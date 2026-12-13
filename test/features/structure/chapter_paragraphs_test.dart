import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory workspace;
  late AppDatabase database;
  late DriftChapterRepository chapters;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_chapter_');
    database = AppDatabase.memory();
    chapters = DriftChapterRepository(database);

    final file = File(p.join(workspace.path, 'book.txt'));
    await file.writeAsString('第一章 总则\n第一条 正文内容。\n');
    await DriftBookRepository(database).insertBook(
      NewBook(
        id: 'book-1',
        title: '测试教材',
        format: BookFormat.txt,
        filePath: file.path,
        fileHash: 'hash-chapter-para',
        createdAt: 1700000000000,
      ),
    );
  });

  tearDown(() async {
    await database.close();
    await workspace.delete(recursive: true);
  });

  test('解析产出的原文段落可落库并读回', () async {
    await chapters.replaceForBook('book-1', const [
      ChapterNode(
        title: '第一章 总则',
        level: 1,
        ordinal: 1,
        path: '第一章',
        paragraphs: ['第一条 正文内容。', '第二条 合同因欺诈而可撤销。'],
      ),
      ChapterNode(
        title: '第二章 分则',
        level: 1,
        ordinal: 2,
        path: '第二章',
      ),
    ]);

    final list = await chapters.watchByBook('book-1').first;
    expect(list, hasLength(2));
    expect(list.first.paragraphs, [
      '第一条 正文内容。',
      '第二条 合同因欺诈而可撤销。',
    ]);
    expect(list.last.paragraphs, isEmpty);

    final single = await chapters.watchById(list.first.id).first;
    expect(single?.paragraphs, list.first.paragraphs);
    expect(single?.title, '第一章 总则');
  });

  test('章节不存在时 watchById 返回 null', () async {
    expect(await chapters.watchById('missing').first, isNull);
  });
}
