import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// 构造可用于解析测试的 EPUB 文件。
Uint8List buildEpub({
  required String opfPath,
  required String opf,
  required Map<String, String> documents,
}) {
  final archive = Archive()
    ..add(
      ArchiveFile.noCompress(
        'mimetype',
        20,
        utf8.encode('application/epub+zip'),
      ),
    )
    ..add(
      ArchiveFile.string(
        'META-INF/container.xml',
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<container version="1.0" '
            'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
            '<rootfiles><rootfile full-path="$opfPath" '
            'media-type="application/oebps-package+xml"/></rootfiles></container>',
      ),
    )
    ..add(ArchiveFile.string(opfPath, opf));

  documents.forEach((path, content) {
    archive.add(ArchiveFile.string(path, content));
  });

  return Uint8List.fromList(ZipEncoder().encode(archive));
}

String opf({
  required String title,
  String? creator,
  required Map<String, ({String href, String mediaType, String? properties})>
  items,
  required List<String> spine,
  String? toc,
}) {
  final buffer = StringBuffer()
    ..write(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<package xmlns="http://www.idpf.org/2007/opf" version="3.0" '
      'unique-identifier="book-id">'
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:title>$title</dc:title>',
    );
  if (creator != null) {
    buffer.write('<dc:creator>$creator</dc:creator>');
  }
  buffer.write('</metadata><manifest>');
  items.forEach((id, item) {
    buffer.write(
      '<item id="$id" href="${item.href}" media-type="${item.mediaType}"'
      '${item.properties == null ? '' : ' properties="${item.properties}"'}/>',
    );
  });
  buffer.write('</manifest><spine${toc == null ? '' : ' toc="$toc"'}>');
  for (final idref in spine) {
    buffer.write('<itemref idref="$idref"/>');
  }
  buffer.write('</spine></package>');
  return buffer.toString();
}

String xhtml(String title, String body) {
  return '<?xml version="1.0" encoding="UTF-8"?>'
      '<html xmlns="http://www.w3.org/1999/xhtml"><head>'
      '<title>$title</title></head><body>$body</body></html>';
}

/// EPUB3：nav 文档，三级目录，每节对应独立正文文件。
Uint8List epub3WithNav() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '刑法学',
      creator: '张三',
      items: {
        'nav': (
          href: 'nav.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: 'nav',
        ),
        'part1': (
          href: 'text/part1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        'ch1': (
          href: 'text/ch1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        's1': (
          href: 'text/s1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        's2': (
          href: 'text/s2.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        'part2': (
          href: 'text/part2.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        'ch2': (
          href: 'text/ch2.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['part1', 'ch1', 's1', 's2', 'part2', 'ch2'],
    ),
    documents: {
      'OEBPS/nav.xhtml': xhtml(
        '目录',
        '<nav epub:type="toc" xmlns:epub="http://www.idpf.org/2007/ops"><ol>'
            '<li><a href="text/part1.xhtml">第一篇 总论</a>'
            '<ol><li><a href="text/ch1.xhtml">第一章 刑法概说</a>'
            '<ol>'
            '<li><a href="text/s1.xhtml">第一节 刑法的概念</a></li>'
            '<li><a href="text/s2.xhtml">第二节 刑法的机能</a></li>'
            '</ol></li></ol></li>'
            '<li><a href="text/part2.xhtml">第二篇 分论</a>'
            '<ol><li><a href="text/ch2.xhtml">第二章 危害公共安全罪</a></li></ol>'
            '</li>'
            '</ol></nav>',
      ),
      'OEBPS/text/part1.xhtml': xhtml('第一篇', '<h1>第一篇 总论</h1><p>总论导语。</p>'),
      'OEBPS/text/ch1.xhtml': xhtml('第一章', '<h2>第一章 刑法概说</h2><p>刑法概说正文。</p>'),
      'OEBPS/text/s1.xhtml': xhtml('第一节', '<h3>第一节 刑法的概念</h3><p>刑法的概念正文。</p>'),
      'OEBPS/text/s2.xhtml': xhtml('第二节', '<h3>第二节 刑法的机能</h3><p>刑法的机能正文。</p>'),
      'OEBPS/text/part2.xhtml': xhtml('第二篇', '<h1>第二篇 分论</h1><p>分论导语。</p>'),
      'OEBPS/text/ch2.xhtml': xhtml(
        '第二章',
        '<h2>第二章 危害公共安全罪</h2><p>危害公共安全罪正文。</p>',
      ),
    },
  );
}

