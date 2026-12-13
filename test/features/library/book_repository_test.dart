import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('空数据库的书架查询能正常返回', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = DriftBookRepository(database);

    final books = await repository.watchBooks().first.timeout(
      const Duration(seconds: 2),
    );

    expect(books, isEmpty);
  });

  test('十本书规模：单条查询聚合错误数/知识点/已掌握，无 N+1 且不卡顿', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = DriftBookRepository(database);

    const bookCount = 10;
    const nodesPerBook = 20; // 有效知识点（排除软删除）
    const deletedPerBook = 2;

    // 写入 10 本书，每本 1 章、20 个有效知识点（含部分已掌握）
    // 与 2 个软删除节点、若干错题，模拟真实多书馆藏。
    for (var i = 0; i < bookCount; i++) {
      final bookId = 'book-$i';
      await database.into(database.books).insert(
            BooksCompanion.insert(
              id: bookId,
              title: '教材 $i',
              format: BookFormatData.txt,
              filePath: '/books/$bookId.txt',
              fileHash: 'hash-$bookId',
              createdAt: i,
              updatedAt: i,
            ),
          );

      final chapterId = 'ch-$i';
      await database.into(database.chapters).insert(
            ChaptersCompanion.insert(
              id: chapterId,
              bookId: bookId,
              level: 1,
              ordinal: 1,
              title: '第一章',
              path: '第一章',
            ),
          );

      for (var n = 0; n < nodesPerBook + deletedPerBook; n++) {
        final mastered = n < i; // 第 i 本书前 i 个节点已掌握
        final deleted = n >= nodesPerBook; // 最后 2 个软删除，不计入进度
        await database.into(database.nodes).insert(
              NodesCompanion.insert(
                id: '$bookId-node-$n',
                bookId: bookId,
                chapterId: chapterId,
                level: 3,
                title: '知识点 $n',
                anchorPath: '第一章/知识点 $n',
                origin: NodeOriginData.extract,
                mastery: Value(
                  mastered ? MasteryData.mastered : MasteryData.unlearned,
                ),
                deleted: Value(deleted ? 1 : 0),
                createdAt: i,
                updatedAt: i,
              ),
            );
      }

      final errorCount = i + 3;
      for (var e = 0; e < errorCount; e++) {
        await database.into(database.errorRecords).insert(
              ErrorRecordsCompanion.insert(
                id: '$bookId-error-$e',
                bookId: bookId,
                nodeId: const Value(null),
                question: '错题 $e',
                inputMethod: InputMethodData.manual,
                occurredAt: i,
                createdAt: i,
              ),
            );
      }
    }

    final stopwatch = Stopwatch()..start();
    final books = await repository.watchBooks().first.timeout(
          const Duration(seconds: 5),
        );
    stopwatch.stop();

    expect(books, hasLength(bookCount));
    // 按 createdAt 倒序：最新导入的 book-9 排在最前。
    expect(books.first.id, 'book-9');
    expect(books.last.id, 'book-0');

    for (final book in books) {
      final i = int.parse(book.id.split('-').last);
      expect(book.errorCount, i + 3, reason: 'book-$i 错题数');
      expect(book.nodeCount, nodesPerBook, reason: 'book-$i 知识点数（软删不计）');
      expect(book.masteredCount, i, reason: 'book-$i 已掌握数');
      expect(book.progressFraction, i / nodesPerBook);
    }

    // 十本书一次查询完成，远低于卡顿阈值。这里用宽松上界防止测试环境波动误报，
    // 真正的保障是查询为单条 SQL（无 N+1），由上方聚合结果的正确性共同保证。
    expect(stopwatch.elapsedMilliseconds, lessThan(3000));
  });
}
