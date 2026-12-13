import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_detail_page.dart';
import 'package:cuoti_wisdom_tree/features/diagnosis/domain/diagnose_error_use_case.dart';
import 'package:cuoti_wisdom_tree/features/diagnosis/domain/error_diagnosis.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/generate_variant_use_case.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/variant_question.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/variant_repository.dart';
import 'package:cuoti_wisdom_tree/features/review/presentation/review_card_page.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/ai_test_fakes.dart';
import '../../support/noop_error_repository.dart';
import '../../support/noop_prompt_library.dart';

class _FakePrompts with NoopPromptLibrary implements PromptLibrary {}

class _FakeDiagnoseUseCase extends DiagnoseErrorUseCase {
  _FakeDiagnoseUseCase(this.result)
      : super(
          settings: FakeAiSettingsStore(),
          keys: FakeAiKeyStore(),
          prompts: _FakePrompts(),
          ai: FakeAiClient(),
          chapters: FakeChapterRepository(),
        );

  final DiagnosisResult result;
  int calls = 0;

  @override
  Future<DiagnosisResult> call(ErrorRecord record, {KnowledgeNode? node}) async {
    calls++;
    return result;
  }
}

class _NoopVariantRepository implements VariantRepository {
  @override
  Future<GeneratedVariant> create({
    required String nodeId,
    String? sourceErrorId,
    required String question,
    required String answer,
    String? explanation,
    int? anchorPage,
  }) async => throw UnimplementedError();

  @override
  Future<GeneratedVariant?> latestForError(String errorId) async => null;
}

class _FakeGenerateVariant extends GenerateVariantUseCase {
  _FakeGenerateVariant({this.variant, this.error})
    : super(
        settings: FakeAiSettingsStore(),
        keys: FakeAiKeyStore(),
        prompts: _FakePrompts(),
        ai: FakeAiClient(),
        chapters: FakeChapterRepository(),
        variants: _NoopVariantRepository(),
      );

  final GeneratedVariant? variant;
  final Object? error;
  final List<({ErrorRecord record, KnowledgeNode? node})> calls = [];

  @override
  Future<GeneratedVariant> call(ErrorRecord record, {KnowledgeNode? node}) async {
    calls.add((record: record, node: node));
    if (error != null) {
      throw error!;
    }
    return variant!;
  }
}

class _FakeReviewLogRepository implements ReviewLogRepository {
  final List<({String? nodeId, String? errorId, ReviewResult result})> records =
      [];

  @override
  Future<void> record({
    String? nodeId,
    String? errorId,
    required ReviewResult result,
  }) async {
    records.add((nodeId: nodeId, errorId: errorId, result: result));
  }
}

class _FakeErrorRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  final List<Map<String, Object?>> diagnosisSaves = [];
  final List<({String id, bool doubt})> doubtCalls = [];

  @override
  Future<void> saveDiagnosis(
    String id, {
    required ErrorType? errorType,
    required String? diagnosis,
    required String? advice,
    required String? anchorQuote,
    required double? confidence,
  }) async {
    diagnosisSaves.add({
      'id': id,
      'errorType': errorType,
      'diagnosis': diagnosis,
      'advice': advice,
      'anchorQuote': anchorQuote,
      'confidence': confidence,
    });
  }

  @override
  Future<void> setDiagnosisDoubt(String id, bool doubt) async {
    doubtCalls.add((id: id, doubt: doubt));
  }

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}

  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async =>
      const [];

  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) =>
      Stream.value(const []);
}

ErrorRecord _diagnosedRecord() => ErrorRecord(
  id: 'e1',
  bookId: 'b1',
  question: '1 + 1 = ?',
  userAnswer: '3',
  correctAnswer: '2',
  inputMethod: ErrorInputMethod.manual,
  occurredAt: 1,
  errorType: ErrorType.calculation,
  aiDiagnosis: '把加法误按乘法计算',
  aiAdvice: '核对运算符号后再算一遍',
  aiAnchorQuote: '加法是基本四则运算之一',
  aiConfidence: 0.8,
);

Future<(_FakeErrorRepository, _FakeDiagnoseUseCase)> _pumpDetail(
  WidgetTester tester,
  ErrorRecord record, {
  DiagnosisResult? diagnosis,
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final repository = _FakeErrorRepository();
  final useCase = _FakeDiagnoseUseCase(
    diagnosis ??
        const DiagnosisResult(
          errorType: ErrorType.calculation,
          diagnosis: '符号看错',
          advice: '圈出运算符',
          anchorQuote: '先看清楚符号',
          confidence: 0.7,
        ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        errorRecordRepositoryProvider.overrideWithValue(repository),
        diagnoseErrorProvider.overrideWithValue(useCase),
      ],
      child: MaterialApp(home: ErrorDetailPage(record: record)),
    ),
  );
  await tester.pump();
  return (repository, useCase);
}

const _node = KnowledgeNode(
  id: 'n1',
  bookId: 'b1',
  chapterId: 'c1',
  level: 3,
  title: '加法',
  anchorPath: '第一章/加法',
  origin: KnowledgeOrigin.extract,
  summary: '加法是基本四则运算之一。',
);

