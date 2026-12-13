import 'package:cuoti_wisdom_tree/features/review/domain/mastery_state_machine.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:flutter_test/flutter_test.dart';

ReviewAttempt _right(DateTime at) =>
    ReviewAttempt(result: ReviewResult.right, reviewedAt: at);

ReviewAttempt _wrong(DateTime at) =>
    ReviewAttempt(result: ReviewResult.wrong, reviewedAt: at);

void main() {
  const machine = MasteryStateMachine();

  test('连续三次答对且跨越两个自然日判定已掌握', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _right(DateTime(2026, 12, 2, 21)),
        _right(DateTime(2026, 12, 3, 8)),
      ]),
      isTrue,
    );
  });

  test('同日多次答对不算跨日', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 8)),
        _right(DateTime(2026, 12, 1, 12)),
        _right(DateTime(2026, 12, 1, 22)),
      ]),
      isFalse,
    );
  });

  test('仅两次答对未达次数阈值', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _right(DateTime(2026, 12, 5, 9)),
      ]),
      isFalse,
    );
  });

  test('三次答对但只跨一个自然日不达标', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 23)),
        _right(DateTime(2026, 12, 2, 0, 10)),
        _right(DateTime(2026, 12, 2, 8)),
      ]),
      isFalse,
    );
  });

  test('答错中断连续计数', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _wrong(DateTime(2026, 12, 2, 9)),
        _right(DateTime(2026, 12, 3, 9)),
        _right(DateTime(2026, 12, 4, 9)),
      ]),
      isFalse,
    );
  });

  test('最新一条答错时不迁移', () {
    expect(
      machine.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _right(DateTime(2026, 12, 2, 9)),
        _wrong(DateTime(2026, 12, 3, 9)),
      ]),
      isFalse,
    );
  });

  test('自定义阈值与跨日天数生效', () {
    const custom = MasteryStateMachine(rightThreshold: 2, crossDaySpan: 1);

    expect(
      custom.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _right(DateTime(2026, 12, 2, 9)),
      ]),
      isTrue,
    );
    expect(
      custom.reachesMastered([
        _right(DateTime(2026, 12, 1, 9)),
        _right(DateTime(2026, 12, 1, 20)),
      ]),
      isFalse,
    );
  });
}
