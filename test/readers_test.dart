import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fast_gbk/fast_gbk.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_reader/reader/txt_document.dart';
import 'package:offline_reader/services/covers.dart';
import 'package:offline_reader/services/translation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('识别 UTF-8、GBK、UTF-16 LE 和 UTF-16 BE', () {
    const content = '第一章\n白日依山尽，黄河入海流。';
    expect(
      TxtDocument.decodeTxt(Uint8List.fromList(utf8.encode(content))),
      content,
    );
    expect(
      TxtDocument.decodeTxt(Uint8List.fromList(gbk.encode(content))),
      content,
    );
    for (final little in [true, false]) {
      final data = ByteData(2 * (content.length + 1));
      data.setUint16(0, 0xfeff, little ? Endian.little : Endian.big);
      for (var i = 0; i < content.length; i++) {
        data.setUint16(
          (i + 1) * 2,
          content.codeUnitAt(i),
          little ? Endian.little : Endian.big,
        );
      }
      expect(TxtDocument.decodeTxt(data.buffer.asUint8List()), content);
    }
  });

  test('大文本切章有界并保留全书定位字符', () {
    final body = '第一章\n${'行间文字。' * 2000000}\n第二章\n完';
    final doc = TxtDocument.parse(Uint8List.fromList(utf8.encode(body)));
    expect(doc.text.length, greaterThan(10000000));
    expect(doc.outline.map((section) => section.title), ['第一章', '第二章']);
    expect(
      doc.sections.every((section) => section.end - section.start <= 18000),
      true,
    );
    expect(
      doc.offset(doc.locator(doc.outline.last.start)),
      doc.outline.last.start,
    );
  });

  test('分页在字号和栏宽变化后仍包含原定位字符', () {
    final body = '第一章\n${'甲😀乙丙丁\n' * 85}';
    final doc = TxtDocument.parse(Uint8List.fromList(utf8.encode(body)));
    final unit = body.indexOf('乙', 128);
    final position = doc.locator(unit);
    expect(doc.offset(position), unit);
    for (final (font, width) in [(14.0, 300.0), (27.0, 160.0)]) {
      final pages = TxtPaginator(
        doc,
        TextStyle(fontSize: font, height: 1.4),
        width,
        200,
        8,
        TextScaler.noScaling,
      );
      final page = pages.at(doc.offset(position));
      expect(page.start, lessThanOrEqualTo(unit));
      expect(page.end, greaterThan(unit));
      expect(pages.chapter(0).last.end, body.length);
    }
  });

  test('解析封面与翻译响应，缓存键区分模式且忽略解析上下文', () {
    final open = Covers.parseOpenLibrary({
      'docs': [
        {'title': 'A', 'cover_i': 12},
        {'title': 'B'},
      ],
    });
    expect(open.single.url.host, 'covers.openlibrary.org');
    final google = Covers.parseGoogleBooks({
      'items': [
        {
          'volumeInfo': {
            'title': 'B',
            'imageLinks': {'thumbnail': 'http://books.google.com/image'},
          },
        },
      ],
    });
    expect(google.single.url.scheme, 'https');
    expect(
      TranslationService.parseQuick([
        [
          ['你好', 'hello'],
          ['世界', 'world'],
        ],
      ]),
      '你好世界',
    );
    expect(
      TranslationService.parseDeepL({
        'translations': [
          {'text': '你好'},
        ],
      }),
      '你好',
    );
    expect(
      TranslationService.parseDelta('{"choices":[{"delta":{"content":"你好"}}]}'),
      '你好',
    );
    final plain = TranslationService.cacheKey(
      'book',
      Translator.openAi,
      TranslationMode.literal,
      'ZH',
    );
    final analysis = TranslationService.cacheKey(
      'book',
      Translator.openAi,
      TranslationMode.analysis,
      'ZH',
      context: 'Book a table.',
    );
    expect(plain, isNot(analysis));
    expect(
      TranslationService.cacheKey(
        'book',
        Translator.openAi,
        TranslationMode.analysis,
        'ZH',
        context: 'A different paragraph.',
      ),
      analysis,
    );
    expect(['ZH', 'EN', 'JA', 'FR', 'DE'].map(languageName), [
      '简体中文 (Simplified Chinese)',
      'English',
      '日本語 (Japanese)',
      'Français (French)',
      'Deutsch (German)',
    ]);
  });

  test('Google Books 查询需配置 Key，并清理题名和作者中的引号', () async {
    FlutterSecureStorage.setMockInitialValues({});
    var requests = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests++;
            expect(request.uri.host, 'www.googleapis.com');
            expect(request.uri.path, '/books/v1/volumes');
            expect(request.queryParameters['q'], 'intitle:"Book" inauthor:"A"');
            expect(request.queryParameters['key'], 'test-books-key');
            expect(request.followRedirects, isFalse);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                data: {
                  'items': [
                    {
                      'volumeInfo': {
                        'title': 'Book',
                        'imageLinks': {
                          'thumbnail': 'https://books.google.com/cover',
                        },
                      },
                    },
                  ],
                },
              ),
            );
          },
        ),
      );
    final covers = Covers(dio);
    expect(await covers.googleBooks('Book', 'A'), isEmpty);
    expect(requests, 0);
    await const FlutterSecureStorage().write(
      key: Covers.googleBooksKey,
      value: 'test-books-key',
    );
    expect(
      (await covers.googleBooks('"Book"', '"A"')).single.source,
      'Google Books',
    );
    expect(requests, 1);
  });
}
