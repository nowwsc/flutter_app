import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../../../features/structure/domain/chapter.dart';
import '../book_parser.dart';

/// 用于承接 `<br/>` 的占位符，纯文本转排的 EPUB 依赖它分行。
const _lineBreakMarker = '\uE000';

class EpubParseException implements Exception {
  const EpubParseException(this.message);

  final String message;

  @override
  String toString() => 'EpubParseException: $message';
}

/// 解析 EPUB2 与 EPUB3：读取 OPF 目录、spine 顺序与正文段落。
///
/// 目录优先取 EPUB3 的 nav 文档，其次取 EPUB2 的 NCX。当目录缺失、
/// 只有一个条目或覆盖不到一半正文文件时，改为从正文标题生成候选目录。
/// 同一正文文件内的多个目录项按锚点切分段落，避免整章共用一段文本。
class EpubParser implements BookParser {
  const EpubParser();

  static const _blockTags = {
    'p',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'li',
    'blockquote',
    'dd',
    'td',
    'pre',
  };

  static final _chineseChapterMarker = RegExp(
    r'^第\s*[0-9〇零一二三四五六七八九十百千]+\s*([章回節节講讲课課編编篇則则卷部集])',
  );

  @override
  Future<ParsedBook> parse(String filePath) async {
    final archive = _openArchive(await File(filePath).readAsBytes());
    final warnings = <String>[];

    final opfPath = _locateOpf(archive);
    final opf = _parseDocument(_readText(archive, opfPath), opfPath);
    final opfDirectory = p.posix.dirname(opfPath);

    final manifest = _readManifest(opf, opfDirectory);
    final spineDocuments = _readSpineDocuments(opf, manifest);

    final content = <String, _ContentDocument>{};
    for (final documentPath in spineDocuments) {
      final parsed = _tryReadContent(archive, documentPath, warnings);
      if (parsed != null) {
        content[documentPath] = parsed;
      }
    }

    final toc = _readToc(archive, opf, manifest, warnings);
    final entries = _tocIsUsable(toc, content)
        ? _flattenToc(toc)
        : _candidateEntries(spineDocuments, content, warnings);

    final chapters = _assembleChapters(entries, content, warnings);
    if (chapters.isEmpty) {
      warnings.add('未能从本书解析出章节');
    }

    return ParsedBook(
      title: _metadata(opf, 'title') ?? p.basenameWithoutExtension(filePath),
      author: _metadata(opf, 'creator'),
      chapters: chapters,
      warnings: warnings,
      quality: _qualityOf(chapters, warnings),
    );
  }

