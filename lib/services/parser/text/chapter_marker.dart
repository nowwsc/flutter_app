/// 纯文本类书籍共用的章节标题识别。
///
/// 返回 1 表示章级、2 表示节级，null 表示普通正文。
int? chapterMarkerLevel(String line) {
  final trimmed = line.trim();
  if (trimmed.isEmpty || trimmed.length > 40) {
    return null;
  }

  final chinese = RegExp(r'^第\s*[0-9〇零一二三四五六七八九十百千]+\s*([章回節节講讲课課編编篇則则卷部集])')
      .firstMatch(trimmed);
  if (chinese != null) {
    final unit = chinese.group(1);
    const sectionUnits = {'节', '節', '讲', '講', '课', '課'};
    return sectionUnits.contains(unit) ? 2 : 1;
  }

  final english = RegExp(r'^(CHAPTER|Chapter)\s*([0-9]+|[IVXLC]+)')
      .firstMatch(trimmed);
  if (english != null) {
    return 1;
  }

  return null;
}

/// 判断一行是否只是页码之类的噪声。
bool isPageNoise(String line) {
  final trimmed = line.trim();
  if (trimmed.length <= 1) {
    return true;
  }
  return RegExp(r'^\d{1,4}$').hasMatch(trimmed);
}
