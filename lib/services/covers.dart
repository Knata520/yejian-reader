import 'dart:ui' as ui;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image/image.dart' as image;

class CoverCandidate {
  const CoverCandidate(this.title, this.source, this.url);
  final String title;
  final String source;
  final Uri url;
}

class Covers {
  static const googleBooksKey = 'googleBooksKey';

  Covers([Dio? client])
    : _dio =
          client ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  final Dio _dio;

  static List<CoverCandidate> parseOpenLibrary(Map<String, dynamic> data) => [
    for (final doc in (data['docs'] as List? ?? []))
      if (doc is Map && doc['cover_i'] is int && doc['cover_i'] > 0)
        CoverCandidate(
          doc['title']?.toString() ?? '',
          'Open Library',
          Uri.https('covers.openlibrary.org', '/b/id/${doc['cover_i']}-M.jpg', {
            'default': 'false',
          }),
        ),
  ];

  static List<CoverCandidate> parseGoogleBooks(Map<String, dynamic> data) => [
    for (final item in (data['items'] as List? ?? []))
      if (item is Map && item['volumeInfo'] is Map)
        ?_googleCandidate(item['volumeInfo'] as Map),
  ];

  static CoverCandidate? _googleCandidate(Map info) {
    final links = info['imageLinks'];
    if (links is! Map) return null;
    final uri = Uri.tryParse(
      (links['thumbnail'] ?? links['smallThumbnail'] ?? '').toString(),
    );
    if (uri == null ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      return null;
    }
    return CoverCandidate(
      info['title']?.toString() ?? '',
      'Google Books',
      uri.replace(scheme: 'https'),
    );
  }

  Future<List<CoverCandidate>> openLibrary(String title, String author) async {
    final result = await _dio.get<Map<String, dynamic>>(
      'https://openlibrary.org/search.json',
      queryParameters: {
        'title': title,
        if (author.isNotEmpty) 'author': author,
        'fields': 'title,author_name,cover_i',
        'limit': 12,
      },
    );
    return parseOpenLibrary(result.data ?? {});
  }

  Future<List<CoverCandidate>> googleBooks(String title, String author) async {
    final key = await const FlutterSecureStorage().read(key: googleBooksKey);
    if (key == null || key.isEmpty) return [];
    final safeTitle = title.replaceAll('"', '').trim();
    final safeAuthor = author.replaceAll('"', '').trim();
    final query =
        'intitle:"$safeTitle"${safeAuthor.isEmpty ? '' : ' inauthor:"$safeAuthor"'}';
    final result = await _dio.get<Map<String, dynamic>>(
      'https://www.googleapis.com/books/v1/volumes',
      options: Options(followRedirects: false),
      queryParameters: {
        'q': query,
        'maxResults': 12,
        'printType': 'books',
        'key': key,
      },
    );
    return parseGoogleBooks(result.data ?? {});
  }

  Future<List<CoverCandidate>> search(String title, String author) async {
    final sources = await Future.wait([
      openLibrary(title, author).catchError((Object _) => <CoverCandidate>[]),
      googleBooks(title, author).catchError((Object _) => <CoverCandidate>[]),
    ]);
    return sources.expand((source) => source).toList();
  }

  Future<Uint8List?> automatic(String title, String author) async {
    for (final search in [openLibrary, googleBooks]) {
      try {
        final candidates = await search(title, author);
        if (candidates.isNotEmpty) return await download(candidates.first);
      } on Exception {
        // The offline typeset cover remains available without either provider.
      }
    }
    return null;
  }

  Future<Uint8List> download(CoverCandidate cover) async {
    final response = await _dio.get<ResponseBody>(
      cover.url.toString(),
      options: Options(responseType: ResponseType.stream, maxRedirects: 3),
    );
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.data!.stream) {
      if (bytes.length + chunk.length > 8 * 1024 * 1024) {
        throw const FormatException('封面文件过大');
      }
      bytes.add(chunk);
    }
    return thumbnail(bytes.takeBytes());
  }

  static Future<Uint8List> typeset(
    String title,
    String author,
    String hash,
  ) async {
    const colors = [0xff30564b, 0xff774a3f, 0xff425574, 0xff624a68, 0xff675732];
    const width = 360;
    const height = 530;
    final index = hash.codeUnits.fold(0, (sum, n) => sum + n) % colors.length;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawColor(ui.Color(colors[index]), ui.BlendMode.src);
    canvas.drawRect(
      const ui.Rect.fromLTWH(16, 0, 3, 530),
      ui.Paint()..color = const ui.Color(0x36FFFFFF),
    );
    canvas.drawLine(
      const ui.Offset(35, 306),
      const ui.Offset(108, 306),
      ui.Paint()
        ..color = const ui.Color(0xB9FFFFFF)
        ..strokeWidth = 2,
    );

    void draw(
      String text,
      double size,
      double y,
      int lines,
      ui.FontWeight weight,
    ) {
      final paragraph =
          (ui.ParagraphBuilder(
                  ui.ParagraphStyle(
                    fontSize: size,
                    height: 1.2,
                    maxLines: lines,
                    ellipsis: '…',
                    fontWeight: weight,
                  ),
                )
                ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFF8F1DF)))
                ..addText(text))
              .build();
      paragraph.layout(const ui.ParagraphConstraints(width: width - 70.0));
      canvas.drawParagraph(paragraph, ui.Offset(35, y));
      paragraph.dispose();
    }

    draw(title, 35, 35, 5, ui.FontWeight.w700);
    if (author.isNotEmpty) draw(author, 22, 332, 3, ui.FontWeight.w400);
    final picture = recorder.endRecording();
    try {
      final raster = await picture.toImage(width, height);
      try {
        final bytes = (await raster.toByteData(
          format: ui.ImageByteFormat.png,
        ))!;
        return await thumbnail(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
      } finally {
        raster.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  static Future<Uint8List> thumbnail(Uint8List bytes) =>
      compute(_thumbnail, bytes);
}

Uint8List _thumbnail(Uint8List bytes) {
  final decoder = image.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null || info.width * info.height > 28000000) {
    throw const FormatException('无法读取封面图片或图片尺寸过大');
  }
  final decoded = decoder!.decodeFrame(0);
  if (decoded == null) throw const FormatException('无法读取封面图片');
  final bounded = image.copyResize(
    decoded,
    width: decoded.width > 440 ? 440 : decoded.width,
  );
  final resized = bounded.height > 660
      ? image.copyResize(bounded, height: 660)
      : bounded;
  return image.encodeJpg(resized, quality: 82);
}
