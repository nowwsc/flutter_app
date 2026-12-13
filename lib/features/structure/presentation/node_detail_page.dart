import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../capture/domain/error_record.dart';
import '../../capture/presentation/error_detail_page.dart';
import '../domain/knowledge_node.dart';
import 'knowledge_tree_view.dart';
import 'reading_page.dart';

/// P05 节点详情。展示释义、原文摘录与错题列表。
/// 手册 7.3：删除错题有 3 秒撤销条，撤销期内不落库。
class NodeDetailPage extends ConsumerStatefulWidget {
  const NodeDetailPage({required this.node, super.key});

  final KnowledgeNode node;

  @override
  ConsumerState<NodeDetailPage> createState() => _NodeDetailPageState();
}

class _NodeDetailPageState extends ConsumerState<NodeDetailPage> {
  static const _undoWindow = Duration(seconds: 3);

  /// 已请求删除但仍在撤销期内的错题，列表先隐藏，到点才真正删除。
  final _pendingDeletes = <String>{};
  final _timers = <String, Timer>{};

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  Future<void> _openDetail(ErrorRecord record) async {
    final action = await Navigator.of(context).push<ErrorDetailAction>(
      MaterialPageRoute(
        builder: (_) => ErrorDetailPage(record: record, node: widget.node),
      ),
    );
    if (!mounted || action != ErrorDetailAction.delete) {
      return;
    }
    _requestDelete(record.id);
  }

  void _requestDelete(String errorId) {
    setState(() => _pendingDeletes.add(errorId));
    _timers[errorId]?.cancel();
    _timers[errorId] = Timer(_undoWindow, () => _commitDelete(errorId));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('已删除 1 道错题'),
          duration: _undoWindow,
          action: SnackBarAction(
            label: '撤销',
            onPressed: () => _cancelDelete(errorId),
          ),
        ),
      );
  }

  void _cancelDelete(String errorId) {
    _timers.remove(errorId)?.cancel();
    if (!mounted) {
      return;
    }
    setState(() => _pendingDeletes.remove(errorId));
  }

  Future<void> _commitDelete(String errorId) async {
    _timers.remove(errorId)?.cancel();
    try {
      await ref.read(errorRecordRepositoryProvider).delete(errorId);
      // 成功后仍保留隐藏标记，避免列表流刷新前短暂闪回。
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _pendingDeletes.remove(errorId));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('删除失败，已恢复该错题')));
    }
  }

  void _startReview() {
    // T23：今日复习队列统一在复习页逐条出卡。
    context.go('/review');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final node = widget.node;
    final mastery = masteryColor(node.mastery, colors);
    final errorsAsync = ref.watch(errorRecordsByNodeProvider(node.id));

    return Scaffold(
      appBar: AppBar(title: const Text('知识点')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Row(
            children: [
              BranchBar(
                thickness: branchThickness(node.errorCount),
                color: mastery,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  node.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            node.masteryLabel,
            style: TextStyle(color: mastery, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          if (node.summary != null) ...[
            Text(node.summary!, style: const TextStyle(height: 1.6)),
            const SizedBox(height: 16),
          ],
          _DetailRow(label: '错题数量', value: '${node.errorCount} 题'),
          _DetailRow(label: '来源', value: node.originLabel),
          _DetailRow(label: '原文位置', value: node.anchorPath),
          const SizedBox(height: 16),
          _SourceExcerpt(node: node),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _startReview,
            icon: const Icon(Icons.repeat, size: 18),
            label: const Text('开始复习'),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('错题记录', style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              if (errorsAsync.asData != null)
                Text(
                  '${_visibleErrors(errorsAsync.asData!.value).length} 道',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          errorsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LinearProgressIndicator(minHeight: 2),
            ),
            error: (error, _) => Text(
              '错题加载失败：$error',
              style: TextStyle(fontSize: 12, color: colors.error),
            ),
            data: (errors) {
              final visible = _visibleErrors(errors);
              if (visible.isEmpty) {
                return Text(
                  '还没有错题记录，可从录入页添加',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                );
              }
              return Column(
                children: [
                  for (final record in visible)
                    _ErrorCard(
                      record: record,
                      onTap: () => _openDetail(record),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<ErrorRecord> _visibleErrors(List<ErrorRecord> errors) {
    if (_pendingDeletes.isEmpty) {
      return errors;
    }
    return [
      for (final error in errors)
        if (!_pendingDeletes.contains(error.id)) error,
    ];
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.record, required this.onTap});

  final ErrorRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              record.question,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 8),
            Text(
              '我的答案：${record.userAnswer}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
            Text(
              '正确答案：${record.correctAnswer}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (record.errorType != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      record.errorType!.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  _formatDate(record.occurredAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(int millis) {
    final date = DateTime.fromMillisecondsSinceEpoch(millis);
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

/// 原文摘录。手册 P05：点击原文进阅读定位，命中段落会滚动并高亮。
class _SourceExcerpt extends StatelessWidget {
  const _SourceExcerpt({required this.node});

  final KnowledgeNode node;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final excerpt = node.anchorText;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text('原文摘录', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            excerpt ?? '该知识点暂无原文摘录，可在原文中长按段落重新锚定',
            style: TextStyle(
              height: 1.6,
              fontSize: 13,
              color: excerpt == null
                  ? colors.onSurfaceVariant
                  : colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.push(
                '/library/books/${node.bookId}/reading',
                extra: ReadingTarget(
                  bookId: node.bookId,
                  chapterId: node.chapterId,
                  node: node,
                ),
              ),
              icon: const Icon(Icons.my_location_outlined, size: 16),
              label: const Text('跳到原文'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
