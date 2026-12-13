import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../capture/domain/error_record.dart';
import '../../capture/presentation/error_detail_page.dart';
import '../../library/domain/book.dart';
import '../../qa/domain/book_qa.dart';
import '../../structure/domain/chapter.dart';
import '../../structure/domain/knowledge_node.dart';
import '../../structure/presentation/node_detail_page.dart';
import '../domain/error_search.dart';

/// 时间快捷区间，避免让用户填日期。
enum _Period {
  all('不限时间'),
  week('近一周'),
  month('近一月'),
  quarter('近三月');

  const _Period(this.label);

  final String label;

  DateTime? get from => switch (this) {
    _Period.all => null,
    _Period.week => DateTime.now().subtract(const Duration(days: 7)),
    _Period.month => DateTime.now().subtract(const Duration(days: 30)),
    _Period.quarter => DateTime.now().subtract(const Duration(days: 90)),
  };
}

/// P12 检索。关键词覆盖题干、两次答案、知识点与章节标题，
/// 结果按「书籍 → 知识点」分组，点击进 P08，点分组标题进 P05。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _keyword = TextEditingController();
  Timer? _debounce;

  String _keywordText = '';
  int _tab = 0;
  String? _bookId;
  String? _chapterId;
  String? _nodeId;
  ErrorType? _errorType;
  _Period _period = _Period.all;

  /// 在选定区间时取一次时间，避免每次重建都产生不同的查询 key。
  DateTime? _from;

  @override
  void dispose() {
    _debounce?.cancel();
    _keyword.dispose();
    super.dispose();
  }

  void _onKeywordChanged(String value) {
    _debounce?.cancel();
    // 输入停顿后再查询，避免逐字打库。
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _keywordText = value);
      }
    });
  }

  ErrorSearchQuery get _query => ErrorSearchQuery(
    keyword: _keywordText,
    bookId: _bookId,
    chapterId: _chapterId,
    nodeId: _nodeId,
    errorType: _errorType,
    from: _from,
  );

  void _clearFilters() {
    setState(() {
      _bookId = null;
      _chapterId = null;
      _nodeId = null;
      _errorType = null;
      _period = _Period.all;
      _from = null;
    });
  }

  Future<void> _openFilters(
    List<BookSummary> books,
    List<ChapterSummary> chapters,
    List<KnowledgeNode> nodes,
  ) async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(
        books: books,
        chapters: chapters,
        nodes: nodes,
        bookId: _bookId,
        chapterId: _chapterId,
        nodeId: _nodeId,
        errorType: _errorType,
        period: _period,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _bookId = result.bookId;
      _chapterId = result.chapterId;
      _nodeId = result.nodeId;
      _errorType = result.errorType;
      _period = result.period;
      _from = result.period.from;
    });
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(bookSummariesProvider).value ?? const [];
    final chapters = _bookId == null
        ? const <ChapterSummary>[]
        : ref.watch(bookChaptersProvider(_bookId!)).value ?? const [];
    final nodes = _bookId == null
        ? const <KnowledgeNode>[]
        : ref.watch(bookNodesProvider(_bookId!)).value ?? const [];

    final query = _query;
    final results = query.isEmpty
        ? const AsyncValue<List<SearchHit>>.data([])
        : ref.watch(errorSearchProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('检索'),
        actions: [
          IconButton(
            tooltip: '筛选',
            onPressed: () => _openFilters(books, chapters, nodes),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('错题检索')),
                ButtonSegment(value: 1, label: Text('书籍问答')),
              ],
              selected: {_tab},
              onSelectionChanged: (selection) {
                setState(() => _tab = selection.first);
              },
            ),
          ),
          if (_tab == 0) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _keyword,
                autofocus: true,
                onChanged: _onKeywordChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: '搜索题干、答案、知识点或章节',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _keywordText.isEmpty
                      ? null
                      : IconButton(
                          tooltip: '清空关键词',
                          onPressed: () {
                            _keyword.clear();
                            setState(() => _keywordText = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                ),
              ),
            ),
            if (query.hasFilters) _activeFilters(books, chapters, nodes),
            Expanded(
              child: query.isEmpty
                  ? _hint('输入关键词，或用右上角筛选')
                  : results.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, _) => _hint('检索失败：$error'),
                      data: (hits) {
                        if (hits.isEmpty) {
                          return _hint('没有匹配的错题');
                        }
                        return _buildResults(hits);
                      },
                    ),
            ),
          ] else
            const Expanded(child: _BookQaView()),
        ],
      ),
    );
  }

  Widget _hint(String text) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _activeFilters(
    List<BookSummary> books,
    List<ChapterSummary> chapters,
    List<KnowledgeNode> nodes,
  ) {
    final labels = <String>[
      if (_bookId != null)
        books.firstWhere((b) => b.id == _bookId, orElse: () => books.first)
            .title,
      if (_chapterId != null)
        chapters
                .where((c) => c.id == _chapterId)
                .map((c) => c.title)
                .firstOrNull ??
            '本章节',
      if (_nodeId != null)
        nodes.where((n) => n.id == _nodeId).map((n) => n.title).firstOrNull ??
            '本知识点',
      if (_errorType != null) _errorType!.label,
      if (_period != _Period.all) _period.label,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final label in labels)
                  Chip(
                    label: Text(label, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          TextButton(onPressed: _clearFilters, child: const Text('清除')),
        ],
      ),
    );
  }

  Widget _buildResults(List<SearchHit> hits) {
    final groups = groupSearchHits(hits);
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          '共 ${hits.length} 条结果',
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 16,
                  color: colors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${group.bookTitle}（${group.count}）',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          for (final nodeGroup in group.nodes) ...[
            Padding(
              padding: const EdgeInsets.only(left: 22, top: 6, bottom: 4),
              child: InkWell(
                onTap: nodeGroup.node == null
                    ? null
                    : () => _openNode(nodeGroup.node!),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        nodeGroup.title,
                        style: TextStyle(fontSize: 13, color: colors.primary),
                      ),
                    ),
                    if (nodeGroup.node != null)
                      Text(
                        '${nodeGroup.hits.length} 题',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            for (final hit in nodeGroup.hits)
              _HitTile(
                hit: hit,
                onTap: () => _openError(hit),
              ),
          ],
        ],
      ],
    );
  }

  void _openNode(KnowledgeNode node) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => NodeDetailPage(node: node)),
    );
  }

  void _openError(SearchHit hit) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ErrorDetailPage(record: hit.record, node: hit.node),
      ),
    );
  }
}

