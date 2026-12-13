import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../../../../core/db/tables.dart';
import '../domain/book.dart';

class DriftBookRepository extends BaseRepository implements BookRepository {
  const DriftBookRepository(super.db);

  @override
  Stream<List<BookSummary>> watchBooks() {
    // 单条语句完成书架全部聚合：错题数、知识点数、已掌握数各用关联子查询，
    // 避免多表 LEFT JOIN 产生笛卡儿积膨胀，也避免每本书单独查询的 N+1。
    // 子查询走 idx_error_book(book_id) 与 idx_node_book(book_id) 索引，
    // 十本书规模下仍是常数级开销，保证书架滚动不卡顿。
    return db
        .customSelect(
          '''
SELECT b.id, b.title, b.author, b.format, b.parse_status,
       (SELECT COUNT(*) FROM error_record e WHERE e.book_id = b.id) AS error_count,
       (SELECT COUNT(*) FROM node n WHERE n.book_id = b.id AND n.deleted = 0) AS node_count,
       (SELECT COUNT(*) FROM node n
          WHERE n.book_id = b.id AND n.deleted = 0 AND n.mastery = 'mastered') AS mastered_count
FROM book b
ORDER BY b.created_at DESC
''',
          readsFrom: {db.books, db.errorRecords, db.nodes},
        )
        .watch()
        .map((rows) => rows.map(_rowToSummary).toList());
  }

  BookSummary _rowToSummary(QueryRow row) {
    return BookSummary(
      id: row.read<String>('id'),
      title: row.read<String>('title'),
      author: row.readNullable<String>('author'),
      format: BookFormat.values.byName(row.read<String>('format')),
      parseStatus:
          BookParseStatus.values.byName(row.read<String>('parse_status')),
      errorCount: row.read<int>('error_count'),
      nodeCount: row.read<int>('node_count'),
      masteredCount: row.read<int>('mastered_count'),
    );
  }

  @override
  Future<String?> findBookIdByFileHash(String fileHash) async {
    final book = await (db.select(
      db.books,
    )..where((row) => row.fileHash.equals(fileHash))).getSingleOrNull();
    return book?.id;
  }

  @override
  Future<void> insertBook(NewBook book) async {
    await transaction(() async {
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              id: book.id,
              title: book.title,
              format: BookFormatData.values.byName(book.format.name),
              filePath: book.filePath,
              fileHash: book.fileHash,
              createdAt: book.createdAt,
              updatedAt: book.createdAt,
            ),
          );
      await syncMeta.markDirty(
        SyncEntities.book,
        book.id,
        at: book.createdAt,
      );
    });
  }

  @override
  Future<BookSource?> findSource(String bookId) async {
    final book = await (db.select(
      db.books,
    )..where((row) => row.id.equals(bookId))).getSingleOrNull();
    if (book == null) {
      return null;
    }
    return BookSource(
      id: book.id,
      format: BookFormat.values.byName(book.format.name),
      filePath: book.filePath,
      parseStatus: BookParseStatus.values.byName(book.parseStatus.name),
    );
  }

  @override
  Future<void> updateParseResult(
    String bookId, {
    required BookParseStatus status,
    double? quality,
    String? title,
    String? author,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (db.update(db.books)..where((row) => row.id.equals(bookId))).write(
        BooksCompanion(
          parseStatus: Value(ParseStatusData.values.byName(status.name)),
          parseQuality: quality == null ? const Value.absent() : Value(quality),
          title: title == null ? const Value.absent() : Value(title),
          author: author == null ? const Value.absent() : Value(author),
          updatedAt: Value(now),
        ),
      );
      await syncMeta.markDirty(SyncEntities.book, bookId, at: now);
    });
  }
}
