import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/draft.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_entry_page.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeErrorRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) => Stream.value(const []);

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}
  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async => const [];
  final List<ErrorRecordDraft> drafts = [];

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async {
    drafts.add(draft);
    return ErrorRecord(
      id: 'e-1',
      bookId: draft.bookId,
      question: draft.question,
      userAnswer: draft.userAnswer,
      correctAnswer: draft.correctAnswer,
      inputMethod: draft.inputMethod,
      occurredAt: 1,
      nodeId: draft.nodeId,
      errorType: draft.errorType,
    );
  }
}

class _FakeNodeRepository implements NodeRepository {
  @override
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  }) async {}
  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) => Stream.value(const [
    KnowledgeNode(
      id: 'n-1',
      bookId: 'book-1',
      chapterId: 'ch-1',
      level: 3,
      title: '共犯成立条件',
      anchorPath: '第一章',
      origin: KnowledgeOrigin.extract,
    ),
  ]);

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(const []);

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

class _FakeDraftRepository implements DraftRepository {
  _FakeDraftRepository([this._draft]);

  Draft? _draft;
  bool cleared = false;

  @override
  Future<Draft?> loadLatest() async => _draft;

  @override
  Future<void> save(Draft draft) async {
    _draft = draft;
  }

  @override
  Future<void> clear() async {
    cleared = true;
    _draft = null;
  }
}

void main() {
  Future<void> pumpForm(
    WidgetTester tester,
    _FakeErrorRepository repository, {
    String? bookId = 'book-1',
    String? initialQuestion,
    _FakeDraftRepository? draftRepo,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          errorRecordRepositoryProvider.overrideWithValue(repository),
          draftRepositoryProvider.overrideWithValue(
            draftRepo ?? _FakeDraftRepository(),
          ),
          nodeRepositoryProvider.overrideWithValue(_FakeNodeRepository()),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'book-1',
                title: '刑法学',
                format: BookFormat.txt,
                parseStatus: BookParseStatus.ready,
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ErrorEntryPage(
                          bookId: bookId,
                          initialQuestion: initialQuestion,
                        ),
                      ),
                    );
                  },
                  child: const Text('来源页'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('来源页'));
    await tester.pumpAndSettle();
  }

  testWidgets('三个必填字段为空时逐项提示且不保存', (tester) async {
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository);

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('请填写题干'), findsOneWidget);
    expect(find.text('请填写我的答案'), findsOneWidget);
    expect(find.text('请填写正确答案'), findsOneWidget);
    expect(repository.drafts, isEmpty);
  });

  testWidgets('填写三个字段后保存成功并返回来源页', (tester) async {
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '关于共犯的说法，正确的是');
    await tester.enterText(fields.at(1), '选项 A');
    await tester.enterText(fields.at(2), '选项 B');

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(repository.drafts, hasLength(1));
    final draft = repository.drafts.single;
    expect(draft.bookId, 'book-1');
    expect(draft.question, '关于共犯的说法，正确的是');
    expect(draft.userAnswer, '选项 A');
    expect(draft.correctAnswer, '选项 B');
    expect(draft.nodeId, isNull); // 未选知识点进入待归类

    // 保存成功回来源页。
    expect(find.text('来源页'), findsOneWidget);
    expect(find.byType(ErrorEntryPage), findsNothing);
  });

  testWidgets('识别文本预填题干，光标位于末尾', (tester) async {
    final repository = _FakeErrorRepository();
    await pumpForm(
      tester,
      repository,
      initialQuestion: '第一行题干\n第二行',
    );

    final question = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(question.controller!.text, '第一行题干\n第二行');
    expect(question.controller!.selection.baseOffset, '第一行题干\n第二行'.length);
  });

  testWidgets('可展开更多信息并选择知识点', (tester) async {
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('更多信息（可选）'));
    await tester.pumpAndSettle();

    expect(find.text('知识点'), findsOneWidget);
    expect(find.text('概念混淆'), findsOneWidget);

    await tester.tap(find.text('不指定（进入待归类）'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('共犯成立条件'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '题干');
    await tester.enterText(fields.at(1), '我的答案');
    await tester.enterText(fields.at(2), '正确答案');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(repository.drafts.single.nodeId, 'n-1');
  });

  testWidgets('打开页面时恢复上次未保存的草稿', (tester) async {
    final draftRepo = _FakeDraftRepository(
      const Draft(
        id: 'd-1',
        question: '恢复的题干',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        errorType: ErrorType.conceptConfusion,
        bookId: 'book-1',
        nodeId: 'n-1',
        updatedAt: 1,
      ),
    );
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository, draftRepo: draftRepo);
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      '恢复的题干',
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      '我的答案',
    );
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller!.text,
      '正确答案',
    );
    // 恢复不会主动清空草稿。
    expect(draftRepo.cleared, isFalse);
  });

  testWidgets('输入内容后防抖自动保存草稿', (tester) async {
    final draftRepo = _FakeDraftRepository();
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository, draftRepo: draftRepo);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '写到一半的题干');

    // 越过 500ms 防抖窗口，草稿应被写入。
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(draftRepo._draft?.question, '写到一半的题干');
  });

  testWidgets('保存成功后清空草稿', (tester) async {
    final draftRepo = _FakeDraftRepository();
    final repository = _FakeErrorRepository();
    await pumpForm(tester, repository, draftRepo: draftRepo);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '题干');
    await tester.enterText(fields.at(1), '我的答案');
    await tester.enterText(fields.at(2), '正确答案');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(repository.drafts, hasLength(1));
    expect(draftRepo.cleared, isTrue);
    expect(draftRepo._draft, isNull);
  });
}
