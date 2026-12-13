import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fast_gbk/fast_gbk.dart';

/// GBK 编码的中文 TXT。
Uint8List gbkTxt(String text) => Uint8List.fromList(gbk.encode(text));

Uint8List utf8Txt(String text) => Uint8List.fromList(utf8.encode(text));

String docxParagraph(String text, {int? headingLevel}) {
  final style = headingLevel == null
      ? ''
      : '<w:pPr><w:pStyle w:val="Heading$headingLevel"/></w:pPr>';
  return '<w:p>$style<w:r><w:t>$text</w:t></w:r></w:p>';
}

/// 生成只含 word/document.xml 的最小 DOCX。
Uint8List docxDocument({required String body, String title = '测试文档'}) {
  final archive = Archive()
    ..add(
      ArchiveFile.string(
        '[Content_Types].xml',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="xml" ContentType="application/xml"/></Types>',
      ),
    )
    ..add(
      ArchiveFile.string(
        'word/document.xml',
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
            '<w:body>$body</w:body></w:document>',
      ),
    )
    ..add(
      ArchiveFile.string(
        'docProps/core.xml',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<cp:coreProperties '
            'xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
            'xmlns:dc="http://purl.org/dc/elements/1.1/">'
            '<dc:title>$title</dc:title></cp:coreProperties>',
      ),
    );

  return Uint8List.fromList(ZipEncoder().encode(archive));
}
