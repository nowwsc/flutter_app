import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/qa/domain/ask_book_use_case.dart';
import 'package:cuoti_wisdom_tree/features/qa/domain/book_context_retriever.dart';
import 'package:cuoti_wisdom_tree/features/qa/domain/book_qa.dart';
import 'package:cuoti_wisdom_tree/features/search/presentation/search_page.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/ai_test_fakes.dart';
import '../../support/noop_prompt_library.dart';

class _FakePrompts with NoopPromptLibrary implements PromptLibrary {}

class _FakeAskBookUseCase extends AskBookUseCase {
  _FakeAskBookUseCase(this.result)
      : super(
          settings: FakeAiSettingsStore(),
          keys: FakeAiKeyStore(),
          prompts: _FakePrompts(),
          ai: FakeAiClient(),
          retriever: BookContextRetriever(chapters: FakeChapterRepository()),
        );

  final QaResult result;
  final List<({String bookId, String question})> calls = [];

  @override
  Future<QaResult> call(String bookId, String question) async {
    calls.add((bookId: bookId, question: question));
    return result;
  }
}

Future<_FakeAskBookUseCase> _pumpQa(
  WidgetTester tester,
  QaResult result,
) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final useCase = _FakeAskBookUseCase(result);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        askBookProvider.overrideWithValue(useCase),
        bookSummariesProvider.overrideWith(
          (ref) => Stream.value(const [
            BookSummary(
              id: 'b1',
              title: '生物学',
              format: BookFormat.txt,
              parseStatus: BookParseStatus.ready,
            ),
          ]),
        ),
      ],
      child: const MaterialApp(home: SearchPage()),
    ),
  );
  await tester.pump();
  return useCase;
}

Future<void> _ask(WidgetTester tester, String question) async {
  await tester.tap(find.text('书籍问答'));
  await tester.pump();
  await tester.enterText(find.byType(TextField), question);
  await tester.tap(find.text('提问'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('默认展示错题检索，切换后展示书籍问答视图', (tester) async {
    await _pumpQa(
      tester,
      const QaAiAnswer(
        QaAnswer(answer: '答', citations: [], inScope: true),
      ),
    );

    expect(find.text('错题检索'), findsOneWidget);
    expect(find.text('输入关键词，或用右上角筛选'), findsOneWidget);
    expect(find.text('书籍问答'), findsOneWidget);

    await tester.tap(find.text('书籍问答'));
    await tester.pump();
    expect(find.text('书籍问答'), findsNWidgets(2)); // 分段标签 + 视图标题
    expect(find.text('依据教材原文回答，附出处引用；超出范围会提示。'),
        findsOneWidget);
  });

  testWidgets('提问后展示 AI 回答与出处引用', (tester) async {
    final useCase = await _pumpQa(
      tester,
      const QaAiAnswer(
        QaAnswer(
          answer: '光合作用是绿色植物合成有机物的过程。',
          citations: [
            QaCitation(
              sentence: '光合作用是绿色植物利用光能合成有机物的过程。',
              chapter: '第一章/光合作用',
            ),
          ],
          inScope: true,
        ),
      ),
    );

    await _ask(tester, '什么是光合作用');

    expect(useCase.calls, hasLength(1));
    expect(useCase.calls.single.bookId, 'b1');
    expect(useCase.calls.single.question, '什么是光合作用');
    expect(find.text('光合作用是绿色植物合成有机物的过程。'), findsOneWidget);
    expect(find.text('出处引用'), findsOneWidget);
    expect(find.text('第一章/光合作用'), findsOneWidget);
    expect(
      find.text('光合作用是绿色植物利用光能合成有机物的过程。'),
      findsOneWidget,
    );
  });

  testWidgets('超范围时展示固定文案与范围提示', (tester) async {
    await _pumpQa(
      tester,
      const QaAiAnswer(
        QaAnswer(answer: kOutOfScopeAnswer, citations: [], inScope: false),
      ),
    );

    await _ask(tester, '外星生命存在吗');

    expect(find.text(kOutOfScopeAnswer), findsOneWidget);
    expect(find.text('该问题超出本书内容范围。'), findsOneWidget);
    expect(find.text('出处引用'), findsNothing);
  });

  testWidgets('AI 失败降级时展示关键词命中', (tester) async {
    await _pumpQa(
      tester,
      const QaKeywordFallback([
        KeywordHit(
          chapterTitle: '光合作用',
          chapterId: 'c1',
          paragraph: '光合作用是绿色植物利用光能合成有机物的过程。',
        ),
      ]),
    );

    await _ask(tester, '什么是光合');

    expect(find.text('AI 暂不可用，已退化为关键词检索：'), findsOneWidget);
    expect(find.text('光合作用'), findsOneWidget);
    expect(
      find.text('光合作用是绿色植物利用光能合成有机物的过程。'),
      findsOneWidget,
    );
  });
}
