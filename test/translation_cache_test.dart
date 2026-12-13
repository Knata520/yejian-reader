import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_reader/core/preferences.dart';
import 'package:offline_reader/data/database.dart';
import 'package:offline_reader/services/translation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('曾经翻译过的正文片段从 SQLite 命中，断网无需重新请求', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await Preferences.load();
    final database = ReaderDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    var requests = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests++;
            if (requests > 1) {
              handler.reject(
                DioException.connectionError(
                  requestOptions: options,
                  reason: 'offline',
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  [
                    ['试读', 'sample'],
                  ],
                ],
              ),
            );
          },
        ),
      );
    final service = TranslationService(database, preferences, dio: dio);
    expect(await service.translate('sample').last, '试读');
    expect(await service.translate('sample').single, '试读');
    expect(requests, 1);
    final stored =
        (await database.select(database.translationCache).get()).single;
    expect(stored.provider, 'quick');
    expect(stored.targetLang, 'ZH');
  });

  test('DeepL 免费端点使用系统凭据并提交正确的目标语种', () async {
    SharedPreferences.setMockInitialValues({'translator': 'deepl'});
    FlutterSecureStorage.setMockInitialValues({'deeplKey': 'test-key:fx'});
    final preferences = await Preferences.load();
    final database = ReaderDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(
              request.uri.toString(),
              'https://api-free.deepl.com/v2/translate',
            );
            expect(
              request.headers['Authorization'],
              'DeepL-Auth-Key test-key:fx',
            );
            expect(request.data, {
              'text': ['sample'],
              'target_lang': 'ZH-HANS',
            });
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                data: {
                  'translations': [
                    {'text': '示例'},
                  ],
                },
              ),
            );
          },
        ),
      );
    expect(
      await TranslationService(
        database,
        preferences,
        dio: dio,
      ).translate('sample').single,
      '示例',
    );
  });

  for (final (name, end) in [
    ('[DONE]', 'data: [DONE]\n\n'),
    (
      'finish_reason',
      'data: {"choices":[{"delta":{},"finish_reason":"stop"}]}\n\n',
    ),
  ]) {
    test('OpenAI 流以 $name 结束并缓存完整结果，无重复输出', () async {
      SharedPreferences.setMockInitialValues({
        'openAiBase': 'https://example.invalid/v1/',
        'openAiModel': 'test-model',
      });
      FlutterSecureStorage.setMockInitialValues({'openAiKey': 'test-key'});
      final preferences = await Preferences.load();
      final database = ReaderDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      var requests = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests++;
              expect(
                request.uri.toString(),
                'https://example.invalid/v1/chat/completions',
              );
              expect(request.headers['Authorization'], 'Bearer test-key');
              expect(request.responseType, ResponseType.stream);
              final payload = request.data as Map<String, dynamic>;
              expect(payload['stream'], true);
              expect(payload['model'], 'test-model');
              final messages = payload['messages'] as List<Map<String, String>>;
              expect(
                messages.last['content'],
                '<source_text>book</source_text>',
              );
              final system = messages.first['content']!;
              expect(system, contains('简体中文 (Simplified Chinese)'));
              expect(system, contains('人間（にんげん）'));
              expect(
                system,
                matches(RegExp(r'【译文】[\s\S]*【逐词与读法】[\s\S]*【语法分析】')),
              );
              expect(system, isNot(contains('Please book a table.')));
              handler.resolve(
                Response<ResponseBody>(
                  requestOptions: request,
                  data: ResponseBody.fromString(
                    'data: {"choices":[{"delta":{"content":"预订"}}]}\n\n'
                    'data: {"choices":[{"delta":{"content":"座位"}}]}\n\n'
                    '$end',
                    200,
                  ),
                ),
              );
            },
          ),
        );
      final service = TranslationService(database, preferences, dio: dio);
      Stream<String> request(String context) => service.translate(
        'book',
        context: context,
        mode: TranslationMode.analysis,
      );
      final chunks = await request('Please book a table.').toList();
      expect(chunks, ['预订', '预订座位']);
      expect(await request('A different context').single, '预订座位');
      expect(requests, 1);
    });
  }

  test('直译约束输出语言和格式，隔离旧缓存，重译覆盖 v2 缓存', () async {
    SharedPreferences.setMockInitialValues({'translator': 'openAi'});
    FlutterSecureStorage.setMockInitialValues({'openAiKey': 'test-key'});
    final preferences = await Preferences.load();
    final database = ReaderDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final oldHash = sha256
        .convert(
          utf8.encode(
            jsonEncode([
              '緊迫',
              'openAi',
              'literal',
              'ZH',
              '${TranslationService.defaultOpenAiBase}/${TranslationService.defaultOpenAiModel}',
            ]),
          ),
        )
        .toString();
    await database
        .into(database.translationCache)
        .insert(
          TranslationCacheCompanion.insert(
            hash: oldHash,
            provider: 'openAi',
            mode: 'literal',
            targetLang: 'ZH',
            result: '緊迫しています',
            createdAt: DateTime.utc(2026),
          ),
        );
    var requests = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            final messages =
                request.data['messages'] as List<Map<String, String>>;
            expect(messages.last['content'], '<source_text>緊迫</source_text>');
            final prompt = messages.first['content']!;
            for (final requirement in [
              '简体中文 (Simplified Chinese)',
              'literally',
              'only the plain translated text',
              'explanations',
              'background',
              'quotes',
              'prefixes',
              'suffixes',
              'source language',
            ]) {
              expect(prompt, contains(requirement));
            }
            final result = ++requests == 1 ? '紧张' : '紧迫';
            handler.resolve(
              Response<ResponseBody>(
                requestOptions: request,
                data: ResponseBody.fromString(
                  'data: {"choices":[{"delta":{"content":"$result"}}]}\n\n'
                  'data: [DONE]\n\n',
                  200,
                ),
              ),
            );
          },
        ),
      );
    final service = TranslationService(database, preferences, dio: dio);
    expect(await service.translate('緊迫').single, '紧张');
    expect(await service.translate('緊迫', forceRefresh: true).single, '紧迫');
    expect(await service.translate('緊迫').single, '紧迫');
    expect(requests, 2);
    expect(
      await database.select(database.translationCache).get(),
      hasLength(2),
    );
  });
}
