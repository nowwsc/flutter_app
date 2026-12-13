import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../capture/domain/error_record.dart';
import '../domain/anchor_match.dart';
import '../domain/chapter.dart';
import '../domain/knowledge_node.dart';

/// 阅读页的定位目标：章节 + 可选知识点锚点。
class ReadingTarget {
  const ReadingTarget({
    required this.bookId,
    required this.chapterId,
    this.node,
  });

  final String bookId;
  final String chapterId;
  final KnowledgeNode? node;
}

/// 原文阅读页。手册 5.4：从错题到原文时按锚点匹配并滚动高亮，
/// 未命中则退回章首并提示重新锚定；长按段落可反向查看该段所属节点与错题。
class ReadingPage extends ConsumerStatefulWidget {
  const ReadingPage({required this.target, super.key});

  final ReadingTarget target;

  @override
  ConsumerState<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends ConsumerState<ReadingPage> {
  final _paragraphKeys = <int, GlobalKey>{};
  AnchorMatch? _match;
  String? _matchChapterId;
  bool _scrolled = false;

  @override
  Widget build(BuildContext context) {
    final chapterAsync = ref.watch(
      chapterByIdProvider(widget.target.chapterId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(chapterAsync.asData?.value?.title ?? '原文'),
      ),
      body: chapterAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _Message(text: '原文加载失败：$error'),
        data: (chapter) {
          if (chapter == null) {
            return const _Message(text: '章节不存在或已被删除');
          }
          return _buildReader(context, chapter);
        },
      ),
    );
  }

  Widget _buildReader(BuildContext context, ChapterSummary chapter) {
    if (chapter.paragraphs.isEmpty) {
      return const _Message(text: '本章暂无可显示的原文段落');
    }

    final match = _resolveMatch(chapter);
    _scheduleScroll(match);
    final nodes =
        ref.watch(chapterNodesProvider(chapter.id)).asData?.value ??
        const <KnowledgeNode>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        if (match.needsReanchor) _ReanchorBanner(onPick: _showReanchorHint),
        for (var index = 0; index < chapter.paragraphs.length; index++)
          _ParagraphTile(
            key: _keyFor(index),
            index: index,
            text: chapter.paragraphs[index],
            highlighted: index == match.paragraphIndex,
            onLongPress: () => _showParagraphSheet(
              chapter: chapter,
              nodes: nodes,
              text: chapter.paragraphs[index],
            ),
          ),
      ],
    );
  }

  AnchorMatch _resolveMatch(ChapterSummary chapter) {
    if (_match != null && _matchChapterId == chapter.id) {
      return _match!;
    }
    final match = matchAnchor(
      paragraphs: chapter.paragraphs,
      anchorText: widget.target.node?.anchorText,
    );
    _match = match;
    _matchChapterId = chapter.id;
    return match;
  }

  GlobalKey _keyFor(int index) =>
      _paragraphKeys.putIfAbsent(index, () => GlobalKey());

  /// 命中后滚动到该段并居中一次；返回页时重新进入不再打断用户滚动。
  void _scheduleScroll(AnchorMatch match) {
    if (_scrolled || !match.isMatched) {
      return;
    }
    _scrolled = true;
    final index = match.paragraphIndex!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _paragraphKeys[index]?.currentContext;
      if (context == null || !mounted) {
        return;
      }
      Scrollable.ensureVisible(
        context,
        alignment: 0.4,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  void _showReanchorHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('长按正确的段落，可把它设为该知识点的原文锚点')),
      );
  }

  void _showParagraphSheet({
    required ChapterSummary chapter,
    required List<KnowledgeNode> nodes,
    required String text,
  }) {
    final owners = nodesForParagraph(nodes, text);
    final leafOwners = owners.isEmpty
        ? const <KnowledgeNode>[]
        : _leafmost(owners);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _ParagraphSheet(
        paragraph: text,
        owners: leafOwners,
        page: chapter.startPage,
        anchorNode: widget.target.node,
        onSetAnchor: () => _setAnchor(sheetContext, text, chapter),
      ),
    );
  }

  /// 祖先与后代同时命中时只保留最下层，避免重复列出父节点。
  List<KnowledgeNode> _leafmost(List<KnowledgeNode> nodes) {
    final ids = {for (final node in nodes) node.id};
    return [
      for (final node in nodes)
        if (node.parentId == null || !ids.contains(node.parentId)) node,
    ];
  }

  Future<void> _setAnchor(
    BuildContext sheetContext,
    String text,
    ChapterSummary chapter,
  ) async {
    final node = widget.target.node;
    if (node == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(sheetContext);
    await ref
        .read(nodeRepositoryProvider)
        .updateAnchor(
          id: node.id,
          anchorText: text,
          anchorPage: chapter.startPage,
        );
    if (!mounted) {
      return;
    }
    navigator.pop();
    final index = _paragraphsIndexOf(chapter, text);
    setState(() {
      _match = AnchorMatch.exact(index);
      _matchChapterId = chapter.id;
      _scrolled = true;
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已更新原文锚点')));
  }

  int _paragraphsIndexOf(ChapterSummary chapter, String text) {
    final target = normalizeAnchor(text);
    for (var index = 0; index < chapter.paragraphs.length; index++) {
      if (normalizeAnchor(chapter.paragraphs[index]) == target) {
        return index;
      }
    }
    return 0;
  }
}

class _ParagraphTile extends StatelessWidget {
  const _ParagraphTile({
    required this.index,
    required this.text,
    required this.highlighted,
    required this.onLongPress,
    super.key,
  });

  final int index;
  final String text;
  final bool highlighted;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        key: ValueKey('paragraph-$index'),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: highlighted
              ? colors.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: highlighted
              ? Border(left: BorderSide(color: colors.primary, width: 3))
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            height: 1.7,
            color: highlighted
                ? colors.onPrimaryContainer
                : colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _ReanchorBanner extends StatelessWidget {
  const _ReanchorBanner({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '未能在本章找到原段落，已定位到章首，建议重新锚定',
              style: TextStyle(fontSize: 13, color: colors.onErrorContainer),
            ),
          ),
          TextButton(onPressed: onPick, child: const Text('怎么锚定')),
        ],
      ),
    );
  }
}

