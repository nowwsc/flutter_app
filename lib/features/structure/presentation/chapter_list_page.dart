import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../library/domain/book.dart';
import '../domain/chapter.dart';
import '../domain/extract_knowledge_use_case.dart';
import '../domain/knowledge_node.dart';
import 'knowledge_tree_view.dart';

class ChapterListPage extends ConsumerStatefulWidget {
  const ChapterListPage({required this.bookId, super.key});

  final String bookId;

  @override
  ConsumerState<ChapterListPage> createState() => _ChapterListPageState();
}

class _ChapterListPageState extends ConsumerState<ChapterListPage> {
  /// false = 章节列表（P03）；true = 知识树视图（P04）。
  bool _treeView = false;
  bool _extracting = false;

  /// 列表与树共享的选中状态：切到另一视图时据此定位并居中。
  String? _focusedChapterId;
  String? _focusedNodeId;
  final GlobalKey _listFocusKey = GlobalKey();
  final GlobalKey _treeFocusKey = GlobalKey();

  /// 未记录的节点按层级决定默认展开状态：一级展开，二级及以下折叠。
  final Map<String, bool> _expandedOverrides = {};

  /// 撤销期内（3 秒）暂存的待软删除节点 id：尚未落库，从视图隐藏。
  final Set<String> _pendingNodeDeletes = {};
  final Map<String, Timer> _nodeDeleteTimers = {};
  static const _nodeUndoWindow = Duration(seconds: 3);

  bool _isExpanded(ChapterSummary chapter) =>
      _expandedOverrides[chapter.id] ?? chapter.level <= 1;

  void _toggle(ChapterSummary chapter) {
    setState(() {
      _expandedOverrides[chapter.id] = !_isExpanded(chapter);
    });
  }

  void _focusChapter(String chapterId) {
    _focusedChapterId = chapterId;
    _focusedNodeId = null;
  }

