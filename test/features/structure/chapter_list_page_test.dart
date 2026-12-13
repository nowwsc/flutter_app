import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/error_ring.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/chapter_list_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeErrorRingRepository implements ErrorRingRepository {
  _FakeErrorRingRepository(this.rings);

  final List<NodeErrorRing> rings;

  @override
  Stream<List<NodeErrorRing>> watchByBook(String bookId) => Stream.value(rings);
}

class _FakeChapterRepository implements ChapterRepository {
  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(null);
  _FakeChapterRepository(this.chapters);

  final List<ChapterSummary> chapters;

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
  const chapters = [
    ChapterSummary(
      id: 'ch-1',
      title: '第一章 总则',
      level: 1,
      ordinal: 1,
      path: '第一章 总则',
    ),
    ChapterSummary(
      id: 'ch-2',
      title: '第一节 范围',
      level: 2,
      ordinal: 2,
      path: '第一章 总则/第一节 范围',
      parentId: 'ch-1',
      errorCount: 2,
    ),
    ChapterSummary(
      id: 'ch-3',
      title: '第二节 效力',
      level: 2,
      ordinal: 3,
      path: '第一章 总则/第二节 效力',
      parentId: 'ch-1',
      errorCount: 1,
    ),
    ChapterSummary(
      id: 'ch-4',
      title: '第二章 分则',
      level: 1,
      ordinal: 4,
      path: '第二章 分则',
    ),
  ];

  const nodes = [
    KnowledgeNode(
      id: 'n-1',
      bookId: 'book-1',
      chapterId: 'ch-2',
      level: 3,
      title: '适用范围',
      anchorPath: '第一章 总则/第一节 范围',
      origin: KnowledgeOrigin.extract,
      mastery: KnowledgeMastery.learning,
      errorCount: 2,
    ),
    KnowledgeNode(
      id: 'n-2',
      bookId: 'book-1',
      chapterId: 'ch-3',
      level: 3,
      title: '法律效力',
      anchorPath: '第一章 总则/第二节 效力',
      origin: KnowledgeOrigin.extract,
      mastery: KnowledgeMastery.fragile,
      errorCount: 5,
    ),
  ];

  Future<void> pumpPage(WidgetTester tester) async {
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
        child: const MaterialApp(home: ChapterListPage(bookId: 'book-1')),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('章节视图默认展开一级、折叠二级以下', (tester) async {
    await pumpPage(tester);

    expect(find.text('第一章 总则'), findsOneWidget);
    expect(find.text('第一节 范围'), findsOneWidget);
    expect(find.text('第二节 效力'), findsOneWidget);
    expect(find.text('第二章 分则'), findsOneWidget);
    expect(find.text('3 题'), findsOneWidget);
  });

  testWidgets('点击一级章节可以折叠与展开', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('第一章 总则'));
    await tester.pumpAndSettle();
    expect(find.text('第一节 范围'), findsNothing);
    expect(find.text('第二章 分则'), findsOneWidget);

    await tester.tap(find.text('第一章 总则'));
    await tester.pumpAndSettle();
    expect(find.text('第一节 范围'), findsOneWidget);
  });

  testWidgets('切换到树视图后展示知识点及其掌握度', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byTooltip('切换为树视图'));
    await tester.pumpAndSettle();

    // 章节作为枝干仍在，且默认全部展开以露出知识点。
    expect(find.text('第一章 总则'), findsOneWidget);
    expect(find.text('适用范围'), findsOneWidget);
    expect(find.text('法律效力'), findsOneWidget);
    expect(find.text('学习中'), findsOneWidget);
    expect(find.text('易错'), findsOneWidget);
  });

  testWidgets('从树视图可切回章节列表', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byTooltip('切换为树视图'));
    await tester.pumpAndSettle();
    expect(find.text('适用范围'), findsOneWidget);

    await tester.tap(find.byTooltip('切换为章节列表'));
    await tester.pumpAndSettle();
    expect(find.text('第一章 总则'), findsOneWidget);
    expect(find.text('适用范围'), findsNothing);
  });
}
