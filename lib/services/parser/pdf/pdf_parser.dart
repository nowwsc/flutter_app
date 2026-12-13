import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../../../features/structure/domain/chapter.dart';
import '../book_parser.dart';
import 'pdf_chapter_detector.dart';

class PdfParseException implements Exception {
  const PdfParseException(this.message);

  final String message;

  @override
  String toString() => 'PdfParseException: $message';
}

/// 扫描版 PDF 没有文本层，只能改用拍照录入。
class PdfTextLayerMissingException implements Exception {
  const PdfTextLayerMissingException();

  String get message => '未检测到文本层，请改用拍照录入错题';

  @override
  String toString() => 'PdfTextLayerMissingException';
}

/// 解析带文本层的 PDF：按页提取文字，识别章节标题并建立页码映射。
class PdfParser implements BookParser {
  const PdfParser();

  /// 平均每页有效字符低于该值时，判定为扫描版。
  static const _minCharactersPerPage = 30;

  @override
  Future<ParsedBook> parse(String filePath) async {
    final bytes = await File(filePath).readAsBytes();

    final PdfDocument document;
    try {
      document = PdfDocument(inputBytes: bytes);
    } on Object catch (error) {
      throw PdfParseException('无法读取 PDF 文件：$error');
    }

    try {
      final pages = _extractPages(document);
      final characters = pages.fold<int>(
        0,
        (total, page) => total + page.replaceAll(RegExp(r'\s'), '').length,
      );
      if (pages.isEmpty || characters / pages.length < _minCharactersPerPage) {
        throw const PdfTextLayerMissingException();
      }

      const detector = PdfChapterDetector();
      final warnings = <String>[];
      final chapters = _buildChapters(
        detector.detect(pages),
        pages,
        detector,
        warnings,
      );

      return ParsedBook(
        title: _titleOf(document, filePath),
        chapters: chapters,
        warnings: warnings,
        quality: _qualityOf(chapters, warnings),
      );
    } finally {
      document.dispose();
    }
  }

  List<String> _extractPages(PdfDocument document) {
    final extractor = PdfTextExtractor(document);
    final count = document.pages.count;
    return [
      for (var index = 0; index < count; index++)
        extractor.extractText(
          startPageIndex: index,
          endPageIndex: index,
          layoutText: true,
        ),
    ];
  }

  List<ChapterNode> _buildChapters(
    List<PdfHeading> headings,
    List<String> pages,
    PdfChapterDetector detector,
    List<String> warnings,
  ) {
    if (headings.isEmpty) {
      return const [];
    }
    if (headings.length == 1 && headings.first.title.contains('页')) {
      warnings.add('未识别到章节标题，已按每 10 页分节');
    }

    final normalized = <PdfHeading>[];
    var previousLevel = 1;
    for (final heading in headings) {
      var level = heading.level < 1 ? 1 : heading.level;
      if (level > previousLevel + 2) {
        warnings.add('「${heading.title}」层级跳级，已调整为第 ${previousLevel + 1} 层');
        level = previousLevel + 1;
      }
      normalized.add(
        PdfHeading(title: heading.title, level: level, page: heading.page),
      );
      previousLevel = level;
    }

    final chapters = <ChapterNode>[];
    final stack = <_StackEntry>[];

    for (var index = 0; index < normalized.length; index++) {
      final heading = normalized[index];
      while (stack.isNotEmpty && stack.last.level >= heading.level) {
        stack.removeLast();
      }

      final endPage = index + 1 < normalized.length
          ? normalized[index + 1].page - 1
          : pages.length;

      final titles = [
        for (final item in stack) chapters[item.index].title,
        heading.title,
      ];

      chapters.add(
        ChapterNode(
          title: heading.title,
          level: heading.level,
          ordinal: index + 1,
          path: titles.join('/'),
          parentIndex: stack.isEmpty ? null : stack.last.index,
          startPage: heading.page,
          endPage: endPage < heading.page ? heading.page : endPage,
          paragraphs: _paragraphsBetween(
            pages,
            detector,
            heading.page,
            endPage,
            heading.title,
          ),
        ),
      );
      stack.add(_StackEntry(level: heading.level, index: index));
    }

    return chapters;
  }

  List<String> _paragraphsBetween(
    List<String> pages,
    PdfChapterDetector detector,
    int startPage,
    int endPage,
    String headingTitle,
  ) {
    final paragraphs = <String>[];
    for (
      var page = startPage;
      page <= endPage && page <= pages.length;
      page++
    ) {
      for (final paragraph in detector.paragraphsOf(pages[page - 1])) {
        if (paragraph == headingTitle) {
          continue;
        }
        paragraphs.add(paragraph);
      }
    }
    return paragraphs;
  }

  String _titleOf(PdfDocument document, String filePath) {
    final title = document.documentInformation.title.trim();
    return title.isEmpty ? p.basenameWithoutExtension(filePath) : title;
  }

  double _qualityOf(List<ChapterNode> chapters, List<String> warnings) {
    if (chapters.isEmpty) {
      return 0;
    }
    final quality = 1 - warnings.length * 0.15;
    return quality < 0.1 ? 0.1 : quality;
  }
}

class _StackEntry {
  const _StackEntry({required this.level, required this.index});

  final int level;
  final int index;
}