  void _openNode(KnowledgeNode node) {
    setState(() {
      _focusedChapterId = node.chapterId;
      _focusedNodeId = node.id;
    });
    context
        .push('/library/books/${widget.bookId}/nodes/${node.id}', extra: node)
        .then((_) {
          if (mounted) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _centerFocused(),
            );
          }
        });
  }

  void _switchView() {
    setState(() => _treeView = !_treeView);
    // 切换后把共享的选中项滚动到视口中央，保持阅读位置。
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerFocused());
  }

  void _centerFocused() {
    if (!mounted) {
      return;
    }
    final key = _treeView ? _treeFocusKey : _listFocusKey;
    final targetContext = key.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: Duration.zero,
        alignment: 0.5,
      );
    }
  }

  Future<void> _startExtraction({Set<String>? chapterIds}) async {
    if (_extracting) {
      return;
    }

    try {
      final settings = await ref.read(aiSettingsStoreProvider).read();
      if (!mounted) {
        return;
      }
      if (!settings.isConfigured) {
        _showMessage('请先在设置中配置模型服务');
        return;
      }
    } on Object {
      if (mounted) {
        _showMessage('无法读取模型配置，请到设置中检查');
      }
      return;
    }

    final scope = chapterIds == null ? '将按章节调用模型抽取三级以内知识点' : '将抽取本节的知识点';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('AI 抽取知识点'),
        content: Text('$scope，过程中可能产生模型调用费用。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('开始'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _extracting = true);
    final progress = ValueNotifier<ExtractionProgress?>(null);
    final dialog = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ExtractionProgressDialog(progress: progress),
    );

    try {
      final report = await ref.read(extractKnowledgeProvider)(
        widget.bookId,
        chapterIds: chapterIds,
        onProgress: (value) => progress.value = value,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await dialog;
      if (!mounted) {
        return;
      }
      await _showReport(report);
    } on KnowledgeExtractionException catch (error) {
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await dialog;
      if (mounted) {
        _showMessage(error.message);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await dialog;
      if (mounted) {
        _showMessage('抽取失败：$error');
      }
    } finally {
      progress.dispose();
      if (mounted) {
        setState(() => _extracting = false);
      }
    }
  }

  Future<void> _showReport(ExtractionReport report) async {
    final parts = <String>[
      '成功 ${report.successCount} 章',
      if (report.failureCount > 0) '失败 ${report.failureCount} 章',
      if (report.skippedCount > 0) '跳过 ${report.skippedCount} 章',
      '新增 ${report.nodeCount} 个知识点',
    ];
    _showMessage(parts.join(' · '));

    final failures = report.failures;
    if (failures.isEmpty) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('部分章节未完成'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('以下章节抽取失败，已自动跳过：'),
            const SizedBox(height: 8),
            for (final failure in failures.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '· ${failure.chapterTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (failures.length > 5) Text('等 ${failures.length} 章'),
            const SizedBox(height: 12),
            Text(
              '可在章节菜单中手动添加知识点，不影响导入与查看。',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Future<void> _addManualNode(ChapterSummary chapter) async {
    final draft = await showDialog<_ManualNodeDraft>(
      context: context,
      builder: (_) => _AddNodeDialog(chapterTitle: chapter.title),
    );
    if (draft == null) {
      return;
    }

    try {
      await ref
          .read(nodeRepositoryProvider)
          .addManual(
            bookId: widget.bookId,
            chapterId: chapter.id,
            anchorPath: chapter.path,
            title: draft.title,
            summary: draft.summary,
          );
      if (mounted) {
        _showMessage('已添加知识点');
      }
    } on Object catch (error) {
      if (mounted) {
        _showMessage('添加失败：$error');
      }
    }
  }

  void _showNodes(ChapterSummary chapter) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ChapterNodesSheet(
        chapter: chapter,
        hiddenNodeIds: _pendingNodeDeletes,
        onDelete: _requestNodeDelete,
      ),
    );
  }

  void _requestNodeDelete(KnowledgeNode node) {
    setState(() => _pendingNodeDeletes.add(node.id));
    // 先关闭知识点底部表，让页面级撤销条完整可见且可点击。
    Navigator.of(context).pop();
    _nodeDeleteTimers[node.id] = Timer(
      _nodeUndoWindow,
      () => _commitNodeDelete(node.id),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('已删除「${node.title}」'),
          duration: _nodeUndoWindow,
          action: SnackBarAction(
            label: '撤销',
            onPressed: () => _cancelNodeDelete(node.id),
          ),
        ),
      );
  }

  Future<void> _commitNodeDelete(String id) async {
    _nodeDeleteTimers.remove(id);
    if (!mounted) {
      return;
    }
    setState(() => _pendingNodeDeletes.remove(id));
    try {
      await ref.read(nodeRepositoryProvider).softDeleteNode(id);
    } on Object {
      // 落库失败不打扰用户，节点仍保持隐藏。
    }
  }

  void _cancelNodeDelete(String id) {
    _nodeDeleteTimers.remove(id)?.cancel();
    if (!mounted) {
      return;
    }
    setState(() => _pendingNodeDeletes.remove(id));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  @override
  void dispose() {
    for (final timer in _nodeDeleteTimers.values) {
      timer.cancel();
    }
    _nodeDeleteTimers.clear();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final chapters = ref.watch(bookChaptersProvider(widget.bookId));
    final book = _bookOf();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(book?.title ?? '章节'),
        actions: [
          IconButton(
            tooltip: 'AI 抽取知识点',
            onPressed: _extracting ? null : () => _startExtraction(),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
          IconButton(
            tooltip: _treeView ? '切换为章节列表' : '切换为树视图',
            onPressed: _switchView,
            icon: Icon(
              _treeView
                  ? Icons.view_list_outlined
                  : Icons.account_tree_outlined,
            ),
          ),
        ],
      ),
      body: chapters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            '章节加载失败',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return _EmptyChapters(status: book?.parseStatus);
          }

          if (_treeView) {
            final nodes = ref.watch(bookNodesProvider(widget.bookId));
            final rings = ref.watch(bookErrorRingsProvider(widget.bookId));
            return nodes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text(
                  '知识点加载失败',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
              data: (nodeItems) => rings.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    '错题聚合加载失败',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
                data: (ringMap) => KnowledgeTreeView(
                  chapters: items,
                  nodes: nodeItems,
                  errorRings: ringMap,
                  focusedId: _focusedNodeId ?? _focusedChapterId,
                  focusKey: _treeFocusKey,
                  onFocusChapter: _focusChapter,
                  onTapNode: _openNode,
                ),
              ),
            );
          }

          final rows = <_VisibleRow>[];
          void visit(ChapterTreeNode node, int depth) {
            rows.add(_VisibleRow(node: node, depth: depth));
            if (_isExpanded(node.chapter)) {
              for (final child in node.children) {
                visit(child, depth + 1);
              }
            }
          }

          for (final root in buildChapterForest(items)) {
            visit(root, 0);
          }

          return ListView.builder(
            key: const PageStorageKey('chapter-list'),
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 32),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final chapter = row.node.chapter;
              return KeyedSubtree(
                key: chapter.id == _focusedChapterId && _focusedNodeId == null
                    ? _listFocusKey
                    : ValueKey('list-${chapter.id}'),
                child: _ChapterRow(
                  chapter: chapter,
                  depth: row.depth,
                  errorCount: row.node.subtreeErrorCount,
                  knowledgeCount: chapter.knowledgeCount,
                  expanded: row.node.hasChildren ? _isExpanded(chapter) : null,
                  onTap: () {
                    _focusChapter(chapter.id);
                    if (row.node.hasChildren) {
                      _toggle(chapter);
                    }
                  },
                  onExtract: () => _startExtraction(chapterIds: {chapter.id}),
                  onAddNode: () => _addManualNode(chapter),
                  onShowNodes: () => _showNodes(chapter),
                ),
              );
            },
          );
        },
      ),
    );
  }

  BookSummary? _bookOf() {
    final summaries = ref.watch(bookSummariesProvider).value;
    if (summaries == null) {
      return null;
    }
    for (final summary in summaries) {
      if (summary.id == widget.bookId) {
        return summary;
      }
    }
    return null;
  }
}

