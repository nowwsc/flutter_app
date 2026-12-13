import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/sync_entities.dart';
import '../domain/sync_change.dart';

class SyncApplyResult {
  const SyncApplyResult({this.upserted = 0, this.deleted = 0});

  final int upserted;
  final int deleted;

  int get total => upserted + deleted;
}

abstract interface class SyncDeltaStore {
  /// 全部实体的最后同步时间与待推送标记。
  Future<Map<String, LocalSyncState>> localStates();

  /// 导出本机未推送的变更，物理删除在导出时推导为 delete。
  Future<List<SyncRecord>> exportPending();

  /// 应用合并后的远端变更，并同步更新 sync_meta。
  Future<SyncApplyResult> applyRemote(List<SyncRecord> records);

  /// 推送成功后清除 dirty，仅清除本次导出时的时间戳，避免覆盖并发修改。
  Future<void> markPushed(List<SyncRecord> records);

  /// 冲突提示使用的可读名称，例如《书名》或知识点标题。
  Future<String?> describe(String entity, String id);
}

class DriftSyncDeltaStore implements SyncDeltaStore {
  DriftSyncDeltaStore(this.db);

  final AppDatabase db;
  final Map<String, Set<String>> _columns = {};

  @override
  Future<Map<String, LocalSyncState>> localStates() async {
    final rows = await db.select(db.syncMetas).get();
    return {
      for (final row in rows)
        '${row.entity}:${row.entityId}': LocalSyncState(
          dirty: row.dirty != 0,
          updatedAt: row.updatedAt,
        ),
    };
  }

  @override
  Future<List<SyncRecord>> exportPending() async {
    final metas = await (db.select(
      db.syncMetas,
    )..where((row) => row.dirty.equals(1))).get();

    final records = <SyncRecord>[];
    for (final meta in metas) {
      final table = SyncEntities.tableNames[meta.entity];
      if (table == null) {
        continue;
      }
      final row = await db
          .customSelect(
            'SELECT * FROM $table WHERE id = ?',
            variables: [Variable.withString(meta.entityId)],
          )
          .getSingleOrNull();
      records.add(
        SyncRecord(
          entity: meta.entity,
          id: meta.entityId,
          operation: row == null ? SyncOperation.delete : SyncOperation.upsert,
          updatedAt: meta.updatedAt,
          row: row?.data,
        ),
      );
    }
    records.sort(
      (a, b) => SyncEntities.orderOf(a.entity).compareTo(
        SyncEntities.orderOf(b.entity),
      ),
    );
    return records;
  }

