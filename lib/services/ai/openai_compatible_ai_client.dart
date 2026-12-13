import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'ai_client.dart';

/// OpenAI 兼容的 chat completions 客户端，固定返回 JSON 对象。
class OpenAiCompatibleAiClient implements AiClient {
  OpenAiCompatibleAiClient({
    required this.httpClient,
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 6)],
  });

  final http.Client httpClient;
  final List<Duration> retryDelays;

  final Map<String, Map<String, Object?>> _cache = {};
  static const _maxCacheEntries = 64;

  @override
  Future<T> completeJson<T>({
    required AiConnection connection,
    required AiRequest request,
    required AiResponseParser<T> parse,
  }) async {
    final cacheKey = '${connection.model}:${request.idempotencyKey}';
    final cached = _cache[cacheKey];
    if (cached != null) {
      return _parse(cached, parse);
    }

    final messages = <Map<String, Object?>>[
      {'role': 'system', 'content': request.systemPrompt},
      {'role': 'user', 'content': _userContent(request)},
    ];
    var networkRetries = 0;
    var schemaRetried = false;

    while (true) {
      try {
        final json = await _requestJson(connection, request, messages);
        final value = _parse(json, parse);
        if (_cache.length >= _maxCacheEntries) {
          _cache.clear();
        }
        _cache[cacheKey] = json;
        return value;
      } on AiSchemaException catch (error) {
        if (schemaRetried) {
          throw AiException(
            AiFailureKind.invalidResponse,
            error.message,
            cause: error,
          );
        }
        schemaRetried = true;
        messages.add({
          'role': 'user',
          'content':
              '上一次返回不符合要求：${error.message}。'
              '请重新只输出符合要求的 JSON，不要输出解释文字。',
        });
      } on AiException catch (error) {
        if (!error.isRetryable || networkRetries >= retryDelays.length) {
          rethrow;
        }
        await Future<void>.delayed(retryDelays[networkRetries]);
        networkRetries++;
      }
    }
  }

  T _parse<T>(Map<String, Object?> json, AiResponseParser<T> parse) {
    try {
      return parse(json);
    } on AiSchemaException {
      rethrow;
    } catch (error) {
      throw AiSchemaException('返回结构解析失败：$error');
    }
  }

  /// 纯文本任务直接发字符串；带图片时按 OpenAI 视觉格式发内容数组。
  Object _userContent(AiRequest request) {
    final image = request.imageDataUrl;
    if (image == null || image.isEmpty) {
      return request.userPrompt;
    }
    return <Map<String, Object?>>[
      {'type': 'text', 'text': request.userPrompt},
      {
        'type': 'image_url',
        'image_url': {'url': image},
      },
    ];
  }

  Future<Map<String, Object?>> _requestJson(
    AiConnection connection,
    AiRequest request,
    List<Map<String, Object?>> messages,
  ) async {
    final baseUrl = connection.baseUrl.trim();
    final model = connection.model.trim();
    if (baseUrl.isEmpty || model.isEmpty) {
      throw const AiException(
        AiFailureKind.notConfigured,
        '请先在设置中配置模型服务地址与模型名',
      );
    }

    final uri = Uri.tryParse(_endpointOf(baseUrl));
    if (uri == null || !uri.hasScheme) {
      throw AiException(AiFailureKind.notConfigured, '模型服务地址无效：$baseUrl');
    }

    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      'X-AI-Task': request.task.id,
      'X-Book-Id': request.bookId,
      'Idempotency-Key': request.idempotencyKey,
    };
    if (connection.apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${connection.apiKey}';
    }

    final body = jsonEncode({
      'model': model,
      'messages': messages,
      'temperature': connection.temperature,
      'response_format': {'type': 'json_object'},
    });

    http.Response response;
    try {
      response = await httpClient
          .post(uri, headers: headers, body: body)
          .timeout(connection.timeout);
    } on TimeoutException catch (error) {
      throw AiException(
        AiFailureKind.timeout,
        '模型调用超时（${connection.timeout.inSeconds} 秒）',
        cause: error,
      );
    } on SocketException catch (error) {
      throw AiException(
        AiFailureKind.network,
        '无法连接模型服务：${error.message}',
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw AiException(
        AiFailureKind.network,
        '网络请求失败：${error.message}',
        cause: error,
      );
    } catch (error) {
      throw AiException(AiFailureKind.network, '网络请求失败：$error', cause: error);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final snippet = response.body.length > 200
          ? response.body.substring(0, 200)
          : response.body;
      throw AiException(
        AiFailureKind.http,
        '模型服务返回 ${response.statusCode}：$snippet',
        statusCode: response.statusCode,
      );
    }

    final decoded = _decode(response.body, '响应不是合法 JSON');
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AiSchemaException('响应缺少 choices 数组');
    }
    final first = choices.first;
    if (first is! Map) {
      throw const AiSchemaException('choices[0] 不是对象');
    }
    final message = first['message'];
    if (message is! Map) {
      throw const AiSchemaException('响应缺少 message 对象');
    }
    final content = message['content'];
    if (content is! String || content.trim().isEmpty) {
      throw const AiSchemaException('响应缺少 message.content 文本');
    }

    return _decode(_stripCodeFence(content), 'message.content 不是 JSON 对象');
  }

  Map<String, Object?> _decode(String source, String errorMessage) {
    Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      throw AiSchemaException('$errorMessage：${error.message}');
    }
    if (decoded is! Map) {
      throw AiSchemaException(errorMessage);
    }
    return decoded.cast<String, Object?>();
  }

  String _stripCodeFence(String content) {
    var text = content.trim();
    if (!text.startsWith('```')) {
      return text;
    }
    text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
    text = text.replaceFirst(RegExp(r'\s*```\s*$'), '');
    return text.trim();
  }

  String _endpointOf(String baseUrl) {
    final trimmed = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (trimmed.endsWith('/chat/completions')) {
      return trimmed;
    }
    return '$trimmed/chat/completions';
  }
}
