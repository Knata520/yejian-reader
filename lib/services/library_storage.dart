import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';
import 'package:uuid/uuid.dart';

import '../core/preferences.dart';
import '../data/database.dart';
import '../data/reader_store.dart';

class LibraryStorage {
  LibraryStorage(this.store, this.preferences, this.defaultRoot);

  final ReaderStore store;
  final Preferences preferences;
  final Directory defaultRoot;
  final Lock writes = Lock();
  final _coverRevisions = <String, ValueNotifier<int>>{};

  ValueListenable<int> coverRevision(String hash) =>
      _coverRevisions.putIfAbsent(hash, () => ValueNotifier(0));

  void coverWritten(String hash, File file) {
    ImageCache? cache;
    try {
      cache = PaintingBinding.instance.imageCache;
    } on FlutterError {
      // Storage can run without a binding in tests.
    } on TypeError {
      // The missing binding is a null check failure in release mode.
    }
    cache?.evict(FileImage(file));
    final revision = _coverRevisions[hash];
    if (revision != null) revision.value++;
  }

  Directory get root =>
      Directory(preferences.string('libraryRoot', defaultRoot.path));

  File bookFile(String hash, String format) {
    _validate(hash);
    if (!const {'epub', 'txt', 'pdf'}.contains(format)) {
      throw ArgumentError.value(format, 'format');
    }
    return File(p.join(root.path, 'books', '$hash.$format'));
  }

  File coverFile(String hash) {
    _validate(hash);
    return File(p.join(root.path, 'covers', '$hash.jpg'));
  }

  static bool isHash(String hash) => RegExp(r'^[0-9a-f]{40}$').hasMatch(hash);

  static void _validate(String hash) {
    if (!isHash(hash)) throw ArgumentError.value(hash, 'hash');
  }

  static Future<String> hashFile(File file) async =>
      (await sha1.bind(file.openRead()).first).toString();

  static Future<void> writeFile(
    File destination,
    Stream<List<int>> content, {
    String? expectedHash,
    int? maxBytes,
  }) async {
    await destination.parent.create(recursive: true);
    final part = File('${destination.path}.${const Uuid().v4()}.part');
    try {
      final sink = part.openWrite();
      var count = 0;
      try {
        await sink.addStream(
          content.map((chunk) {
            count += chunk.length;
            if (maxBytes != null && count > maxBytes) {
              throw const FileSystemException('文件超出允许大小');
            }
            return chunk;
          }),
        );
      } finally {
        await sink.close();
      }
      if (expectedHash != null && await hashFile(part) != expectedHash) {
        throw const FileSystemException('文件 SHA-1 校验失败');
      }
      await part.rename(destination.path);
    } finally {
      if (await part.exists()) await part.delete();
    }
  }

  Future<void> clearBook(Book book, {required bool remove}) =>
      writes.synchronized(() async {
        final current = await store.book(book.fileHash);
        if (current == null) return;
        final file = bookFile(current.fileHash, current.format);
        // Stage the file until the database update succeeds.
        final staged = await file.exists()
            ? await file.rename('${file.path}.removing')
            : null;
        try {
          await store.updateBook(
            current.fileHash,
            BooksCompanion(
              hasLocalFile: const Value(false),
              localFileName: const Value(null),
              deleted: remove ? const Value(true) : const Value.absent(),
              updatedAt: remove
                  ? Value(DateTime.now().toUtc())
                  : const Value.absent(),
            ),
          );
        } catch (_) {
          if (staged != null) await staged.rename(file.path);
          rethrow;
        }
        if (staged != null) await staged.delete();
      });

  Future<void> recoverInterruptedRemoval() => writes.synchronized(() async {
    final directory = Directory(p.join(root.path, 'books'));
    if (!await directory.exists()) return;
    final removed = RegExp(r'^([a-f0-9]{40})\.(epub|txt|pdf)\.removing$');
    await for (final file in directory.list(followLinks: false)) {
      final name = removed.firstMatch(p.basename(file.path));
      if (file is! File || name == null) continue;
      final book = await store.book(name[1]!);
      if (book != null &&
          book.hasLocalFile &&
          !book.deleted &&
          book.format == name[2]) {
        final destination = bookFile(book.fileHash, book.format);
        if (!await destination.exists()) {
          await file.rename(destination.path);
          continue;
        }
      }
      await file.delete();
    }
  });

  Future<void> migrate(String path) => writes.synchronized(() async {
    final source = root;
    final target = Directory(p.normalize(p.absolute(path)));
    await target.create(recursive: true);
    final destination = await target.resolveSymbolicLinks();
    final origin = await source.exists()
        ? await source.resolveSymbolicLinks()
        : source.absolute.path;
    if (p.equals(origin, destination)) return;
    if (p.isWithin(origin, destination) || p.isWithin(destination, origin)) {
      throw const FileSystemException('请选择与原书库互不包含的目录');
    }

    final moved = <File>[];
    for (final folder in ['books', 'covers']) {
      final from = Directory(p.join(origin, folder));
      final to = await Directory(p.join(destination, folder)).create();
      if (!p.isWithin(destination, await to.resolveSymbolicLinks())) {
        throw const FileSystemException('目标目录包含指向书库之外的链接');
      }
      if (!await from.exists()) continue;
      if (!p.isWithin(origin, await from.resolveSymbolicLinks())) {
        throw const FileSystemException('原目录包含指向书库之外的链接');
      }
      await for (final file
          in from
              .list(followLinks: false)
              .where((e) => e is File)
              .cast<File>()) {
        final name = p.basename(file.path);
        final validName = folder == 'covers'
            ? RegExp(r'^[a-f0-9]{40}\.jpg$')
            : RegExp(r'^[a-f0-9]{40}\.(epub|txt|pdf)$');
        if (!validName.hasMatch(name)) continue;
        final targetFile = File(p.join(to.path, name));
        final digest = await hashFile(file);
        if (await targetFile.exists()) {
          if (await hashFile(targetFile) != digest) {
            throw FileSystemException('目标目录存在不同内容的同名文件', targetFile.path);
          }
        } else {
          await writeFile(targetFile, file.openRead(), expectedHash: digest);
        }
        moved.add(file);
      }
    }
    await preferences.setString('libraryRoot', destination);
    // The verified copy is active. Files still open in a native viewer can
    // remain in the old directory until it is safe to remove them.
    for (final file in moved) {
      try {
        await file.delete();
      } on FileSystemException {
        // Windows may hold an exclusive lock.
      }
    }
  });
}
