import 'dart:convert';
import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/parse_book_use_case.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/extract_knowledge_use_case.dart';
import 'package:cuoti_wisdom_tree/services/parser/book_parser_factory.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:ulid/ulid.dart';

import '../../support/epub_fixture.dart';

void main() {
  late Directory workspace;
  late AppDatabase database;
  late DriftBookRepository books;
  late DriftChapterRepository chapters;
  late ParseBookUseCase parseBook;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_parse_test_');
    database = AppDatabase.memory();
    books = DriftBookRepository(database);
    chapters = DriftChapterRepository(database);
    parseBook = ParseBookUseCase(
      books: books,
      chapters: chapters,
      parsers: const BookParserFactory(),
    );
  });

  tearDown(() async {
    await database.close();
    await workspace.delete(recursive: true);
  });

  Future<String> write(String name, List<int> bytes) async {
    final file = File(p.join(workspace.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<String> insertBook({
    required String filePath,
    BookFormat format = BookFormat.epub,
  }) async {
    final bookId = Ulid().toString();
    await books.insertBook(
      NewBook(
        id: bookId,
        title: '待解析',
        format: format,
        filePath: filePath,
        fileHash: 'hash-$bookId',
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    return bookId;
  }

  test('解析 EPUB 后写入章节树并更新书籍状态', () async {
    final filePath = await write('criminal-law.epub', epub3WithNav());
    final bookId = await insertBook(filePath: filePath);

    final parsed = await parseBook(bookId);

    expect(parsed, isNotNull);
    expect(parsed!.chapters, hasLength(6));

    final book = await database.select(database.books).getSingle();
    expect(book.parseStatus, ParseStatusData.ready);
    expect(book.title, '刑法学');
    expect(book.author, '张三');
    expect(book.parseQuality, 1.0);

    final rows = await (database.select(
      database.chapters,
    )..orderBy([(row) => OrderingTerm.asc(row.ordinal)])).get();
    expect(rows, hasLength(6));
    expect(rows.map((row) => row.level), [1, 2, 3, 3, 1, 2]);
    expect(rows.first.parentId, isNull);
    expect(rows[1].parentId, rows.first.id);
    expect(rows[2].path, '第一篇 总论/第一章 刑法概说/第一节 刑法的概念');
  });

  test('重复解析同一本书不会残留旧章节', () async {
    final filePath = await write('criminal-law.epub', epub3WithNav());
    final bookId = await insertBook(filePath: filePath);

    await parseBook(bookId);
    await parseBook(bookId);

    final rows = await database.select(database.chapters).get();
    expect(rows, hasLength(6));
  });

  test('解析失败时把书籍标记为 failed', () async {
    final filePath = await write('broken.epub', [9, 9, 9, 9]);
    final bookId = await insertBook(filePath: filePath);

    await expectLater(parseBook(bookId), throwsA(anything));

    final book = await database.select(database.books).getSingle();
    expect(book.parseStatus, ParseStatusData.failed);
    expect(await database.select(database.chapters).get(), isEmpty);
  });

  test('TXT 书籍解析后生成章节并置为 ready', () async {
    final filePath = await write(
      'notes.txt',
      utf8.encode('第一章 总则\n正文内容。\n第二章 分则\n另一段正文。'),
    );
    final bookId = await insertBook(filePath: filePath, format: BookFormat.txt);

    final parsed = await parseBook(bookId);

    expect(parsed!.chapters.map((chapter) => chapter.title), [
      '第一章 总则',
      '第二章 分则',
    ]);

    final book = await database.select(database.books).getSingle();
    expect(book.parseStatus, ParseStatusData.ready);
    expect(await database.select(database.chapters).get(), hasLength(2));
  });

  test('书籍不存在时抛出明确错误', () async {
    await expectLater(parseBook('missing'), throwsA(isA<ParseBookException>()));
  });

  test('解析成功后自动触发一次知识点抽取', () async {
    final filePath = await write(
      'notes.txt',
      utf8.encode('第一章 总则\n正文内容。'),
    );
    final bookId = await insertBook(filePath: filePath, format: BookFormat.txt);

    final calls = <String>[];
    final parseBookWithExtract = ParseBookUseCase(
      books: books,
      chapters: chapters,
      parsers: const BookParserFactory(),
      extractor: (id) async {
        calls.add(id);
      },
    );

    final parsed = await parseBookWithExtract(bookId);
    expect(parsed, isNotNull);

    // 抽取是异步触发的，让出事件循环让回调执行。
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(calls, [bookId]);

    final book = await database.select(database.books).getSingle();
    expect(book.parseStatus, ParseStatusData.ready);
  });

  test('抽取未配置或失败时静默跳过，不影响解析 ready 状态', () async {
    final filePath = await write(
      'notes.txt',
      utf8.encode('第一章 总则\n正文内容。'),
    );
    final bookId = await insertBook(filePath: filePath, format: BookFormat.txt);

    final parseBookWithExtract = ParseBookUseCase(
      books: books,
      chapters: chapters,
      parsers: const BookParserFactory(),
      extractor: (id) async => throw KnowledgeExtractionException('未配置 AI'),
    );

    // 解析本身不抛错，ready 状态不受抽取失败影响。
    final parsed = await parseBookWithExtract(bookId);
    expect(parsed, isNotNull);

    await Future<void>.delayed(const Duration(milliseconds: 50));
    final book = await database.select(database.books).getSingle();
    expect(book.parseStatus, ParseStatusData.ready);
  });
}