  Archive _openArchive(List<int> bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes);
    } on Object catch (error) {
      throw EpubParseException('文件不是有效的 EPUB 压缩包：$error');
    }
  }

  String _locateOpf(Archive archive) {
    final containerPath = _existingName(archive, 'META-INF/container.xml');
    if (containerPath != null) {
      final container = _parseDocument(
        _readText(archive, containerPath),
        containerPath,
      );
      for (final element in container.findAllElements('rootfile')) {
        final fullPath = element.getAttribute('full-path');
        if (fullPath != null && _findFile(archive, fullPath) != null) {
          return _normalize(fullPath);
        }
      }
    }

    for (final file in archive.files) {
      if (!file.isFile) {
        continue;
      }
      final name = _normalize(file.name);
      if (name.toLowerCase().endsWith('.opf')) {
        return name;
      }
    }
    throw const EpubParseException('缺少 OPF 包文件，无法识别书籍结构');
  }

  Map<String, _ManifestItem> _readManifest(
    XmlDocument opf,
    String opfDirectory,
  ) {
    final manifest = <String, _ManifestItem>{};
    for (final element in opf.findAllElements('item')) {
      final id = element.getAttribute('id');
      final href = element.getAttribute('href');
      if (id == null || href == null) {
        continue;
      }
      manifest[id] = _ManifestItem(
        id: id,
        path: _resolve(opfDirectory, href).path,
        mediaType: element.getAttribute('media-type') ?? '',
        properties: element.getAttribute('properties') ?? '',
      );
    }
    return manifest;
  }

  List<String> _readSpineDocuments(
    XmlDocument opf,
    Map<String, _ManifestItem> manifest,
  ) {
    final spine = opf.findAllElements('spine').firstOrNull;
    if (spine == null) {
      return [
        for (final item in manifest.values)
          if (item.isContentDocument) item.path,
      ];
    }

    final documents = <String>[];
    for (final itemref in spine.findElements('itemref')) {
      final idref = itemref.getAttribute('idref');
      final item = idref == null ? null : manifest[idref];
      if (item != null) {
        documents.add(item.path);
      }
    }
    return documents;
  }

  List<_TocEntry> _readToc(
    Archive archive,
    XmlDocument opf,
    Map<String, _ManifestItem> manifest,
    List<String> warnings,
  ) {
    final navigation = _readNavigationToc(archive, manifest, warnings);
    if (navigation.isNotEmpty) {
      return navigation;
    }
    return _readNcxToc(archive, opf, manifest, warnings);
  }

  List<_TocEntry> _readNavigationToc(
    Archive archive,
    Map<String, _ManifestItem> manifest,
    List<String> warnings,
  ) {
    _ManifestItem? navItem;
    for (final item in manifest.values) {
      if (item.properties.split(' ').contains('nav')) {
        navItem = item;
        break;
      }
    }
    if (navItem == null) {
      return const [];
    }

    final file = _findFile(archive, navItem.path);
    if (file == null) {
      warnings.add('导航目录文件缺失：${p.posix.basename(navItem.path)}');
      return const [];
    }

    final document = _parseDocument(_text(file), navItem.path);
    final baseDirectory = p.posix.dirname(navItem.path);
    final nav = _tocNavElement(document);
    final list = nav == null ? null : _directChild(nav, 'ol');
    if (list == null) {
      return const [];
    }
    return _navEntries(list, baseDirectory);
  }

  XmlElement? _tocNavElement(XmlDocument document) {
    XmlElement? fallback;
    for (final nav in document.findAllElements('nav')) {
      fallback ??= nav;
      final isToc = nav.attributes.any(
        (attribute) =>
            attribute.name.local == 'type' && attribute.value == 'toc',
      );
      if (isToc) {
        return nav;
      }
    }
    return fallback;
  }

  List<_TocEntry> _navEntries(XmlElement list, String baseDirectory) {
    final entries = <_TocEntry>[];
    for (final item in list.childElements.where((e) => e.name.local == 'li')) {
      final label = item.childElements
          .where((e) => e.name.local == 'a' || e.name.local == 'span')
          .firstOrNull;
      final href = label != null && label.name.local == 'a'
          ? label.getAttribute('href')
          : null;
      final nested = _nestedList(item);
      final location = href == null ? null : _resolve(baseDirectory, href);

      entries.add(
        _TocEntry(
          title: _cleanText(label?.innerText) ?? '',
          path: location?.path,
          fragment: location?.fragment,
          children: nested == null
              ? const []
              : _navEntries(nested, baseDirectory),
        ),
      );
    }
    return entries;
  }

  XmlElement? _nestedList(XmlElement item) {
    final direct = _directChild(item, 'ol');
    if (direct != null) {
      return direct;
    }
    for (final child in item.childElements) {
      if (child.name.local == 'div') {
        final nested = _directChild(child, 'ol');
        if (nested != null) {
          return nested;
        }
      }
    }
    return null;
  }

  List<_TocEntry> _readNcxToc(
    Archive archive,
    XmlDocument opf,
    Map<String, _ManifestItem> manifest,
    List<String> warnings,
  ) {
    final spine = opf.findAllElements('spine').firstOrNull;
    final tocId = spine?.getAttribute('toc');
    final ncxItem = tocId == null ? null : manifest[tocId];
    if (ncxItem == null) {
      return const [];
    }

    final file = _findFile(archive, ncxItem.path);
    if (file == null) {
      warnings.add('NCX 目录文件缺失：${p.posix.basename(ncxItem.path)}');
      return const [];
    }

    final document = _parseDocument(_text(file), ncxItem.path);
    final navMap = document.findAllElements('navMap').firstOrNull;
    if (navMap == null) {
      return const [];
    }

    return _ncxPoints(navMap, p.posix.dirname(ncxItem.path));
  }

  List<_TocEntry> _ncxPoints(XmlElement parent, String baseDirectory) {
    final entries = <_TocEntry>[];
    for (final point in parent.childElements.where(
      (e) => e.name.local == 'navPoint',
    )) {
      final label = _directChild(point, 'navLabel');
      final text = label?.findAllElements('text').firstOrNull?.innerText;
      final src = _directChild(point, 'content')?.getAttribute('src');
      final location = src == null ? null : _resolve(baseDirectory, src);

      entries.add(
        _TocEntry(
          title: _cleanText(text) ?? '',
          path: location?.path,
          fragment: location?.fragment,
          children: _ncxPoints(point, baseDirectory),
        ),
      );
    }
    return entries;
  }

  bool _tocIsUsable(
    List<_TocEntry> toc,
    Map<String, _ContentDocument> content,
  ) {
    if (toc.isEmpty || content.isEmpty) {
      return false;
    }

    final entries = _flattenToc(toc);
    if (entries.length < 2) {
      return false;
    }

    final covered = <String>{
      for (final entry in entries)
        if (entry.path != null) entry.path!,
    };
    return covered.length * 2 >= content.length;
  }

  _ContentDocument? _tryReadContent(
    Archive archive,
    String documentPath,
    List<String> warnings,
  ) {
    final file = _findFile(archive, documentPath);
    if (file == null) {
      warnings.add('正文文件缺失：${p.posix.basename(documentPath)}');
      return null;
    }

    try {
      final raw = _text(file).replaceAll(
        RegExp(r'<br\s*/?>', caseSensitive: false),
        _lineBreakMarker,
      );
      final document = _parseDocument(raw, documentPath);
      return _ContentDocument.parse(document);
    } on EpubParseException {
      warnings.add('跳过无法解析的正文：${p.posix.basename(documentPath)}');
      return null;
    }
  }

  List<_FlatEntry> _flattenToc(List<_TocEntry> entries) {
    final flattened = <_FlatEntry>[];

    void walk(List<_TocEntry> nodes, int level) {
      for (final node in nodes) {
        flattened.add(
          _FlatEntry(
            title: node.title.isEmpty ? '未命名章节' : node.title,
            level: level,
            path: node.path,
            fragment: node.fragment,
          ),
        );
        if (node.children.isNotEmpty) {
          walk(node.children, level + 1);
        }
      }
    }

    walk(entries, 1);
    return flattened;
  }

  /// 目录不可用时，从正文特征生成候选目录。
  List<_FlatEntry> _candidateEntries(
    List<String> spineDocuments,
    Map<String, _ContentDocument> content,
    List<String> warnings,
  ) {
    final markers = _entriesFromChapterMarkers(spineDocuments, content);
    if (markers.length >= 2) {
      warnings.add('目录缺失或不可用，已按正文章节标题行生成候选目录');
      return markers;
    }

    final headings = _entriesFromHeadings(spineDocuments, content);
    if (headings.length >= 2) {
      warnings.add('目录缺失或不可用，已按正文标题层级生成候选目录');
      return headings;
    }

    warnings.add('目录缺失或不可用，已按正文文件生成候选目录');
    final entries = <_FlatEntry>[];
    var index = 0;
    for (final documentPath in spineDocuments) {
      final parsed = content[documentPath];
      if (parsed == null || parsed.blocks.isEmpty) {
        continue;
      }
      index++;
      entries.add(
        _FlatEntry(title: '第 $index 节', level: 1, path: documentPath),
      );
    }
    return entries;
  }

  /// 中文教材与古籍常见的「第X章 / 第X回 / 第X节」标题行。
  List<_FlatEntry> _entriesFromChapterMarkers(
    List<String> spineDocuments,
    Map<String, _ContentDocument> content,
  ) {
    final entries = <_FlatEntry>[];
    for (final documentPath in spineDocuments) {
      final parsed = content[documentPath];
      if (parsed == null) {
        continue;
      }
      for (final block in parsed.blocks) {
        if (block.text.length > 40) {
          continue;
        }
        final match = _chineseChapterMarker.firstMatch(block.text);
        if (match == null) {
          continue;
        }
        final unit = match.group(1);
        entries.add(
          _FlatEntry(
            title: block.text,
            level:
                unit == '节' ||
                    unit == '節' ||
                    unit == '讲' ||
                    unit == '講' ||
                    unit == '课' ||
                    unit == '課'
                ? 2
                : 1,
            path: documentPath,
            startOrder: block.order,
          ),
        );
      }
    }
    return entries;
  }

  List<_FlatEntry> _entriesFromHeadings(
    List<String> spineDocuments,
    Map<String, _ContentDocument> content,
  ) {
    final entries = <_FlatEntry>[];
    for (final documentPath in spineDocuments) {
      final heading = content[documentPath]?.heading;
      if (heading == null) {
        continue;
      }
      entries.add(
        _FlatEntry(
          title: heading.title,
          level: heading.level,
          path: documentPath,
          startOrder: heading.order,
        ),
      );
    }
    return entries;
  }

  List<ChapterNode> _assembleChapters(
    List<_FlatEntry> entries,
    Map<String, _ContentDocument> content,
    List<String> warnings,
  ) {
    final normalized = <_FlatEntry>[];
    var previousLevel = 1;
    for (final entry in entries) {
      var level = entry.level < 1 ? 1 : entry.level;
      if (level > previousLevel + 2) {
        warnings.add('「${entry.title}」层级跳级，已调整为第 ${previousLevel + 1} 层');
        level = previousLevel + 1;
      }
      normalized.add(entry.withLevel(level));
      previousLevel = level;
    }

    final starts = [
      for (final entry in normalized) _startOrderOf(entry, content),
    ];
    final ends = [
      for (var index = 0; index < normalized.length; index++)
        _endOrderOf(index, normalized, starts),
    ];

    final chapters = <ChapterNode>[];
    final stack = <_StackEntry>[];

    for (var index = 0; index < normalized.length; index++) {
      final entry = normalized[index];
      while (stack.isNotEmpty && stack.last.level >= entry.level) {
        stack.removeLast();
      }

      final titles = [
        for (final item in stack) chapters[item.index].title,
        entry.title,
      ];

      final document = entry.path == null ? null : content[entry.path];
      final start = starts[index];
      final end = ends[index];
      final paragraphs = document == null || start == null
          ? const <String>[]
          : document.paragraphsInRange(start, end);

      chapters.add(
        ChapterNode(
          title: entry.title,
          level: entry.level,
          ordinal: index + 1,
          path: titles.join('/'),
          parentIndex: stack.isEmpty ? null : stack.last.index,
          paragraphs: paragraphs,
        ),
      );
      stack.add(_StackEntry(level: entry.level, index: index));
    }

    return chapters;
  }

  int? _startOrderOf(_FlatEntry entry, Map<String, _ContentDocument> content) {
    if (entry.startOrder != null) {
      return entry.startOrder;
    }
    if (entry.path == null) {
      return null;
    }
    final document = content[entry.path];
    if (document == null) {
      return null;
    }
    if (entry.fragment == null) {
      return 0;
    }
    return document.orderOfAnchor(entry.fragment!);
  }

  int? _endOrderOf(int index, List<_FlatEntry> entries, List<int?> starts) {
    final current = starts[index];
    if (current == null) {
      return null;
    }

    for (var next = index + 1; next < entries.length; next++) {
      if (entries[next].path != entries[index].path) {
        continue;
      }
      final candidate = starts[next];
      if (candidate != null && candidate > current) {
        return candidate;
      }
    }
    return null;
  }

  String? _metadata(XmlDocument opf, String localName) {
    final metadata = opf.findAllElements('metadata').firstOrNull;
    if (metadata == null) {
      return null;
    }
    for (final element in metadata.descendantElements) {
      if (element.name.local.toLowerCase() == localName) {
        final text = _cleanText(element.innerText);
        if (text != null) {
          return text;
        }
      }
    }
    return null;
  }

  double _qualityOf(List<ChapterNode> chapters, List<String> warnings) {
    if (chapters.isEmpty) {
      return 0;
    }
    final quality = 1 - warnings.length * 0.15;
    return quality < 0.1 ? 0.1 : quality;
  }

  XmlDocument _parseDocument(String content, String source) {
    final sanitized = content.replaceAllMapped(
      RegExp(r'&(?!amp;|lt;|gt;|quot;|apos;|#)[a-zA-Z][a-zA-Z0-9]*;'),
      (_) => ' ',
    );

    try {
      return XmlDocument.parse(sanitized);
    } on XmlException {
      final withoutDoctype = sanitized.replaceAll(
        RegExp(r'<!DOCTYPE[^\[>]*(\[[\s\S]*?\])?[^>]*>', caseSensitive: false),
        '',
      );
      try {
        return XmlDocument.parse(withoutDoctype);
      } on XmlException catch (error) {
        throw EpubParseException('无法解析 $source：${error.message}');
      }
    }
  }

  ArchiveFile? _findFile(Archive archive, String path) {
    final normalized = _normalize(path);
    for (final file in archive.files) {
      if (file.isFile && _normalize(file.name) == normalized) {
        return file;
      }
    }

    final lowered = normalized.toLowerCase();
    for (final file in archive.files) {
      if (file.isFile && _normalize(file.name).toLowerCase() == lowered) {
        return file;
      }
    }
    return null;
  }

  String? _existingName(Archive archive, String path) =>
      _findFile(archive, path)?.name;

  String _readText(Archive archive, String path) {
    final file = _findFile(archive, path);
    if (file == null) {
      throw EpubParseException('缺少文件：$path');
    }
    return _text(file);
  }

  String _text(ArchiveFile file) =>
      utf8.decode(file.content, allowMalformed: true);

  String _normalize(String path) => p.posix
      .normalize(path.replaceAll('\\', '/'))
      .replaceFirst(RegExp(r'^\./'), '');

  _Location _resolve(String baseDirectory, String href) {
    final uri = Uri.tryParse(href);
    final rawPath = uri == null ? href : uri.path;
    final fragment = uri?.fragment;
    final decoded = Uri.decodeFull(rawPath);
    return _Location(
      path: _normalize(p.posix.join(baseDirectory, decoded)),
      fragment: fragment == null || fragment.isEmpty ? null : fragment,
    );
  }

  XmlElement? _directChild(XmlElement parent, String localName) {
    return parent.childElements
        .where((element) => element.name.local == localName)
        .firstOrNull;
  }

  String? _cleanText(String? value) {
    if (value == null) {
      return null;
    }
    final cleaned = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned.isEmpty ? null : cleaned;
  }
}

