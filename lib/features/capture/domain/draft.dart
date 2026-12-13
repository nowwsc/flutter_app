import 'error_record.dart';

/// 录入确认页的未保存草稿。崩溃或杀进程后重进，能恢复上次写到一半的错题。
/// 全局只保留一份最近草稿：保存成功或主动清空时删除。
class Draft {
  const Draft({
    required this.id,
    required this.question,
    this.bookId,
    this.userAnswer,
    this.correctAnswer,
    this.errorType,
    this.nodeId,
    this.imagePath,
    this.inputMethod,
    required this.updatedAt,
  });

  final String id;
  final String? bookId;
  final String question;
  final String? userAnswer;
  final String? correctAnswer;
  final ErrorType? errorType;
  final String? nodeId;
  final String? imagePath;
  final ErrorInputMethod? inputMethod;
  final int updatedAt;

  Draft copyWith({
    String? id,
    String? bookId,
    String? question,
    String? userAnswer,
    String? correctAnswer,
    ErrorType? errorType,
    String? nodeId,
    String? imagePath,
    ErrorInputMethod? inputMethod,
    int? updatedAt,
  }) {
    return Draft(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      question: question ?? this.question,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      errorType: errorType ?? this.errorType,
      nodeId: nodeId ?? this.nodeId,
      imagePath: imagePath ?? this.imagePath,
      inputMethod: inputMethod ?? this.inputMethod,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

abstract class DraftRepository {
  /// 取最近一份草稿，没有则返回 null。
  Future<Draft?> loadLatest();

  /// 保存草稿，同时丢弃旧草稿，保证全局只有一份。
  Future<void> save(Draft draft);

  /// 清空全部草稿（保存成功后调用）。
  Future<void> clear();
}