  @override
  Future<SyncApplyResult> applyRemote(List<SyncRecord> records) async {
    final applicable = [
      for (final record in records)
        if (SyncEntities.isKnown(record.entity) &&
            record.id.isNotEmpty &&
            (record.operation == SyncOperation.delete || record.row != null))
          record,
    ];
    if (applicable.isEmpty) {
      return const SyncApplyResult();
    }

    var upserted = 0;
    var deleted = 0;
    final touched = <String>{};

    await db.transaction(() async {
      // 增量包按实体分别导出，父子行可能跨批次到达，外键检查推迟到提交时。
      await db.customStatement('PRAGMA defer_foreign_keys = ON');

      final deletions = [
        for (final record in applicable)
          if (record.operation == SyncOperation.delete) record,
      ]..sort(
        (a, b) => SyncEntities.orderOf(b.entity).compareTo(
          SyncEntities.orderOf(a.entity),
        ),
      );
      for (final record in deletions) {
        final table = SyncEntities.tableNames[record.entity]!;
        await db.customStatement('DELETE FROM $table WHERE id = ?', [record.id]);
        deleted += 1;
        touched.add(record.entity);
      }

      final upserts = [
        for (final record in applicable)
          if (record.operation == SyncOperation.upsert) record,
      ]..sort(
        (a, b) => SyncEntities.orderOf(a.entity).compareTo(
          SyncEntities.orderOf(b.entity),
        ),
      );
      for (final record in upserts) {
        final table = SyncEntities.tableNames[record.entity]!;
        final row = Map<String, Object?>.of(record.row!);
        // 书籍文件与错题原图只在本机存在，跨设备同步时保留本地路径。
        if (record.entity == SyncEntities.book) {
          final localBook = await (db.select(
            db.books,
          )..where((item) => item.id.equals(record.id))).getSingleOrNull();
          if (localBook != null) {
            row['file_path'] = localBook.filePath;
            row['file_hash'] = localBook.fileHash;
          }
        } else if (record.entity == SyncEntities.errorRecord) {
          final localError = await (db.select(
            db.errorRecords,
          )..where((item) => item.id.equals(record.id))).getSingleOrNull();
          if (localError != null && localError.originalImage != null) {
            row['original_image'] = localError.originalImage;
          }
        }
        final columns = await _columnsOf(table);
        final keys = [
          'id',
          for (final key in row.keys)
            if (key != 'id' && columns.contains(key)) key,
        ];
        final assignments = [
          for (final key in keys)
            if (key != 'id') '$key = excluded.$key',
        ].join(', ');
        final placeholders = List.filled(keys.length, '?').join(', ');
        final variables = [
          Variable<Object>(record.id),
          for (final key in keys.skip(1)) Variable<Object>(row[key]),
        ];

        // 用 ON CONFLICT DO UPDATE 而非 INSERT OR REPLACE：
        // 后者会先删除旧行，触发外键级联，误删本地子表数据。
        final statement = assignments.isEmpty
            ? 'INSERT OR IGNORE INTO $table (${keys.join(', ')}) '
                  'VALUES ($placeholders)'
            : 'INSERT INTO $table (${keys.join(', ')}) '
                  'VALUES ($placeholders) '
                  'ON CONFLICT(id) DO UPDATE SET $assignments';
        await db.customInsert(statement, variables: variables);
        upserted += 1;
        touched.add(record.entity);
      }

      for (final record in applicable) {
        await db
            .into(db.syncMetas)
            .insertOnConflictUpdate(
              SyncMetasCompanion.insert(
                entity: record.entity,
                entityId: record.id,
                dirty: const Value(0),
                updatedAt: record.updatedAt,
              ),
            );
      }
    });

    // 绕过 drift 的写入 API，手动通知流式查询刷新。
    db.markTablesUpdated([for (final entity in touched) _tableOf(entity)]);
    return SyncApplyResult(upserted: upserted, deleted: deleted);
  }

  @override
  Future<void> markPushed(List<SyncRecord> records) async {
    if (records.isEmpty) {
      return;
    }
    await db.transaction(() async {
      for (final record in records) {
        await (db.update(db.syncMetas)..where(
              (row) =>
                  row.entity.equals(record.entity) &
                  row.entityId.equals(record.id) &
                  row.updatedAt.equals(record.updatedAt),
            ))
            .write(const SyncMetasCompanion(dirty: Value(0)));
      }
    });
  }

  @override
  Future<String?> describe(String entity, String id) async {
    switch (entity) {
      case SyncEntities.book:
        final row = await (db.select(
          db.books,
        )..where((item) => item.id.equals(id))).getSingleOrNull();
        return row == null ? null : '书籍《${row.title}》';
      case SyncEntities.chapter:
        final row = await (db.select(
          db.chapters,
        )..where((item) => item.id.equals(id))).getSingleOrNull();
        return row == null ? null : '章节「${row.title}」';
      case SyncEntities.node:
        final row = await (db.select(
          db.nodes,
        )..where((item) => item.id.equals(id))).getSingleOrNull();
        return row == null ? null : '知识点「${row.title}」';
      case SyncEntities.errorRecord:
        final row = await (db.select(
          db.errorRecords,
        )..where((item) => item.id.equals(id))).getSingleOrNull();
        if (row == null) {
          return null;
        }
        final question = row.question.trim();
        final clipped = question.length > 18
            ? '${question.substring(0, 18)}…'
            : question;
        return '错题「$clipped」';
      default:
        return null;
    }
  }

  Future<Set<String>> _columnsOf(String table) async {
    final cached = _columns[table];
    if (cached != null) {
      return cached;
    }
    final rows = await db.customSelect('PRAGMA table_info($table)').get();
    final columns = {for (final row in rows) row.read<String>('name')};
    _columns[table] = columns;
    return columns;
  }

  TableInfo _tableOf(String entity) {
    return switch (entity) {
      SyncEntities.book => db.books,
      SyncEntities.chapter => db.chapters,
      SyncEntities.node => db.nodes,
      SyncEntities.errorRecord => db.errorRecords,
      SyncEntities.reviewLog => db.reviewLogs,
      SyncEntities.variant => db.variants,
      _ => db.syncMetas,
    };
  }
}
