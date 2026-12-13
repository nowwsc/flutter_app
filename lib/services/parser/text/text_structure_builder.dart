import '../../../features/structure/domain/chapter.dart';
import 'chapter_marker.dart';

/// 纯文本排版的一段内容，[headingLevel] 来自 DOCX 样式。
class TextBlock {
  const TextBlock(this.text, {this.headingLevel});

  final String text;
  final int? headingLevel;
}

/// 把 TXT、DOCX 的段落流转换为章节树。
class TextStructureBuilder {
  const TextStructureBuilder({this.fallbackBlocksPerChapter = 200});

  final int fallbackBlocksPerChapter;

  List<ChapterNode> build(List<TextBlock> blocks, List<String> warnings) {
    final headings = <({int index, int level})>[];
    for (var index = 0; index < blocks.length; index++) {
      final level =
          blocks[index].headingLevel ?? chapterMarkerLevel(blocks[index].text);
      if (level != null && level >= 1) {
        headings.add((index: index, level: level));
      }
    }

    if (headings.isEmpty) {
      return _fallbackChapters(blocks, warnings);
    }

    var previousLevel = 1;
    final normalized = <({int index, int level})>[];
    for (final heading in headings) {
      var level = heading.level;
      if (level > previousLevel + 2) {
        warnings.add(
          '「${blocks[heading.index].text}」层级跳级，已调整为第 ${previousLevel + 1} 层',
        );
        level = previousLevel + 1;
      }
      normalized.add((index: heading.index, level: level));
      previousLevel = level;
    }

    final chapters = <ChapterNode>[];
    final stack = <({int level, int index})>[];

    for (var position = 0; position < normalized.length; position++) {
      final heading = normalized[position];
      while (stack.isNotEmpty && stack.last.level >= heading.level) {
        stack.removeLast();
      }

      final nextIndex = position + 1 < normalized.length
          ? normalized[position + 1].index
          : blocks.length;
      final titles = [
        for (final item in stack) chapters[item.index].title,
        blocks[heading.index].text,
      ];

      chapters.add(
        ChapterNode(
          title: blocks[heading.index].text,
          level: heading.level,
          ordinal: position + 1,
          path: titles.join('/'),
          parentIndex: stack.isEmpty ? null : stack.last.index,
          paragraphs: [
            for (var index = heading.index + 1; index < nextIndex; index++)
              if (!isPageNoise(blocks[index].text)) blocks[index].text,
          ],
        ),
      );
      stack.add((level: heading.level, index: position));
    }

    return chapters;
  }

  List<ChapterNode> _fallbackChapters(
    List<TextBlock> blocks,
    List<String> warnings,
  ) {
    final meaningful = [
      for (final block in blocks)
        if (!isPageNoise(block.text)) block.text,
    ];
    if (meaningful.isEmpty) {
      return const [];
    }

    warnings.add('未识别到章节标题，已按每 $fallbackBlocksPerChapter 段分节');

    final chapters = <ChapterNode>[];
    for (
      var start = 0;
      start < meaningful.length;
      start += fallbackBlocksPerChapter
    ) {
      final end = (start + fallbackBlocksPerChapter).clamp(
        0,
        meaningful.length,
      );
      chapters.add(
        ChapterNode(
          title: '第 ${start + 1}\u2013$end 段',
          level: 1,
          ordinal: chapters.length + 1,
          path: '第 ${start + 1}\u2013$end 段',
          paragraphs: meaningful.sublist(start, end),
        ),
      );
    }
    return chapters;
  }
}
