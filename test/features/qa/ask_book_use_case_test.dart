import 'package:cuoti_wisdom_tree/features/qa/domain/ask_book_use_case.dart';
import 'package:cuoti_wisdom_tree/features/qa/domain/book_context_retriever.dart';
import 'package:cuoti_wisdom_tree/features/qa/domain/book_qa.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/ai_test_fakes.dart';
import '../../support/noop_prompt_library.dart';

class _FakePrompts with NoopPromptLibrary implements PromptLibrary {
  @override
  Future<String> bookQuestion() async => '问题：{{question}}\n原文片段：{{context}}';
}

const _chapters = [
  ChapterSummary(
    id: 'c1',
    title: '光合作用',
    level: 1,
    ordinal: 1,
    path: '第一章/光合作用',
    paragraphs: ['光合作用是绿色植物利用光能合成有机物的过程。'],
  ),
  ChapterSummary(
    id: 'c2',
    title: '呼吸作用',
    level: 1,
    ordinal: 2,
    path: '第一章/呼吸作用',
    paragraphs: ['呼吸作用消耗有机物释放能量。'],
  ),
];

void main() {
  BookContextRetriever retriever([List<ChapterSummary> chapters = _chapters]) {
    return BookContextRetriever(chapters: FakeChapterRepository(chapters: chapters));
  }

  AskBookUseCase build({
    required FakeAiClient ai,
    AiSettings? settings,
    List<ChapterSummary> chapters = _chapters,
  }) {
    return AskBookUseCase(
      settings: FakeAiSettingsStore(
        settings: settings ??
            const AiSettings(baseUrl: 'https://api.test', model: 'm'),
      ),
      keys: FakeAiKeyStore(),
      prompts: _FakePrompts(),
      ai: ai,
      retriever: retriever(chapters),
    );
  }

  test('范围内返回回答与出处引用', () async {
    final ai = FakeAiClient()
      ..response = {
        'answer': '光合作用是绿色植物利用光能合成有机物的过程。',
        'citations': [
          {
            'sentence': '光合作用是绿色植物利用光能合成有机物的过程',
            'chapter': '第一章/光合作用',
          }
        ],
        'in_scope': true,
      };
    final useCase = build(ai: ai);

    final result = await useCase('b1', '光合作用');

    expect(result, isA<QaAiAnswer>());
    final answer = (result as QaAiAnswer).answer;
    expect(answer.inScope, isTrue);
    expect(answer.answer, contains('光合作用'));
    expect(answer.citations, hasLength(1));
    expect(answer.citations.single.sentence, contains('光合作用'));
    expect(answer.citations.single.chapter, '第一章/光合作用');
    expect(ai.requests.single.task, AiTask.bookQuestion);
  });

  test('超范围且 answer 非固定文案 → schema 失败后降级关键词检索', () async {
    final ai = FakeAiClient()
      ..response = {
        'answer': '我用常识随便答一句',
        'citations': [],
        'in_scope': false,
      };
    final useCase = build(ai: ai);

    final result = await useCase('b1', '光合作用');
    expect(result, isA<QaKeywordFallback>());
    expect((result as QaKeywordFallback).hits, isNotEmpty);
  });

  test('超范围且 answer 为固定文案 → 返回范围内为假的空引用回答', () async {
    final ai = FakeAiClient()
      ..response = {
        'answer': kOutOfScopeAnswer,
        'citations': [],
        'in_scope': false,
      };
    final useCase = build(ai: ai);

    final result = await useCase('b1', '外星生命');
    expect(result, isA<QaAiAnswer>());
    final answer = (result as QaAiAnswer).answer;
    expect(answer.inScope, isFalse);
    expect(answer.answer, kOutOfScopeAnswer);
    expect(answer.citations, isEmpty);
  });

  test('引用句子不在原文中 → schema 失败后降级关键词检索', () async {
    final ai = FakeAiClient()
      ..response = {
        'answer': '答',
        'citations': [
          {'sentence': '月亮是方的', 'chapter': '第一章'}
        ],
        'in_scope': true,
      };
    final useCase = build(ai: ai);

    final result = await useCase('b1', '光合作用');
    expect(result, isA<QaKeywordFallback>());
  });

  test('未配置模型 → 直接降级关键词检索且不调用 AI', () async {
    final ai = FakeAiClient();
    final useCase = build(
      ai: ai,
      settings: const AiSettings(),
    );

    final result = await useCase('b1', '光合作用');
    expect(result, isA<QaKeywordFallback>());
    expect(ai.requests, isEmpty);
  });

  test('无原文片段时降级关键词检索且不调用 AI', () async {
    final ai = FakeAiClient();
    final useCase = build(ai: ai, chapters: const [
      ChapterSummary(
        id: 'c1',
        title: '空章',
        level: 1,
        ordinal: 1,
        path: '第一章',
        paragraphs: [],
      ),
    ]);

    final result = await useCase('b1', '光合作用');
    expect(result, isA<QaKeywordFallback>());
    expect(ai.requests, isEmpty);
  });

  test('AI 网络异常 → 降级关键词检索', () async {
    final ai = FakeAiClient()
      ..error = const AiException(AiFailureKind.network, '断网');
    final useCase = build(ai: ai);

    final result = await useCase('b1', '光合作用');
    expect(result, isA<QaKeywordFallback>());
    expect((result as QaKeywordFallback).hits, isNotEmpty);
  });

  test('检索器按关键词相关性排序片段', () async {
    final r = retriever();
    final context = await r.retrieve('b1', '光合作用');
    expect(context.text, contains('光合作用是绿色植物'));
    expect(context.snippets.first.chapterPath, '第一章/光合作用');

    final hits = await r.search('b1', '呼吸作用');
    expect(hits.first.chapterTitle, '呼吸作用');
  });
}
