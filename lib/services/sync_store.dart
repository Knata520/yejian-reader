import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../data/database.dart';
import 'library_storage.dart';

typedef Json = Map<String, dynamic>;

class ProgressConflict {
  const ProgressConflict(this.hash, this.local, this.remote);
  final String hash;
  final ReadingProgress local;
  final ReadingProgress remote;
}

class LibraryManifest {
  LibraryManifest({
    required this.deviceId,
    required this.series,
    required this.books,
    required this.progress,
    required this.bookmarks,
    required this.sessions,
    required this.available,
    required this.covers,
    required this.baselines,
  });

  factory LibraryManifest.decode(Json json) {
    List<Json> rows(String key) => (json[key] as List).cast<Json>();
    Json withLocalId(Json row) => {...row, 'id': 0};
    final books = rows('books')
        .map(
          (row) => Book.fromJson({
            ...withLocalId(row),
            'localFileName': null,
            'hasLocalFile': false,
          }),
        )
        .toList();
    if (books.any(
      (book) =>
          !LibraryStorage.isHash(book.fileHash) ||
          !const {'txt', 'epub', 'pdf'}.contains(book.format),
    )) {
      throw const FormatException('书库清单包含无效文件标识');
    }
    final progress = rows('progress').map(ReadingProgress.fromJson).toList();
    if (progress.any(
      (row) =>
          row.locator.isEmpty ||
          row.locator.length > 8192 ||
          !row.percent.isFinite ||
          row.percent < 0 ||
          row.percent > 1,
    )) {
      throw const FormatException('书库清单包含无效进度');
    }
    final covers = (json['covers'] as Map).cast<String, String>();
    if (covers.entries.any(
      (entry) =>
          !LibraryStorage.isHash(entry.key) ||
          !LibraryStorage.isHash(entry.value),
    )) {
      throw const FormatException('无效封面校验值');
    }
    return LibraryManifest(
      deviceId: json['deviceId'] as String,
      series: rows('series')
          .map((row) => BookSeries.fromJson(withLocalId(row)))
          .toList(),
      books: books,
      progress: progress,
      bookmarks: rows('bookmarks')
          .map((row) => Bookmark.fromJson(withLocalId(row)))
          .toList(),
      sessions: rows('sessions')
          .map((row) => ReadingSession.fromJson(withLocalId(row)))
          .toList(),
      available: (json['available'] as List).cast<String>().toSet(),
      covers: covers,
      baselines: (json['baselines'] as Map).cast<String, String>(),
    );
  }

  final String deviceId;
  final List<BookSeries> series;
  final List<Book> books;
  final List<ReadingProgress> progress;
  final List<Bookmark> bookmarks;
  final List<ReadingSession> sessions;
  final Set<String> available;
  final Map<String, String> covers;
  final Map<String, String> baselines;

  Json encode() {
    Json portable(Json json) => json..remove('id');
    return {
      'deviceId': deviceId,
      'series': series.map((s) => portable(s.toJson())).toList(),
      'books': books
          .map(
            (b) => portable(b.toJson())
              ..remove('localFileName')
              ..remove('hasLocalFile'),
          )
          .toList(),
      'progress': progress
          .map((p) => p.toJson()..remove('lastSyncedPercent'))
          .map((p) => {...p, 'lastSyncedPercent': null})
          .toList(),
      'bookmarks': bookmarks.map((b) => portable(b.toJson())).toList(),
      'sessions': sessions.map((s) => portable(s.toJson())).toList(),
      'available': available.toList(),
      'covers': covers,
      'baselines': baselines,
    };
  }
}

class MergedLibrary {
  const MergedLibrary(this.manifest, this.conflicts);
  final LibraryManifest manifest;
  final List<ProgressConflict> conflicts;
}

Map<String, T> _by<T>(Iterable<T> rows, String Function(T) key) => {
  for (final row in rows) key(row): row,
};

T _latest<T>(
  T local,
  T remote,
  DateTime Function(T) date,
  Json Function(T) encode,
  bool Function(T) deleted,
) {
  final byDate = date(local).compareTo(date(remote));
  if (byDate != 0) return byDate > 0 ? local : remote;
  if (deleted(local) != deleted(remote)) return deleted(local) ? local : remote;
  String canonical(T row) => jsonEncode(
    encode(row)
      ..remove('id')
      ..remove('hasLocalFile')
      ..remove('localFileName'),
  );
  return canonical(local).compareTo(canonical(remote)) >= 0 ? local : remote;
}

List<T> _merge<T>(
  Iterable<T> local,
  Iterable<T> remote,
  String Function(T) key,
  T Function(T, T) reconcile,
) {
  final records = _by(local, key);
  for (final row in remote) {
    records.update(
      key(row),
      (existing) => reconcile(existing, row),
      ifAbsent: () => row,
    );
  }
  return records.values.toList();
}

