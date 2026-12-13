import 'dart:io';

import 'package:cuoti_wisdom_tree/services/parser/epub/epub_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/epub_fixture.dart';

void main() {
  late Directory workspace;
  late EpubParser parser;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_epub_test_');
    parser = const EpubParser();
  });

  tearDown(() => workspace.delete(recursive: true));

  Future<String> write(String name, List<int> bytes) async {
    final file = File(p.join(workspace.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  test('EPUB3 nav 目录解析出三级章节与正文段落', () async {
    final path = await write('criminal-law.epub', epub3WithNav());

    final parsed = await parser.parse(path);

    expect(parsed.title, '刑法学');
    expect(parsed.author, '张三');
    expect(parsed.warnings, isEmpty);
    expect(parsed.quality, 1.0);

    expect(parsed.chapters.map((chapter) => chapter.title), [
      '第一篇 总论',
      '第一章 刑法概说',
      '第一节 刑法的概念',
      '第二节 刑法的机能',
      '第二篇 分论',
      '第二章 危害公共安全罪',
    ]);
    expect(parsed.chapters.map((chapter) => chapter.level), [1, 2, 3, 3, 1, 2]);
    expect(parsed.chapters.map((chapter) => chapter.ordinal), [
      1,
      2,
      3,
      4,
      5,
      6,
    ]);
    expect(parsed.chapters.map((chapter) => chapter.parentIndex), [
      null,
      0,
      1,
      1,
      null,
      4,
    ]);

    expect(parsed.chapters[2].path, '第一篇 总论/第一章 刑法概说/第一节 刑法的概念');
    expect(parsed.chapters[2].paragraphs, ['第一节 刑法的概念', '刑法的概念正文。']);
    expect(parsed.chapters[4].paragraphs, ['第二篇 分论', '分论导语。']);
  });

  test('EPUB2 NCX 目录同样生成层级结构', () async {
    final path = await write('civil-law.epub', epub2WithNcx());

    final parsed = await parser.parse(path);

    expect(parsed.title, '民法讲义');
    expect(parsed.chapters.map((chapter) => chapter.level), [1, 2, 1]);
    expect(parsed.chapters[1].title, '第一章 民事法律关系');
    expect(parsed.chapters[1].parentIndex, 0);
    expect(parsed.chapters[1].path, '第一编 总则/第一章 民事法律关系');
    expect(parsed.warnings, isEmpty);
  });

  test('缺少目录时按标题层级生成候选目录并提示', () async {
    final path = await write('no-toc.epub', epubWithoutToc());

    final parsed = await parser.parse(path);

    expect(parsed.chapters.map((chapter) => chapter.title), [
      'Chapter One',
      'Section Four',
    ]);
    expect(parsed.chapters.map((chapter) => chapter.level), [1, 2]);
    expect(parsed.warnings, contains('目录缺失或不可用，已按正文标题层级生成候选目录'));
    expect(parsed.warnings.any((warning) => warning.contains('层级跳级')), isTrue);
    expect(parsed.quality, lessThan(1));
  });

  test('目录只有一个无效条目时改按「第X回」生成候选目录', () async {
    final path = await write('three-kingdoms.epub', epubWithChineseMarkers());

    final parsed = await parser.parse(path);

    expect(parsed.chapters.map((chapter) => chapter.title), [
      '第一回 宴桃園豪傑三結義',
      '第二回 張翼德怒鞭督郵',
      '第三回 議溫明董卓叱丁原',
    ]);
    expect(parsed.chapters.map((chapter) => chapter.level), [1, 1, 1]);
    expect(parsed.chapters.first.paragraphs, ['第一回 宴桃園豪傑三結義', '正文一。']);
    expect(parsed.chapters[1].paragraphs, ['第二回 張翼德怒鞭督郵', '正文二。']);
  });

  test('同一正文文件内的多个章节按锚点切分段落', () async {
    final path = await write('merged.epub', epubWithFragments());

    final parsed = await parser.parse(path);

    expect(parsed.chapters.map((chapter) => chapter.title), ['第一章', '第二章']);
    expect(parsed.chapters.first.paragraphs, ['第一章', '甲段。']);
    expect(parsed.chapters.last.paragraphs, ['第二章', '乙段。']);
  });

  test('章节标题挤在上一段同一 <p> 内时仍能切分', () async {
    final path = await write('glued.epub', epubWithGluedChapterTitle());

    final parsed = await parser.parse(path);

    expect(parsed.chapters.map((chapter) => chapter.title), [
      '第一回 宴桃園豪傑三結義',
      '第二回 張翼德怒鞭督郵',
    ]);
    expect(parsed.chapters.first.paragraphs, ['第一回 宴桃園豪傑三結義', '正文一。']);
    expect(parsed.chapters.last.paragraphs, ['第二回 張翼德怒鞭督郵', '正文二。']);
  });

  test('损坏的压缩包给出明确错误', () async {
    final path = await write('broken.epub', [1, 2, 3, 4, 5]);

    await expectLater(parser.parse(path), throwsA(isA<EpubParseException>()));
  });
}
