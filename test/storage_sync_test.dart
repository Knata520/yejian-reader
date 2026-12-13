import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_reader/core/preferences.dart';
import 'package:offline_reader/data/database.dart';
import 'package:offline_reader/data/reader_store.dart';
import 'package:offline_reader/services/covers.dart';
import 'package:offline_reader/services/import_books.dart';
import 'package:offline_reader/services/lan_sync.dart';
import 'package:offline_reader/services/library_storage.dart';
import 'package:offline_reader/services/sync_store.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

const aId = 'aaaaaaaa-1111-4444-8888-111111111111';
const bId = 'bbbbbbbb-2222-4444-8888-222222222222';
final bytes = '离线测试。'.codeUnits.map((value) => value & 0xff).toList();
final bookHash = sha1.convert(bytes).toString();

Future<LibraryStorage> library() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await Preferences.load();
  final db = ReaderDatabase(NativeDatabase.memory());
  final root = await Directory.systemTemp.createTemp('offline-reader-test-');
  addTearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });
  return LibraryStorage(
    ReaderStore(db, prefs.deviceId),
    prefs,
    Directory(p.join(root.path, 'library')),
  );
}

Future<Book> seed(
  LibraryStorage storage, {
  String? series,
  bool local = true,
  String hash = '',
  String title = '试读',
  List<int>? content,
}) async {
  final id = hash.isEmpty ? bookHash : hash;
  final date = DateTime.utc(2026, 12, 10);
  if (local) {
    await LibraryStorage.writeFile(
      storage.bookFile(id, 'txt'),
      Stream.value(content ?? bytes),
    );
  }
  await storage.store.db
      .into(storage.store.db.books)
      .insert(
        BooksCompanion.insert(
          uuid: ReaderStore.uuid.v4(),
          fileHash: id,
          title: title,
          format: 'txt',
          addedAt: date,
          updatedAt: date,
          hasLocalFile: Value(local),
          localFileName: Value(local ? '$id.txt' : null),
          seriesUuid: Value(series),
          seriesIndex: series == null ? const Value.absent() : const Value(2.5),
        ),
      );
  return (await storage.store.book(id))!;
}

Future<File> epub(LibraryStorage storage, String container, String name) {
  final archive = Archive()
    ..addFile(
      ArchiveFile.bytes('META-INF/container.xml', utf8.encode(container)),
    );
  return File(p.join(storage.root.parent.path, '$name.epub'))
      .writeAsBytes(ZipEncoder().encode(archive));
}

LibraryManifest manifest(
  String peer,
  List<ReadingProgress> progress, {
  String? base,
}) => LibraryManifest(
  deviceId: peer,
  books: [],
  series: [],
  bookmarks: [],
  sessions: [],
  available: {},
  covers: {},
  progress: progress,
  baselines: {bookHash: ?base},
);

ReadingProgress position(
  String device,
  String revision,
  double percent,
  int day,
) => ReadingProgress(
  bookHash: bookHash,
  locator: 'char:${(percent * 1000).round()}',
  percent: percent,
  deviceId: device,
  updatedAt: DateTime.utc(2026, 12, day),
  revision: revision,
);