/// 长按段落弹出：该段所属节点及其下全部错题。
class _ParagraphSheet extends ConsumerWidget {
  const _ParagraphSheet({
    required this.paragraph,
    required this.owners,
    required this.page,
    required this.anchorNode,
    required this.onSetAnchor,
  });

  final String paragraph;
  final List<KnowledgeNode> owners;
  final int? page;
  final KnowledgeNode? anchorNode;
  final VoidCallback onSetAnchor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final key = owners.map((node) => node.id).join(',');

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text('本段内容', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              paragraph,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.6),
            ),
            if (page != null) ...[
              const SizedBox(height: 6),
              Text(
                '第 $page 页',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 16),
            Text('本段知识点', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            if (owners.isEmpty)
              Text(
                '该段落暂无关联知识点',
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              )
            else
              for (final node in owners) _OwnerTile(node: node),
            if (owners.isNotEmpty) ...[
              const SizedBox(height: 12),
              _OwnerErrors(nodeIdsKey: key),
            ],
            if (anchorNode != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onSetAnchor,
                icon: const Icon(Icons.push_pin_outlined, size: 18),
                label: const Text('设为该知识点的原文锚点'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OwnerTile extends StatelessWidget {
  const _OwnerTile({required this.node});

  final KnowledgeNode node;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(node.title, style: const TextStyle(fontSize: 14)),
          ),
          Text(
            '${node.errorCount} 题',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// 该段所属节点下的全部错题。
class _OwnerErrors extends ConsumerWidget {
  const _OwnerErrors({required this.nodeIdsKey});

  final String nodeIdsKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final errorsAsync = ref.watch(errorRecordsByNodesProvider(nodeIdsKey));

    return errorsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(minHeight: 2),
      ),
      error: (error, _) => Text(
        '错题加载失败：$error',
        style: TextStyle(fontSize: 12, color: colors.error),
      ),
      data: (errors) {
        if (errors.isEmpty) {
          return Text(
            '该段落暂无错题',
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '本段错题 ${errors.length} 道',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            for (final error in errors) _ErrorTile(error: error),
          ],
        );
      },
    );
  }
}

class _ErrorTile extends StatelessWidget {
  const _ErrorTile({required this.error});

  final ErrorRecord error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error.question,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 4),
          Text(
            '我的答案：${error.userAnswer}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          if (error.errorType != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error.errorType!.label,
                style: TextStyle(fontSize: 11, color: colors.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      ),
    );
  }
}
