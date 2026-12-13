import 'dart:io';

import 'package:cuoti_wisdom_tree/services/parser/docx/docx_parser.dart';
import 'package:cuoti_wisdom_tree/services/parser/txt/txt_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/text_fixture.dart';

void main() {
  late Directory workspace;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_text_test_');
  });

  tearDown(() => workspace.delete(recursive: true));

  Future<String> write(String name, List<int> bytes) async {
    final file = File(p.join(workspace.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  group('TXT', () {
    const parser = TxtParser();
    const content =
        '前言\n\n第一章 总则\n第一条 正文内容。\n'
        '第二章 分则\n第二条 另一段正文。\n';

    test('UTF-8 TXT 按章节标题切分', () async {
      final path = await write('law.txt', utf8Txt(content));

      final parsed = await parser.parse(path);

      expect(parsed.chapters.map((chapter) => chapter.title), [
        '第一章 总则',
        '第二章 分则',
      ]);
      expect(parsed.chapters.first.paragraphs, ['第一条 正文内容。']);
      expect(parsed.chapters.last.paragraphs, ['第二条 另一段正文。']);
    });

    test('GBK TXT 自动识别编码', () async {
      final path = await write('law-gbk.txt', gbkTxt(content));

      final parsed = await parser.parse(path);

      expect(parsed.chapters.map((chapter) => chapter.title), [
        '第一章 总则',
        '第二章 分则',
      ]);
      expect(parsed.chapters.first.paragraphs, ['第一条 正文内容。']);
    });

    test('空文件给出可读错误', () async {
      final path = await write('empty.txt', []);

      await expectLater(parser.parse(path), throwsA(isA<TxtParseException>()));
    });
  });

  group('DOCX', () {
    const parser = DocxParser();

    test('按标题样式生成层级并读取书名', () async {
      final body = [
        docxParagraph('第一章 总则', headingLevel: 1),
        docxParagraph('正文第一段。'),
        docxParagraph('第一节 立法目的', headingLevel: 2),
        docxParagraph('正文第二段。'),
      ].join();
      final path = await write(
        'law.docx',
        docxDocument(body: body, title: '民法典讲义'),
      );

      final parsed = await parser.parse(path);

      expect(parsed.title, '民法典讲义');
      expect(parsed.chapters.map((chapter) => chapter.title), [
        '第一章 总则',
        '第一节 立法目的',
      ]);
      expect(parsed.chapters.map((chapter) => chapter.level), [1, 2]);
      expect(parsed.chapters.last.parentIndex, 0);
      expect(parsed.chapters.first.paragraphs, ['正文第一段。']);
      expect(parsed.chapters.last.paragraphs, ['正文第二段。']);
    });

    test('没有标题样式时按正文标题行兜底', () async {
      final body = [
        docxParagraph('第一章 总则'),
        docxParagraph('正文内容。'),
        docxParagraph('第二章 分则'),
        docxParagraph('正文内容。'),
      ].join();
      final path = await write('plain.docx', docxDocument(body: body));

      final parsed = await parser.parse(path);

      expect(parsed.chapters.map((chapter) => chapter.title), [
        '第一章 总则',
        '第二章 分则',
      ]);
      expect(parsed.chapters.first.paragraphs, ['正文内容。']);
    });

    test('损坏的 DOCX 给出可读错误', () async {
      final path = await write('broken.docx', [1, 2, 3]);

      await expectLater(parser.parse(path), throwsA(isA<DocxParseException>()));
    });
  });
}