class _Location {
  const _Location({required this.path, this.fragment});

  final String path;
  final String? fragment;
}

class _ManifestItem {
  const _ManifestItem({
    required this.id,
    required this.path,
    required this.mediaType,
    required this.properties,
  });

  final String id;
  final String path;
  final String mediaType;
  final String properties;

  bool get isContentDocument =>
      mediaType.contains('xhtml') ||
      mediaType.contains('html') ||
      path.toLowerCase().endsWith('.xhtml') ||
      path.toLowerCase().endsWith('.html');
}

class _TocEntry {
  const _TocEntry({
    required this.title,
    required this.path,
    this.fragment,
    this.children = const [],
  });

  final String title;
  final String? path;
  final String? fragment;
  final List<_TocEntry> children;
}

class _FlatEntry {
  const _FlatEntry({
    required this.title,
    required this.level,
    this.path,
    this.fragment,
    this.startOrder,
  });

  final String title;
  final int level;
  final String? path;
  final String? fragment;

  /// 候选目录直接给出起始块序号。
  final int? startOrder;

  _FlatEntry withLevel(int value) => _FlatEntry(
    title: title,
    level: value,
    path: path,
    fragment: fragment,
    startOrder: startOrder,
  );
}

class _StackEntry {
  const _StackEntry({required this.level, required this.index});

