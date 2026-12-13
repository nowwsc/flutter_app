import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../../../features/structure/domain/chapter.dart';
import '../book_parser.dart';
import '../text/text_structure_builder.dart';

class DocxParseException implements Exception {
  const DocxParseException(this.message);

  final String message;

  @override
  String toString() => 'DocxParseException: $message';
}

/// 解析 DOCX：读取 word/document.xml，优先使用标题样式判断层级。
class DocxParser implements BookParser {
  const DocxParser();

  static final _headingStyle = RegExp(r'^(?:heading|Heading|標題|标题)\s*([1-9])$');

  @override
  Future<ParsedBook> parse(String filePath) async {
    final archive = _openArchive(await File(filePath).readAsBytes());
    final documentFile = _findFile(archive, 'word/document.xml');
    if (documentFile == null) {
      throw const DocxParseException('缺少 word/document.xml，不是有效的 DOCX');
    }

    final document = XmlDocument.parse(
      utf8.decode(documentFile.content, allowMalformed: true),
    );

    final blocks = <TextBlock>[];
    for (final paragraph in document.descendantElements.where(
      (element) => element.name.local == 'p',
    )) {
      final text = _textOf(paragraph);
      if (text.isEmpty) {
        continue;
      }
      blocks.add(TextBlock(text, headingLevel: _headingLevelOf(paragraph)));
    }

    final warnings = <String>[];
    final chapters = const TextStructureBuilder().build(blocks, warnings);

    return ParsedBook(
      title: _titleOf(archive, filePath),
      chapters: chapters,
      warnings: warnings,
      quality: chapters.isEmpty
          ? 0.0
          : (1 - warnings.length * 0.15).clamp(0.1, 1.0).toDouble(),
    );
  }

  Archive _openArchive(List<int> bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes);
    } on Object catch (error) {
      throw DocxParseException('文件不是有效的 DOCX 压缩包：$error');
    }
  }

  ArchiveFile? _findFile(Archive archive, String path) {
    for (final file in archive.files) {
      if (file.isFile && file.name.toLowerCase() == path) {
        return file;
      }
    }
    return null;
  }

  String _textOf(XmlElement paragraph) {
    final buffer = StringBuffer();
    for (final element in paragraph.descendantElements) {
      switch (element.name.local) {
        case 't':
          buffer.write(element.innerText);
        case 'tab':
          buffer.write(' ');
        case 'br':
          buffer.write(' ');
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  int? _headingLevelOf(XmlElement paragraph) {
    final properties = paragraph.childElements
        .where((element) => element.name.local == 'pPr')
        .firstOrNull;
    if (properties == null) {
      return null;
    }

    final style = properties.childElements
        .where((element) => element.name.local == 'pStyle')
        .firstOrNull;
    final styleId = _attributeValue(style, 'val');
    if (styleId != null) {
      final match = _headingStyle.firstMatch(styleId);
      if (match != null) {
        return int.parse(match.group(1)!);
      }
    }

    final outline = properties.childElements
        .where((element) => element.name.local == 'outlineLvl')
        .firstOrNull;
    final outlineLevel = int.tryParse(_attributeValue(outline, 'val') ?? '');
    if (outlineLevel != null) {
      return (outlineLevel + 1).clamp(1, 9);
    }

    return null;
  }

  String? _attributeValue(XmlElement? element, String localName) {
    if (element == null) {
      return null;
    }
    for (final attribute in element.attributes) {
      if (attribute.name.local == localName) {
        return attribute.value;
      }
    }
    return null;
  }

  String _titleOf(Archive archive, String filePath) {
    final core = _findFile(archive, 'docprops/core.xml');
    if (core != null) {
      try {
        final document = XmlDocument.parse(
          utf8.decode(core.content, allowMalformed: true),
        );
        for (final element in document.descendantElements) {
          if (element.name.local == 'title') {
            final text = element.innerText.trim();
            if (text.isNotEmpty) {
              return text;
            }
          }
        }
      } on XmlException {
        // 元数据损坏时退回文件名。
      }
    }
    return p.basenameWithoutExtension(filePath);
  }
}
