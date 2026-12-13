import 'ocr_result.dart';

/// OCR 失败。[unavailable] 为 true 表示当前没有可用的识别能力（未配置模型），
/// 页面应直接引导手动输入而不是重试。
class OcrException implements Exception {
  const OcrException(this.message, {this.unavailable = false, this.cause});

  final String message;
  final bool unavailable;
  final Object? cause;

  @override
  String toString() => 'OcrException: $message';
}

/// 图片转文字能力抽象。表现层必须经领域用例调用，不直接使用。
abstract interface class OcrService {
  Future<OcrResult> recognize(String imagePath);
}