  final int level;
  final int index;
}

class _Block {
  const _Block({required this.text, required this.order});

  final String text;
  final int order;
}

class _ContentDocument {
  const _ContentDocument({
    required this.blocks,
    required this.anchorOrders,
    this.heading,
  });

  factory _ContentDocument.parse(XmlDocument document) {
    final elements = document.descendantElements.toList();
    final anchors = <String, int>{};

    for (var index = 0; index < elements.length; index++) {
      final element = elements[index];
      for (final attribute in const ['id', 'name']) {
        final value = element.getAttribute(attribute);
        if (value != null && value.isNotEmpty) {
          anchors.putIfAbsent(value, () => index * _lineScale);
        }
      }
    }

    final candidates = <XmlElement>{
      for (final element in elements)
        if (EpubParser._blockTags.contains(element.name.local.toLowerCase()))
          element,
    };

    final blocks = <_Block>[];
    for (var index = 0; index < elements.length; index++) {
      final element = elements[index];
      if (!candidates.contains(element)) {
        continue;
      }
      if (element.descendantElements.any(candidates.contains)) {
        continue;
      }

      // `<br/>` 是硬换行；源码里的换行只是排版折行，需要合并回整段。
      // 章节标题常被挤进上一段，按「行首第X回」切开。
      final segments = element.innerText.split(_lineBreakMarker);
      final buffer = <String>[];
      var line = 0;

      void flushBuffer() {
        final text = _clean(buffer.join(' '));
        buffer.clear();
        if (text != null && text.length >= 2) {
          blocks.add(_Block(text: text, order: index * _lineScale + line));
          line++;
        }
      }

      for (final segment in segments) {
        for (final raw in segment.replaceAll('\r\n', '\n').split('\n')) {
          final trimmed = raw.trim();
          if (trimmed.isEmpty) {
            continue;
          }
          final isChapterTitle =
              trimmed.length <= 40 &&
              EpubParser._chineseChapterMarker.hasMatch(trimmed);
          if (isChapterTitle) {
            flushBuffer();
            blocks.add(_Block(text: trimmed, order: index * _lineScale + line));
            line++;
            continue;
          }
          buffer.add(trimmed);
          // 上一行没有句末标点且足够长，说明只是排版折行，继续拼接；
          // 否则视为独立段落。
          if (trimmed.length >= 30 && !_endsSentence(trimmed)) {
            continue;
          }
          flushBuffer();
        }
        flushBuffer();
      }
    }

    _Heading? heading;
    for (var index = 0; index < elements.length; index++) {
      final element = elements[index];
      final name = element.name.local.toLowerCase();
      if (name.length != 2 ||
          !name.startsWith('h') ||
          int.tryParse(name[1]) == null) {
        continue;
      }
      final text = _clean(element.innerText.split(_lineBreakMarker).first);
      if (text != null) {
        heading = _Heading(
          title: text,
          level: int.parse(name[1]),
          order: index * _lineScale,
        );
        break;
      }
    }

    return _ContentDocument(
      blocks: blocks,
      anchorOrders: anchors,
      heading: heading,
    );
  }

  static const _lineScale = 10000;

  static bool _endsSentence(String text) {
    const endings = '。！？；：」』…!?;:”’';
    return endings.contains(text[text.length - 1]);
  }

  final List<_Block> blocks;
  final Map<String, int> anchorOrders;
  final _Heading? heading;

  int? orderOfAnchor(String anchor) => anchorOrders[anchor];

  List<String> paragraphsInRange(int start, int? end) {
    return [
      for (final block in blocks)
        if (block.order >= start && (end == null || block.order < end))
          block.text,
    ];
  }

  static String? _clean(String value) {
    final cleaned = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned.isEmpty ? null : cleaned;
  }
}

class _Heading {
  const _Heading({
    required this.title,
    required this.level,
    required this.order,
  });

  final String title;
  final int level;
  final int order;
}
