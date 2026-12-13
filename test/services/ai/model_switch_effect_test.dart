import 'dart:convert';
import 'dart:io';

import 'package:cuoti_wisdom_tree/features/settings/data/ai_settings_store.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/openai_compatible_ai_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 验收「切换模型后调用生效」：配置存进 store，下一次调用按当前配置发请求。
void main() {
  test('保存新模型后，下一次调用请求体携带新模型', () async {
    final workspace = await Directory.systemTemp.createTemp('cuoti_model_switch_');
    addTearDown(() => workspace.delete(recursive: true));

    final store = FileAiSettingsStore(
      directoryProvider: () async => workspace,
    );

    final bodies = <Map<String, Object?>>[];
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        bodies.add(jsonDecode(request.body) as Map<String, Object?>);
        return http.Response(
          jsonEncode({
            'choices': [
              {'message': {'content': '{}'}},
            ],
          }),
          200,
        );
      }),
      retryDelays: const [],
    );

    /// 模拟调用方每次调用前都从 store 读取最新配置。
    Future<void> call() async {
      final config = await store.read();
      await client.completeJson<Map<String, Object?>>(
        connection: AiConnection(
          baseUrl: config.baseUrl,
          model: config.model,
          apiKey: 'sk-key',
        ),
        request: const AiRequest(
          task: AiTask.knowledgeExtraction,
          bookId: 'book-1',
          idempotencyKey: 'same-input',
          systemPrompt: '系统提示',
          userPrompt: '用户提示',
        ),
        parse: (json) => json,
      );
    }

    await store.write(
      const AiSettings(baseUrl: 'https://api.example.com/v1', model: 'model-a'),
    );
    await call();
    expect(bodies.last['model'], 'model-a');

    // 切换模型后再调用：缓存键带 model，不会命中旧结果。
    await store.write(
      const AiSettings(baseUrl: 'https://api.example.com/v1', model: 'model-b'),
    );
    await call();
    expect(bodies.last['model'], 'model-b');
  });
}
