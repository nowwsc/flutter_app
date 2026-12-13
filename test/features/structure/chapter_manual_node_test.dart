import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/chapter_list_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('抽取失败章节可通过章节菜单手动添加知识点', (tester) async {
    final nodeRepository = _FakeNodeRepository();
    final chapterRepository = _FakeChapterRepository(const [
      ChapterSummary(
        id: 'ch-1',
        title: '第一章 总则',
        level: 1,
        ordinal: 1,
        path: '第一章 总则',
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chapterRepositoryProvider.overrideWithValue(chapterRepository),
          nodeRepositoryProvider.overrideWithValue(nodeRepository),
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

    expect(find.text('第一章 总则'), findsOneWidget);

    await tester.tap(find.byTooltip('章节操作'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('手动添加知识点'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextFormField).first, '手动知识点');
    await tester.pump();

    await tester.tap(find.text('添加'));
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('已添加知识点'), findsOneWidget);
    expect(nodeRepository.added, isNotNull);
    expect(nodeRepository.added!.title, '手动知识点');
    expect(nodeRepository.added!.chapterId, 'ch-1');
    expect(nodeRepository.added!.origin, KnowledgeOrigin.userKept);

    // 等 SnackBar 计时器结束，避免测试结束时仍有挂起的 Timer。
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
  KnowledgeNode? added;
  final List<String> softDeleted = [];
  final List<String> restored = [];

  @override
  Future<KnowledgeNode> addManual({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required String title,
    String? summary,
  }) async {
    final node = KnowledgeNode(
      id: 'node-manual',
      bookId: bookId,
      chapterId: chapterId,
      level: 3,
      title: title,
      summary: summary,
      anchorPath: anchorPath,
      origin: KnowledgeOrigin.userKept,
    );
    added = node;
    return node;
  }

  @override
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  }) async {}

  @override
  Future<void> softDeleteNode(String id) async {
    softDeleted.add(id);
  }

  @override
  Future<void> restoreNode(String id) async {
    restored.add(id);
  }

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(const []);

  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) =>
      Stream.value(const []);
}
