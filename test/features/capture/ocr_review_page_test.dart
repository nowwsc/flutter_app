import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_entry_page.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/ocr_review_page.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_result.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeOcr implements OcrService {
  const _FakeOcr({this.result, this.error});

  final OcrResult? result;
  final OcrException? error;

  @override
  Future<OcrResult> recognize(String imagePath) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return result!;
  }
}

/// 按调用次数返回不同结果：用于模拟「先识别成功、重新识别又失败」。
class _SequencedOcr implements OcrService {
  _SequencedOcr(this.responses);

  final List<Object> responses;
  int calls = 0;

  @override
  Future<OcrResult> recognize(String imagePath) async {
    final index = calls < responses.length ? calls : responses.length - 1;
    final response = responses[index];
    calls++;
    if (response is OcrException) {
      throw response;
    }
    return response as OcrResult;
  }
}

void main() {
  Future<void> pumpPage(WidgetTester tester, OcrService ocr) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ocrServiceProvider.overrideWithValue(ocr)],
        child: const MaterialApp(
          home: OcrReviewPage(imagePath: '/tmp/page.jpg'),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('展示识别文本并标记低置信度行', (tester) async {
    await pumpPage(
      tester,
      const _FakeOcr(
        result: OcrResult(
          lines: [
            OcrLine(text: '下列关于共犯的表述，正确的是', confidence: 0.95),
            OcrLine(text: '模糊不清的一行', confidence: 0.4),
          ],
        ),
      ),
    );

    expect(find.text('下列关于共犯的表述，正确的是'), findsOneWidget);
    expect(find.text('模糊不清的一行'), findsOneWidget);
    // 低置信度行带「待核对」标记，高置信度行没有。
    expect(find.text('待核对'), findsOneWidget);
    expect(find.byType(OcrLineTile), findsNWidgets(2));
    // 整体置信度取平均：0.675 → 68%。
    expect(find.textContaining('整体置信度 68%'), findsOneWidget);
    expect(find.textContaining('1 行待核对'), findsOneWidget);
  });

  testWidgets('全部高置信度时不出现待核对标记', (tester) async {
    await pumpPage(
      tester,
      const _FakeOcr(
        result: OcrResult(
          lines: [OcrLine(text: '清晰的一行', confidence: 0.9)],
        ),
      ),
    );

    expect(find.text('待核对'), findsNothing);
    expect(find.textContaining('未发现可疑行'), findsOneWidget);
  });

  testWidgets('未配置模型时引导手动输入', (tester) async {
    await pumpPage(
      tester,
      const _FakeOcr(
        error: OcrException('尚未配置模型服务，可先手动输入', unavailable: true),
      ),
    );

    expect(find.text('尚未配置模型服务，可先手动输入'), findsOneWidget);
    expect(find.text('手动输入'), findsOneWidget);
  });

  testWidgets('没有识别到文字时给出提示', (tester) async {
    await pumpPage(tester, const _FakeOcr(result: OcrResult(lines: [])));

    expect(find.text('没有识别到文字'), findsOneWidget);
    expect(find.text('手动输入'), findsOneWidget);
  });

  testWidgets('C04 重新识别失败转手打时保留已识别文本', (tester) async {
    final ocr = _SequencedOcr([
      const OcrResult(
        lines: [OcrLine(text: '已识别到题干片段', confidence: 0.9)],
      ),
      const OcrException('识别失败，请稍后重试'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ocrServiceProvider.overrideWithValue(ocr),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const <BookSummary>[]),
          ),
        ],
        child: const MaterialApp(
          home: OcrReviewPage(imagePath: '/tmp/page.jpg'),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('已识别到题干片段'), findsOneWidget);

    // 重新识别失败，页面切到错误态。
    await tester.tap(find.byTooltip('重新识别'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('识别失败，请稍后重试'), findsOneWidget);

    // 一键转手打：进入确认页，且已识别文本被预填，不要求用户重敲。
    await tester.tap(find.text('手动输入'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorEntryPage), findsOneWidget);
    expect(find.text('已识别到题干片段'), findsOneWidget);
  });
}
