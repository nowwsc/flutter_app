import 'dart:io';

import 'package:cuoti_wisdom_tree/services/parser/pdf/pdf_chapter_detector.dart';
import 'package:cuoti_wisdom_tree/services/parser/pdf/pdf_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/pdf_fixture.dart';

void main() {
  late Directory workspace;
  const parser = PdfParser();

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_pdf_test_');
  });

  tearDown(() => workspace.delete(recursive: true));

  Future<String> write(String name, List<int> bytes) async {
    final file = File(p.join(workspace.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  test('有文本层的 PDF 生成章节并映射页码', () async {
    final path = await write('text-book.pdf', await textLayerPdf());

    final parsed = await parser.parse(path);

    expect(parsed.chapters.map((chapter) => chapter.title), [
      'Chapter 1 Introduction',
      'Chapter 2 Methods',
      'Chapter 3 Results',
    ]);
    expect(parsed.chapters.map((chapter) => chapter.startPage), [1, 3, 5]);
    expect(parsed.chapters.map((chapter) => chapter.endPage), [2, 4, 6]);
    expect(parsed.chapters.first.paragraphs, isNotEmpty);
    expect(parsed.quality, 1.0);
  });

  test('C01 三百页 PDF 在 30 秒内完成章节切分', () async {
    final path = await write('large.pdf', await largeTextLayerPdf());

    final stopwatch = Stopwatch()..start();
    final parsed = await parser.parse(path);
    stopwatch.stop();

    expect(parsed.chapters, hasLength(30));
    expect(parsed.chapters.first.startPage, 1);
    expect(parsed.chapters.last.endPage, 300);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 30)));
  });

  test('扫描版 PDF 明确提示没有文本层', () async {
    final path = await write('scanned.pdf', await scannedPdf());

    await expectLater(
      parser.parse(path),
      throwsA(isA<PdfTextLayerMissingException>()),
    );
  });

  test('损坏的 PDF 给出可读错误', () async {
    final path = await write('broken.pdf', [1, 2, 3, 4]);

    await expectLater(parser.parse(path), throwsA(isA<PdfParseException>()));
  });

  group('章节标题识别', () {
    const detector = PdfChapterDetector();

    test('识别中文章节与节，并记录页码', () {
      final headings = detector.detect([
        '第一章 总则\n第一节 立法目的\n正文内容。',
        '第二节 适用范围\n正文内容。',
      ]);

      expect(headings.map((heading) => heading.title), [
        '第一章 总则',
        '第一节 立法目的',
        '第二节 适用范围',
      ]);
      expect(headings.map((heading) => heading.level), [1, 2, 2]);
      expect(headings.map((heading) => heading.page), [1, 1, 2]);
    });

    test('识别英文 Chapter 标题', () {
      final headings = detector.detect([
        'Chapter 1 Overview',
        'Chapter 2 Detail',
      ]);

      expect(headings.map((heading) => heading.title), [
        'Chapter 1 Overview',
        'Chapter 2 Detail',
      ]);
    });

    test('没有标题时按每 10 页回退分节', () {
      final headings = detector.detect(List.filled(25, '只是一些正文内容。'));

      expect(headings, hasLength(3));
      expect(headings.first.title, startsWith('第 1'));
      expect(headings.last.page, 21);
    });

    test('段落提取忽略页码行', () {
      final paragraphs = detector.paragraphsOf('12\n第一段正文内容。\n第二段正文内容。');

      expect(paragraphs, ['第一段正文内容。', '第二段正文内容。']);
    });
  });
}
