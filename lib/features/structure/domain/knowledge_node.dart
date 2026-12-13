enum KnowledgeOrigin { toc, extract, userKept }

/// 节点掌握度四态，与数据库 mastery 列一一对应。
enum KnowledgeMastery { unlearned, learning, fragile, mastered }

/// 已落库的知识点节点。
class KnowledgeNode {
  const KnowledgeNode({
    required this.id,
    required this.bookId,
    required this.chapterId,
    required this.level,
    required this.title,
    required this.anchorPath,
    required this.origin,
    this.parentId,
    this.summary,
    this.anchorText,
    this.mastery = KnowledgeMastery.unlearned,
    this.errorCount = 0,
    this.deleted = false,
  });

  final String id;
  final String bookId;
  final String chapterId;
  final String? parentId;
  final int level;
  final String title;
  final String? summary;
  final String anchorPath;
  final String? anchorText;
  final KnowledgeOrigin origin;

  /// 掌握度，决定树视图节点颜色。
  final KnowledgeMastery mastery;

  /// 该节点挂载的错题数量，由 error_record 实时聚合得出，决定枝干粗细。
  final int errorCount;

  /// 软删除标记。查询已过滤掉已删除节点，正常读取时恒为 false。
  final bool deleted;

  String get originLabel {
    return switch (origin) {
      KnowledgeOrigin.toc => '目录',
      KnowledgeOrigin.extract => 'AI 抽取',
      KnowledgeOrigin.userKept => '手动添加',
    };
  }

  String get masteryLabel {
    return switch (mastery) {
      KnowledgeMastery.unlearned => '未学',
      KnowledgeMastery.learning => '学习中',
      KnowledgeMastery.fragile => '易错',
      KnowledgeMastery.mastered => '已掌握',
    };
  }
}

/// 知识点树节点，[subtreeErrorCount] 含所有后代。
class KnowledgeTreeNode {
  KnowledgeTreeNode({required this.node, required this.children});

  final KnowledgeNode node;
  final List<KnowledgeTreeNode> children;

  bool get hasChildren => children.isNotEmpty;

  int get subtreeErrorCount =>
      node.errorCount +
      children.fold(0, (sum, child) => sum + child.subtreeErrorCount);
}

/// 按 parentId 把扁平知识点装配成森林，保持原有顺序。
/// 父节点不在集合内（如父级被删）时按根节点处理，避免丢节点。
List<KnowledgeTreeNode> buildKnowledgeForest(List<KnowledgeNode> nodes) {
  final byId = <String, KnowledgeTreeNode>{
    for (final node in nodes)
      node.id: KnowledgeTreeNode(node: node, children: []),
  };

  final roots = <KnowledgeTreeNode>[];
  for (final node in nodes) {
    final treeNode = byId[node.id]!;
    final parent = node.parentId == null ? null : byId[node.parentId];
    if (parent == null) {
      roots.add(treeNode);
    } else {
      parent.children.add(treeNode);
    }
  }
  return roots;
}

/// AI 抽取出的候选节点，尚未分配主键。
class ExtractedKnowledgeNode {
  const ExtractedKnowledgeNode({
    required this.title,
    this.summary,
    this.anchorText,
    this.level = 3,
  });

  final String title;
  final String? summary;
  final String? anchorText;
  final int level;
}

abstract interface class NodeRepository {
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId);

  /// 整本书的知识点（过滤已软删除），mastery 取自节点列，
  /// errorCount 由 error_record 实时聚合，供树视图使用。
  Stream<List<KnowledgeNode>> watchByBook(String bookId);

  /// 用最新抽取结果替换本章 AI 节点，手动添加的节点保留。
  /// 已被用户软删除的节点不会被重新创建（按标题+锚点指纹去重）。
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  });

  Future<KnowledgeNode> addManual({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required String title,
    String? summary,
  });

  /// 软删除节点及其所有后代节点（置 deleted=1，不物理删除）。
  Future<void> softDeleteNode(String id);

  /// 恢复节点及其后代节点（置 deleted=0）。
  Future<void> restoreNode(String id);

  /// 手动重新锚定：更新节点的原文锚点文本与页码。
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  });
}