/// EPUB2：NCX 目录，两层结构。
Uint8List epub2WithNcx() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '民法讲义',
      items: {
        'ncx': (
          href: 'toc.ncx',
          mediaType: 'application/x-dtbncx+xml',
          properties: null,
        ),
        'c1': (
          href: 'text/c1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        'c2': (
          href: 'text/c2.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['c1', 'c2'],
      toc: 'ncx',
    ),
    documents: {
      'OEBPS/toc.ncx':
          '<?xml version="1.0" encoding="UTF-8"?>'
          '<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">'
          '<navMap>'
          '<navPoint id="p1"><navLabel><text>第一编 总则</text></navLabel>'
          '<content src="text/c1.xhtml"/>'
          '<navPoint id="p2"><navLabel><text>第一章 民事法律关系</text></navLabel>'
          '<content src="text/c1.xhtml#c1"/></navPoint>'
          '</navPoint>'
          '<navPoint id="p3"><navLabel><text>第二编 物权</text></navLabel>'
          '<content src="text/c2.xhtml"/>'
          '</navPoint>'
          '</navMap></ncx>',
      'OEBPS/text/c1.xhtml': xhtml('第一编', '<h1>第一编 总则</h1><p>总则正文。</p>'),
      'OEBPS/text/c2.xhtml': xhtml('第二编', '<h1>第二编 物权</h1><p>物权正文。</p>'),
    },
  );
}

/// 没有 nav 也没有 NCX，只能按正文标题推断（标题用英文，避免命中中文章节规则）。
Uint8List epubWithoutToc() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '无目录的书',
      items: {
        'c1': (
          href: 'c1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
        'c2': (
          href: 'c2.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['c1', 'c2'],
    ),
    documents: {
      'OEBPS/c1.xhtml': xhtml('第一章', '<h1>Chapter One</h1><p>alpha</p>'),
      'OEBPS/c2.xhtml': xhtml('第四节', '<h4>Section Four</h4><p>beta</p>'),
    },
  );
}

/// 目录只有一个无效条目、正文以「第X回」起段的中文书。
Uint8List epubWithChineseMarkers() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '三國志演義',
      items: {
        'ncx': (
          href: 'toc.ncx',
          mediaType: 'application/x-dtbncx+xml',
          properties: null,
        ),
        'c1': (
          href: 'c1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['c1'],
      toc: 'ncx',
    ),
    documents: {
      'OEBPS/toc.ncx':
          '<?xml version="1.0" encoding="UTF-8"?>'
          '<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">'
          '<navMap><navPoint id="p1"><navLabel><text>版權頁</text></navLabel>'
          '<content src="c1.xhtml"/></navPoint></navMap></ncx>',
      'OEBPS/c1.xhtml': xhtml(
        '三國志演義',
        '<p>開篇詩。</p>'
            '<p>第一回 宴桃園豪傑三結義</p><p>正文一。</p>'
            '<p>第二回 張翼德怒鞭督郵</p><p>正文二。</p>'
            '<p>第三回 議溫明董卓叱丁原</p><p>正文三。</p>',
      ),
    },
  );
}

/// 同一正文文件内的两个目录项，按锚点切分段落。
Uint8List epubWithFragments() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '合并排版的书',
      items: {
        'nav': (
          href: 'nav.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: 'nav',
        ),
        'c1': (
          href: 'c1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['c1'],
    ),
    documents: {
      'OEBPS/nav.xhtml': xhtml(
        '目录',
        '<nav epub:type="toc" xmlns:epub="http://www.idpf.org/2007/ops"><ol>'
            '<li><a href="c1.xhtml#a">第一章</a></li>'
            '<li><a href="c1.xhtml#b">第二章</a></li>'
            '</ol></nav>',
      ),
      'OEBPS/c1.xhtml': xhtml(
        '正文',
        '<h2 id="a">第一章</h2><p>甲段。</p>'
            '<h2 id="b">第二章</h2><p>乙段。</p>',
      ),
    },
  );
}

/// 章节标题被挤进上一段，中间只有源码换行（纯文本转排的常见情况）。
Uint8List epubWithGluedChapterTitle() {
  const opfPath = 'OEBPS/content.opf';
  return buildEpub(
    opfPath: opfPath,
    opf: opf(
      title: '挤在一起的标题',
      items: {
        'c1': (
          href: 'c1.xhtml',
          mediaType: 'application/xhtml+xml',
          properties: null,
        ),
      },
      spine: ['c1'],
    ),
    documents: {
      'OEBPS/c1.xhtml': xhtml(
        '正文',
        '<p>上文結束。</p>'
            '<p>　　未知後事如何，且看下文分解\n'
            '第一回 宴桃園豪傑三結義\n正文一。\n'
            '第二回 張翼德怒鞭督郵\n正文二。</p>',
      ),
    },
  );
}
