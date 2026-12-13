import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/diagnosis/domain/diagnose_error_use_case.dart';
import 'package:cuoti_wisdom_tree/features/diagnosis/domain/error_diagnosis.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/ai_test_fakes.dart';
import '../../support/noop_prompt_library.dart';

class _FakePrompts with NoopPromptLibrary implements PromptLibrary {
  @override
  Future<String> errorDiagnosis() async =>
      '知识点：{{node_summary}}\n教材原文片段：{{context}}';
}

const _node = KnowledgeNode(
  id: 'n1',
  bookId: 'b1',
  chapterId: 'c1',
  level: 3,
  title: '力学',
  anchorPath: '第一章/力学',
  origin: KnowledgeOrigin.extract,
  summary: '力的单位是牛顿。',
);

ErrorRecord get _record => ErrorRecord(
      id: 'e1',
      bookId: 'b1',
      question: '1N 等于多少',
      userAnswer: '1kg',
      correctAnswer: '使 1kg 物体产生 1m/s² 加速度的力',
      inputMethod: ErrorInputMethod.manual,
      occurredAt: 1,
      nodeId: 'n1',
    );

const _contextParagraphs = [
  '力的单位是牛顿，符号为 N。',
  '牛顿第二定律：F = ma。',
];

void main() {
  DiagnoseErrorUseCase build({
    required FakeAiClient ai,
    List<String> paragraphs = _contextParagraphs,
    AiSettings? settings,
  }) {
    return DiagnoseErrorUseCase(
      settings: FakeAiSettingsStore(
        settings: settings ?? const AiSettings(baseUrl: 'https://api.test', model: 'm'),
      ),
      keys: FakeAiKeyStore(),
      prompts: _FakePrompts(),
      ai: ai,
      chapters: FakeChapterRepository(
        chapters: [
          ChapterSummary(
            id: 'c1',
            title: '力学',
            level: 1,
            ordinal: 1,
            path: '第一章/力学',
            paragraphs: paragraphs,
          ),
        ],
      ),
    );
  }

  test('合法响应解析为诊断结果，上下文与任务标识正确', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '计算失误',
        'diagnosis': '单位换算错误',
        'advice': '牢记量纲',
        'anchor_quote': '力的单位是牛顿',
        'confidence': 0.9,
      };
    final useCase = build(ai: ai);

    final result = await useCase(_record, node: _node);

    expect(result.errorType, ErrorType.calculation);
    expect(result.diagnosis, '单位换算错误');
    expect(result.advice, '牢记量纲');
    expect(result.anchorQuote, '力的单位是牛顿');
    expect(result.confidence, 0.9);
    expect(ai.requests.single.task, AiTask.errorDiagnosis);
    expect(ai.lastSystemPrompt, contains('力的单位是牛顿'));
  });

  test('anchor_quote 不在原文中 → 抛 AiException', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '概念混淆',
        'diagnosis': 'd',
        'advice': 'a',
        'anchor_quote': '不存在的引用句',
        'confidence': 0.5,
      };
    final useCase = build(ai: ai);

    expect(() => useCase(_record, node: _node), throwsA(isA<AiException>()));
  });

  test('非法 error_type → 抛 AiException', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '胡乱分类',
        'diagnosis': 'd',
        'advice': 'a',
        'anchor_quote': '力的单位是牛顿',
        'confidence': 0.5,
      };
    final useCase = build(ai: ai);

    expect(() => useCase(_record, node: _node), throwsA(isA<AiException>()));
  });

  test('缺少必填字段 → 抛 AiException', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '概念混淆',
        'advice': 'a',
        'anchor_quote': '力的单位是牛顿',
        'confidence': 0.5,
      };
    final useCase = build(ai: ai);

    expect(() => useCase(_record, node: _node), throwsA(isA<AiException>()));
  });

  test('confidence 超出 [0,1] 被钳制到边界', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '其他',
        'diagnosis': 'd',
        'advice': 'a',
        'anchor_quote': '力的单位是牛顿',
        'confidence': 1.5,
      };
    final useCase = build(ai: ai);
    expect((await useCase(_record, node: _node)).confidence, 1.0);

    ai.response = {
      'error_type': '其他',
      'diagnosis': 'd',
      'advice': 'a',
      'anchor_quote': '力的单位是牛顿',
      'confidence': -0.2,
    };
    expect((await useCase(_record, node: _node)).confidence, 0.0);
  });

  test('未配置模型时抛 ErrorDiagnosisException 且不调用 AI', () async {
    final ai = FakeAiClient();
    final useCase = build(
      ai: ai,
      settings: const AiSettings(), // baseUrl 为空 → 未配置
    );

    expect(
      () => useCase(_record, node: _node),
      throwsA(isA<ErrorDiagnosisException>()),
    );
    expect(ai.requests, isEmpty);
  });

  test('相同输入生成相同幂等键', () async {
    final ai = FakeAiClient()
      ..response = {
        'error_type': '计算失误',
        'diagnosis': 'd',
        'advice': 'a',
        'anchor_quote': '力的单位是牛顿',
        'confidence': 0.9,
      };
    final useCase = build(ai: ai);

    await useCase(_record, node: _node);
    final first = ai.requests.single.idempotencyKey;
    ai.requests.clear();
    await useCase(_record, node: _node);

    expect(ai.requests.single.idempotencyKey, first);
  });
}
