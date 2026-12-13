import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/error_ring_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftErrorRingRepository rings;

  final day1 = DateTime(2026, 12, 1, 10);
  final day1Noon = DateTime(2026, 12, 1, 18);
  final day2 = DateTime(2026, 12, 2, 9);

  String localDay(DateTime time) {
    final month = time.month.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    return '${time.year}-$month-$day';
  }

  setUp(() async {
    database = AppDatabase.memory();
    rings = DriftErrorRingRepository(database);

    for (final book in [('book-1', '刑法学'), ('book-2', '民法学')]) {
      await database
          .into(database.books)
          .insert(
            BooksCompanion.insert(
              id: book.$1,
              title: book.$2,
              format: BookFormatData.txt,
              filePath: '/books/${book.$1}.txt',
              fileHash: 'hash-${book.$1}',
              createdAt: 1,
              updatedAt: 1,
            ),
          );
    }
    await database
        .into(database.chapters)
        .insert(
          ChaptersCompanion.insert(
            id: 'ch-1',
            bookId: 'book-1',
            level: 1,
            ordinal: 1,
            title: '第一章',
            path: '第一章',
          ),
        );
    for (final node in [
      ('n1', 'book-1', 'ch-1', '犯罪故意'),
      ('n2', 'book-1', 'ch-1', '犯罪过失'),
      ('n3', 'book-2', 'ch-1', '合同效力'),
    ]) {
      await database
          .into(database.nodes)
          .insert(
            NodesCompanion.insert(
              id: node.$1,
              bookId: node.$2,
              chapterId: node.$3,
              level: 3,
              title: node.$4,
              anchorPath: '第一章/${node.$4}',
              origin: NodeOriginData.extract,
              createdAt: 1,
              updatedAt: 1,
            ),
          );
    }
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> insertError({
    required String bookId,
    String? nodeId,
    required DateTime at,
  }) {
    return database
        .into(database.errorRecords)
        .insert(
          ErrorRecordsCompanion.insert(
            id: 'e-$bookId-${nodeId ?? 'none'}-${at.millisecondsSinceEpoch}',
            bookId: bookId,
            nodeId: Value(nodeId),
            question: '题干',
            inputMethod: InputMethodData.manual,
            occurredAt: at.millisecondsSinceEpoch,
            createdAt: at.millisecondsSinceEpoch,
          ),
        );
  }

  test('按节点与本地日期聚合，结果与错题记录一致', () async {
    await insertError(bookId: 'book-1', nodeId: 'n1', at: day1);
    await insertError(bookId: 'book-1', nodeId: 'n1', at: day1Noon);
    await insertError(bookId: 'book-1', nodeId: 'n1', at: day2);
    await insertError(bookId: 'book-1', nodeId: 'n2', at: day1);

    final result = await rings.watchByBook('book-1').first;
    final byNode = {for (final ring in result) ring.nodeId: ring};

    expect(byNode.keys, unorderedEquals(['n1', 'n2']));
    expect(byNode['n1']!.total, 3);
    expect(byNode['n1']!.activeDays, 2);
    expect(byNode['n1']!.days.map((item) => item.day), [
      localDay(day1),
      localDay(day2),
    ]);
    expect(byNode['n1']!.days.map((item) => item.count), [2, 1]);
    expect(byNode['n2']!.total, 1);
  });

  test('排除待归类错题与其他书籍', () async {
    await insertError(bookId: 'book-1', nodeId: 'n1', at: day1);
    await insertError(bookId: 'book-1', at: day1);
    await insertError(bookId: 'book-2', nodeId: 'n3', at: day1);

    final result = await rings.watchByBook('book-1').first;

    expect(result.map((ring) => ring.nodeId), ['n1']);
    expect(result.single.total, 1);
  });
}
