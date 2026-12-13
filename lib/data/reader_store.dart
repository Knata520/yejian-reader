import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

class ReaderStore {
  ReaderStore(this.db, this.deviceId);

  final ReaderDatabase db;
  final String deviceId;
  static const uuid = Uuid();

  Stream<List<Book>> watchBooks() =>
      (db.select(db.books)..where((b) => b.deleted.not())).watch();
  Stream<List<BookSeries>> watchSeries() =>
      (db.select(db.series)..where((s) => s.deleted.not())).watch();
  Stream<List<ReadingProgress>> watchProgress() =>
      db.select(db.progress).watch();
  Stream<List<ReadingSession>> watchSessions() =>
      db.select(db.readingSessions).watch();
  Stream<List<Bookmark>> watchBookmarks(String hash) =>
      (db.select(db.bookmarks)
            ..where((b) => b.bookHash.equals(hash) & b.deleted.not())
            ..orderBy([(b) => OrderingTerm.desc(b.createdAt)]))
          .watch();

  Future<Book?> book(String hash) => (db.select(
    db.books,
  )..where((b) => b.fileHash.equals(hash))).getSingleOrNull();

  Future<ReadingProgress?> progress(String hash) => (db.select(
    db.progress,
  )..where((p) => p.bookHash.equals(hash))).getSingleOrNull();

  Future<int> updateBook(String hash, BooksCompanion values) => (db.update(
    db.books,
  )..where((b) => b.fileHash.equals(hash))).write(values);

  Future<void> opened(String hash) async {
    await updateBook(
      hash,
      BooksCompanion(lastOpenedAt: Value(DateTime.now().toUtc())),
    );
  }

  Future<bool> saveProgress(String hash, String locator, double percent) =>
      db.transaction(() async {
        final currentBook = await book(hash);
        if (currentBook == null || currentBook.deleted) return false;
        final current = await progress(hash);
        final value = percent.isFinite
            ? percent.clamp(0.0, 1.0).toDouble()
            : 0.0;
        final now = DateTime.now().toUtc();
        if (current?.locator != locator || current?.percent != value) {
          await db
              .into(db.progress)
              .insertOnConflictUpdate(
                ProgressCompanion.insert(
                  bookHash: hash,
                  locator: locator,
                  percent: value,
                  deviceId: deviceId,
                  updatedAt: now,
                  revision: uuid.v4(),
                  lastSyncedPercent: Value(current?.lastSyncedPercent),
                ),
              );
        }
        if (value < .99 ||
            currentBook.finished ||
            currentBook.finishedOverride == -1) {
          return false;
        }
        await updateBook(
          hash,
          BooksCompanion(
            finished: const Value(true),
            finishedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        return true;
      });

  Future<void> setFinished(String hash, bool finished) async {
    final now = DateTime.now().toUtc();
    await updateBook(
      hash,
      BooksCompanion(
        finished: Value(finished),
        finishedAt: Value(finished ? now : null),
        finishedOverride: Value(finished ? 1 : -1),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> saveSeries(String name, {String? id}) async {
    final now = DateTime.now().toUtc();
    if (id == null) {
      await db
          .into(db.series)
          .insert(
            SeriesCompanion.insert(uuid: uuid.v4(), name: name, updatedAt: now),
          );
    } else {
      await (db.update(db.series)..where((s) => s.uuid.equals(id))).write(
        SeriesCompanion(name: Value(name), updatedAt: Value(now)),
      );
    }
  }

  Future<void> deleteSeries(String id) => db.transaction(() async {
    final now = DateTime.now().toUtc();
    await (db.update(db.series)..where((s) => s.uuid.equals(id))).write(
      SeriesCompanion(deleted: const Value(true), updatedAt: Value(now)),
    );
    await (db.update(db.books)..where((b) => b.seriesUuid.equals(id))).write(
      BooksCompanion(
        seriesUuid: const Value(null),
        seriesIndex: const Value(null),
        updatedAt: Value(now),
      ),
    );
  });

  Future<void> assignSeries(
    Iterable<String> hashes,
    String? series, {
    double? index,
  }) async {
    await (db.update(db.books)..where((b) => b.fileHash.isIn(hashes))).write(
      BooksCompanion(
        seriesUuid: Value(series),
        seriesIndex: Value(index),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> saveBookmark(
    String hash,
    String locator, {
    String excerpt = '',
    String note = '',
  }) => db.transaction(() async {
    final now = DateTime.now().toUtc();
    if (excerpt.isEmpty) {
      final existing =
          await (db.select(db.bookmarks)..where(
                (b) =>
                    b.bookHash.equals(hash) &
                    b.locator.equals(locator) &
                    b.excerpt.equals('') &
                    b.deleted.not(),
              ))
              .get();
      if (existing.isNotEmpty) {
        await (db.update(
          db.bookmarks,
        )..where((b) => b.id.isIn(existing.map((row) => row.id)))).write(
          BookmarksCompanion(deleted: const Value(true), updatedAt: Value(now)),
        );
        return;
      }
    }
    await db
        .into(db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            uuid: uuid.v4(),
            bookHash: hash,
            locator: locator,
            excerpt: excerpt,
            note: note,
            createdAt: now,
            updatedAt: now,
          ),
        );
  });

  Future<void> deleteBookmark(String id) async {
    await (db.update(db.bookmarks)..where((b) => b.uuid.equals(id))).write(
      BookmarksCompanion(
        deleted: const Value(true),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> addSession(String hash, DateTime start, int seconds) async {
    if (seconds <= 0) return;
    await db
        .into(db.readingSessions)
        .insert(
          ReadingSessionsCompanion.insert(
            uuid: uuid.v4(),
            bookHash: hash,
            start: start.toUtc(),
            durationSec: seconds,
            deviceId: deviceId,
          ),
        );
  }
}
