import 'package:drift/drift.dart';
import 'package:ulid/ulid.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../../../../core/db/tables.dart';
import '../domain/mastery_state_machine.dart';
import '../domain/review_log.dart';

class DriftReviewLogRepository extends BaseRepository
    implements ReviewLogRepository {
  const DriftReviewLogRepository(super.db);

  @override
  Future<void> record({
    String? nodeId,
    String? errorId,
    required ReviewResult result,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final storedResult = ReviewResultData.values.byName(result.name);

    await transaction(() async {
      // review_log.node_id 非空，待归类错题只回写错题的复习字段。
      if (nodeId != null) {
        final history = await (db.select(
          db.reviewLogs,
        )..where((row) => row.nodeId.equals(nodeId))).get();
        final logId = Ulid().toString();
        await db
            .into(db.reviewLogs)
            .insert(
              ReviewLogsCompanion.insert(
                id: logId,
                nodeId: nodeId,
                errorId: Value(errorId),
                round: history.length + 1,
                result: storedResult,
                reviewedAt: now,
              ),
            );
        await syncMeta.markDirty(SyncEntities.reviewLog, logId, at: now);

        // 手册 5.5：连续答对跨日达标后转已掌握，其余情况保持原状态。
        if (result == ReviewResult.right) {
          final attempts = [
            for (final row in history)
              ReviewAttempt(
                result: row.result == ReviewResultData.right
                    ? ReviewResult.right
                    : ReviewResult.wrong,
                reviewedAt: DateTime.fromMillisecondsSinceEpoch(row.reviewedAt),
              ),
            ReviewAttempt(
              result: ReviewResult.right,
              reviewedAt: DateTime.fromMillisecondsSinceEpoch(now),
            ),
          ];
          if (masteryStateMachine.reachesMastered(attempts)) {
            await (db.update(
              db.nodes,
            )..where((row) => row.id.equals(nodeId))).write(
              NodesCompanion(
                mastery: const Value(MasteryData.mastered),
                updatedAt: Value(now),
              ),
            );
            await syncMeta.markDirty(SyncEntities.node, nodeId, at: now);
          }
        }
      }

      if (errorId != null) {
        final row = await (db.select(
          db.errorRecords,
        )..where((row) => row.id.equals(errorId))).getSingleOrNull();
        if (row != null) {
          await (db.update(
            db.errorRecords,
          )..where((r) => r.id.equals(errorId))).write(
            ErrorRecordsCompanion(
              reviewCount: Value(row.reviewCount + 1),
              lastResult: Value(storedResult),
              lastReviewedAt: Value(now),
            ),
          );
          await syncMeta.markDirty(SyncEntities.errorRecord, errorId, at: now);
        }
      }

      // 手册 5.5：答错时节点回到易错。
      if (result == ReviewResult.wrong && nodeId != null) {
        await (db.update(
          db.nodes,
        )..where((row) => row.id.equals(nodeId))).write(
          NodesCompanion(
            mastery: const Value(MasteryData.fragile),
            updatedAt: Value(now),
          ),
        );
        await syncMeta.markDirty(SyncEntities.node, nodeId, at: now);
      }
    });
  }
}
