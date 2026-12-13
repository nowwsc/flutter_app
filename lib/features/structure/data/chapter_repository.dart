import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ulid/ulid.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../domain/chapter.dart';

class DriftChapterRepository extends BaseRepository
    implements ChapterRepository {
  const DriftChapterRepository(super.db);

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) {
    return db
        .customSelect(
          '''
SELECT c.id AS id, c.title AS title, c.level AS level,
       c.ordinal AS ordinal, c.path AS path, c.parent_id AS parent_id,
       c.start_page AS start_page, c.end_page AS end_page,
       c.paragraphs AS paragraphs,
       COUNT(DISTINCT n.id) AS knowledge_count,
       COUNT(DISTINCT e.id) AS error_count
FROM chapter c
LEFT JOIN node n ON n.chapter_id = c.id AND n.deleted = 0
LEFT JOIN error_record e ON e.node_id = n.id
WHERE c.book_id = ?
GROUP BY c.id
ORDER BY c.ordinal ASC
''',
          variables: [Variable.withString(bookId)],
          readsFrom: {db.chapters, db.nodes, db.errorRecords},
        )
        .watch()
        .map((rows) => [for (final row in rows) _toSummary(row)]);
  }

  @override
  Stream<ChapterSummary?> watchById(String chapterId) {
    return db
        .customSelect(
          '''
SELECT c.id AS id, c.title AS title, c.level AS level,
       c.ordinal AS ordinal, c.path AS path, c.parent_id AS parent_id,
       c.start_page AS start_page, c.end_page AS end_page,
       c.paragraphs AS paragraphs,
       (SELECT COUNT(*) FROM node n
         WHERE n.chapter_id = c.id AND n.deleted = 0) AS knowledge_count,
       (SELECT COUNT(*) FROM error_record e
         JOIN node n ON e.node_id = n.id
         WHERE n.chapter_id = c.id AND n.deleted = 0) AS error_count
FROM chapter c
WHERE c.id = ?
''',
          variables: [Variable.withString(chapterId)],
          readsFrom: {db.chapters, db.nodes, db.errorRecords},
        )
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toSummary(row));
  }

  ChapterSummary _toSummary(QueryRow row) {
    return ChapterSummary(
      id: row.read<String>('id'),
      title: row.read<String>('title'),
      level: row.read<int>('level'),
      ordinal: row.read<int>('ordinal'),
      path: row.read<String>('path'),
      parentId: row.readNullable<String>('parent_id'),
      startPage: row.readNullable<int>('start_page'),
      endPage: row.readNullable<int>('end_page'),
      errorCount: row.read<int>('error_count'),
      knowledgeCount: row.read<int>('knowledge_count'),
      paragraphs: _decodeParagraphs(row.readNullable<String>('paragraphs')),
    );
  }

  List<String> _decodeParagraphs(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return [
          for (final item in decoded)
            if (item is String) item,
        ];
      }
    } on FormatException {
      // 历史数据损坏时按无原文处理，不影响章节浏览。
    }
    return const [];
  }

  @override
  Future<void> replaceForBook(String bookId, List<ChapterNode> chapters) async {
    await transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      // 旧章节会被级联删除，先留下删除标记再重建。
      final existing = await (db.selectOnly(db.chapters)
            ..addColumns([db.chapters.id])
            ..where(db.chapters.bookId.equals(bookId)))
          .get();
      await syncMeta.markAllDirty(
        SyncEntities.chapter,
        existing.map((row) => row.read(db.chapters.id)!),
        at: now,
      );

      // 章节删除会级联清空节点，错题的 node_id 被置空，需要一并同步。
      final errors = await (db.selectOnly(db.errorRecords)
            ..addColumns([db.errorRecords.id])
            ..where(db.errorRecords.bookId.equals(bookId)))
          .get();
      await syncMeta.markAllDirty(
        SyncEntities.errorRecord,
        errors.map((row) => row.read(db.errorRecords.id)!),
        at: now,
      );

      // 节点也会随章节级联删除，其复习记录与变式题同样要产生删除标记。
      final nodes = await (db.selectOnly(db.nodes)
            ..addColumns([db.nodes.id])
            ..where(db.nodes.bookId.equals(bookId)))
          .get();
      final nodeIds = [for (final row in nodes) row.read(db.nodes.id)!];
      if (nodeIds.isNotEmpty) {
        final logs = await (db.selectOnly(db.reviewLogs)
              ..addColumns([db.reviewLogs.id])
              ..where(db.reviewLogs.nodeId.isIn(nodeIds)))
            .get();
        await syncMeta.markAllDirty(
          SyncEntities.reviewLog,
          logs.map((row) => row.read(db.reviewLogs.id)!),
          at: now,
        );
        final variants = await (db.selectOnly(db.variants)
              ..addColumns([db.variants.id])
              ..where(db.variants.nodeId.isIn(nodeIds)))
            .get();
        await syncMeta.markAllDirty(
          SyncEntities.variant,
          variants.map((row) => row.read(db.variants.id)!),
          at: now,
        );
      }

      await (db.delete(
        db.chapters,
      )..where((row) => row.bookId.equals(bookId))).go();

      if (chapters.isEmpty) {
        return;
      }

      final ids = [for (final _ in chapters) Ulid().toString()];
      await db.batch((batch) {
        batch.insertAll(db.chapters, [
          for (var index = 0; index < chapters.length; index++)
            ChaptersCompanion.insert(
              id: ids[index],
              bookId: bookId,
              parentId: Value(
                chapters[index].parentIndex == null
                    ? null
                    : ids[chapters[index].parentIndex!],
              ),
              level: chapters[index].level,
              ordinal: chapters[index].ordinal,
              title: chapters[index].title,
              path: chapters[index].path,
              startPage: Value(chapters[index].startPage),
              endPage: Value(chapters[index].endPage),
              paragraphs: Value(jsonEncode(chapters[index].paragraphs)),
            ),
        ]);
      });
      await syncMeta.markAllDirty(SyncEntities.chapter, ids, at: now);
    });
  }
}