MergedLibrary mergeLibraries(
  LibraryManifest local,
  LibraryManifest remote, {
  Map<String, bool> takeRemote = const {},
}) {
  final series = _merge(
    local.series,
    remote.series,
    (row) => row.uuid,
    (a, b) =>
        _latest(a, b, (s) => s.updatedAt, (s) => s.toJson(), (s) => s.deleted),
  );
  final covers = {...local.covers, ...remote.covers};
  final books = _merge(local.books, remote.books, (row) => row.fileHash, (
    a,
    b,
  ) {
    final winner = _latest(
      a,
      b,
      (r) => r.updatedAt,
      (r) => r.toJson(),
      (r) => r.deleted,
    );
    final cover =
        (identical(winner, a) ? local.covers : remote.covers)[a.fileHash] ??
        local.covers[a.fileHash] ??
        remote.covers[a.fileHash];
    if (cover != null) covers[a.fileHash] = cover;
    final aOpened = a.lastOpenedAt;
    final bOpened = b.lastOpenedAt;
    return winner.copyWith(
      lastOpenedAt: Value(
        aOpened == null || (bOpened != null && bOpened.isAfter(aOpened))
            ? bOpened
            : aOpened,
      ),
    );
  });
  final dead = {
    for (final book in books)
      if (book.deleted) book.fileHash,
  };
  final conflicts = <ProgressConflict>[];
  final progress = _merge(
    local.progress,
    remote.progress,
    (row) => row.bookHash,
    (a, b) {
      if (a.revision == b.revision) return a;
      final hash = a.bookHash;
      final newer = a.updatedAt.isAfter(b.updatedAt) ? a : b;
      final older = identical(newer, a) ? b : a;
      final base = local.baselines[hash] ?? remote.baselines[hash];
      final bothChanged = a.revision != base && b.revision != base;
      final backward =
          newer.updatedAt.isAfter(older.updatedAt) &&
          newer.percent + .00001 < older.percent;
      if (!dead.contains(hash) &&
          ((bothChanged && a.locator != b.locator) || backward)) {
        final choice = takeRemote[hash];
        if (choice != null) return choice ? b : a;
        conflicts.add(ProgressConflict(hash, a, b));
      }
      if (a.revision == base && !backward) return b;
      if (b.revision == base && !backward) return a;
      return newer;
    },
  );
  return MergedLibrary(
    LibraryManifest(
      deviceId: local.deviceId,
      series: series,
      books: books,
      progress: progress,
      bookmarks: _merge(
        local.bookmarks,
        remote.bookmarks,
        (row) => row.uuid,
        (a, b) => _latest(
          a,
          b,
          (r) => r.updatedAt,
          (r) => r.toJson(),
          (r) => r.deleted,
        ),
      ),
      sessions: _merge(
        local.sessions,
        remote.sessions,
        (row) => row.uuid,
        (a, _) => a,
      ),
      available: {...local.available, ...remote.available},
      covers: covers,
      baselines: const {},
    ),
    conflicts,
  );
}

class SyncStore {
  SyncStore(this.storage);
  final LibraryStorage storage;
  ReaderDatabase get db => storage.store.db;
  String get deviceId => storage.store.deviceId;

  Future<LibraryManifest> snapshot(String peer) => storage.writes.synchronized(
    () => db.transaction(() async {
      final books = await db.select(db.books).get();
      final available = <String>{};
      final covers = <String, String>{};
      for (final book in books) {
        if (book.deleted) continue;
        if (book.hasLocalFile &&
            await storage.bookFile(book.fileHash, book.format).exists()) {
          available.add(book.fileHash);
        }
        final cover = storage.coverFile(book.fileHash);
        if (await cover.exists()) {
          covers[book.fileHash] = await LibraryStorage.hashFile(cover);
        }
      }
      return LibraryManifest(
        deviceId: deviceId,
        series: await db.select(db.series).get(),
        books: books,
        progress: await db.select(db.progress).get(),
        bookmarks: await db.select(db.bookmarks).get(),
        sessions: await db.select(db.readingSessions).get(),
        available: available,
        covers: covers,
        baselines: {
          for (final b in await (db.select(
            db.progressBaselines,
          )..where((b) => b.peerId.equals(peer))).get())
            b.bookHash: b.revision,
        },
      );
    }),
  );

