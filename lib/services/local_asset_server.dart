import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class EpubAssetServer {
  EpubAssetServer._(this._server, this._token);

  final HttpServer _server;
  final String _token;

  Uri get url => Uri.http('127.0.0.1:${_server.port}', '/$_token/reader.html');

  static Future<EpubAssetServer> start(File book, Directory fonts) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final token = const Uuid().v4();
    http.listen((request) async {
      final response = request.response;
      try {
        final segments = request.uri.pathSegments;
        if (request.method != 'GET' ||
            segments.length < 2 ||
            segments.first != token ||
            request.headers.value('host') != '127.0.0.1:${http.port}' ||
            segments.any(
              (part) =>
                  !RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(part) || part == '..',
            )) {
          response.statusCode = HttpStatus.notFound;
          return;
        }
        final name = segments.skip(1).join('/');
        response.headers
          ..set('Cache-Control', 'no-store')
          ..set('X-Content-Type-Options', 'nosniff')
          ..set('Referrer-Policy', 'no-referrer')
          ..set(
            'Content-Security-Policy',
            "default-src 'none'; script-src 'self'; "
                "connect-src 'self'; style-src 'unsafe-inline' blob:; img-src blob: data:; "
                "font-src 'self' blob: data:; frame-src blob:; media-src blob: data:; "
                "base-uri 'none'; form-action 'none';",
          );
        if (name == 'book.epub') {
          response.headers.contentType = ContentType('application', 'epub+zip');
          response.contentLength = await book.length();
          await response.addStream(book.openRead());
        } else if (name == 'font') {
          final font = request.uri.queryParameters['name'] ?? '';
          if (!RegExp(r'^font_[a-z0-9-]+$').hasMatch(font)) {
            response.statusCode = HttpStatus.notFound;
            return;
          }
          final file = File(p.join(fonts.path, font));
          response.headers.contentType = ContentType('font', 'ttf');
          await response.addStream(file.openRead());
        } else {
          final data = await rootBundle.load('assets/foliate/$name');
          response.headers.contentType = name.endsWith('.js')
              ? ContentType('text', 'javascript', charset: 'utf-8')
              : ContentType.html;
          response.add(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        }
      } catch (_) {
        try {
          response.statusCode = HttpStatus.notFound;
        } on StateError {
          // Headers are already sent if a book disappears during reading.
        }
      } finally {
        await response.close();
      }
    });
    return EpubAssetServer._(http, token);
  }

  Future<void> close() async => _server.close(force: true);
}
