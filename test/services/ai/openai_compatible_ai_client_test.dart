import 'dart:async';
import 'dart:convert';

import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/openai_compatible_ai_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const connection = AiConnection(
    baseUrl: 'https://api.example.com/v1/',
    model: 'deepseek-chat',
    apiKey: 'sk-test',
    temperature: 0.2,
    timeout: Duration(seconds: 2),
  );
  const request = AiRequest(
    task: AiTask.knowledgeExtraction,
    bookId: 'book-1',
    idempotencyKey: 'idem-1',
    systemPrompt: '系统提示',
    userPrompt: '用户提示',
  );

  String contentResponse(String content) {
    return jsonEncode({
      'choices': [
        {
          'message': {'content': content},
        },
      ],
    });
  }

  test('请求体与请求头符合 OpenAI 兼容协议', () async {
    late http.Request captured;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response(
          contentResponse('{"nodes":[{"title":"知识点"}]}'),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      retryDelays: const [],
    );

    final title = await client.completeJson<String>(
      connection: connection,
      request: request,
      parse: (json) =>
          ((json['nodes']! as List).first as Map)['title']! as String,
    );

    expect(title, '知识点');
    expect(
      captured.url.toString(),
      'https://api.example.com/v1/chat/completions',
    );
    final body = jsonDecode(captured.body) as Map<String, Object?>;
    expect(body['model'], 'deepseek-chat');
    expect(body['temperature'], 0.2);
    expect(body['response_format'], {'type': 'json_object'});
    expect(captured.headers['Authorization'], 'Bearer sk-test');
    expect(captured.headers['X-AI-Task'], 'knowledge_extraction');
    expect(captured.headers['X-Book-Id'], 'book-1');
    expect(captured.headers['Idempotency-Key'], 'idem-1');
  });

  test('结构校验失败时携带错误提示重试一次', () async {
    final bodies = <String>[];
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        bodies.add(request.body);
        if (bodies.length == 1) {
          return http.Response(contentResponse('{"nodes":"bad"}'), 200);
        }
        return http.Response(contentResponse('{"nodes":[]}'), 200);
      }),
      retryDelays: const [],
    );

    final nodes = await client.completeJson<List<Object?>>(
      connection: connection,
      request: request,
      parse: (json) {
        final nodes = json['nodes'];
        if (nodes is! List) {
          throw const AiSchemaException('nodes 必须为数组');
        }
        return nodes;
      },
    );

    expect(nodes, isEmpty);
    expect(bodies, hasLength(2));
    final retryBody = jsonDecode(bodies.last) as Map<String, Object?>;
    final messages = retryBody['messages']! as List;
    expect(messages, hasLength(3));
    expect((messages.last as Map)['content'], contains('上一次返回不符合要求'));
  });

  test('结构校验两次失败后抛出不可重试的结构错误', () async {
    var calls = 0;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        calls++;
        return http.Response(contentResponse('{"nodes":"bad"}'), 200);
      }),
      retryDelays: const [],
    );

    await expectLater(
      client.completeJson<List<Object?>>(
        connection: connection,
        request: request,
        parse: (json) {
          final nodes = json['nodes'];
          if (nodes is! List) {
            throw const AiSchemaException('nodes 必须为数组');
          }
          return nodes;
        },
      ),
      throwsA(
        isA<AiException>().having(
          (error) => error.kind,
          'kind',
          AiFailureKind.invalidResponse,
        ),
      ),
    );
    expect(calls, 2);
  });

  test('网络失败按间隔重试后成功', () async {
    var calls = 0;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        calls++;
        if (calls == 1) {
          throw http.ClientException('连接被重置');
        }
        return http.Response(contentResponse('{}'), 200);
      }),
      retryDelays: const [Duration.zero, Duration.zero],
    );

    final result = await client.completeJson<bool>(
      connection: connection,
      request: request,
      parse: (json) => true,
    );

    expect(result, isTrue);
    expect(calls, 2);
  });

  test('超时进入超时失败并可重试', () async {
    var calls = 0;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) {
        calls++;
        return Completer<http.Response>().future;
      }),
      retryDelays: const [],
    );

    await expectLater(
      client.completeJson<bool>(
        connection: const AiConnection(
          baseUrl: 'https://api.example.com/v1',
          model: 'deepseek-chat',
          apiKey: '',
          timeout: Duration(milliseconds: 20),
        ),
        request: request,
        parse: (json) => true,
      ),
      throwsA(
        isA<AiException>().having(
          (error) => error.kind,
          'kind',
          AiFailureKind.timeout,
        ),
      ),
    );
    expect(calls, 1);
  });

  test('HTTP 401 不重试', () async {
    var calls = 0;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        calls++;
        return http.Response('unauthorized', 401);
      }),
      retryDelays: const [Duration.zero, Duration.zero],
    );

    await expectLater(
      client.completeJson<bool>(
        connection: connection,
        request: request,
        parse: (json) => true,
      ),
      throwsA(
        isA<AiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(calls, 1);
  });

  test('相同幂等键复用缓存，不重复请求', () async {
    var calls = 0;
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient((request) async {
        calls++;
        return http.Response(contentResponse('{"nodes":[]}'), 200);
      }),
      retryDelays: const [],
    );

    Future<List<Object?>> call() {
      return client.completeJson<List<Object?>>(
        connection: connection,
        request: request,
        parse: (json) => json['nodes']! as List,
      );
    }

    await call();
    await call();
    expect(calls, 1);
  });

  test('去掉代码块围栏后仍可解析 JSON', () async {
    final client = OpenAiCompatibleAiClient(
      httpClient: MockClient(
        (request) async =>
            http.Response(contentResponse('```json\n{"nodes":[]}\n```'), 200),
      ),
      retryDelays: const [],
    );

    final nodes = await client.completeJson<List<Object?>>(
      connection: connection,
      request: request,
      parse: (json) => json['nodes']! as List,
    );
    expect(nodes, isEmpty);
  });
}
