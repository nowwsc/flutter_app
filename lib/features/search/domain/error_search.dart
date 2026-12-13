import '../../capture/domain/error_record.dart';
import '../../structure/domain/knowledge_node.dart';

/// 检索条件。关键词为空时按筛选条件浏览，二者可组合。
class ErrorSearchQuery {
  const ErrorSearchQuery({
    this.keyword = '',
    this.bookId,
    this.chapterId,
    this.nodeId,
    this.errorType,
    this.from,
    this.to,
  });

  final String keyword;
  final String? bookId;
  final String? chapterId;
  final String? nodeId;
  final ErrorType? errorType;
  final DateTime? from;
  final DateTime? to;

  bool get hasFilters =>
      bookId != null ||
      chapterId != null ||
      nodeId != null ||
      errorType != null ||
      from != null ||
      to != null;

  /// 既没关键词也没筛选条件时不发起查询。
  bool get isEmpty => keyword.trim().isEmpty && !hasFilters;

  ErrorSearchQuery normalized() => ErrorSearchQuery(
    keyword: keyword.trim(),
    bookId: bookId,
    chapterId: chapterId,
    nodeId: nodeId,
    errorType: errorType,
    from: from,
    to: to,
  );

  // 值相等是必须的：检索结果按查询对象做 provider family 的 key，
  // 否则每次重建都会生成新 key，请求永远停在加载中。
  @override
  bool operator ==(Object other) {
    return other is ErrorSearchQuery &&
        other.keyword == keyword &&
        other.bookId == bookId &&
        other.chapterId == chapterId &&
        other.nodeId == nodeId &&
        other.errorType == errorType &&
        other.from == from &&
        other.to == to;
  }

  @override
  int get hashCode =>
      Object.hash(keyword, bookId, chapterId, nodeId, errorType, from, to);
}

/// 一条命中结果，带上所属书籍、章节与知识点，便于分组与跳转。
class SearchHit {
  const SearchHit({
    required this.record,
    required this.bookTitle,
    this.chapterTitle,
    this.node,
  });

  final ErrorRecord record;
  final String bookTitle;
  final String? chapterTitle;
  final KnowledgeNode? node;

  String get nodeTitle => node?.title ?? '待归类';
}

/// 按书籍与知识点两级分组后的展示结构。
class SearchGroup {
  SearchGroup({required this.bookTitle, required this.nodes});

  final String bookTitle;
  final List<NodeGroup> nodes;

  int get count =>
      nodes.fold(0, (total, group) => total + group.hits.length);
}

class NodeGroup {
  NodeGroup({required this.title, required this.hits, this.node});

  final String title;
  final List<SearchHit> hits;

  /// 可直接进 P05；待归类分组为空。
  final KnowledgeNode? node;
}

/// 把命中结果按「书 → 知识点」聚合，保持仓储返回的顺序。
List<SearchGroup> groupSearchHits(List<SearchHit> hits) {
  final books = <String, List<SearchHit>>{};
  for (final hit in hits) {
    books.putIfAbsent(hit.bookTitle, () => []).add(hit);
  }

  return [
    for (final entry in books.entries)
      SearchGroup(
        bookTitle: entry.key,
        nodes: _groupByNode(entry.value),
      ),
  ];
}

List<NodeGroup> _groupByNode(List<SearchHit> hits) {
  final nodes = <String, List<SearchHit>>{};
  for (final hit in hits) {
    final key = hit.node?.id ?? '__unclassified__';
    nodes.putIfAbsent(key, () => []).add(hit);
  }

  return [
    for (final entry in nodes.entries)
      NodeGroup(
        title: entry.value.first.nodeTitle,
        node: entry.value.first.node,
        hits: entry.value,
      ),
  ];
}

abstract interface class ErrorSearchRepository {
  /// 关键词覆盖题干、两次答案、知识点标题与章节标题。
  Future<List<SearchHit>> search(ErrorSearchQuery query);
}
