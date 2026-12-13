import 'knowledge_node.dart';

/// 锚点匹配方式，对应手册 5.4 的三级策略。
enum AnchorMatchKind {
  /// 精确命中 anchor_text。
  exact,

  /// 按前二十字模糊命中。
  fuzzy,

  /// 仅能定位到章，需要用户重新锚定。
  chapterFallback,
}

/// 一次原文定位的结果。[paragraphIndex] 为命中的段落下标，未命中时为 null。
class AnchorMatch {
  const AnchorMatch({required this.kind, this.paragraphIndex});

  const AnchorMatch.exact(int index)
    : this(kind: AnchorMatchKind.exact, paragraphIndex: index);

  const AnchorMatch.fuzzy(int index)
    : this(kind: AnchorMatchKind.fuzzy, paragraphIndex: index);

  const AnchorMatch.chapterFallback()
    : this(kind: AnchorMatchKind.chapterFallback);

  final AnchorMatchKind kind;
  final int? paragraphIndex;

  /// 是否需要在节点详情页提示「待重新锚定」。
  bool get needsReanchor => kind == AnchorMatchKind.chapterFallback;

  bool get isMatched => paragraphIndex != null;
}

/// 按手册 5.4 在段落中定位锚点：先精确匹配，再按前二十字模糊匹配，
/// 仍失败则退回章首并标记待重新锚定。
AnchorMatch matchAnchor({
  required List<String> paragraphs,
  required String? anchorText,
}) {
  final anchor = normalizeAnchor(anchorText ?? '');
  if (anchor.isEmpty || paragraphs.isEmpty) {
    return const AnchorMatch.chapterFallback();
  }

  for (var index = 0; index < paragraphs.length; index++) {
    if (normalizeAnchor(paragraphs[index]) == anchor) {
      return AnchorMatch.exact(index);
    }
  }

  final prefix = anchor.length <= 20 ? anchor : anchor.substring(0, 20);
  for (var index = 0; index < paragraphs.length; index++) {
    if (normalizeAnchor(paragraphs[index]).contains(prefix)) {
      return AnchorMatch.fuzzy(index);
    }
  }

  return const AnchorMatch.chapterFallback();
}

/// 原文到错题方向：找出锚点落在该段落上的全部节点。
/// 与 [matchAnchor] 共用同一份归一化规则，不维护第二套索引。
List<KnowledgeNode> nodesForParagraph(
  List<KnowledgeNode> nodes,
  String paragraph,
) {
  final target = normalizeAnchor(paragraph);
  if (target.isEmpty) {
    return const [];
  }

  return [
    for (final node in nodes)
      if (_paragraphMatchesAnchor(target, node.anchorText)) node,
  ];
}

bool _paragraphMatchesAnchor(String paragraph, String? anchorText) {
  final anchor = normalizeAnchor(anchorText ?? '');
  if (anchor.isEmpty) {
    return false;
  }
  if (paragraph.contains(anchor)) {
    return true;
  }
  final prefix = anchor.length <= 20 ? anchor : anchor.substring(0, 20);
  return prefix.isNotEmpty && paragraph.contains(prefix);
}

/// 去除全部空白与中英文标点后转小写，作为段落指纹。
/// 与节点去重指纹、抽取用例的归一化保持一致。
String normalizeAnchor(String text) {
  return text
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAll(RegExp(r'[，。、；：？！,.;:?!"“”‘’()（）\[\]【】\-—…]'), '')
      .toLowerCase();
}
