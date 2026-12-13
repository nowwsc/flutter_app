import '../../capture/domain/error_record.dart';

/// T21 错题诊断的结构化输出，对应手册表 9 的契约。
class DiagnosisResult {
  const DiagnosisResult({
    required this.errorType,
    required this.diagnosis,
    required this.advice,
    required this.anchorQuote,
    required this.confidence,
  });

  /// 五类之一。
  final ErrorType errorType;

  /// 具体错在哪一步，≤80 字。
  final String diagnosis;

  /// 可执行的改进动作，≤60 字。
  final String advice;

  /// 逐字出自教材原文的引用句。
  final String anchorQuote;

  /// 0–1，依据不足时低于 0.5。
  final double confidence;
}

/// 诊断前置条件不满足（未配置模型等），区别于 AI 调用失败。
class ErrorDiagnosisException implements Exception {
  const ErrorDiagnosisException(this.message);

  final String message;

  @override
  String toString() => 'ErrorDiagnosisException: $message';
}