  Future<void> apply(
    LibraryManifest merged,
    String peer,
    LibraryManifest expected,
  ) => storage.writes.synchronized(() async {
    final removed = <File>[];
    await db.transaction(() async {
      final now = await db.select(db.progress).get();
      final versions = _by(expected.progress, (row) => row.bookHash);
      if (now.length != versions.length ||
          now.any((row) => versions[row.bookHash]?.revision != row.revision)) {
        throw StateError('同步期间进度发生变化，请重新同步');
      }
      final localBooks = _by(
        await db.select(db.books).get(),
        (row) => row.fileHash,
      );
      final localSeries = await db.select(db.series).get();
      final localMarks = await db.select(db.bookmarks).get();
      bool changed<T>(
        Iterable<T> current,
        Iterable<T> previous,
        String Function(T) key,
        Json Function(T) encode,
      ) {
        final before = _by(previous, key);
        return before.length != current.length ||
            current.any((row) {
              final original = before[key(row)];
              return original == null ||
                  jsonEncode(encode(original)..remove('id')) !=
                      jsonEncode(encode(row)..remove('id'));
            });
      }

      Json publicBook(Book book) => book.toJson()
        ..remove('hasLocalFile')
        ..remove('localFileName');
      if (changed(
            localBooks.values,
            expected.books,
            (b) => b.fileHash,
            publicBook,
          ) ||
          changed(
            localSeries,
            expected.series,
            (s) => s.uuid,
            (s) => s.toJson(),
          ) ||
          changed(
            localMarks,
            expected.bookmarks,
            (b) => b.uuid,
            (b) => b.toJson(),
          )) {
        throw StateError('同步期间书库发生变化，请重新同步');
      }
      final deletedSeries = {
        for (final row in merged.series)
          if (row.deleted) row.uuid,
      };
      await db.batch((batch) {
        for (final row in merged.series) {
          final values = row
              .toCompanion(false)
              .copyWith(id: const Value.absent());
          batch.insert(
            db.series,
            values,
            onConflict: DoUpdate.withExcluded(
              (_, excluded) => values,
              target: [db.series.uuid],
            ),
          );
        }
        for (final row in merged.books) {
          final previous = localBooks[row.fileHash];
          final have = !row.deleted && previous?.hasLocalFile == true;
          final file = storage.bookFile(row.fileHash, row.format);
          if (row.deleted && previous?.hasLocalFile == true) {
            removed.add(storage.bookFile(row.fileHash, previous!.format));
          }
          final values = row
              .toCompanion(false)
              .copyWith(
                id: const Value.absent(),
                hasLocalFile: Value(have),
                localFileName: Value(have ? p.basename(file.path) : null),
                coverFileName: Value(
                  !row.deleted && merged.covers.containsKey(row.fileHash)
                      ? '${row.fileHash}.jpg'
                      : null,
                ),
                seriesUuid: Value(
                  deletedSeries.contains(row.seriesUuid)
                      ? null
                      : row.seriesUuid,
                ),
                seriesIndex: Value(
                  deletedSeries.contains(row.seriesUuid)
                      ? null
                      : row.seriesIndex,
                ),
              );
          batch.insert(
            db.books,
            values,
            onConflict: DoUpdate((_) => values, target: [db.books.fileHash]),
          );
        }
        for (final row in merged.progress) {
          batch.insert(
            db.progress,
            row
                .toCompanion(false)
                .copyWith(lastSyncedPercent: Value(row.percent)),
            mode: InsertMode.insertOrReplace,
          );
          batch.insert(
            db.progressBaselines,
            ProgressBaselinesCompanion.insert(
              peerId: peer,
              bookHash: row.bookHash,
              revision: row.revision,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
        for (final row in merged.bookmarks) {
          final values = row
              .toCompanion(false)
              .copyWith(id: const Value.absent());
          batch.insert(
            db.bookmarks,
            values,
            onConflict: DoUpdate((_) => values, target: [db.bookmarks.uuid]),
          );
        }
        for (final row in merged.sessions) {
          batch.insert(
            db.readingSessions,
            row.toCompanion(false).copyWith(id: const Value.absent()),
            mode: InsertMode.insertOrIgnore,
          );
        }
      });
    });
    for (final file in removed) {
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // The tombstone is durable even if the file is still open.
      }
    }
  });

  Future<void> receiveBook(String hash, Stream<List<int>> bytes) =>
      storage.writes.synchronized(() async {
        final book = await storage.store.book(hash);
        if (book == null || book.deleted) throw StateError('请先同步书库记录');
        final file = storage.bookFile(hash, book.format);
        await LibraryStorage.writeFile(file, bytes, expectedHash: hash);
        await storage.store.updateBook(
          hash,
          BooksCompanion(
            hasLocalFile: const Value(true),
            localFileName: Value(p.basename(file.path)),
          ),
        );
      });

  Future<void> receiveCover(
    String hash,
    String digest,
    Stream<List<int>> bytes,
  ) => storage.writes.synchronized(() async {
    final book = await storage.store.book(hash);
    if (book == null || book.deleted) throw StateError('书籍已从书库移除');
    final file = storage.coverFile(hash);
    await LibraryStorage.writeFile(
      file,
      bytes,
      expectedHash: digest,
      maxBytes: 8 * 1024 * 1024,
    );
    storage.coverWritten(hash, file);
    await storage.store.updateBook(
      hash,
      BooksCompanion(coverFileName: Value(p.basename(file.path))),
    );
  });
}
