/// PDF 没有可用目录结构时的章节标题识别。
///
/// 优先匹配中文「第X章 / 第X节」，其次英文「Chapter 1」；
/// 两者都没有时按固定页数切分，保证仍能生成可用的候选目录。
class PdfChapterDetector {
  const PdfChapterDetector();

  static final _chineseMarker = RegExp(
    r'^第\s*[0-9〇零一二三四五六七八九十百千]+\s*([章回節节講讲课課編编篇則则卷部集])',
  );

  static final _englishMarker = RegExp(
    r'^(CHAPTER|Chapter)\s*([0-9]+|[IVXLC]+)',
  );

  static bool _endsSentence(String text) {
    const endings = '。！？；：」』…!?;:”’';
    return endings.contains(text[text.length - 1]);
  }

  List<PdfHeading> detect(List<String> pageTexts) {
    final headings = <PdfHeading>[];

    for (var index = 0; index < pageTexts.length; index++) {
      for (final line in _linesOf(pageTexts[index])) {
        final match = _chineseMarker.firstMatch(line);
        if (match != null && line.length <= 30) {
          final unit = match.group(1);
          headings.add(
            PdfHeading(
              title: line,
              level:
                  unit == '节' ||
                      unit == '節' ||
                      unit == '讲' ||
                      unit == '講' ||
                      unit == '课' ||
                      unit == '課'
                  ? 2
                  : 1,
              page: index + 1,
            ),
          );
          continue;
        }

        final english = _englishMarker.firstMatch(line);
        if (english != null && line.length <= 60) {
          headings.add(
            PdfHeading(title: _readableTitle(line), level: 1, page: index + 1),
          );
        }
      }
    }

    if (headings.isNotEmpty) {
      return headings;
    }
    return _fallbackHeadings(pageTexts);
  }

  /// 未识别到标题时每 10 页切一节，避免整本书只有一个章节。
  List<PdfHeading> _fallbackHeadings(List<String> pageTexts) {
    if (pageTexts.isEmpty) {
      return const [];
    }

    const pagesPerChapter = 10;
    final headings = <PdfHeading>[];
    for (var start = 0; start < pageTexts.length; start += pagesPerChapter) {
      final end = (start + pagesPerChapter).clamp(0, pageTexts.length);
      headings.add(
        PdfHeading(
          title: '第 ${start + 1}\u2013$end 页',
          level: 1,
          page: start + 1,
        ),
      );
    }
    return headings;
  }

  /// 把一页正文拆成段落，去掉页码行与页眉页脚类噪声。
  List<String> paragraphsOf(String pageText) {
    final paragraphs = <String>[];
    final buffer = <String>[];

    void flush() {
      final text = buffer.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      buffer.clear();
      if (text.length >= 2) {
        paragraphs.add(text);
      }
    }

    for (final line in _linesOf(pageText)) {
      if (_isNoise(line)) {
        continue;
      }
      buffer.add(line);
      if (line.length >= 30 && !_endsSentence(line)) {
        continue;
      }
      flush();
    }
    flush();
    return paragraphs;
  }

  Iterable<String> _linesOf(String pageText) => pageText
      .replaceAll('\r\n', '\n')
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty);

  bool _isNoise(String line) {
    if (RegExp(r'^\d{1,4}$').hasMatch(line)) {
      return true;
    }
    return line.length <= 1;
  }

  /// 布局模式提取会丢掉词间空格，这里把 `Chapter1Introduction` 还原成可读标题。
  String _readableTitle(String line) {
    return line
        .replaceAllMapped(
          RegExp(r'([A-Za-z])(?=[0-9])'),
          (match) => '${match[1]} ',
        )
        .replaceAllMapped(
          RegExp(r'([0-9])(?=[A-Z])'),
          (match) => '${match[1]} ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class PdfHeading {
  const PdfHeading({
    required this.title,
    required this.level,
    required this.page,
  });

  final String title;
  final int level;
  final int page;
}
