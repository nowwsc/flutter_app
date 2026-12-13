/// 录入来源，对应 error_record.input_method。
enum ErrorInputMethod { ocr, share, manual }

/// 错误类型固定五项，对应 AI 诊断契约中的取值。
enum ErrorType {
  conceptConfusion('概念混淆'),
  calculation('计算失误'),
  readingDeviation('审题偏差'),
  memoryGap('记忆遗漏'),
  other('其他');

  const ErrorType(this.label);

  final String label;
}

/// 表单字段标识，用于把校验错误精确回填到对应输入框。
enum ErrorField { book, question, userAnswer, correctAnswer }

class ErrorRecordValidationException implements Exception {
  const ErrorRecordValidationException(this.errors);

  final Map<ErrorField, String> errors;

  @override
  String toString() => 'ErrorRecordValidationException: $errors';
}

/// 已落库的错题记录。
class ErrorRecord {
  const ErrorRecord({
    required this.id,
    required this.bookId,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.inputMethod,
    required this.occurredAt,
    this.nodeId,
    this.errorType,
    this.originalImage,
    this.ocrConfidence,
    this.aiAdvice,
    this.aiDiagnosis,
    this.aiAnchorQuote,
    this.aiConfidence,
    this.diagnosisDoubt = false,
  });

  final String id;
  final String bookId;
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final ErrorInputMethod inputMethod;
  final int occurredAt;
  final String? nodeId;
  final ErrorType? errorType;
  final String? originalImage;
  final double? ocrConfidence;

  /// T21 错题诊断结果，未诊断时为 null。
  final String? aiAdvice;
  final String? aiDiagnosis;
  final String? aiAnchorQuote;
  final double? aiConfidence;

  /// 用户标记该诊断存疑。
  final bool diagnosisDoubt;

  /// 是否已生成过诊断。
  bool get hasDiagnosis => aiDiagnosis != null;

  /// 局部更新，未传字段保持原值（可空字段不支持置空，仅用于从 null→有值）。
  ErrorRecord copyWith({
    String? question,
    String? userAnswer,
    String? correctAnswer,
    ErrorType? errorType,
    String? aiAdvice,
    String? aiDiagnosis,
    String? aiAnchorQuote,
    double? aiConfidence,
    bool? diagnosisDoubt,
  }) {
    return ErrorRecord(
      id: id,
      bookId: bookId,
      question: question ?? this.question,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      inputMethod: inputMethod,
      occurredAt: occurredAt,
      nodeId: nodeId,
      errorType: errorType ?? this.errorType,
      originalImage: originalImage,
      ocrConfidence: ocrConfidence,
      aiAdvice: aiAdvice ?? this.aiAdvice,
      aiDiagnosis: aiDiagnosis ?? this.aiDiagnosis,
      aiAnchorQuote: aiAnchorQuote ?? this.aiAnchorQuote,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      diagnosisDoubt: diagnosisDoubt ?? this.diagnosisDoubt,
    );
  }
}

/// 待保存的错题草稿。知识点与错误类型可缺省，缺省时归入「待归类」。
class ErrorRecordDraft {
  const ErrorRecordDraft({
    required this.bookId,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.inputMethod,
    this.nodeId,
    this.errorType,
    this.originalImage,
    this.ocrConfidence,
  });

  final String bookId;
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final ErrorInputMethod inputMethod;
  final String? nodeId;
  final ErrorType? errorType;
  final String? originalImage;
  final double? ocrConfidence;

  /// 去除首尾空白，空白串归一为 null。
  ErrorRecordDraft normalized() {
    return ErrorRecordDraft(
      bookId: bookId.trim(),
      question: question.trim(),
      userAnswer: userAnswer.trim(),
      correctAnswer: correctAnswer.trim(),
      inputMethod: inputMethod,
      nodeId: _blankToNull(nodeId),
      errorType: errorType,
      originalImage: _blankToNull(originalImage),
      ocrConfidence: ocrConfidence,
    );
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// 手册 5.3 的三条必填校验。保存与编辑共用同一份规则，避免两处不一致。
Map<ErrorField, String> validateErrorDraft(ErrorRecordDraft draft) {
  final normalized = draft.normalized();
  final errors = <ErrorField, String>{};

  if (normalized.bookId.isEmpty) {
    errors[ErrorField.book] = '请选择教材';
  }
  if (normalized.question.isEmpty) {
    errors[ErrorField.question] = '请填写题干';
  }
  if (normalized.userAnswer.isEmpty) {
    errors[ErrorField.userAnswer] = '请填写我的答案';
  }
  if (normalized.correctAnswer.isEmpty) {
    errors[ErrorField.correctAnswer] = '请填写正确答案';
  }
  return errors;
}

abstract interface class ErrorRecordRepository {
  /// 写入错题，并在同一事务内更新所属节点的错误缓存与掌握度。
  Future<ErrorRecord> create(ErrorRecordDraft draft);

  /// 按节点批量读取错题，最近发生在前。原文到错题方向使用。
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds);

  /// 监听某节点的错题列表，编辑与删除后自动刷新。
  Stream<List<ErrorRecord>> watchByNode(String nodeId);

  /// 更新题干、两次答案与错误类型。
  Future<void> update(String id, ErrorRecordDraft draft);

  /// 物理删除错题，并回退所属节点的错误次数。
  Future<void> delete(String id);

  /// 持久化 AI 诊断结果（T21），写入时重置存疑标记为 false。
  Future<void> saveDiagnosis(
    String id, {
    required ErrorType? errorType,
    required String? diagnosis,
    required String? advice,
    required String? anchorQuote,
    required double? confidence,
  });

  /// 标记或取消标记诊断存疑。
  Future<void> setDiagnosisDoubt(String id, bool doubt);

  /// 按 id 读取单条错题，不存在时为 null。
  Future<ErrorRecord?> findById(String id);
}