class _HitTile extends StatelessWidget {
  const _HitTile({required this.hit, required this.onTap});

  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(left: 22, bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hit.record.question,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 6),
            Text(
              [
                if (hit.chapterTitle != null) hit.chapterTitle!,
                if (hit.record.errorType != null) hit.record.errorType!.label,
                _date(hit.record.occurredAt),
              ].join(' · '),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  String _date(int millis) {
    final date = DateTime.fromMillisecondsSinceEpoch(millis);
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _FilterResult {
  const _FilterResult({
    this.bookId,
    this.chapterId,
    this.nodeId,
    this.errorType,
    required this.period,
  });

  final String? bookId;
  final String? chapterId;
  final String? nodeId;
  final ErrorType? errorType;
  final _Period period;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.books,
    required this.chapters,
    required this.nodes,
    required this.bookId,
    required this.chapterId,
    required this.nodeId,
    required this.errorType,
    required this.period,
  });

  final List<BookSummary> books;
  final List<ChapterSummary> chapters;
  final List<KnowledgeNode> nodes;
  final String? bookId;
  final String? chapterId;
  final String? nodeId;
  final ErrorType? errorType;
  final _Period period;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _bookId;
  String? _chapterId;
  String? _nodeId;
  ErrorType? _errorType;
  late _Period _period;

  @override
  void initState() {
    super.initState();
    _bookId = widget.bookId;
    _chapterId = widget.chapterId;
    _nodeId = widget.nodeId;
    _errorType = widget.errorType;
    _period = widget.period;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('筛选', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _bookId,
              decoration: const InputDecoration(labelText: '书籍'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('全部')),
                for (final book in widget.books)
                  DropdownMenuItem<String?>(
                    value: book.id,
                    child: Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _bookId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _chapterId,
              decoration: const InputDecoration(labelText: '章节'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('全部')),
                for (final chapter in widget.chapters)
                  DropdownMenuItem<String?>(
                    value: chapter.id,
                    child: Text(
                      chapter.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _chapterId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _nodeId,
              decoration: const InputDecoration(labelText: '知识点'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('全部')),
                for (final node in widget.nodes)
                  DropdownMenuItem<String?>(
                    value: node.id,
                    child: Text(
                      node.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _nodeId = value),
            ),
            const SizedBox(height: 16),
            Text(
              '错误类型',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final type in ErrorType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _errorType == type,
                    onSelected: (selected) =>
                        setState(() => _errorType = selected ? type : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '时间范围',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final period in _Period.values)
                  ChoiceChip(
                    label: Text(period.label),
                    selected: _period == period,
                    onSelected: (_) => setState(() => _period = period),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(
                      _FilterResult(
                        bookId: _bookId,
                        chapterId: _chapterId,
                        nodeId: _nodeId,
                        errorType: _errorType,
                        period: _period,
                      ),
                    ),
                    child: const Text('应用'),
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

/// T20 书籍问答：选书 + 提问 → 展示回答与原文引用，失败降级关键词检索。
class _BookQaView extends ConsumerStatefulWidget {
  const _BookQaView();

  @override
  ConsumerState<_BookQaView> createState() => _BookQaViewState();
}

class _BookQaViewState extends ConsumerState<_BookQaView> {
  final _question = TextEditingController();
  String? _selectedBookId;
  bool _asking = false;
  String? _error;
  QaResult? _result;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask(List<BookSummary> books) async {
    final bookId =
        _selectedBookId ?? (books.isNotEmpty ? books.first.id : null);
    final question = _question.text.trim();
    if (bookId == null || question.isEmpty) {
      setState(() => _error = '请选择书籍并输入问题');
      return;
    }
    setState(() {
      _asking = true;
      _error = null;
    });
    try {
      final result = await ref.read(askBookProvider)(bookId, question);
      if (!mounted) {
        return;
      }
      setState(() => _result = result);
    } on Object {
      if (mounted) {
        setState(() => _error = '提问失败，请稍后重试');
      }
    } finally {
      if (mounted) {
        setState(() => _asking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(bookSummariesProvider).value ?? const [];
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('书籍问答', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '依据教材原文回答，附出处引用；超出范围会提示。',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (books.isEmpty)
            const Text('请先导入书籍后再提问。')
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _selectedBookId ?? books.first.id,
              decoration: const InputDecoration(labelText: '选择书籍'),
              items: [
                for (final book in books)
                  DropdownMenuItem<String>(
                    value: book.id,
                    child: Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _selectedBookId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _question,
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _ask(books),
              decoration: const InputDecoration(
                labelText: '输入你的问题',
                hintText: '例如：光合作用的总反应式是什么？',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _asking ? null : () => _ask(books),
                child: _asking
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('提问'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(child: _buildResult()),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final colors = Theme.of(context).colorScheme;
    if (_asking) {
      return _hint('正在检索原文并回答…');
    }
    if (_error != null) {
      return Text(_error!, style: TextStyle(color: colors.error));
    }
    final result = _result;
    if (result == null) {
      return _hint('提出问题后，将展示回答与原文引用。');
    }
    return switch (result) {
      QaAiAnswer(:final answer) => _buildAiAnswer(answer),
      QaKeywordFallback(:final hits) => _buildFallback(hits),
    };
  }

  Widget _buildAiAnswer(QaAnswer answer) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            answer.answer,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
        ),
        if (answer.inScope && answer.citations.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '出处引用',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (final citation in answer.citations)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: colors.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    citation.chapter,
                    style: TextStyle(fontSize: 11, color: colors.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    citation.sentence,
                    style: const TextStyle(fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
        ],
        if (!answer.inScope)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              '该问题超出本书内容范围。',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
      ],
    );
  }

  Widget _buildFallback(List<KeywordHit> hits) {
    final colors = Theme.of(context).colorScheme;
    if (hits.isEmpty) {
      return _hint('未找到相关原文片段。');
    }
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'AI 暂不可用，已退化为关键词检索：',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        for (final hit in hits)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hit.chapterTitle,
                  style: TextStyle(fontSize: 11, color: colors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  hit.paragraph,
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _hint(String text) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
