import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/reading_page.dart';

const _paragraphs = [
  '第一段与合同无关的介绍性文字。',
  '因欺诈、胁迫订立的合同，受损害方有权请求撤销。',
  '第三段继续讨论撤销权的行使期间。',
];

class _FakeChapterRepository implements ChapterRepository {
  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(
    ChapterSummary(
      id: chapterId,
      title: '第一节 可撤销合同',
      level: 3,
      ordinal: 1,
      path: '第一章/第一节',
      startPage: 42,
      paragraphs: _paragraphs,
    ),
  );

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) =>
      Stream.value(const []);

  @override
  Future<void> replaceForBook(String bookId, List<ChapterNode> chapters) async {}
}

class _FakeNodeRepository implements NodeRepository {
  final List<({String id, String anchorText})> anchors = [];

  @override
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  }) async {
    anchors.add((id: id, anchorText: anchorText));
  }

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(_nodes);

  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) =>
      Stream.value(_nodes);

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
  }) async => throw UnimplementedError();

  @override
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  }) async {}
}

KnowledgeNode _node({String? anchorText}) {
  return KnowledgeNode(
    id: 'node-1',
    bookId: 'book-1',
    chapterId: 'chapter-1',
    level: 1,
    title: '可撤销合同',
    anchorPath: '第一章/第一节',
    anchorText: anchorText,
    origin: KnowledgeOrigin.extract,
    errorCount: 1,
  );
}

class _FakeErrorRecordRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) => Stream.value(const []);

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}
  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async => [
    const ErrorRecord(
      id: 'error-1',
      bookId: 'book-1',
      question: '因欺诈订立的合同效力如何？',
      userAnswer: '有效',
      correctAnswer: '可撤销',
      inputMethod: ErrorInputMethod.manual,
      occurredAt: 1,
      nodeId: 'node-1',
      errorType: ErrorType.conceptConfusion,
    ),
  ];

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async =>
      throw UnimplementedError();
}

List<KnowledgeNode> _nodes = [_node(anchorText: '因欺诈、胁迫订立的合同，受损害方有权请求撤销。')];

Future<void> _pump(
  WidgetTester tester, {
  String? anchorText = '因欺诈、胁迫订立的合同，受损害方有权请求撤销。',
  _FakeNodeRepository? nodes,
}) async {
  _nodes = [_node(anchorText: anchorText)];
  final nodeRepository = nodes ?? _FakeNodeRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chapterRepositoryProvider.overrideWithValue(_FakeChapterRepository()),
        nodeRepositoryProvider.overrideWithValue(nodeRepository),
        errorRecordRepositoryProvider.overrideWithValue(
          _FakeErrorRecordRepository(),
        ),
      ],
      child: MaterialApp(
        home: ReadingPage(
          target: ReadingTarget(
            bookId: 'book-1',
            chapterId: 'chapter-1',
            node: _node(anchorText: anchorText),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Color? _paragraphColor(WidgetTester tester, int index) {
  final container = tester.widget<Container>(
    find.byKey(ValueKey('paragraph-$index')),
  );
  return (container.decoration as BoxDecoration?)?.color;
}

Color? _primaryContainer(WidgetTester tester) {
  final context = tester.element(find.byType(ReadingPage));
  return Theme.of(context).colorScheme.primaryContainer;
}

void main() {
  testWidgets('命中锚点时高亮对应段落', (tester) async {
    await _pump(tester);

    expect(find.text(_paragraphs[1]), findsOneWidget);
    expect(_paragraphColor(tester, 1), _primaryContainer(tester));
    expect(_paragraphColor(tester, 0), Colors.transparent);
    // 命中时不应出现重新锚定提示。
    expect(find.textContaining('未能在本章找到原段落'), findsNothing);
  });

  testWidgets('锚点失配时退回章首并提示重新锚定', (tester) async {
    await _pump(tester, anchorText: '这本书换版后已经删掉的旧段落');

    expect(find.textContaining('未能在本章找到原段落'), findsOneWidget);
    expect(find.text(_paragraphs[0]), findsOneWidget);
  });

  testWidgets('长按段落显示所属节点与其下错题', (tester) async {
    await _pump(tester);

    await tester.longPress(find.text(_paragraphs[1]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('本段知识点'), findsOneWidget);
    expect(find.text('可撤销合同'), findsOneWidget);
    expect(find.text('因欺诈订立的合同效力如何？'), findsOneWidget);
    expect(find.text('我的答案：有效'), findsOneWidget);
  });

  testWidgets('手动指认新段落会更新节点锚点', (tester) async {
    final repository = _FakeNodeRepository();
    await _pump(tester, anchorText: '已被删除的旧段落', nodes: repository);

    await tester.longPress(find.text(_paragraphs[2]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('设为该知识点的原文锚点'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.anchors, hasLength(1));
    expect(repository.anchors.single.id, 'node-1');
    expect(repository.anchors.single.anchorText, _paragraphs[2]);
    expect(find.text('已更新原文锚点'), findsOneWidget);
    expect(_paragraphColor(tester, 2), _primaryContainer(tester));
  });
}
