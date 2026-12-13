import 'package:drift/drift.dart';
import 'package:ulid/ulid.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../../../../core/db/tables.dart';
import '../domain/knowledge_node.dart';

class DriftNodeRepository extends BaseRepository implements NodeRepository {
  const DriftNodeRepository(super.db);

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) {
    return db
        .customSelect(
          '''
SELECT n.id, n.book_id, n.chapter_id, n.parent_id, n.level, n.title, n.summary,
       n.anchor_path, n.anchor_text, n.origin, n.mastery, n.deleted,
       (SELECT COUNT(*) FROM error_record e WHERE e.node_id = n.id) AS error_count
FROM node n
WHERE n.chapter_id = ? AND n.deleted = 0
ORDER BY n.rowid ASC
''',
          variables: [Variable.withString(chapterId)],
          readsFrom: {db.nodes, db.errorRecords},
        )
        .watch()
        .map((rows) => [for (final row in rows) _mapRow(row)]);
  }

  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) {
    return db
        .customSelect(
          '''
SELECT n.id, n.book_id, n.chapter_id, n.parent_id, n.level, n.title, n.summary,
       n.anchor_path, n.anchor_text, n.origin, n.mastery, n.deleted,
       (SELECT COUNT(*) FROM error_record e WHERE e.node_id = n.id) AS error_count
FROM node n
WHERE n.book_id = ? AND n.deleted = 0
ORDER BY n.rowid ASC
''',
          variables: [Variable.withString(bookId)],
          readsFrom: {db.nodes, db.errorRecords},
        )
        .watch()
        .map((rows) => [for (final row in rows) _mapRow(row)]);
  }

  KnowledgeNode _mapRow(QueryRow row) {
    return KnowledgeNode(
      id: row.read<String>('id'),
      bookId: row.read<String>('book_id'),
      chapterId: row.read<String>('chapter_id'),
      parentId: row.readNullable<String>('parent_id'),
      level: row.read<int>('level'),
      title: row.read<String>('title'),
      summary: row.readNullable<String>('summary'),
      anchorPath: row.read<String>('anchor_path'),
      anchorText: row.readNullable<String>('anchor_text'),
      origin: _originOf(row.read<String>('origin')),
      mastery: _masteryOf(row.read<String>('mastery')),
      errorCount: row.read<int>('error_count'),
      deleted: row.read<int>('deleted') == 1,
    );
  }

  @override
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  }) async {
    await transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      // 先记录将被物理删除的节点（含级联删除的后代），供另一端同步删除。
      final removed = await db
          .customSelect(
            '''
WITH RECURSIVE subtree(id) AS (
  SELECT id FROM node
  WHERE chapter_id = ? AND origin = 'extract' AND deleted = 0
  UNION
  SELECT n.id FROM node n JOIN subtree s ON n.parent_id = s.id
)
SELECT id FROM subtree
''',
            variables: [Variable.withString(chapterId)],
            readsFrom: {db.nodes},
          )
          .get();
      final removedIds = [for (final row in removed) row.read<String>('id')];
      if (removedIds.isNotEmpty) {
        await syncMeta.markAllDirty(
          SyncEntities.node,
          removedIds,
          at: now,
        );
        // 节点删除会把关联错题的 node_id 置空，错题也要同步。
        final errors = await (db.selectOnly(db.errorRecords)
              ..addColumns([db.errorRecords.id])
              ..where(db.errorRecords.nodeId.isIn(removedIds)))
            .get();
        await syncMeta.markAllDirty(
          SyncEntities.errorRecord,
          errors.map((row) => row.read(db.errorRecords.id)!),
          at: now,
        );
        // 复习记录与变式题随节点级联删除，需要同步到其他设备。
        final logs = await (db.selectOnly(db.reviewLogs)
              ..addColumns([db.reviewLogs.id])
              ..where(db.reviewLogs.nodeId.isIn(removedIds)))
            .get();
        await syncMeta.markAllDirty(
          SyncEntities.reviewLog,
          logs.map((row) => row.read(db.reviewLogs.id)!),
          at: now,
        );
        final variants = await (db.selectOnly(db.variants)
              ..addColumns([db.variants.id])
              ..where(db.variants.nodeId.isIn(removedIds)))
            .get();
        await syncMeta.markAllDirty(
          SyncEntities.variant,
          variants.map((row) => row.read(db.variants.id)!),
          at: now,
        );
      }

      // 只清理未被软删除的 AI 节点，保留 deleted=1 的墓碑，防止重建。
      await (db.delete(db.nodes)..where(
            (row) =>
                row.chapterId.equals(chapterId) &
                row.origin.equalsValue(NodeOriginData.extract) &
                row.deleted.equals(0),
          ))
          .go();

      if (nodes.isEmpty) {
        return;
      }

      // 已被用户删除的节点按指纹跳过，重新抽取不再生成。
      final tombstones = await (db.select(db.nodes)
            ..where(
              (row) =>
                  row.chapterId.equals(chapterId) & row.deleted.equals(1),
            ))
          .get();
      final deletedFingerprints = {
        for (final row in tombstones)
          _fingerprint(row.title, row.anchorText),
      };
      final kept = <ExtractedKnowledgeNode>[
        for (final node in nodes)
          if (!deletedFingerprints.contains(_fingerprint(node.title, node.anchorText)))
            node,
      ];
      if (kept.isEmpty) {
        return;
      }

      final ids = [for (final _ in kept) Ulid().toString()];
      final parentIds = <String?>[];
      for (var index = 0; index < kept.length; index++) {
        final level = _clampLevel(kept[index].level);
        String? parentId;
        for (var previous = index - 1; previous >= 0; previous--) {
          if (_clampLevel(kept[previous].level) == level - 1) {
            parentId = ids[previous];
            break;
          }
        }
        parentIds.add(level <= 1 ? null : parentId);
      }

      await db.batch((batch) {
        batch.insertAll(db.nodes, [
          for (var index = 0; index < kept.length; index++)
            NodesCompanion.insert(
              id: ids[index],
              bookId: bookId,
              chapterId: chapterId,
              parentId: Value(parentIds[index]),
              level: _clampLevel(kept[index].level),
              title: _requiredText(kept[index].title, '未命名知识点'),
              summary: Value(_optionalText(kept[index].summary)),
              anchorPath: anchorPath,
              anchorText: Value(_optionalText(kept[index].anchorText)),
              origin: NodeOriginData.extract,
              createdAt: now,
              updatedAt: now,
            ),
        ]);
      });
      await syncMeta.markAllDirty(SyncEntities.node, ids, at: now);
    });
  }

  @override
  Future<KnowledgeNode> addManual({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required String title,
    String? summary,
  }) async {
    final id = Ulid().toString();
    final now = DateTime.now().millisecondsSinceEpoch;
    final normalizedTitle = _requiredText(title, '未命名知识点');
    final normalizedSummary = _optionalText(summary);

    await transaction(() async {
      await db
          .into(db.nodes)
          .insert(
            NodesCompanion.insert(
              id: id,
              bookId: bookId,
              chapterId: chapterId,
              level: 3,
              title: normalizedTitle,
              summary: Value(normalizedSummary),
              anchorPath: anchorPath,
              origin: NodeOriginData.user_kept,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await syncMeta.markDirty(SyncEntities.node, id, at: now);
    });

    return KnowledgeNode(
      id: id,
      bookId: bookId,
      chapterId: chapterId,
      level: 3,
      title: normalizedTitle,
      summary: normalizedSummary,
      anchorPath: anchorPath,
      origin: KnowledgeOrigin.userKept,
    );
  }

  @override
  Future<void> softDeleteNode(String id) async {
    await _setDeletedForSubtree(id, deleted: true);
  }

  @override
  Future<void> restoreNode(String id) async {
    await _setDeletedForSubtree(id, deleted: false);
  }

  @override
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (db.update(db.nodes)..where((row) => row.id.equals(id))).write(
        NodesCompanion(
          anchorText: Value(anchorText.trim()),
          anchorPage: Value(anchorPage),
          updatedAt: Value(now),
        ),
      );
      await syncMeta.markDirty(SyncEntities.node, id, at: now);
    });
  }

  Future<void> _setDeletedForSubtree(String rootId, {required bool deleted}) async {
    await transaction(() async {
      final rows = await db.customSelect(
        '''
WITH RECURSIVE subtree(id) AS (
  SELECT ?
  UNION
  SELECT n.id FROM node n JOIN subtree s ON n.parent_id = s.id
)
SELECT id FROM subtree
''',
        variables: [Variable.withString(rootId)],
        readsFrom: {db.nodes},
      ).get();
      final ids = rows.map((row) => row.read<String>('id')).toList();
      if (ids.isEmpty) {
        return;
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      await (db.update(db.nodes)..where((row) => row.id.isIn(ids))).write(
        NodesCompanion(
          deleted: Value(deleted ? 1 : 0),
          updatedAt: Value(now),
        ),
      );
      await syncMeta.markAllDirty(SyncEntities.node, ids, at: now);
    });
  }

  KnowledgeOrigin _originOf(String value) {
    return switch (value) {
      'toc' => KnowledgeOrigin.toc,
      'extract' => KnowledgeOrigin.extract,
      'user_kept' => KnowledgeOrigin.userKept,
      _ => KnowledgeOrigin.extract,
    };
  }

  KnowledgeMastery _masteryOf(String value) {
    return switch (value) {
      'unlearned' => KnowledgeMastery.unlearned,
      'learning' => KnowledgeMastery.learning,
      'fragile' => KnowledgeMastery.fragile,
      'mastered' => KnowledgeMastery.mastered,
      _ => KnowledgeMastery.unlearned,
    };
  }

  int _clampLevel(int level) {
    if (level < 1) {
      return 1;
    }
    if (level > 3) {
      return 3;
    }
    return level;
  }

  String _requiredText(String value, String fallback) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }

  String? _optionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// 标题 + 锚点的归一化指纹，用于识别「同一个候选节点」。
  String _fingerprint(String title, String? anchorText) {
    return '${_normalize(title)}|${_normalize(anchorText ?? '')}';
  }

  String _normalize(String text) {
    return text
        .replaceAll(
          RegExp(
            r"[\s\u3000\u00A0，。、；：！？…—–·“”‘’（）《》〈〉【】「」『』,.;:!?()\[\]{}'`~@#$%^&*+=|\\/<>_-]+",
          ),
          '',
        )
        .toLowerCase();
  }
}
