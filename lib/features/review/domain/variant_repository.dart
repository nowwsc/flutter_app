import 'variant_question.dart';

/// 变式题仓储。变式题挂在知识点上，可追溯来源错题。
abstract interface class VariantRepository {
  Future<GeneratedVariant> create({
    required String nodeId,
    String? sourceErrorId,
    required String question,
    required String answer,
    String? explanation,
    int? anchorPage,
  });

  /// 该错题最近一次生成的变式题，用于再次进入练习时复用。
  Future<GeneratedVariant?> latestForError(String errorId);
}
