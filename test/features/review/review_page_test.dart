import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_queue.dart';
import 'package:cuoti_wisdom_tree/features/review/presentation/review_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeReviewQueueRepository implements ReviewQueueRepository {
  _FakeReviewQueueRepository(this.entries);

  final List<ReviewQueueEntry> entries;

  @override
  Future<List<ReviewQueueEntry>> loadDaily({
    int limit = reviewQueueDailyLimit,
  }) async {
    return entries;
  }
}

class _ThrowingReviewQueueRepository implements ReviewQueueRepository {
  @override
  Future<List<ReviewQueueEntry>> loadDaily({
    int limit = reviewQueueDailyLimit,
  }) async {
    throw Exception('数据库不可用');
  }
}

class _FakeReviewLogRepository implements ReviewLogRepository {
  final List<ReviewResult> records = [];

  @override
  Future<void> record({
    String? nodeId,
    String? errorId,
    required ReviewResult result,
  }) async {
    records.add(result);
  }
}

ReviewQueueEntry _entry(String nodeId, int errorCount) {
  return ReviewQueueEntry(
    nodeId: nodeId,
    nodeTitle: '节点$nodeId',
    errorCount: errorCount,
    errorId: 'e$nodeId',
    question: '题干$nodeId',
    myAnswer: '我的答案$nodeId',
    correctAnswer: '正确答案$nodeId',
    anchorQuote: '原文$nodeId',
  );
}

Future<_FakeReviewLogRepository> _pump(
  WidgetTester tester,
  ReviewQueueRepository queueRepository,
) async {
  final logRepository = _FakeReviewLogRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reviewQueueRepositoryProvider.overrideWithValue(queueRepository),
        reviewLogRepositoryProvider.overrideWithValue(logRepository),
      ],
      child: const MaterialApp(home: ReviewPage()),
    ),
  );
  await tester.pumpAndSettle();
  return logRepository;
}

void main() {
  testWidgets('展示今日队列、节点与错误次数', (tester) async {
    await _pump(
      tester,
      _FakeReviewQueueRepository([_entry('A', 3), _entry('B', 1)]),
    );

    expect(find.text('今日复习'), findsOneWidget);
    expect(find.text('今日队列'), findsOneWidget);
    expect(find.text('待复习 2 条 · 已复习 0 条'), findsOneWidget);
    expect(find.text('节点A'), findsOneWidget);
    expect(find.text('节点B'), findsOneWidget);
    expect(find.text('错误 3 次'), findsOneWidget);
    expect(find.text('错误 1 次'), findsOneWidget);
    expect(find.text('开始复习'), findsOneWidget);
  });

  testWidgets('逐条出卡，答错回插队尾，队列结束给总结', (tester) async {
    final logs = await _pump(
      tester,
      _FakeReviewQueueRepository([_entry('A', 3), _entry('B', 1)]),
    );

    await tester.tap(find.text('开始复习'));
    await tester.pumpAndSettle();
    expect(find.text('复习卡片'), findsOneWidget);
    expect(find.text('题干A'), findsOneWidget);

    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('不会'));
    await tester.pumpAndSettle();
    expect(find.text('题干B'), findsOneWidget);

    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('会'));
    await tester.pumpAndSettle();

    // A 答错后回插队尾，当日第二次出现。
    expect(find.text('题干A'), findsOneWidget);
    await tester.tap(find.text('查看答案'));
    await tester.pump();
    await tester.tap(find.text('会'));
    await tester.pumpAndSettle();

    expect(find.text('今日复习完成'), findsOneWidget);
    expect(find.text('共复习 3 条，答对 2 条，答错 1 条'), findsOneWidget);
    expect(logs.records, [
      ReviewResult.wrong,
      ReviewResult.right,
      ReviewResult.right,
    ]);
  });

  testWidgets('队列为空时给出录入引导', (tester) async {
    await _pump(tester, _FakeReviewQueueRepository([]));

    expect(find.text('今日暂无可复习的错题'), findsOneWidget);
    expect(find.text('开始复习'), findsNothing);
  });

  testWidgets('队列生成失败时可重试', (tester) async {
    await _pump(tester, _ThrowingReviewQueueRepository());

    expect(find.textContaining('队列生成失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