Future<(_FakeGenerateVariant, _FakeReviewLogRepository)> _pumpVariant(
  WidgetTester tester,
  ErrorRecord record, {
  KnowledgeNode? node,
  GeneratedVariant? variant,
  Object? error,
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final generate = _FakeGenerateVariant(variant: variant, error: error);
  final reviewLogs = _FakeReviewLogRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        errorRecordRepositoryProvider.overrideWithValue(_FakeErrorRepository()),
        diagnoseErrorProvider.overrideWithValue(
          _FakeDiagnoseUseCase(
            const DiagnosisResult(
              errorType: ErrorType.calculation,
              diagnosis: '符号看错',
              advice: '圈出运算符',
              anchorQuote: '先看清楚符号',
              confidence: 0.7,
            ),
          ),
        ),
        generateVariantProvider.overrideWithValue(generate),
        reviewLogRepositoryProvider.overrideWithValue(reviewLogs),
      ],
      child: MaterialApp(home: ErrorDetailPage(record: record, node: node)),
    ),
  );
  await tester.pump();
  return (generate, reviewLogs);
}

void main() {
  testWidgets('已有诊断时展示卡片、引用与置信度', (tester) async {
    await _pumpDetail(tester, _diagnosedRecord());

    expect(find.text('AI 诊断'), findsOneWidget);
    // 表单错误类型 chip 与诊断卡片 chip 各出现一次。
    expect(find.text('计算失误'), findsNWidgets(2));
    expect(find.text('把加法误按乘法计算'), findsOneWidget);
    expect(find.text('核对运算符号后再算一遍'), findsOneWidget);
    expect(find.text('加法是基本四则运算之一'), findsOneWidget);
    expect(find.text('置信度 80%'), findsOneWidget);
    expect(find.text('标记诊断存疑'), findsOneWidget);
    expect(find.text('重新诊断'), findsOneWidget);
  });

  testWidgets('切换存疑开关调用仓储并更新状态', (tester) async {
    final (repository, _) = await _pumpDetail(tester, _diagnosedRecord());

    expect(find.byType(Switch), findsOneWidget);
    await tester.tap(find.text('标记诊断存疑'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(repository.doubtCalls, hasLength(1));
    expect(repository.doubtCalls.single.id, 'e1');
    expect(repository.doubtCalls.single.doubt, isTrue);

    await tester.tap(find.text('标记诊断存疑'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(repository.doubtCalls.last.doubt, isFalse);
  });

  testWidgets('未诊断时点「获取 AI 诊断」触发诊断并持久化', (tester) async {
    final record = ErrorRecord(
      id: 'e2',
      bookId: 'b1',
      question: '2 + 2 = ?',
      userAnswer: '5',
      correctAnswer: '4',
      inputMethod: ErrorInputMethod.manual,
      occurredAt: 1,
    );
    final (repository, useCase) = await _pumpDetail(tester, record);

    expect(find.text('获取 AI 诊断'), findsOneWidget);
    await tester.tap(find.text('获取 AI 诊断'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(useCase.calls, 1);
    expect(repository.diagnosisSaves, hasLength(1));
    final saved = repository.diagnosisSaves.single;
    expect(saved['id'], 'e2');
    expect(saved['errorType'], ErrorType.calculation);
    expect(saved['diagnosis'], '符号看错');
    expect(saved['anchorQuote'], '先看清楚符号');
    expect(saved['confidence'], 0.7);

    // 诊断结果回填到界面。
    expect(find.text('符号看错'), findsOneWidget);
    expect(find.text('置信度 70%'), findsOneWidget);
  });

  // ---- T22 变式训练 ----
  testWidgets('生成变式题后进入复习卡片并展示变式题干', (tester) async {
    final record = _diagnosedRecord();
    final (generate, _) = await _pumpVariant(
      tester,
      record,
      node: _node,
      variant: const GeneratedVariant(
        question: '变式：2 + 3 = ?',
        answer: '5',
        explanation: '按加法规则计算',
        anchorQuote: '加法是基本四则运算之一',
      ),
    );

    await tester.tap(find.text('生成变式题'));
    await tester.pumpAndSettle();

    expect(generate.calls, hasLength(1));
    expect(generate.calls.single.node?.id, 'n1');
    expect(find.byType(ReviewCardPage), findsOneWidget);
    expect(find.text('变式：2 + 3 = ?'), findsOneWidget);
  });

  testWidgets('生成失败时提示并退回原题重做', (tester) async {
    final record = _diagnosedRecord();
    await _pumpVariant(
      tester,
      record,
      node: _node,
      error: const VariantOutOfScopeException('越界'),
    );

    await tester.tap(find.text('生成变式题'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('变式题超出教材范围，已退回原题重做'), findsOneWidget);

    await tester.tap(find.text('重做原题'));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewCardPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReviewCardPage),
        matching: find.text(record.question),
      ),
      findsOneWidget,
    );
  });

  testWidgets('未归类错题生成变式题时提示先归类', (tester) async {
    final record = _diagnosedRecord();
    await _pumpVariant(
      tester,
      record,
      error: const VariantGenerationException('该错题尚未归类到知识点，无法生成变式题'),
    );

    await tester.tap(find.text('生成变式题'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('该错题尚未归类到知识点，无法生成变式题'), findsOneWidget);
    expect(find.text('重做原题'), findsOneWidget);
  });

  // ---- T24 复习卡片入口 ----
  testWidgets('加入复习打开原题卡片并写回自评结果', (tester) async {
    final record = _diagnosedRecord();
    final (_, reviewLogs) = await _pumpVariant(
      tester,
      record,
      node: _node,
    );

    await tester.tap(find.text('加入复习'));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewCardPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReviewCardPage),
        matching: find.text(record.question),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('会'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(reviewLogs.records, hasLength(1));
    expect(reviewLogs.records.single.nodeId, 'n1');
    expect(reviewLogs.records.single.errorId, 'e1');
    expect(reviewLogs.records.single.result, ReviewResult.right);
  });
}
