import 'review_log.dart';

/// 判定已掌握所需的连续答对次数，对应手册配置 review.threshold 默认值。
const int masteryRightThreshold = 3;

/// 连续答对需要跨越的天数，对应手册配置 review.crossDay 默认值。
const int masteryCrossDaySpan = 2;

/// 一次复习尝试，用于掌握度判定。
class ReviewAttempt {
  const ReviewAttempt({required this.result, required this.reviewedAt});

  final ReviewResult result;
  final DateTime reviewedAt;
}

/// 掌握度状态机（手册 5.5）。
///
/// 状态迁移只由三个事件触发：首次生成节点置为未学、产生第一条错题置为易错、
/// 连续答对达到阈值且跨越规定天数置为已掌握。本类只负责最后一条判定，
/// 其余情况由调用方保持原状态，不做隐式变更。
class MasteryStateMachine {
  const MasteryStateMachine({
    this.rightThreshold = masteryRightThreshold,
    this.crossDaySpan = masteryCrossDaySpan,
  });

  final int rightThreshold;
  final int crossDaySpan;

  /// 从最新一条复习记录向前数连续答对，次数达到阈值且首尾相隔
  /// 至少 [crossDaySpan] 个自然日时返回 true。
  bool reachesMastered(Iterable<ReviewAttempt> attempts) {
    final ordered = attempts.toList()
      ..sort((a, b) => b.reviewedAt.compareTo(a.reviewedAt));
    if (ordered.length < rightThreshold) {
      return false;
    }

    final streak = <ReviewAttempt>[];
    for (final attempt in ordered) {
      if (attempt.result != ReviewResult.right) {
        break;
      }
      streak.add(attempt);
      if (streak.length == rightThreshold) {
        break;
      }
    }
    if (streak.length < rightThreshold) {
      return false;
    }

    final latest = streak.first.reviewedAt;
    final earliest = streak.last.reviewedAt;
    return _calendarDayGap(earliest, latest) >= crossDaySpan;
  }

  /// 按本地日历日计算间隔，避免同日多次答对被当成跨日。
  int _calendarDayGap(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
}

/// 供仓储默认使用的状态机实例。
const masteryStateMachine = MasteryStateMachine();
