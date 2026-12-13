import 'dart:convert';
import 'dart:io';

import 'package:fast_gbk/fast_gbk.dart';
import 'package:path/path.dart' as p;

import '../../../features/structure/domain/chapter.dart';
import '../book_parser.dart';
import '../text/text_structure_builder.dart';

class TxtParseException implements Exception {
  const TxtParseException(this.message);

  final String message;

  @override
  String toString() => 'TxtParseException: $message';
}

/// 解析 TXT：自动识别 UTF-8 与 GBK，按章节标题切分段落。
class TxtParser implements BookParser {
  const TxtParser();

  @override
  Future<ParsedBook> parse(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    if (bytes.isEmpty) {
      throw const TxtParseException('文件内容为空');
    }

    final text = _decode(bytes);
    if (text.trim().isEmpty) {
      throw const TxtParseException('解码后没有可读文本');
    }

    final blocks = <TextBlock>[
      for (final line in text.split(RegExp(r'\r\n|\r|\n')))
        if (line.trim().isNotEmpty) TextBlock(line.trim()),
    ];

    final warnings = <String>[];
    final chapters = const TextStructureBuilder().build(blocks, warnings);

    return ParsedBook(
      title: p.basenameWithoutExtension(filePath),
      chapters: chapters,
      warnings: warnings,
      quality: chapters.isEmpty
          ? 0.0
          : (1 - warnings.length * 0.15).clamp(0.1, 1.0).toDouble(),
    );
  }

  String _decode(List<int> bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return utf8.decode(bytes.sublist(3), allowMalformed: true);
    }

    String? utf8Text;
    try {
      utf8Text = utf8.decode(bytes);
    } on FormatException {
      utf8Text = null;
    }

    String? gbkText;
    try {
      gbkText = gbk.decode(bytes);
    } on Object {
      gbkText = null;
    }

    if (utf8Text == null) {
      return gbkText ?? utf8.decode(bytes, allowMalformed: true);
    }
    if (gbkText == null) {
      return utf8Text;
    }

    // GBK 字节偶尔也能解成合法 UTF-8，用字符分布判断哪种更可信。
    return _plausibility(gbkText) > _plausibility(utf8Text)
        ? gbkText
        : utf8Text;
  }

  int _plausibility(String text) {
    var score = 0;
    for (final rune in text.runes) {
      if (rune >= 0x4E00 && rune <= 0x9FFF) {
        score += 3;
      } else if (rune >= 0x20 && rune < 0x7F) {
        score += 1;
      } else if (rune == 0x0A || rune == 0x0D || rune == 0x09) {
        score += 1;
      } else if (rune > 0x2E80 && rune < 0x4E00) {
        score += 2;
      } else {
        score -= 2;
      }
    }
    return score;
  }
}
