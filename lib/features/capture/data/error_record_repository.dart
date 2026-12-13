import 'package:drift/drift.dart';
import 'package:ulid/ulid.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../../../../core/db/tables.dart';
import '../domain/error_record.dart';

class DriftErrorRecordRepository extends BaseRepository
    implements ErrorRecordRepository {
  const DriftErrorRecordRepository(super.db);

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = Ulid().toString();
    final nodeId = draft.nodeId;

    await transaction(() async {
      await db
          .into(db.errorRecords)
          .insert(
            ErrorRecordsCompanion.insert(
              id: id,
              bookId: draft.bookId,
              nodeId: Value(nodeId),
              question: draft.question,
              userAnswer: Value(draft.userAnswer),
              correctAnswer: Value(draft.correctAnswer),
              errorType: Value(draft.errorType?.label),
              inputMethod: InputMethodData.values.byName(draft.inputMethod.name),
              originalImage: Value(draft.originalImage),
              ocrConfidence: Value(draft.ocrConfidence),
              occurredAt: now,
              createdAt: now,
            ),
          );
      await syncMeta.markDirty(SyncEntities.errorRecord, id, at: now);

      if (nodeId != null) {
        await _bumpNodeCache(nodeId, now);
      }
    });

    return ErrorRecord(
      id: id,
      bookId: draft.bookId,
      question: draft.question,
      userAnswer: draft.userAnswer,
      correctAnswer: draft.correctAnswer,
      inputMethod: draft.inputMethod,
      occurredAt: now,
      nodeId: nodeId,
      errorType: draft.errorType,
      originalImage: draft.originalImage,
      ocrConfidence: draft.ocrConfidence,
    );
  }

  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) {
    return (db.select(db.errorRecords)
          ..where((row) => row.nodeId.equals(nodeId))
          ..orderBy([(row) => OrderingTerm.desc(row.occurredAt)]))
        .watch()
        .map((rows) => [for (final row in rows) _toRecord(row)]);
  }

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (db.update(db.errorRecords)..where((row) => row.id.equals(id))).write(
        ErrorRecordsCompanion(
          question: Value(draft.question),
          userAnswer: Value(draft.userAnswer),
          correctAnswer: Value(draft.correctAnswer),
          errorType: Value(draft.errorType?.label),
        ),
      );
      await syncMeta.markDirty(SyncEntities.errorRecord, id, at: now);
    });
  }

  @override
  Future<void> delete(String id) async {
    await transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final row = await (db.select(
        db.errorRecords,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (row == null) {
        return;
      }

      // 删除错题会把复习记录上的 error_id 置空，需一并同步。
      final logs = await (db.selectOnly(db.reviewLogs)
            ..addColumns([db.reviewLogs.id])
            ..where(db.reviewLogs.errorId.equals(id)))
          .get();

      await (db.delete(db.errorRecords)..where((row) => row.id.equals(id))).go();
      // 物理删除后保留 sync_meta，导出时据此生成 delete 记录。
      await syncMeta.markDirty(SyncEntities.errorRecord, id, at: now);
      await syncMeta.markAllDirty(
        SyncEntities.reviewLog,
        logs.map((log) => log.read(db.reviewLogs.id)!),
        at: now,
      );

      final nodeId = row.nodeId;
      if (nodeId != null) {
        final node = await (db.select(
          db.nodes,
        )..where((row) => row.id.equals(nodeId))).getSingleOrNull();
        if (node != null) {
          await (db.update(db.nodes)..where((r) => r.id.equals(nodeId))).write(
            NodesCompanion(
              errorCount: Value(node.errorCount > 0 ? node.errorCount - 1 : 0),
              lastErrorAt: node.errorCount <= 1
                  ? const Value<int?>(null)
                  : Value(node.lastErrorAt),
              updatedAt: Value(now),
            ),
          );
          await syncMeta.markDirty(SyncEntities.node, nodeId, at: now);
        }
      }
    });
  }

  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async {
    if (nodeIds.isEmpty) {
      return const [];
    }
    final rows =
        await (db.select(db.errorRecords)
              ..where((row) => row.nodeId.isIn(nodeIds))
              ..orderBy([(row) => OrderingTerm.desc(row.occurredAt)]))
            .get();
    return [for (final row in rows) _toRecord(row)];
  }

  @override
  Future<void> saveDiagnosis(
    String id, {
    required ErrorType? errorType,
    required String? diagnosis,
    required String? advice,
    required String? anchorQuote,
    required double? confidence,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (db.update(db.errorRecords)..where((row) => row.id.equals(id))).write(
        ErrorRecordsCompanion(
          errorType: Value(errorType?.label),
          aiDiagnosis: Value(diagnosis),
          aiAdvice: Value(advice),
          aiAnchorQuote: Value(anchorQuote),
          aiConfidence: Value(confidence),
          diagnosisDoubt: const Value(0),
        ),
      );
      await syncMeta.markDirty(SyncEntities.errorRecord, id, at: now);
    });
  }

  @override
  Future<void> setDiagnosisDoubt(String id, bool doubt) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (db.update(db.errorRecords)..where((row) => row.id.equals(id))).write(
        ErrorRecordsCompanion(diagnosisDoubt: Value(doubt ? 1 : 0)),
      );
      await syncMeta.markDirty(SyncEntities.errorRecord, id, at: now);
    });
  }

  @override
  Future<ErrorRecord?> findById(String id) async {
    final row = await (db.select(
      db.errorRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toRecord(row);
  }

  ErrorRecord _toRecord(ErrorRecordEntry row) {
    return ErrorRecord(
      id: row.id,
      bookId: row.bookId,
      question: row.question,
      userAnswer: row.userAnswer ?? '',
      correctAnswer: row.correctAnswer ?? '',
      inputMethod: ErrorInputMethod.values.byName(row.inputMethod.name),
      occurredAt: row.occurredAt,
      nodeId: row.nodeId,
      errorType: _errorTypeOf(row.errorType),
      originalImage: row.originalImage,
      ocrConfidence: row.ocrConfidence,
      aiAdvice: row.aiAdvice,
      aiDiagnosis: row.aiDiagnosis,
      aiAnchorQuote: row.aiAnchorQuote,
      aiConfidence: row.aiConfidence,
      diagnosisDoubt: row.diagnosisDoubt != 0,
    );
  }

  /// error_type 以中文标签落库，未知标签按「其他」处理。
  ErrorType? _errorTypeOf(String? label) {
    if (label == null) {
      return null;
    }
    for (final type in ErrorType.values) {
      if (type.label == label) {
        return type;
      }
    }
    return ErrorType.other;
  }

  /// 节点冗余缓存：错误次数与最近错误时间随时更新；
  /// 按手册 5.5，仅「未学」在产生错题时迁移为「易错」，其余状态保持不变。
  Future<void> _bumpNodeCache(String nodeId, int now) async {
    final node = await (db.select(
      db.nodes,
    )..where((row) => row.id.equals(nodeId))).getSingleOrNull();
    if (node == null) {
      return;
    }

    await (db.update(db.nodes)..where((row) => row.id.equals(nodeId))).write(
      NodesCompanion(
        errorCount: Value(node.errorCount + 1),
        lastErrorAt: Value(now),
        mastery: node.mastery == MasteryData.unlearned
            ? const Value(MasteryData.fragile)
            : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
    await syncMeta.markDirty(SyncEntities.node, nodeId, at: now);
  }
}
