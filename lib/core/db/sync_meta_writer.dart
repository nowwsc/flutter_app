import 'package:drift/drift.dart';

import 'app_database.dart';

/// 写入数据时同步维护 sync_meta，作为增量同步的发件箱。
class SyncMetaWriter {
  const SyncMetaWriter(this.db);

  final AppDatabase db;

  /// 标记某条实体为待同步；同一实体重复修改只保留最新时间。
  Future<void> markDirty(String entity, String id, {int? at}) async {
    await db
        .into(db.syncMetas)
        .insertOnConflictUpdate(
          SyncMetasCompanion.insert(
            entity: entity,
            entityId: id,
            dirty: const Value(1),
            updatedAt: at ?? DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> markAllDirty(
    String entity,
    Iterable<String> ids, {
    int? at,
  }) async {
    final stamp = at ?? DateTime.now().millisecondsSinceEpoch;
    for (final id in ids) {
      await markDirty(entity, id, at: stamp);
    }
  }
}
