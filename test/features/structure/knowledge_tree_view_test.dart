import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/core/theme/app_theme.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';

import '../../support/noop_error_repository.dart';

import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/error_ring.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/chapter_list_page.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/knowledge_tree_view.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/node_detail_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _FakeErrorRecordRepository
    with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) =>
      Stream.value(const []);

  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async =>
      const [];

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async =>
      throw UnimplementedError();
}

class _FakeErrorRingRepository implements ErrorRingRepository {
  _FakeErrorRingRepository(this.rings);

  final List<NodeErrorRing> rings;

  @override
  Stream<List<NodeErrorRing>> watchByBook(String bookId) => Stream.value(rings);
}

class _FakeChapterRepository implements ChapterRepository {
  _FakeChapterRepository(this.chapters);

  final List<ChapterSummary> chapters;

  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(null);

  @override
  Future<void> replaceForBook(String bookId, List<ChapterNode> nodes) async {}

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) =>
      Stream.value(chapters);
}

class _FakeNodeRepository implements NodeRepository {
  @override
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  }) async {}
  _FakeNodeRepository(this.nodes);

  final List<KnowledgeNode> nodes;

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(nodes.where((node) => node.chapterId == chapterId).toList());

  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) => Stream.value(nodes);

  @override
  Future<void> softDeleteNode(String id) async {}

  @override
  Future<void> restoreNode(String id) async {}

  @override
  Future<KnowledgeNode> addManual({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required String title,
    String? summary,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  }) async {}
}

