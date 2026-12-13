import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_detail_page.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/features/structure/presentation/node_detail_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeErrorRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  _FakeErrorRepository(this.errors);

  final List<ErrorRecord> errors;
  final List<String> deleted = [];
  final List<({String id, ErrorRecordDraft draft})> updates = [];

  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) => Stream.value(errors);

  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async => errors;

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {
    updates.add((id: id, draft: draft));
  }

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
  }

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async =>
      throw UnimplementedError();
}

const _node = KnowledgeNode(
  id: 'node-1',
  bookId: 'book-1',
  chapterId: 'chapter-1',
  level: 1,
  title: '可撤销合同',
  anchorPath: '第一章/第一节',
  anchorText: '因欺诈、胁迫订立的合同，受损害方有权请求撤销。',
  origin: KnowledgeOrigin.extract,
  errorCount: 2,
);

const _record = ErrorRecord(
  id: 'error-1',
  bookId: 'book-1',
  question: '因欺诈订立的合同效力如何？',
  userAnswer: '有效',
  correctAnswer: '可撤销',
  inputMethod: ErrorInputMethod.manual,
  occurredAt: 1735689600000,
  nodeId: 'node-1',
  errorType: ErrorType.conceptConfusion,
);

Future<_FakeErrorRepository> _pumpNodeDetail(
  WidgetTester tester, {
  List<ErrorRecord> errors = const [_record],
}) async {
  final repository = _FakeErrorRepository(errors);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        errorRecordRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: NodeDetailPage(node: _node)),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return repository;
}

void main() {
  testWidgets('节点详情展示错题列表并可进入详情', (tester) async {
    await _pumpNodeDetail(tester);

    expect(find.text('因欺诈订立的合同效力如何？'), findsOneWidget);
    expect(find.text('我的答案：有效'), findsOneWidget);
    expect(find.text('概念混淆'), findsOneWidget);

    await tester.tap(find.text('因欺诈订立的合同效力如何？'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ErrorDetailPage), findsOneWidget);
    expect(find.text('错题详情'), findsOneWidget);
  });

  testWidgets('在详情页删除后回到列表并给出撤销条，期间不落库', (tester) async {
    final repository = await _pumpNodeDetail(tester);

    await tester.tap(find.text('因欺诈订立的合同效力如何？'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byTooltip('删除错题'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 回到列表，条目先隐藏，撤销条可见。
    expect(find.byType(NodeDetailPage), findsOneWidget);
    expect(find.text('因欺诈订立的合同效力如何？'), findsNothing);
    expect(find.widgetWithText(SnackBarAction, '撤销'), findsOneWidget);
    expect(repository.deleted, isEmpty);

    // 撤销后可恢复。
    await tester.tap(find.widgetWithText(SnackBarAction, '撤销'));
    await tester.pump();
    expect(find.text('因欺诈订立的合同效力如何？'), findsOneWidget);
    expect(repository.deleted, isEmpty);
  });

  testWidgets('超过撤销期才真正删除', (tester) async {
    final repository = await _pumpNodeDetail(tester);

    await tester.tap(find.text('因欺诈订立的合同效力如何？'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('删除错题'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repository.deleted, isEmpty);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.deleted, ['error-1']);
    expect(find.text('因欺诈订立的合同效力如何？'), findsNothing);
  });

  group('错题详情编辑', () {
    Future<_FakeErrorRepository> pumpDetail(WidgetTester tester) async {
      final repository = _FakeErrorRepository(const [_record]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errorRecordRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: ErrorDetailPage(record: _record, node: _node),
          ),
        ),
      );
      await tester.pump();
      return repository;
    }

    testWidgets('编辑后保存并展示新内容', (tester) async {
      final repository = await pumpDetail(tester);

      await tester.tap(find.byTooltip('编辑'));
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '改过的题干');
      await tester.tap(find.text('保存修改'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(repository.updates, hasLength(1));
      expect(repository.updates.single.id, 'error-1');
      expect(repository.updates.single.draft.question, '改过的题干');

      final question = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(question.controller!.text, '改过的题干');
      // 保存后退出编辑态。
      expect(find.text('保存修改'), findsNothing);
    });

    testWidgets('清空题干时提示必填且不提交', (tester) async {
      final repository = await pumpDetail(tester);

      await tester.tap(find.byTooltip('编辑'));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.tap(find.text('保存修改'));
      await tester.pump();

      expect(find.text('请填写题干'), findsOneWidget);
      expect(repository.updates, isEmpty);
    });

    testWidgets('删除操作把意图返回给列表页', (tester) async {
      final repository = _FakeErrorRepository(const [_record]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errorRecordRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ErrorDetailPage(
                          record: _record,
                          node: _node,
                        ),
                      ),
                    ),
                    child: const Text('打开详情'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开详情'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorDetailPage), findsOneWidget);

      await tester.tap(find.byTooltip('删除错题'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorDetailPage), findsNothing);
      expect(find.text('打开详情'), findsOneWidget);
    });
  });
}
