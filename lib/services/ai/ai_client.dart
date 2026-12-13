/// 四类 AI 任务，任务标识随请求发送，便于服务端区分与计费。
/// 另有 [ocrExtraction]：图片转文字，属于录入链路而非分析任务。
enum AiTask {
  knowledgeExtraction('knowledge_extraction'),
  errorDiagnosis('error_diagnosis'),
  variantGeneration('variant_generation'),
  bookQuestion('book_question'),
  ocrExtraction('ocr_extraction');

  const AiTask(this.id);

  final String id;
}

class AiConnection {
  const AiConnection({
    required this.baseUrl,
    required this.model,
    required this.apiKey,
    this.temperature = 0.2,
    this.timeout = const Duration(seconds: 60),
  });

  final String baseUrl;
  final String model;
  final String apiKey;
  final double temperature;
  final Duration timeout;
}

class AiRequest {
  const AiRequest({
    required this.task,
    required this.bookId,
    required this.idempotencyKey,
    required this.systemPrompt,
    required this.userPrompt,
    this.imageDataUrl,
  });

  final AiTask task;
  final String bookId;

  /// 由输入内容哈希生成，相同输入直接复用上次结果。
  final String idempotencyKey;
  final String systemPrompt;
  final String userPrompt;

  /// 可选图片（`data:image/jpeg;base64,...`），用于视觉类任务如 OCR。
  final String? imageDataUrl;
}

typedef AiResponseParser<T> = T Function(Map<String, Object?> json);

abstract interface class AiClient {
  Future<T> completeJson<T>({
    required AiConnection connection,
    required AiRequest request,
    required AiResponseParser<T> parse,
  });
}

enum AiFailureKind { notConfigured, network, timeout, http, invalidResponse }

class AiException implements Exception {
  const AiException(this.kind, this.message, {this.statusCode, this.cause});

  final AiFailureKind kind;
  final String message;
  final int? statusCode;
  final Object? cause;

  bool get isRetryable {
    if (kind == AiFailureKind.network || kind == AiFailureKind.timeout) {
      return true;
    }
    final status = statusCode;
    return status != null && (status == 429 || status >= 500);
  }

  @override
  String toString() => 'AiException(${kind.name}): $message';
}

/// 返回结构不符合任务契约，客户端会携带错误提示重试一次。
class AiSchemaException implements Exception {
  const AiSchemaException(this.message);

  final String message;

  @override
  String toString() => 'AiSchemaException: $message';
}
