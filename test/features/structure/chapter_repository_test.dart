import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftChapterRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = DriftChapterRepository(database);
  });

  tearDown(() => database.close());

  Future<void> seed() async {
    const now = 1700000000000;
    await database
        .into(database.books)
        .insert(
          BooksCompanion.insert(
            id: 'book-1',
            title: '刑法学',
            format: BookFormatData.epub,
            filePath: '/tmp/book.epub',
            fileHash: 'hash-1',
            createdAt: now,
            updatedAt: now,
          ),
        );

    const chapters = [
      (id: 'ch-1', title: '第一章 总则', level: 1, parentId: null, ordinal: 1),
      (id: 'ch-2', title: '第一节 范围', level: 2, parentId: 'ch-1', ordinal: 2),
      (id: 'ch-3', title: '第二节 效力', level: 2, parentId: 'ch-1', ordinal: 3),
    ];
    for (final chapter in chapters) {
      await database
          .into(database.chapters)
          .insert(
            ChaptersCompanion.insert(
              id: chapter.id,
              bookId: 'book-1',
              parentId: Value(chapter.parentId),
              level: chapter.level,
              ordinal: chapter.ordinal,
              title: chapter.title,
              path: chapter.title,
            ),
          );
    }

    await database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: 'node-1',
            bookId: 'book-1',
            chapterId: 'ch-2',
            level: 1,
            title: '属地原则',
            anchorPath: '第一章 总则/第一节 范围',
            origin: NodeOriginData.toc,
            errorCount: const Value(2),
            createdAt: now,
            updatedAt: now,
          ),
        );

    for (var index = 0; index < 2; index++) {
      await database
          .into(database.errorRecords)
          .insert(
            ErrorRecordsCompanion.insert(
              id: 'error-$index',
              bookId: 'book-1',
              nodeId: const Value('node-1'),
              question: '题目 $index',
              inputMethod: InputMethodData.manual,
              occurredAt: now,
              createdAt: now,
            ),
          );
    }
  }

  test('章节列表带出每节错题数量', () async {
    await seed();

    final chapters = await repository.watchByBook('book-1').first;

    expect(chapters.map((chapter) => chapter.title), [
      '第一章 总则',
      '第一节 范围',
      '第二节 效力',
    ]);
    expect(chapters.map((chapter) => chapter.errorCount), [0, 2, 0]);
    expect(chapters[1].parentId, 'ch-1');
  });

  test('章节列表带出每节知识点数量', () async {
    await seed();

    final chapters = await repository.watchByBook('book-1').first;

    expect(chapters.map((chapter) => chapter.knowledgeCount), [0, 1, 0]);
  });

  test('新增错题后计数跟随更新', () async {
    await seed();
    final emissions = <List<ChapterSummary>>[];
    final subscription = repository.watchByBook('book-1').listen(emissions.add);
    await pumpEventQueue();

    await database
        .into(database.errorRecords)
        .insert(
          ErrorRecordsCompanion.insert(
            id: 'error-extra',
            bookId: 'book-1',
            nodeId: const Value('node-1'),
            question: '新错题',
            inputMethod: InputMethodData.manual,
            occurredAt: 1700000001000,
            createdAt: 1700000001000,
          ),
        );
    await pumpEventQueue();

    expect(emissions.last.firstWhere((c) => c.id == 'ch-2').errorCount, 3);
    await subscription.cancel();
  });
}
