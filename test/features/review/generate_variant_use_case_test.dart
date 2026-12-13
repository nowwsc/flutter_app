import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/generate_variant_use_case.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/variant_question.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/variant_repository.dart';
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
  Future<String> variantTraining() async =>
      '知识点：{{node_summary}}\n原题：{{question}}\n原题答案：{{answer}}\n'
      '教材原文片段：{{context}}';
}

class _FakeVariantRepository implements VariantRepository {
  final List<Map<String, Object?>> creates = [];

  @override
  Future<GeneratedVariant> create({
    required String nodeId,
    String? sourceErrorId,
    required String question,
    required String answer,
    String? explanation,
    int? anchorPage,
  }) async {
    creates.add({
      'nodeId': nodeId,
      'sourceErrorId': sourceErrorId,
      'question': question,
      'answer': answer,
      'explanation': explanation,
    });
    return GeneratedVariant(
      id: 'v1',
      question: question,
      answer: answer,
      explanation: explanation,
    );
  }

  @override
  Future<GeneratedVariant?> latestForError(String errorId) async => null;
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

const _contextParagraphs = ['力的单位是牛顿，符号为 N。', '牛顿第二定律：F = ma。'];

void main() {
  ({
    GenerateVariantUseCase useCase,
    _FakeVariantRepository variants,
    FakeAiClient ai,
  })
  build({
    required FakeAiClient ai,
    List<String> paragraphs = _contextParagraphs,
    AiSettings? settings,
  }) {
    final variants = _FakeVariantRepository();
    final useCase = GenerateVariantUseCase(
      settings: FakeAiSettingsStore(
        settings:
            settings ?? const AiSettings(baseUrl: 'https://api.test', model: 'm'),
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
      variants: variants,
    );
    return (useCase: useCase, variants: variants, ai: ai);
  }

  test('合法结果落库并返回变式题', () async {
    final harness = build(
      ai: FakeAiClient()
        ..response = {
          'question': '2N 的力使 1kg 物体产生多大加速度',
          'answer': '2m/s²',
          'explanation': '依据牛顿第二定律 F = ma',
          'anchor_quote': '牛顿第二定律：F = ma',
        },
    );

    final variant = await harness.useCase(_record, node: _node);

    expect(variant.question, contains('加速度'));
    expect(variant.answer, '2m/s²');
    expect(variant.id, 'v1');
    expect(harness.variants.creates, hasLength(1));
    final saved = harness.variants.creates.single;
    expect(saved['nodeId'], 'n1');
    expect(saved['sourceErrorId'], 'e1');
    expect(saved['answer'], '2m/s²');
    expect(saved['explanation'], '依据牛顿第二定律 F = ma');
    expect(harness.ai.requests.single.task, AiTask.variantGeneration);
    expect(harness.ai.lastSystemPrompt, contains('牛顿第二定律'));
  });

  test('缺 answer 视为结构失败，不落库', () async {
    final harness = build(
      ai: FakeAiClient()
        ..response = {
          'question': '题目',
          'explanation': '解析',
          'anchor_quote': '牛顿第二定律：F = ma',
        },
    );

    await expectLater(
      harness.useCase(_record, node: _node),
      throwsA(
        isA<AiException>().having(
          (error) => error.kind,
          'kind',
          AiFailureKind.invalidResponse,
        ),
      ),
    );
    expect(harness.variants.creates, isEmpty);
  });

  test('引用不在原文中视为内容越界，抛专用异常且不落库', () async {
    final harness = build(
      ai: FakeAiClient()
        ..response = {
          'question': '题目',
          'answer': '答案',
          'explanation': '解析',
          'anchor_quote': '动量守恒定律',
        },
    );

    await expectLater(
      harness.useCase(_record, node: _node),
      throwsA(isA<VariantOutOfScopeException>()),
    );
    expect(harness.variants.creates, isEmpty);
  });

  test('未配置模型时提示配置且不调用 AI', () async {
    final harness = build(ai: FakeAiClient(), settings: const AiSettings());

    await expectLater(
      harness.useCase(_record, node: _node),
      throwsA(isA<VariantGenerationException>()),
    );
    expect(harness.ai.requests, isEmpty);
    expect(harness.variants.creates, isEmpty);
  });

  test('错题未归类到知识点时无法生成', () async {
    final harness = build(ai: FakeAiClient());

    await expectLater(
      harness.useCase(_record),
      throwsA(isA<VariantGenerationException>()),
    );
    expect(harness.ai.requests, isEmpty);
  });

  test('章节无原文时无法校验，直接失败', () async {
    final harness = build(ai: FakeAiClient(), paragraphs: const []);

    await expectLater(
      harness.useCase(_record, node: _node),
      throwsA(isA<VariantGenerationException>()),
    );
    expect(harness.ai.requests, isEmpty);
  });

  test('相同输入的幂等键稳定', () async {
    final ai = FakeAiClient()
      ..response = {
        'question': '题目',
        'answer': '答案',
        'anchor_quote': '牛顿第二定律：F = ma',
      };
    final harness = build(ai: ai);

    await harness.useCase(_record, node: _node);
    await harness.useCase(_record, node: _node);

    expect(ai.requests, hasLength(2));
    expect(
      ai.requests.first.idempotencyKey,
      ai.requests.last.idempotencyKey,
    );
  });
}
