import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:cuoti_wisdom_tree/features/review/presentation/review_card_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => const ReviewCardPage(
                question: '变式题题干',
                myAnswer: '我的错误答案',
                correctAnswer: '变式题答案',
                explanation: '考查牛顿第二定律',
                anchorQuote: '牛顿第二定律：F = ma',
                nodeId: 'n1',
                errorId: 'e1',
              ),
            ),
          ),
          child: const Text('打开卡片'),
        ),
      ),
    );
  }
}

Future<_FakeReviewLogRepository> _pump(WidgetTester tester) async {
  final repository = _FakeReviewLogRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reviewLogRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: _Host()),
    ),
  );
  await tester.tap(find.text('打开卡片'));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('未查看答案时只显示题干与我的答案', (tester) async {
    await _pump(tester);

    expect(find.text('复习卡片'), findsOneWidget);
    expect(find.text('变式题题干'), findsOneWidget);
    expect(find.text('我的错误答案'), findsOneWidget);
    expect(find.text('变式题答案'), findsNothing);
    expect(find.text('查看答案'), findsOneWidget);
  });

  testWidgets('查看答案后展示答案、解析与原文出处', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('查看答案'));
    await tester.pump();

    expect(find.text('变式题答案'), findsOneWidget);
    expect(find.text('考查牛顿第二定律'), findsOneWidget);
    expect(find.text('牛顿第二定律：F = ma'), findsOneWidget);
    expect(find.text('会'), findsOneWidget);
    expect(find.text('不会'), findsOneWidget);
  });

  testWidgets('自评写入复习记录并退出卡片', (tester) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('会'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(repository.records, hasLength(1));
    final record = repository.records.single;
    expect(record.nodeId, 'n1');
    expect(record.errorId, 'e1');
    expect(record.result, ReviewResult.right);
    expect(find.text('已记入复习记录'), findsOneWidget);
    expect(find.byType(ReviewCardPage), findsNothing);
  });

  testWidgets('自评「不会」记为答错', (tester) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('不会'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.records.single.result, ReviewResult.wrong);
  });
}
