import 'dart:convert';
import 'dart:io';

import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/services/ai/openai_compatible_ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import '../../support/noop_prompt_library.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ai_vision_ocr_service.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

class _FakeSettings implements AiSettingsStore {
  _FakeSettings(this.value);

  final AiSettings value;

  @override
  Future<AiSettings> read() async => value;

  @override
  Future<void> write(AiSettings settings) async {}
}

class _FakeKeys implements AiKeyStore {
  @override
  Future<String?> readKey() async => 'sk-test';

  @override
  Future<void> writeKey(String apiKey) async {}

  @override
  Future<void> clearKey() async {}
}

class _FakePromptLibrary with NoopPromptLibrary
    implements PromptLibrary {
  const _FakePromptLibrary();

  @override
  Future<String> knowledgeExtraction() async => '抽取';

  @override
  Future<String> ocrExtraction() async => '逐行识别并给出置信度';
}

void main() {
  late Directory workspace;
  late String imagePath;

  const configured = AiSettings(
    baseUrl: 'https://api.example.com/v1',
    model: 'vision-model',
    timeout: Duration(seconds: 2),
  );

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_ocr_');
    imagePath = p.join(workspace.path, 'page.png');
    await File(imagePath).writeAsBytes([137, 80, 78, 71, 1, 2, 3]);
  });

  tearDown(() async {
    await workspace.delete(recursive: true);
  });

  AiVisionOcrService buildService(
    http.Client client, {
    AiSettings settings = configured,
  }) {
    return AiVisionOcrService(
      ai: OpenAiCompatibleAiClient(
        httpClient: client,
        retryDelays: const [],
      ),
      settings: _FakeSettings(settings),
      keys: _FakeKeys(),
      prompts: const _FakePromptLibrary(),
    );
  }

  String contentResponse(String content) => jsonEncode({
    'choices': [
      {
        'message': {'content': content},
      },
    ],
  });

  /// 必须带 json 头，否则 http.Response 会按 latin1 编码中文而抛错。
  http.Response jsonResponse(String content) => http.Response(
    contentResponse(content),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('请求以视觉格式发送图片并带 OCR 任务标识', () async {
    late http.Request captured;
    final service = buildService(
      MockClient((request) async {
        captured = request;
        return jsonResponse(
          '{"lines":[{"text":"第一题","confidence":0.95}]}',
        );
      }),
    );

    final result = await service.recognize(imagePath);

    expect(result.lines.single.text, '第一题');
    expect(captured.headers['X-AI-Task'], 'ocr_extraction');
    expect(captured.headers['Authorization'], 'Bearer sk-test');

    final body = jsonDecode(captured.body) as Map<String, Object?>;
    expect(body['temperature'], 0);
    final messages = body['messages']! as List;
    final userContent = (messages.last as Map)['content'];
    expect(userContent, isA<List>());
    final parts = userContent! as List;
    final imagePart = parts.firstWhere(
      (part) => (part as Map)['type'] == 'image_url',
    ) as Map;
    final url = (imagePart['image_url'] as Map)['url']! as String;
    expect(url, startsWith('data:image/png;base64,'));
    expect(
      url,
      'data:image/png;base64,${base64Encode([137, 80, 78, 71, 1, 2, 3])}',
    );
  });

  test('未配置模型服务时标记为不可用且不发请求', () async {
    var called = false;
    final service = buildService(
      MockClient((request) async {
        called = true;
        return http.Response('{}', 200);
      }),
      settings: const AiSettings(),
    );

    await expectLater(
      service.recognize(imagePath),
      throwsA(
        isA<OcrException>()
            .having((error) => error.unavailable, 'unavailable', isTrue)
            .having((error) => error.message, 'message', contains('尚未配置')),
      ),
    );
    expect(called, isFalse);
  });

  test('图片不存在时给出可读错误', () async {
    final service = buildService(MockClient((request) async {
      return http.Response('{}', 200);
    }));

    await expectLater(
      service.recognize(p.join(workspace.path, 'missing.png')),
      throwsA(
        isA<OcrException>().having(
          (error) => error.message,
          'message',
          contains('不存在'),
        ),
      ),
    );
  });

  test('HTTP 失败映射为不可自动降级的 OCR 异常', () async {
    final service = buildService(
      MockClient((request) async => http.Response('unauthorized', 401)),
    );

    await expectLater(
      service.recognize(imagePath),
      throwsA(
        isA<OcrException>()
            .having((error) => error.unavailable, 'unavailable', isFalse)
            .having((error) => error.message, 'message', contains('401')),
      ),
    );
  });

  test('返回结构非法时转成可读的识别失败', () async {
    final service = buildService(
      MockClient((request) async {
        return jsonResponse('{"lines":"bad"}');
      }),
    );

    await expectLater(
      service.recognize(imagePath),
      throwsA(
        isA<OcrException>().having(
          (error) => error.message,
          'message',
          contains('格式异常'),
        ),
      ),
    );
  });

  test('相同图片复用缓存，不重复请求', () async {
    var calls = 0;
    final service = buildService(
      MockClient((request) async {
        calls++;
        return jsonResponse('{"lines":[{"text":"题","confidence":0.9}]}');
      }),
    );

    await service.recognize(imagePath);
    await service.recognize(imagePath);
    expect(calls, 1);
  });

  test('低置信度行可被识别出来', () async {
    final service = buildService(
      MockClient((request) async {
        return jsonResponse(
          '{"lines":[{"text":"清晰","confidence":0.9},'
          '{"text":"模糊","confidence":0.3}]}',
        );
      }),
    );

    final result = await service.recognize(imagePath);
    expect(result.hasLowConfidence, isTrue);
    expect(result.lowConfidenceLines.single.text, '模糊');
  });
}
