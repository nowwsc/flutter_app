/// T22 变式题：与错题考查同一知识点、情境或设问方式不同的练习题。
class GeneratedVariant {
  const GeneratedVariant({
    this.id,
    required this.question,
    required this.answer,
    this.explanation,
    this.anchorQuote,
  });

  /// 落库后的变式题 id，未持久化时为 null。
  final String? id;

  final String question;
  final String answer;

  /// 解析，需指出所考查的规则。
  final String? explanation;

  /// 逐字出自教材原文的引用句，用于校验内容未越界。
  final String? anchorQuote;
}

/// 生成前置条件不满足（未配置模型、错题未归类等）。
class VariantGenerationException implements Exception {
  const VariantGenerationException(this.message);

  final String message;

  @override
  String toString() => 'VariantGenerationException: $message';
}

/// 内容越界：引用了教材原文之外的内容。按手册 6.4 直接丢弃，不重试。
class VariantOutOfScopeException implements Exception {
  const VariantOutOfScopeException(this.message);

  final String message;

  @override
  String toString() => 'VariantOutOfScopeException: $message';
}
