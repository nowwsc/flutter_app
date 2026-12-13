import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/tables.dart';
import '../domain/review_queue.dart';

/// 按手册 4.4「复习队列」口径聚合：
/// 只取易错与学习中的节点，错误次数降序、最近复习时间升序、未复习优先。
class DriftReviewQueueRepository extends BaseRepository
    implements ReviewQueueRepository {
  const DriftReviewQueueRepository(super.db);

  @override
  Future<List<ReviewQueueEntry>> loadDaily({
    int limit = reviewQueueDailyLimit,
  }) async {
    final errorCount = db.errorRecords.id.count(distinct: true);
    final lastReviewedAt = db.reviewLogs.reviewedAt.max();

    final rows =
        await (db.select(db.nodes).join([
                leftOuterJoin(
                  db.errorRecords,
                  db.errorRecords.nodeId.equalsExp(db.nodes.id),
                ),
                leftOuterJoin(
                  db.reviewLogs,
                  db.reviewLogs.nodeId.equalsExp(db.nodes.id),
                ),
              ])
              ..where(db.nodes.deleted.equals(0))
              ..where(
                db.nodes.mastery.isIn([
                  MasteryData.fragile.name,
                  MasteryData.learning.name,
                ]),
              )
              ..addColumns([errorCount, lastReviewedAt])
              // 没有错题的节点出不了卡片，不进入队列。
              ..groupBy([db.nodes.id], having: errorCount.isBiggerThanValue(0))
              ..orderBy([
                OrderingTerm(expression: errorCount, mode: OrderingMode.desc),
                OrderingTerm(
                  expression: lastReviewedAt,
                  mode: OrderingMode.asc,
                  nulls: NullsOrder.first,
                ),
                OrderingTerm(expression: db.nodes.id),
              ])
              ..limit(limit))
            .get();

    final nodes = [for (final row in rows) row.readTable(db.nodes)];
    final latestErrors = await _latestErrors([
      for (final node in nodes) node.id,
    ]);

    return [
      for (var i = 0; i < nodes.length; i++)
        _toEntry(
          nodes[i],
          rows[i].read(errorCount) ?? 0,
          rows[i].read(lastReviewedAt),
          latestErrors[nodes[i].id],
        ),
    ];
  }

  /// 每个节点取最近一条错题作为复习卡片的代表题目。
  Future<Map<String, ErrorRecordEntry>> _latestErrors(
    List<String> nodeIds,
  ) async {
    if (nodeIds.isEmpty) {
      return const {};
    }
    final rows =
        await (db.select(db.errorRecords)
              ..where((row) => row.nodeId.isIn(nodeIds))
              ..orderBy([(row) => OrderingTerm.desc(row.occurredAt)]))
            .get();

    final result = <String, ErrorRecordEntry>{};
    for (final row in rows) {
      final nodeId = row.nodeId;
      if (nodeId != null) {
        result.putIfAbsent(nodeId, () => row);
      }
    }
    return result;
  }

  ReviewQueueEntry _toEntry(
    NodeEntry node,
    int errorCount,
    int? lastReviewedAt,
    ErrorRecordEntry? error,
  ) {
    return ReviewQueueEntry(
      nodeId: node.id,
      nodeTitle: node.title,
      errorCount: errorCount,
      lastReviewedAt: lastReviewedAt,
      errorId: error?.id,
      question: error?.question,
      myAnswer: error?.userAnswer,
      correctAnswer: error?.correctAnswer,
      anchorQuote: error?.aiAnchorQuote ?? node.anchorText,
    );
  }
}