void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  test('畸形 EPUB 缺少 rootfile 或 full-path 时按文件名导入', () async {
    final storage = await library();
    await storage.preferences.setFlag('autoCover', false);
    final importer = BookImporter(storage, Covers());
    for (final (xml, name) in [
      ('<container><rootfiles/></container>', 'no-rootfile'),
      ('<container><rootfiles><rootfile/></rootfiles></container>', 'no-path'),
    ]) {
      final source = await epub(storage, xml, name);
      expect(() => readEpubMetadata(source.path), throwsFormatException);
      final book = await importer.add(source.path);
      expect(book.title, name);
      expect(book.hasLocalFile, isTrue);
      expect(await storage.bookFile(book.fileHash, 'epub').exists(), isTrue);
    }
  });

  test('入库写入失败后清理复制的书籍与生成的封面', () async {
    final storage = await library();
    final source = await epub(storage, '<container/>', 'declined');
    final hash = await LibraryStorage.hashFile(source);
    await storage.store.db.customStatement('''
      CREATE TRIGGER reject_import BEFORE INSERT ON books
      BEGIN SELECT RAISE(ABORT, 'test import failure'); END
    ''');
    await expectLater(
      BookImporter(storage, Covers()).add(source.path),
      throwsA(isA<Exception>()),
    );
    expect(await storage.store.book(hash), isNull);
    expect(await storage.bookFile(hash, 'epub').exists(), isFalse);
    expect(await storage.coverFile(hash).exists(), isFalse);
    expect(await source.exists(), isTrue);
  });

  test('只记录正数阅读时长', () async {
    final storage = await library();
    await seed(storage);
    for (final seconds in [-8, 0, 8]) {
      await storage.store.addSession(bookHash, DateTime.utc(2026), seconds);
    }
    expect((await storage.store.watchSessions().first).single.durationSec, 8);
  });

  test('本机清理保留封面与进度，彻底移除写入墓碑', () async {
    final storage = await library();
    final book = await seed(storage);
    await LibraryStorage.writeFile(
      storage.coverFile(bookHash),
      Stream.value([1, 2, 3]),
    );
    await storage.store.saveProgress(bookHash, 'char:20', .2);
    await storage.clearBook(book, remove: false);
    expect(await storage.bookFile(bookHash, 'txt').exists(), false);
    expect(await storage.coverFile(bookHash).exists(), true);
    expect((await storage.store.book(bookHash))!.deleted, false);
    expect((await storage.store.book(bookHash))!.hasLocalFile, false);
    expect((await storage.store.progress(bookHash))!.locator, 'char:20');
    await storage.clearBook(book, remove: true);
    expect((await storage.store.book(bookHash))!.deleted, true);
  });

  test('迁移先验证副本并切换书库路径，SQLite 进度可继续读取', () async {
    final storage = await library();
    await seed(storage);
    await storage.store.saveProgress(bookHash, 'char:10', .1);
    final old = storage.bookFile(bookHash, 'txt');
    final dest = p.join(storage.defaultRoot.parent.path, 'external');
    await storage.migrate(dest);
    expect(await old.exists(), false);
    expect(await storage.bookFile(bookHash, 'txt').readAsBytes(), bytes);
    expect((await storage.store.progress(bookHash))!.percent, .1);
  });

  test('Schema v1 检查唯一键、外键和进度约束', () async {
    final storage = await library();
    final db = storage.store.db;
    await seed(storage);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, 1);
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')),
      containsAll([
        'books',
        'series',
        'progress',
        'bookmarks',
        'reading_sessions',
        'translation_cache',
        'progress_baselines',
      ]),
    );
    await expectLater(seed(storage, local: false), throwsA(isA<Exception>()));
    await expectLater(
      db
          .into(db.progress)
          .insert(
            ProgressCompanion.insert(
              bookHash: 'missing',
              locator: 'char:1',
              percent: .1,
              deviceId: aId,
              updatedAt: DateTime.now(),
              revision: 'a',
            ),
          ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db
          .into(db.progress)
          .insert(
            ProgressCompanion.insert(
              bookHash: bookHash,
              locator: 'char:1',
              percent: 1.1,
              deviceId: aId,
              updatedAt: DateTime.now(),
              revision: 'a',
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('双端修改与单端倒退均需要选择，单端推进自动合并', () {
    final base = position(aId, 'base', .4, 2);
    final advanced = position(bId, 'new', .6, 3);
    final backward = position(bId, 'back', .2, 4);
    final local = position(aId, 'local', .5, 3);
    final first = manifest(aId, [base], base: 'base');
    expect(mergeLibraries(first, manifest(bId, [advanced])).conflicts, isEmpty);
    expect(
      mergeLibraries(
        first,
        manifest(bId, [advanced]),
      ).manifest.progress.single.revision,
      'new',
    );
    expect(
      mergeLibraries(first, manifest(bId, [backward])).conflicts,
      hasLength(1),
    );
    final changed = manifest(aId, [local], base: 'base');
    expect(
      mergeLibraries(changed, manifest(bId, [advanced])).conflicts,
      hasLength(1),
    );
    expect(
      mergeLibraries(
        changed,
        manifest(bId, [advanced]),
        takeRemote: {bookHash: false},
      ).manifest.progress.single.revision,
      'local',
    );
  });

  test('HTTP 配对、系列标识、双向封面、流式拉取、会话去重及墓碑传播', () async {
    final a = await library();
    final b = await library();
    await a.store.saveSeries('阅读系列');
    final series = (await a.store.watchSeries().first).single;
    await seed(a, series: series.uuid);
    await LibraryStorage.writeFile(
      a.coverFile(bookHash),
      Stream.value([1, 2, 3]),
    );
    await a.store.addSession(bookHash, DateTime.utc(2026, 12, 10), 87);
    final receiver = LanReceiver(SyncStore(a));
    final client = LanClient(SyncStore(b));
    addTearDown(client.dispose);
    addTearDown(receiver.close);
    await receiver.start(
      port: 0,
      discovery: false,
      address: InternetAddress.loopbackIPv4,
    );
    final target = LanPeer.parse(
      LanPeer('127.0.0.1', receiver.port!, code: receiver.code).qr,
    );
    expect(target.host, '127.0.0.1');
    expect(target.port, receiver.port);
    expect(target.code, receiver.code);
    Future<Map<String, bool>?> resolve(
      List<ProgressConflict> conflicts,
      Map<String, String> _,
    ) async => {for (final conflict in conflicts) conflict.hash: true};
    final wrongCode = target.code == '000000' ? '000001' : '000000';
    await expectLater(
      client.synchronize(
        LanPeer(target.host, target.port, code: wrongCode),
        resolve,
      ),
      throwsA(isA<StateError>()),
    );
    expect(await client.synchronize(target, resolve), true);
    final item = (await b.store.book(bookHash))!;
    expect(item.seriesUuid, series.uuid);
    expect(item.seriesIndex, 2.5);
    expect(item.hasLocalFile, false);
    expect(await b.coverFile(bookHash).readAsBytes(), [1, 2, 3]);
    expect(await client.pullAll(), 1);
    expect(await b.bookFile(bookHash, 'txt').readAsBytes(), bytes);
    expect(await client.synchronize(target, resolve), true);
    expect(await b.store.watchSessions().first, hasLength(1));
    final removed = (await b.store.book(bookHash))!;
    await b.clearBook(removed, remove: true);
    expect(await client.synchronize(target, resolve), true);
    expect((await a.store.book(bookHash))!.deleted, true);
    expect(await a.bookFile(bookHash, 'txt').exists(), false);
  });

  test('首本封面写入失败后仍同步下一本封面', () async {
    final source = await library();
    final target = await library();
    const otherHash = '0000000000000000000000000000000000000001';
    final first = await seed(source, local: false);
    final second = await seed(source, local: false, hash: otherHash);
    for (final book in [first, second]) {
      await LibraryStorage.writeFile(
        source.coverFile(book.fileHash),
        Stream.value([4, 5, 6]),
      );
    }
    // Force the first downloaded cover's atomic rename to fail.
    await Directory(target.coverFile(first.fileHash).path)
        .create(recursive: true);
    final receiver = LanReceiver(SyncStore(source));
    final client = LanClient(SyncStore(target));
    addTearDown(client.dispose);
    addTearDown(receiver.close);
    await receiver.start(
      port: 0,
      discovery: false,
      address: InternetAddress.loopbackIPv4,
    );
    final peer = LanPeer('127.0.0.1', receiver.port!, code: receiver.code);
    expect(await client.synchronize(peer, (_, _) async => null), isTrue);
    expect(client.failedCoverCount, 1);
    expect(await target.coverFile(second.fileHash).readAsBytes(), [4, 5, 6]);
    await Directory(target.coverFile(first.fileHash).path).delete();
    expect(await client.synchronize(peer, (_, _) async => null), isTrue);
    expect(client.failedCoverCount, 0);
    expect(await target.coverFile(first.fileHash).readAsBytes(), [4, 5, 6]);
  });

  test('单本和批量拉取按书名、顺序和接收字节数报告进度', () async {
    final source = await library();
    final target = await library();
    final books = <Book>[];
    final lengths = <String, int>{};
    for (var i = 0; i < 3; i++) {
      final content = List<int>.filled(262144 * (i + 1), 65 + i);
      final hash = sha1.convert(content).toString();
      books.add(
        await seed(source, hash: hash, title: '卷 $i', content: content),
      );
      lengths['卷 $i'] = content.length;
    }
    final receiver = LanReceiver(SyncStore(source));
    final client = LanClient(SyncStore(target));
    addTearDown(receiver.close);
    addTearDown(client.dispose);
    await receiver.start(
      port: 0,
      discovery: false,
      address: InternetAddress.loopbackIPv4,
    );
    final peer = LanPeer('127.0.0.1', receiver.port!, code: receiver.code);
    expect(await client.synchronize(peer, (_, _) async => null), isTrue);

    void checkProgress(
      List<PullProgress> events,
      int index,
      int total,
      String title,
    ) {
      final length = lengths[title];
      expect(events.length, greaterThanOrEqualTo(2));
      expect(
        events.every(
          (p) =>
              p.current == index &&
              p.total == total &&
              p.title == title &&
              p.totalBytes == length,
        ),
        isTrue,
      );
      final amounts = events.map((p) => p.receivedBytes).toList();
      expect(amounts, orderedEquals(amounts.toList()..sort()));
      expect(amounts.first, 0);
      expect(amounts.last, length);
    }

    final single = <PullProgress>[];
    await client.pull(books.first.fileHash, onProgress: single.add);
    checkProgress(single, 1, 1, books.first.title);

    final batch = <PullProgress>[];
    expect(await client.pullAll(onProgress: batch.add), 2);
    expect(
      batch.map((p) => p.current),
      orderedEquals(batch.map((p) => p.current).toList()..sort()),
    );
    final missing = client.remote!.available
        .where((hash) => hash != books.first.fileHash)
        .map((hash) => books.singleWhere((book) => book.fileHash == hash))
        .toList();
    for (var i = 0; i < missing.length; i++) {
      checkProgress(
        batch.where((p) => p.current == i + 1).toList(),
        i + 1,
        2,
        missing[i].title,
      );
    }
    expect(await client.pullAll(onProgress: (_) => fail('本地书籍不应再次拉取')), 0);
  });
}
