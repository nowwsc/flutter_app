import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/chapter_list_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const node = KnowledgeNode(
    id: 'node-1',
    bookId: 'book-1',
    chapterId: 'ch-1',
    level: 1,
    title: '可删除的知识点',
    anchorPath: '第一章 总则',
    origin: KnowledgeOrigin.extract,
  );

  Future<void> pumpPage(WidgetTester tester, _FakeNodeRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chapterRepositoryProvider.overrideWithValue(
            const _FakeChapterRepository([
              ChapterSummary(
                id: 'ch-1',
                title: '第一章 总则',
                level: 1,
                ordinal: 1,
                path: '第一章 总则',
              ),
            ]),
          ),
          nodeRepositoryProvider.overrideWithValue(repo),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'book-1',
                title: '测试教材',
                format: BookFormat.txt,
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

  Future<void> openNodesSheet(WidgetTester tester) async {
    await tester.tap(find.byTooltip('章节操作'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('查看知识点'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('删除后三秒内不落库，撤销后不会提交', (tester) async {
    final repo = _FakeNodeRepository([node]);
    await pumpPage(tester, repo);
    await openNodesSheet(tester);

    expect(find.text('可删除的知识点'), findsOneWidget);

    await tester.tap(find.byTooltip('删除知识点'));
    // 底部表关闭，页面级撤销条出现。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('已删除'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, '撤销'), findsOneWidget);
    expect(repo.softDeleted, isEmpty); // 撤销期内未落库

    await tester.tap(find.widgetWithText(SnackBarAction, '撤销'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 推进超过撤销窗口，确认撤销已取消计时器，仍未提交。
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.softDeleted, isEmpty);
  });

  testWidgets('超过撤销期后提交软删除', (tester) async {
    final repo = _FakeNodeRepository([node]);
    await pumpPage(tester, repo);
    await openNodesSheet(tester);

    await tester.tap(find.byTooltip('删除知识点'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.softDeleted, isEmpty);

    // 推进超过 3 秒撤销窗口，触发提交。
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.softDeleted, ['node-1']);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));
  });
}

class _FakeChapterRepository implements ChapterRepository {
  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(null);
  const _FakeChapterRepository(this.chapters);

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
  final List<String> softDeleted = [];
  final List<String> restored = [];

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(nodes);

  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) => Stream.value(nodes);

  @override
  Future<void> softDeleteNode(String id) async {
    softDeleted.add(id);
  }

  @override
  Future<void> restoreNode(String id) async {
    restored.add(id);
  }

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
