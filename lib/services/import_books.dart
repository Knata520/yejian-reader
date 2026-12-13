import 'dart:io';
import 'dart:math' as math;
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:ui' as ui;

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:xml/xml.dart';

import '../data/database.dart';
import '../data/reader_store.dart';
import 'covers.dart';
import 'library_storage.dart';

typedef BookMetadata = ({String? title, String? author, Uint8List? cover});

class BookImporter {
  BookImporter(this.storage, this.covers);
  final LibraryStorage storage;
  final Covers covers;

  Future<Book> add(String path) async {
    final source = File(path);
    final ext = p.extension(path).toLowerCase().replaceFirst('.', '');
    if (!const {'epub', 'pdf', 'txt'}.contains(ext)) {
      throw const FormatException('仅支持 EPUB、TXT 与 PDF');
    }
    final hash = await LibraryStorage.hashFile(source);
    String? fallbackDigest;
    final result = await storage.writes.synchronized(() async {
      final store = storage.store;
      final current = await store.book(hash);
      final file = storage.bookFile(hash, ext);
      if (current != null && current.format != ext) {
        throw const FormatException('同一文件已使用不同扩展名导入');
      }
      if (current != null &&
          !current.deleted &&
          current.hasLocalFile &&
          await file.exists()) {
        return current;
      }
      final copy = !p.equals(p.absolute(path), file.absolute.path);
      final now = DateTime.now().toUtc();
      final cover = storage.coverFile(hash);
      var copied = false;
      var newCover = false;
      try {
        if (copy) {
          await LibraryStorage.writeFile(
            file,
            source.openRead(),
            expectedHash: hash,
          );
          copied = true;
        }
        if (current != null) {
          await store.updateBook(
            hash,
            BooksCompanion(
              hasLocalFile: const Value(true),
              localFileName: Value(p.basename(file.path)),
              deleted: const Value(false),
              updatedAt: current.deleted ? Value(now) : const Value.absent(),
            ),
          );
        } else {
          newCover = !await cover.exists();
          BookMetadata? metadata;
          try {
            metadata = switch (ext) {
              'epub' => await compute(readEpubMetadata, file.path),
              'pdf' => await _pdfMetadata(file),
              _ => null,
            };
          } on Exception {
            // A malformed optional metadata block does not discard the file.
          }
          if (metadata?.cover case final bytes?) {
            try {
              await LibraryStorage.writeFile(
                cover,
                Stream.value(await Covers.thumbnail(bytes)),
              );
            } on FormatException {
              // Use the next cover source when the embedded image is unsupported.
            }
          }
          final parsedTitle = metadata?.title?.trim();
          final title = parsedTitle == null || parsedTitle.isEmpty
              ? p.basenameWithoutExtension(path)
              : parsedTitle;
          final author = metadata?.author?.trim() ?? '';
          if (!await cover.exists()) {
            final jpg = await Covers.typeset(title, author, hash);
            await LibraryStorage.writeFile(cover, Stream.value(jpg));
            if (storage.preferences.flag('autoCover', true)) {
              fallbackDigest = sha1.convert(jpg).toString();
            }
          }
          await store.db
              .into(store.db.books)
              .insert(
                BooksCompanion.insert(
                  uuid: ReaderStore.uuid.v4(),
                  fileHash: hash,
                  title: title,
                  author: Value(author),
                  format: ext,
                  localFileName: Value(p.basename(file.path)),
                  hasLocalFile: const Value(true),
                  coverFileName: Value(p.basename(cover.path)),
                  addedAt: now,
                  updatedAt: now,
                ),
              );
        }
      } catch (_) {
        try {
          if (copied && current?.hasLocalFile != true) await file.delete();
        } finally {
          if (newCover && await cover.exists()) await cover.delete();
        }
        rethrow;
      }
      return (await store.book(hash))!;
    });
    if (fallbackDigest case final digest?) {
      unawaited(_automaticCover(result, digest));
    }
    return result;
  }

  Future<void> _automaticCover(Book book, String digest) async {
    try {
      final bytes = await covers.automatic(book.title, book.author);
      if (bytes != null) {
        await replaceCover(book, bytes, expectedPrevious: digest);
      }
    } on Exception {
      // Still readable with its typeset cover.
    }
  }

