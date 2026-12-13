import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_queue.dart';
import 'package:flutter_test/flutter_test.dart';

ReviewQueueEntry _entry(String nodeId, {int errorCount = 1}) {
  return ReviewQueueEntry(
    nodeId: nodeId,
    nodeTitle: '节点$nodeId',
    errorCount: errorCount,
    question: '题干$nodeId',
    correctAnswer: '答案$nodeId',
  );
}

void main() {
  test('答对出队，不改变后续顺序', () {
    final session = ReviewSession([_entry('a'), _entry('b')]);

    expect(session.rate(ReviewResult.right), isFalse);

    expect(session.current!.nodeId, 'b');
    expect(session.rightCount, 1);
    expect(session.wrongCount, 0);
    expect(session.pending.map((entry) => entry.nodeId), ['b']);
  });

  test('答错的节点回插队尾', () {
    final session = ReviewSession([_entry('a'), _entry('b')]);

    expect(session.rate(ReviewResult.wrong), isTrue);

    expect(session.pending.map((entry) => entry.nodeId), ['b', 'a']);
    expect(session.reviewed, 1);
    expect(session.remaining, 2);
  });

  test('同一节点当日最多出现两次', () {
    final session = ReviewSession([_entry('a')]);

    expect(session.rate(ReviewResult.wrong), isTrue);
    expect(session.pending.map((entry) => entry.nodeId), ['a']);

    expect(session.rate(ReviewResult.wrong), isFalse);
    expect(session.isFinished, isTrue);
    expect(session.wrongCount, 2);
  });

  test('答错回插后答对即结束', () {
    final session = ReviewSession([_entry('a'), _entry('b')]);

    session.rate(ReviewResult.wrong);
    session.rate(ReviewResult.right);
    expect(session.pending.map((entry) => entry.nodeId), ['a']);

    session.rate(ReviewResult.right);
    expect(session.isFinished, isTrue);
    expect(session.reviewed, 3);
    expect(session.rightCount, 2);
    expect(session.wrongCount, 1);
  });

  test('空队列无当前项且自评无效果', () {
    final session = ReviewSession([]);

    expect(session.isFinished, isTrue);
    expect(session.current, isNull);
    expect(session.rate(ReviewResult.right), isFalse);
    expect(session.reviewed, 0);
  });
}
