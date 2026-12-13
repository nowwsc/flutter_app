import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/search/data/error_search_repository.dart';
import 'package:cuoti_wisdom_tree/features/search/domain/error_search.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftErrorSearchRepository repository;

  int at(int year, int month, int day) =>
      DateTime(year, month, day).millisecondsSinceEpoch;

  setUp(() async {
    database = AppDatabase.memory();
    repository = DriftErrorSearchRepository(database);

    await database.batch((batch) {
      batch.insertAll(database.books, [
        BooksCompanion.insert(
          id: 'b1',
          title: '刑法学',
          format: BookFormatData.txt,
          filePath: '/books/b1.txt',
          fileHash: 'h1',
          createdAt: 1,
          updatedAt: 1,
        ),
        BooksCompanion.insert(
          id: 'b2',
          title: '民法总论',
          format: BookFormatData.txt,
          filePath: '/books/b2.txt',
          fileHash: 'h2',
          createdAt: 1,
          updatedAt: 1,
        ),
      ]);
      batch.insertAll(database.chapters, [
        ChaptersCompanion.insert(
          id: 'c1',
          bookId: 'b1',
          level: 1,
          ordinal: 1,
          title: '第一章 犯罪构成',
          path: '第一章 犯罪构成',
        ),
        ChaptersCompanion.insert(
          id: 'c2',
          bookId: 'b1',
          level: 1,
          ordinal: 2,
          title: '第二章 共犯',
          path: '第二章 共犯',
        ),
        ChaptersCompanion.insert(
          id: 'c3',
          bookId: 'b2',
          level: 1,
          ordinal: 1,
          title: '第一章 民事法律行为',
          path: '第一章 民事法律行为',
        ),
      ]);
      batch.insertAll(database.nodes, [
        for (final (id, book, chapter, title) in [
          ('n1', 'b1', 'c1', '犯罪故意'),
          ('n2', 'b1', 'c2', '共同犯罪'),
          ('n3', 'b2', 'c3', '意思表示'),
        ])
          NodesCompanion.insert(
            id: id,
            bookId: book,
            chapterId: chapter,
            level: 3,
            title: title,
            anchorPath: chapter,
            origin: NodeOriginData.extract,
            createdAt: 1,
            updatedAt: 1,
          ),
      ]);
      batch.insertAll(database.errorRecords, [
        ErrorRecordsCompanion.insert(
          id: 'e1',
          bookId: 'b1',
          nodeId: const Value('n1'),
          question: '犯罪故意包括哪些要素',
          userAnswer: Value('直接故意与间接故意'),
          correctAnswer: Value('认识因素与意志因素'),
          errorType: const Value('概念混淆'),
          inputMethod: InputMethodData.manual,
          occurredAt: at(2026, 1, 10),
          createdAt: 1,
        ),
        ErrorRecordsCompanion.insert(
          id: 'e2',
          bookId: 'b1',
          nodeId: const Value('n2'),
          question: '共犯的成立条件',
          userAnswer: Value('两人以上'),
          correctAnswer: Value('共同故意与共同行为'),
          errorType: const Value('计算失误'),
          inputMethod: InputMethodData.manual,
          occurredAt: at(2026, 6, 1),
          createdAt: 1,
        ),
        ErrorRecordsCompanion.insert(
          id: 'e3',
          bookId: 'b2',
          nodeId: const Value('n3'),
          question: '意思表示错误的类型',
          userAnswer: Value('重大误解'),
          correctAnswer: Value('内容错误与表示错误'),
          errorType: const Value('概念混淆'),
          inputMethod: InputMethodData.manual,
          occurredAt: at(2026, 12, 1),
          createdAt: 1,
        ),
        ErrorRecordsCompanion.insert(
          id: 'e4',
          bookId: 'b2',
          question: '尚未归类的题目',
          userAnswer: Value('未知'),
          correctAnswer: Value('未知'),
          inputMethod: InputMethodData.manual,
          occurredAt: at(2026, 12, 10),
          createdAt: 1,
        ),
      ]);
    });
  });

  tearDown(() async {
    await database.close();
  });

  Future<List<String>> ids(ErrorSearchQuery query) async {
    final hits = await repository.search(query);
    return [for (final hit in hits) hit.record.id];
  }

  test('关键词命中题干', () async {
    expect(await ids(const ErrorSearchQuery(keyword: '故意包括')), ['e1']);
  });

  test('关键词命中知识点与章节标题', () async {
    // 「共犯」同时出现在第二章标题与该章错题题干中，仍只返回一条。
    expect(await ids(const ErrorSearchQuery(keyword: '共犯')), ['e2']);
    expect(await ids(const ErrorSearchQuery(keyword: '民事法律行为')), ['e3']);
  });

  test('按书籍筛选', () async {
    expect(await ids(const ErrorSearchQuery(bookId: 'b1')), ['e2', 'e1']);
  });

  test('按章节筛选', () async {
    expect(await ids(const ErrorSearchQuery(chapterId: 'c2')), ['e2']);
  });

  test('按知识点筛选', () async {
    expect(await ids(const ErrorSearchQuery(nodeId: 'n3')), ['e3']);
  });

  test('按错误类型筛选', () async {
    expect(await ids(const ErrorSearchQuery(
      errorType: ErrorType.conceptConfusion,
    )), ['e3', 'e1']);
  });

  test('按时间范围筛选', () async {
    expect(
      await ids(ErrorSearchQuery(from: DateTime(2026, 11, 1))),
      ['e4', 'e3'],
    );
  });

  test('关键词与多维筛选组合', () async {
    expect(
      await ids(
        ErrorSearchQuery(
          keyword: '意思',
          bookId: 'b2',
          errorType: ErrorType.conceptConfusion,
          from: DateTime(2026, 1, 1),
        ),
      ),
      ['e3'],
    );
  });

  test('无关键词与筛选时不查询', () async {
    expect(await ids(const ErrorSearchQuery()), isEmpty);
  });

  test('LIKE 通配符按字面处理', () async {
    expect(await ids(const ErrorSearchQuery(keyword: '%')), isEmpty);
  });

  test('结果带出书籍、章节与知识点，可按两级分组', () async {
    final hits = await repository.search(const ErrorSearchQuery(keyword: '错误'));
    expect(hits, hasLength(1));

    final groups = groupSearchHits(hits);
    expect(groups.map((group) => group.bookTitle), ['民法总论']);
    expect(groups.single.nodes.single.title, '意思表示');
    expect(groups.single.nodes.single.node?.id, 'n3');
    expect(groups.single.nodes.single.hits.single.chapterTitle, '第一章 民事法律行为');
  });

  test('未挂知识点的错题归入待归类分组', () async {
    final hits = await repository.search(const ErrorSearchQuery(bookId: 'b2'));
    final groups = groupSearchHits(hits);
    final titles = [
      for (final node in groups.single.nodes) node.title,
    ];
    expect(titles, containsAll(['意思表示', '待归类']));
  });
}
