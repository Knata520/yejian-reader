import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

@DataClassName('BookSeries')
class Series extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
}

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get fileHash => text().unique()();
  TextColumn get title => text()();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get format => text().customConstraint(
    "NOT NULL CHECK (format IN ('epub', 'txt', 'pdf'))",
  )();
  TextColumn get localFileName => text().nullable()();
  BoolColumn get hasLocalFile => boolean().withDefault(const Constant(false))();
  TextColumn get coverFileName => text().nullable()();
  TextColumn get seriesUuid => text().nullable().references(Series, #uuid)();
  RealColumn get seriesIndex => real().nullable()();
  BoolColumn get finished => boolean().withDefault(const Constant(false))();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  IntColumn get finishedOverride => integer().withDefault(const Constant(0))();
}

@DataClassName('ReadingProgress')
class Progress extends Table {
  TextColumn get bookHash => text().references(Books, #fileHash)();
  TextColumn get locator => text()();
  RealColumn get percent =>
      real().customConstraint('NOT NULL CHECK (percent BETWEEN 0 AND 1)')();
  TextColumn get deviceId => text()();
  DateTimeColumn get updatedAt => dateTime()();
  RealColumn get lastSyncedPercent => real().nullable()();
  TextColumn get revision => text()();

  @override
  Set<Column> get primaryKey => {bookHash};
}

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get bookHash => text().references(Books, #fileHash)();
  TextColumn get locator => text()();
  TextColumn get excerpt => text()();
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
}

class ReadingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get bookHash => text().references(Books, #fileHash)();
  DateTimeColumn get start => dateTime()();
  IntColumn get durationSec =>
      integer().customConstraint('NOT NULL CHECK (duration_sec > 0)')();
  TextColumn get deviceId => text()();
}

@DataClassName('CachedTranslation')
class TranslationCache extends Table {
  TextColumn get hash => text()();
  TextColumn get provider => text()();
  TextColumn get mode => text()();
  TextColumn get targetLang => text()();
  TextColumn get result => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {hash};
}

class ProgressBaselines extends Table {
  TextColumn get peerId => text()();
  TextColumn get bookHash => text().references(Books, #fileHash)();
  TextColumn get revision => text()();

  @override
  Set<Column> get primaryKey => {peerId, bookHash};
}

@DriftDatabase(
  tables: [
    Series,
    Books,
    Progress,
    Bookmarks,
    ReadingSessions,
    TranslationCache,
    ProgressBaselines,
  ],
)
class ReaderDatabase extends _$ReaderDatabase {
  ReaderDatabase(super.executor);

  factory ReaderDatabase.open(File file) =>
      ReaderDatabase(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX bookmarks_book ON bookmarks (book_hash, deleted)',
      );
      await customStatement(
        'CREATE INDEX sessions_start ON reading_sessions (start)',
      );
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
