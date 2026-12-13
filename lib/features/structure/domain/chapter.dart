/// 章节节点，由书籍解析器产出，供落库使用。
class ChapterNode {
  const ChapterNode({
    required this.title,
    required this.level,
    required this.ordinal,
    required this.path,
    this.parentIndex,
    this.paragraphs = const [],
    this.startPage,
    this.endPage,
  });

  final String title;
  final int level;
  final int ordinal;

  /// 形如「第一篇/第一章/第一节」，用于原文锚点。
  final String path;

  /// 在所属 [ParsedBook.chapters] 列表中的父节点下标。
  final int? parentIndex;

  final List<String> paragraphs;

  /// PDF 等带页码的格式使用，1 起始；EPUB 为 null。
  final int? startPage;
  final int? endPage;
}

class ParsedBook {
  const ParsedBook({
    required this.title,
    required this.chapters,
    this.author,
    this.warnings = const [],
    this.quality = 1,
  });

  final String title;
  final String? author;
  final List<ChapterNode> chapters;

  /// 解析过程中的降级说明，例如目录缺失、层级跳级。
  final List<String> warnings;

  /// 0 到 1 的解析质量，写入 book.parse_quality。
  final double quality;
}

class ChapterSummary {
  const ChapterSummary({
    required this.id,
    required this.title,
    required this.level,
    required this.ordinal,
    required this.path,
    this.parentId,
    this.startPage,
    this.endPage,
    this.errorCount = 0,
    this.knowledgeCount = 0,
    this.paragraphs = const [],
  });

  final String id;
  final String title;
  final int level;
  final int ordinal;
  final String path;
  final String? parentId;
  final int? startPage;
  final int? endPage;

  /// 本节自身挂载的错题数量，不含子章节。
  final int errorCount;

  /// 本节自身挂载的知识点数量，不含子章节。
  final int knowledgeCount;

  /// 本章原文段落，供原文定位与高亮使用。
  final List<String> paragraphs;
}

/// 章节树节点，[subtreeErrorCount] 含所有后代。
class ChapterTreeNode {
  ChapterTreeNode({required this.chapter, required this.children});

  final ChapterSummary chapter;
  final List<ChapterTreeNode> children;

  int get subtreeErrorCount =>
      chapter.errorCount +
      children.fold(0, (sum, child) => sum + child.subtreeErrorCount);

  bool get hasChildren => children.isNotEmpty;
}

/// 按父节点关系把扁平章节装配成森林，保持原有顺序。
List<ChapterTreeNode> buildChapterForest(List<ChapterSummary> chapters) {
  final nodes = <String, ChapterTreeNode>{
    for (final chapter in chapters)
      chapter.id: ChapterTreeNode(chapter: chapter, children: []),
  };

  final roots = <ChapterTreeNode>[];
  for (final chapter in chapters) {
    final node = nodes[chapter.id]!;
    final parent = chapter.parentId == null ? null : nodes[chapter.parentId];
    if (parent == null) {
      roots.add(node);
    } else {
      parent.children.add(node);
    }
  }
  return roots;
}

abstract interface class ChapterRepository {
  Stream<List<ChapterSummary>> watchByBook(String bookId);

  /// 单章（含原文段落），阅读页使用；章节不存在时为 null。
  Stream<ChapterSummary?> watchById(String chapterId);

  /// 用最新解析结果替换某本书的全部章节。
  Future<void> replaceForBook(String bookId, List<ChapterNode> chapters);
}
