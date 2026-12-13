/// 单行识别结果。confidence 为 0..1，低于阈值即视为可疑行。
class OcrLine {
  const OcrLine({required this.text, required this.confidence});

  final String text;
  final double confidence;

  bool get isLowConfidence => confidence < OcrResult.lowConfidenceThreshold;
}

/// 返回结构不符合 OCR 契约。
class OcrSchemaException implements Exception {
  const OcrSchemaException(this.message);

  final String message;

  @override
  String toString() => 'OcrSchemaException: $message';
}

/// 一次识别的完整结果，保留逐行置信度以便标记可疑段落。
class OcrResult {
  const OcrResult({required this.lines});

  /// 手册表 8：置信度低于该值的段落需高亮，允许重识别或转手打。
  static const lowConfidenceThreshold = 0.6;

  final List<OcrLine> lines;

  bool get isEmpty => lines.isEmpty;

  /// 按行拼接的完整文本，供录入表单回填。
  String get text => lines.map((line) => line.text).join('\n');

  /// 整体置信度取各行平均；无行时为 0。
  double get confidence {
    if (lines.isEmpty) {
      return 0;
    }
    final sum = lines.fold<double>(0, (total, line) => total + line.confidence);
    return sum / lines.length;
  }

  bool get hasLowConfidence => lines.any((line) => line.isLowConfidence);

  List<OcrLine> get lowConfidenceLines =>
      lines.where((line) => line.isLowConfidence).toList();

  /// 解析 {"lines":[{"text":"","confidence":0.0}]}。
  /// 结构不符时抛 [OcrSchemaException]，由调用方决定是否重试。
  factory OcrResult.fromJson(Map<String, Object?> json) {
    final rawLines = json['lines'];
    if (rawLines is! List) {
      throw const OcrSchemaException('缺少 lines 数组');
    }

    final lines = <OcrLine>[];
    for (final item in rawLines) {
      if (item is! Map) {
        throw const OcrSchemaException('lines 中的元素不是对象');
      }
      final text = item['text'];
      if (text is! String) {
        throw const OcrSchemaException('lines 元素缺少 text 文本');
      }
      final confidence = item['confidence'];
      if (confidence is! num) {
        throw const OcrSchemaException('lines 元素缺少 confidence 数值');
      }
      final trimmed = text.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      lines.add(
        OcrLine(
          text: trimmed,
          confidence: confidence.toDouble().clamp(0.0, 1.0),
        ),
      );
    }
    return OcrResult(lines: lines);
  }
}