void main() {
  final colors = AppTheme.light().colorScheme;

  group('branchThickness 粗细随错误密度变化', () {
    test('无错题时最细，随错题数增加而变粗并封顶', () {
      expect(branchThickness(0), 1.5);
      expect(branchThickness(-3), 1.5);
      expect(branchThickness(1), greaterThan(1.5));
      expect(branchThickness(9), greaterThan(branchThickness(1)));
      expect(branchThickness(100), 10.0); // 封顶
    });
  });

  group('masteryColor 颜色随掌握度变化', () {
    test('四种掌握度映射到四种不同颜色', () {
      final mapped = [
        masteryColor(KnowledgeMastery.unlearned, colors),
        masteryColor(KnowledgeMastery.learning, colors),
        masteryColor(KnowledgeMastery.fragile, colors),
        masteryColor(KnowledgeMastery.mastered, colors),
      ];
      expect(mapped.toSet().length, 4);
      expect(masteryColor(KnowledgeMastery.fragile, colors), colors.error);
      expect(masteryColor(KnowledgeMastery.mastered, colors), colors.primary);
    });
  });

  const oneChapter = ChapterSummary(
    id: 'ch-1',
    title: '第一章 总则',
    level: 1,
    ordinal: 1,
    path: '第一章 总则',
  );

  const treeNodes = [
    KnowledgeNode(
      id: 'n-calm',
      bookId: 'book-1',
      chapterId: 'ch-1',
      level: 3,
      title: '未学知识点',
      anchorPath: '第一章 总则',
      origin: KnowledgeOrigin.extract,
      errorCount: 0,
    ),
    KnowledgeNode(
      id: 'n-fragile',
      bookId: 'book-1',
      chapterId: 'ch-1',
      level: 3,
      title: '易错知识点',
      anchorPath: '第一章 总则',
      origin: KnowledgeOrigin.extract,
      mastery: KnowledgeMastery.fragile,
      errorCount: 9,
    ),
  ];

  testWidgets('树视图节点颜色=掌握度、粗细=错误密度', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: KnowledgeTreeView(
            chapters: const [oneChapter],
            nodes: treeNodes,
            errorRings: const {
              'n-fragile': NodeErrorRing(
                nodeId: 'n-fragile',
                days: [
                  ErrorRingDay(day: '2026-12-01', count: 4),
                  ErrorRingDay(day: '2026-12-02', count: 5),
                ],
              ),
            },
            onFocusChapter: (_) {},
            onTapNode: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bars = tester.widgetList<BranchBar>(find.byType(BranchBar)).toList();
    // 未学节点：灰色、最细。
    final calm = bars.singleWhere((bar) => bar.color == colors.outline);
    expect(calm.thickness, branchThickness(0));
    // 易错节点：红色、明显更粗（9 题）。
    final fragile = bars.singleWhere((bar) => bar.color == colors.error);
    expect(fragile.thickness, branchThickness(9));
    expect(fragile.thickness, greaterThan(calm.thickness));
    // 年轮分层按日期升序，色带宽度比例即每日错题数。
    expect(fragile.dayCounts, [4, 5]);
  });

  testWidgets('枝干粗细与徽标取自年轮聚合而非节点缓存', (tester) async {
    const staleNode = KnowledgeNode(
      id: 'n-stale',
      bookId: 'book-1',
      chapterId: 'ch-1',
      level: 3,
      title: '缓存不一致节点',
      anchorPath: '第一章 总则',
      origin: KnowledgeOrigin.extract,
      mastery: KnowledgeMastery.fragile,
      errorCount: 99,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: KnowledgeTreeView(
            chapters: const [oneChapter],
            nodes: const [staleNode],
            // 实际只有 2 条错题，节点缓存 99 不参与渲染。
            errorRings: const {
              'n-stale': NodeErrorRing(
                nodeId: 'n-stale',
                days: [ErrorRingDay(day: '2026-12-01', count: 2)],
              ),
            },
            onFocusChapter: (_) {},
            onTapNode: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fragile = tester
        .widgetList<BranchBar>(find.byType(BranchBar))
        .singleWhere((bar) => bar.color == colors.error);
    expect(fragile.thickness, branchThickness(2));
    expect(fragile.dayCounts, [2]);
    expect(find.text('99 题'), findsNothing);
  });

  Future<void> pumpRouter(
    WidgetTester tester, {
    required List<ChapterSummary> chapters,
    required List<KnowledgeNode> nodes,
  }) async {
    final router = GoRouter(
      initialLocation: '/library/books/book-1',
      routes: [
        GoRoute(
          path: '/library/books/:bookId',
          builder: (context, state) =>
              ChapterListPage(bookId: state.pathParameters['bookId']!),
        ),
        GoRoute(
          path: '/library/books/:bookId/nodes/:nodeId',
          builder: (context, state) =>
              NodeDetailPage(node: state.extra! as KnowledgeNode),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chapterRepositoryProvider.overrideWithValue(
            _FakeChapterRepository(chapters),
          ),
          nodeRepositoryProvider.overrideWithValue(_FakeNodeRepository(nodes)),
          errorRingRepositoryProvider.overrideWithValue(
            _FakeErrorRingRepository([
              for (final node in nodes)
                if (node.errorCount > 0)
                  NodeErrorRing(
                    nodeId: node.id,
                    days: [
                      ErrorRingDay(day: '2026-12-01', count: node.errorCount),
                    ],
                  ),
            ]),
          ),
          errorRecordRepositoryProvider.overrideWithValue(
            _FakeErrorRecordRepository(),
          ),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'book-1',
                title: '刑法学',
                format: BookFormat.epub,
                parseStatus: BookParseStatus.ready,
              ),
            ]),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('点击树视图知识点进入 P05 节点详情', (tester) async {
    await pumpRouter(tester, chapters: const [oneChapter], nodes: treeNodes);

    await tester.tap(find.byTooltip('切换为树视图'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('易错知识点'));
    // P05 的错题列表加载中有无限动画，不能用 pumpAndSettle。
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // 进入 P05：标题、掌握度、错题数量与原文锚点可见。
    expect(find.byType(NodeDetailPage), findsOneWidget);
    expect(find.text('易错知识点'), findsOneWidget);
    expect(find.text('易错'), findsOneWidget);
    expect(find.text('9 题'), findsOneWidget);
    expect(find.text('第一章 总则'), findsOneWidget);
  });

  testWidgets('列表与树切换保持滚动位置', (tester) async {
    final manyChapters = [
      for (var i = 1; i <= 30; i++)
        ChapterSummary(
          id: 'ch-$i',
          title: '第 $i 章',
          level: 1,
          ordinal: i,
          path: '第 $i 章',
        ),
    ];
    await pumpRouter(tester, chapters: manyChapters, nodes: const []);

    double offset() =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    // 在章节列表向下滚动。
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    final before = offset();
    expect(before, greaterThan(0));

    // 切到树视图再切回，章节列表位置应保持，不回到顶部。
    await tester.tap(find.byTooltip('切换为树视图'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('切换为章节列表'));
    await tester.pumpAndSettle();

    expect(offset(), moreOrLessEquals(before));
  });
}