  Future<void> replaceCover(
    Book book,
    Uint8List jpg, {
    String? expectedPrevious,
  }) => storage.writes.synchronized(() async {
    final current = await storage.store.book(book.fileHash);
    if (current == null || current.deleted) return;
    final file = storage.coverFile(book.fileHash);
    if (expectedPrevious != null &&
        (!await file.exists() ||
            await LibraryStorage.hashFile(file) != expectedPrevious)) {
      return;
    }
    await LibraryStorage.writeFile(file, Stream.value(jpg));
    storage.coverWritten(book.fileHash, file);
    await storage.store.updateBook(
      book.fileHash,
      BooksCompanion(
        coverFileName: Value(p.basename(file.path)),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  });

  Future<BookMetadata> _pdfMetadata(File file) async {
    final document = await PdfDocument.openFile(file.path);
    try {
      final (title, author) = await document.useNativeDocumentHandle(
        _readPdfInfo,
      );
      if (document.pages.isEmpty) {
        return (title: title, author: author, cover: null);
      }
      final page = document.pages.first;
      final ratio = math.min(1.0, 550 / math.max(page.width, page.height));
      final rendered = await page.render(
        fullWidth: page.width * ratio,
        fullHeight: page.height * ratio,
      );
      if (rendered == null) return (title: title, author: author, cover: null);
      try {
        final frame = await rendered.createImage();
        try {
          final raster = await frame.toByteData(format: ui.ImageByteFormat.png);
          return (
            title: title,
            author: author,
            cover: raster?.buffer.asUint8List(),
          );
        } finally {
          frame.dispose();
        }
      } finally {
        rendered.dispose();
      }
    } finally {
      await document.dispose();
    }
  }
}

BookMetadata readEpubMetadata(String file) {
  final input = InputFileStream(file);
  try {
    final zip = ZipDecoder().decodeStream(input);
    XmlDocument xml(String name) {
      final entry = zip.findFile(name);
      if (entry == null || entry.size > 4 * 1024 * 1024) {
        throw const FormatException('EPUB 元数据缺失');
      }
      return XmlDocument.parse(utf8.decode(entry.content));
    }

    final path = xml('META-INF/container.xml').descendants
        .whereType<XmlElement>()
        .where((e) => e.name.local == 'rootfile')
        .firstOrNull
        ?.getAttribute('full-path');
    if (path == null || path.trim().isEmpty) {
      throw const FormatException('EPUB 元数据缺失');
    }
    final opf = xml(path);
    final nodes = opf.descendants.whereType<XmlElement>().toList();
    final title = nodes
        .where((e) => e.name.local == 'title')
        .firstOrNull
        ?.innerText;
    final author = nodes
        .where((e) => e.name.local == 'creator')
        .firstOrNull
        ?.innerText;
    final coverId = nodes
        .where(
          (e) => e.name.local == 'meta' && e.getAttribute('name') == 'cover',
        )
        .firstOrNull
        ?.getAttribute('content');
    final item = nodes
        .where(
          (e) =>
              e.name.local == 'item' &&
              ((e.getAttribute('properties') ?? '')
                      .split(RegExp(r'\s+'))
                      .contains('cover-image') ||
                  (coverId != null && e.getAttribute('id') == coverId)),
        )
        .firstOrNull;
    final href = item?.getAttribute('href');
    final location = href == null
        ? null
        : p.posix.normalize(
            p.posix.join(
              p.posix.dirname(path),
              Uri.decodeComponent(href.split('#').first),
            ),
          );
    final entry = location == null ? null : zip.findFile(location);
    return (
      title: title,
      author: author,
      cover: entry == null || entry.size > 16 * 1024 * 1024
          ? null
          : Uint8List.fromList(entry.content),
    );
  } finally {
    input.closeSync();
  }
}

(String?, String?) _readPdfInfo(int address) {
  final pdfium = getPdfium();
  final handle = Pointer<fpdf_document_t__>.fromAddress(address);
  return using((arena) {
    String? read(String tag) {
      final name = tag.toNativeUtf8(allocator: arena).cast<Char>();
      final size = pdfium.FPDF_GetMetaText(handle, name, nullptr, 0);
      if (size < 4 || size > 65536) return null;
      final data = arena<Uint16>(size ~/ 2);
      final read = pdfium.FPDF_GetMetaText(
        handle,
        name,
        data.cast<Void>(),
        size,
      );
      if (read != size) return null;
      return String.fromCharCodes(data.asTypedList(size ~/ 2 - 1));
    }

    return (read('Title'), read('Author'));
  });
}
