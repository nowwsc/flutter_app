/// 复习自评结果，对应 review_log.result 与 error_record.last_result。
enum ReviewResult { right, wrong }

/// 复习记录仓储：写 review_log，并回写错题的复习次数与最近结果。
abstract interface class ReviewLogRepository {
  Future<void> record({
    String? nodeId,
    String? errorId,
    required ReviewResult result,
  });
}