class _VisibleRow {
  const _VisibleRow({required this.node, required this.depth});

  final ChapterTreeNode node;
  final int depth;
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.depth,
    required this.errorCount,
    required this.knowledgeCount,
    required this.expanded,
    required this.onTap,
    required this.onExtract,
    required this.onAddNode,
    required this.onShowNodes,
  });

  final ChapterSummary chapter;
  final int depth;
  final int errorCount;
  final int knowledgeCount;

  /// null 表示该节点没有子章节。
  final bool? expanded;
  final VoidCallback? onTap;
  final VoidCallback onExtract;
  final VoidCallback onAddNode;
  final VoidCallback onShowNodes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isTopLevel = chapter.level <= 1;
    final subtitleParts = <String>[
      if (chapter.startPage != null)
        '第 ${chapter.startPage}\u2013${chapter.endPage ?? chapter.startPage} 页',
      if (knowledgeCount > 0) '$knowledgeCount 个知识点',
    ];

    return Padding(
      padding: EdgeInsetsDirectional.only(start: depth * 20.0),
      child: ListTile(
        dense: !isTopLevel,
        visualDensity: VisualDensity.compact,
        onTap: onTap,
        leading: expanded == null
            ? const SizedBox(width: 24)
            : Icon(
                expanded! ? Icons.expand_more : Icons.chevron_right,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
        title: Text(
          chapter.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: isTopLevel
              ? const TextStyle(fontWeight: FontWeight.w600)
              : null,
        ),
        subtitle: subtitleParts.isEmpty
            ? null
            : Text(
                subtitleParts.join(' · '),
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ErrorCountBadge(count: errorCount),
            PopupMenuButton<_ChapterAction>(
              tooltip: '章节操作',
              iconSize: 20,
              padding: EdgeInsets.zero,
              onSelected: (action) {
                switch (action) {
                  case _ChapterAction.extract:
                    onExtract();
                    break;
                  case _ChapterAction.addNode:
                    onAddNode();
                    break;
                  case _ChapterAction.showNodes:
                    onShowNodes();
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _ChapterAction.extract,
                  child: _MenuRow(
                    icon: Icons.auto_awesome_outlined,
                    label: 'AI 抽取本节',
                  ),
                ),
                PopupMenuItem(
                  value: _ChapterAction.addNode,
                  child: _MenuRow(icon: Icons.add_outlined, label: '手动添加知识点'),
                ),
                PopupMenuItem(
                  value: _ChapterAction.showNodes,
                  child: _MenuRow(
                    icon: Icons.account_tree_outlined,
                    label: '查看知识点',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _ChapterAction { extract, addNode, showNodes }

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 18), const SizedBox(width: 10), Text(label)],
    );
  }
}

class _ErrorCountBadge extends StatelessWidget {
  const _ErrorCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasErrors = count > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: hasErrors
            ? colors.errorContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count 题',
        style: TextStyle(
          fontSize: 12,
          color: hasErrors ? colors.onErrorContainer : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ManualNodeDraft {
  const _ManualNodeDraft({required this.title, this.summary});

  final String title;
  final String? summary;
}

class _AddNodeDialog extends StatefulWidget {
  const _AddNodeDialog({required this.chapterTitle});

  final String chapterTitle;

  @override
  State<_AddNodeDialog> createState() => _AddNodeDialogState();
}

class _AddNodeDialogState extends State<_AddNodeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final summary = _summaryController.text.trim();
    Navigator.pop(
      context,
      _ManualNodeDraft(
        title: _titleController.text.trim(),
        summary: summary.isEmpty ? null : summary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text('添加知识点'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '所属章节：${widget.chapterTitle}',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                maxLength: 20,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '知识点标题',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请填写知识点标题';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _summaryController,
                maxLength: 40,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: '一句话释义（可选）',
                  border: OutlineInputBorder(),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _submit, child: const Text('添加')),
      ],
    );
  }
}

class _ChapterNodesSheet extends ConsumerWidget {
  const _ChapterNodesSheet({
    required this.chapter,
    required this.hiddenNodeIds,
    required this.onDelete,
  });

  final ChapterSummary chapter;
  final Set<String> hiddenNodeIds;
  final void Function(KnowledgeNode node) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodes = ref.watch(chapterNodesProvider(chapter.id));
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${chapter.knowledgeCount} 个知识点 · ${chapter.path}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: nodes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    '知识点加载失败',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
                data: (items) {
                  final visible = items
                      .where((node) => !hiddenNodeIds.contains(node.id))
                      .toList();
                  if (visible.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.account_tree_outlined,
                              size: 40,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '本节还没有知识点',
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '可在章节菜单中选择「AI 抽取本节」或「手动添加知识点」',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final node = visible[index];
                      final detail = [
                        if (node.summary != null) node.summary!,
                        node.originLabel,
                      ].join(' · ');
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsetsDirectional.only(
                          start: 20.0 + (node.level - 1) * 16,
                          end: 8,
                        ),
                        leading: Icon(
                          node.origin == KnowledgeOrigin.userKept
                              ? Icons.edit_note_outlined
                              : Icons.auto_awesome_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        title: Text(node.title),
                        subtitle: Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          tooltip: '删除知识点',
                          iconSize: 20,
                          onPressed: () => onDelete(node),
                          icon: Icon(
                            Icons.delete_outline,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtractionProgressDialog extends StatelessWidget {
  const _ExtractionProgressDialog({required this.progress});

  final ValueNotifier<ExtractionProgress?> progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('正在抽取知识点'),
        content: ValueListenableBuilder<ExtractionProgress?>(
          valueListenable: progress,
          builder: (context, value, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: value?.fraction),
                const SizedBox(height: 14),
                Text(
                  value == null ? '正在准备…' : '第 ${value.index}/${value.total} 章',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (value != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    value.chapterTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '失败章节会自动跳过，可稍后手动添加。',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyChapters extends StatelessWidget {
  const _EmptyChapters({required this.status});

  final BookParseStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, text) = switch (status) {
      BookParseStatus.parsing => (Icons.hourglass_top_outlined, '正在解析章节结构…'),
      BookParseStatus.failed => (Icons.error_outline, '未检测到可用的章节结构，删除后可重新导入'),
      BookParseStatus.ready => (Icons.menu_book_outlined, '这本书没有解析出章节'),
      BookParseStatus.pending ||
      null => (Icons.schedule_outlined, '等待解析，稍后会自动生成章节结构'),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
