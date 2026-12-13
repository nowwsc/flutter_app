import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/chapter.dart';
import '../domain/error_ring.dart';
import '../domain/knowledge_node.dart';

/// 枝干粗细随错误密度变化：错题越多枝干越粗，设置上下限保证可读。
double branchThickness(int errorCount) {
  if (errorCount <= 0) {
    return 1.5;
  }
  return (1.5 + math.sqrt(errorCount) * 2.0).clamp(1.5, 10.0);
}

/// 节点颜色随掌握度变化：未学灰、学习中蓝、易错红、已掌握绿。
Color masteryColor(KnowledgeMastery mastery, ColorScheme colors) {
  return switch (mastery) {
    KnowledgeMastery.unlearned => colors.outline,
    KnowledgeMastery.learning => colors.tertiary,
    KnowledgeMastery.fragile => colors.error,
    KnowledgeMastery.mastered => colors.primary,
  };
}

/// 树视图中的一段枝干：宽度即粗细、颜色即掌握度，供单元测试直接断言。
/// [dayCounts] 为按日期升序的每日错题次数，用分层色带呈现年轮。
class BranchBar extends StatelessWidget {
  const BranchBar({
    required this.thickness,
    required this.color,
    this.dayCounts = const [],
    super.key,
  });

  final double thickness;
  final Color color;
  final List<int> dayCounts;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: thickness,
      height: 22,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dayCounts.isEmpty ? color : color.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(thickness / 2),
      ),
      child: dayCounts.isEmpty
          ? null
          : Column(
              children: [
                for (var i = 0; i < dayCounts.length; i++)
                  Expanded(
                    flex: dayCounts[i],
                    child: Container(
                      width: thickness,
                      color: color.withValues(
                        alpha: 0.45 + 0.55 * (i + 1) / dayCounts.length,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// P04 树视图：章节作为枝干、知识点作为叶节点，
/// 颜色表示掌握度、粗细表示错误密度。默认展开全部章节以露出知识点。
class KnowledgeTreeView extends StatefulWidget {
  const KnowledgeTreeView({
    required this.chapters,
    required this.nodes,
    required this.errorRings,
    required this.onFocusChapter,
    required this.onTapNode,
    this.focusedId,
    this.focusKey,
    super.key,
  });

  final List<ChapterSummary> chapters;
  final List<KnowledgeNode> nodes;

  /// 节点 × 日期的错题聚合（手册表 6），树视图不使用 node 冗余缓存。
  final Map<String, NodeErrorRing> errorRings;

  final String? focusedId;
  final GlobalKey? focusKey;
  final void Function(String chapterId) onFocusChapter;
  final void Function(KnowledgeNode node) onTapNode;

  @override
  State<KnowledgeTreeView> createState() => _KnowledgeTreeViewState();
}

class _KnowledgeTreeViewState extends State<KnowledgeTreeView> {
  /// 默认全部展开，仅记录被用户手动折叠的章节。
  final Set<String> _collapsedChapters = {};

  @override
  Widget build(BuildContext context) {
    if (widget.chapters.isEmpty) {
      return const SizedBox.shrink();
    }

    final nodesByChapter = <String, List<KnowledgeNode>>{};
    for (final node in widget.nodes) {
      nodesByChapter.putIfAbsent(node.chapterId, () => []).add(node);
    }

    final forest = buildChapterForest(widget.chapters);
    final chapterErrors = _chapterErrorTotals(forest);
    final rows = <_TreeRow>[];
    for (final root in forest) {
      _visitChapter(root, 0, nodesByChapter, chapterErrors, rows);
    }

    return ListView.builder(
      // 与章节列表各自用 PageStorageKey 保存滚动位置，切换视图不回到顶部。
      key: const PageStorageKey('knowledge-tree'),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 32),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        final isFocused = row.id == widget.focusedId;
        return KeyedSubtree(
          key: isFocused ? widget.focusKey : ValueKey('tree-${row.id}'),
          child: row.build(context, this),
        );
      },
    );
  }

  /// 章节枝干粗细取子树年轮总数，全部由 error_record 聚合得出。
  Map<String, int> _chapterErrorTotals(List<ChapterTreeNode> forest) {
    final own = <String, int>{};
    for (final node in widget.nodes) {
      final total = widget.errorRings[node.id]?.total ?? 0;
      if (total > 0) {
        own.update(
          node.chapterId,
          (value) => value + total,
          ifAbsent: () => total,
        );
      }
    }

    final totals = <String, int>{};
    int visit(ChapterTreeNode chapterNode) {
      var sum = own[chapterNode.chapter.id] ?? 0;
      for (final child in chapterNode.children) {
        sum += visit(child);
      }
      totals[chapterNode.chapter.id] = sum;
      return sum;
    }

    for (final root in forest) {
      visit(root);
    }
    return totals;
  }

  void _visitChapter(
    ChapterTreeNode chapterNode,
    int depth,
    Map<String, List<KnowledgeNode>> nodesByChapter,
    Map<String, int> chapterErrors,
    List<_TreeRow> out,
  ) {
    final chapter = chapterNode.chapter;
    final collapsed = _collapsedChapters.contains(chapter.id);
    out.add(
      _TreeRow.chapter(
        chapterNode: chapterNode,
        depth: depth,
        collapsed: collapsed,
        errorCount: chapterErrors[chapter.id] ?? 0,
        hasChildren:
            chapterNode.hasChildren ||
            (nodesByChapter[chapter.id]?.isNotEmpty ?? false),
      ),
    );
    if (collapsed) {
      return;
    }

    final chapterNodes = nodesByChapter[chapter.id];
    if (chapterNodes != null) {
      for (final root in buildKnowledgeForest(chapterNodes)) {
        _visitKnowledge(root, depth + 1, out);
      }
    }
    for (final child in chapterNode.children) {
      _visitChapter(child, depth + 1, nodesByChapter, chapterErrors, out);
    }
  }

  void _visitKnowledge(KnowledgeTreeNode node, int depth, List<_TreeRow> out) {
    out.add(
      _TreeRow.knowledge(
        knowledgeNode: node.node,
        depth: depth,
        errorRing: widget.errorRings[node.node.id],
      ),
    );
    for (final child in node.children) {
      _visitKnowledge(child, depth + 1, out);
    }
  }

  void _toggleChapter(String chapterId) {
    setState(() {
      if (!_collapsedChapters.remove(chapterId)) {
        _collapsedChapters.add(chapterId);
      }
    });
    widget.onFocusChapter(chapterId);
  }
}

class _TreeRow {
  const _TreeRow.chapter({
    required this.chapterNode,
    required this.depth,
    required this.collapsed,
    required this.errorCount,
    required this.hasChildren,
  }) : knowledgeNode = null,
       errorRing = null;

  const _TreeRow.knowledge({
    required this.knowledgeNode,
    required this.depth,
    required this.errorRing,
  }) : chapterNode = null,
       collapsed = false,
       hasChildren = false,
       errorCount = 0;

  final ChapterTreeNode? chapterNode;
  final KnowledgeNode? knowledgeNode;
  final NodeErrorRing? errorRing;
  final int depth;
  final bool collapsed;
  final int errorCount;
  final bool hasChildren;

  String get id => chapterNode?.chapter.id ?? knowledgeNode!.id;

  Widget build(BuildContext context, _KnowledgeTreeViewState state) {
    final colors = Theme.of(context).colorScheme;
    final chapterNode = this.chapterNode;
    if (chapterNode != null) {
      final chapter = chapterNode.chapter;
      // 章节为结构枝干：中性色，粗细反映整棵子树的年轮聚合总数。
      final thickness = branchThickness(errorCount);
      return InkWell(
        onTap: () => state._toggleChapter(chapter.id),
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: depth * 18.0),
          child: Row(
            children: [
              Icon(
                hasChildren
                    ? (collapsed ? Icons.chevron_right : Icons.expand_more)
                    : Icons.remove,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              BranchBar(thickness: thickness, color: colors.outlineVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  chapter.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: chapter.level <= 1
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
              _TreeErrorBadge(count: errorCount),
            ],
          ),
        ),
      );
    }

    final node = knowledgeNode!;
    final color = masteryColor(node.mastery, colors);
    final ring = errorRing;
    final total = ring?.total ?? 0;
    return InkWell(
      onTap: () => state.widget.onTapNode(node),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: depth * 18.0,
          top: 8,
          bottom: 8,
        ),
        child: Row(
          children: [
            const SizedBox(width: 24),
            BranchBar(
              thickness: branchThickness(total),
              color: color,
              dayCounts: [
                for (final day in ring?.days ?? const <ErrorRingDay>[])
                  day.count,
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    node.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    node.masteryLabel,
                    style: TextStyle(fontSize: 11, color: color),
                  ),
                ],
              ),
            ),
            _TreeErrorBadge(count: total, color: color),
          ],
        ),
      ),
    );
  }
}

class _TreeErrorBadge extends StatelessWidget {
  const _TreeErrorBadge({required this.count, this.color});

  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasErrors = count > 0;
    final effectiveColor = color ?? colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: hasErrors
            ? effectiveColor.withValues(alpha: 0.12)
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count 题',
        style: TextStyle(
          fontSize: 12,
          color: hasErrors ? effectiveColor : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
