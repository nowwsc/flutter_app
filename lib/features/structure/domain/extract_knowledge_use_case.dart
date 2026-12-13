import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../../services/ai/ai_client.dart';
import '../../../services/ai/prompt_library.dart';
import '../../../services/parser/book_parser_factory.dart';
import '../../library/domain/book.dart';
import '../../settings/domain/ai_settings.dart';
import 'chapter.dart';
import 'knowledge_node.dart';

class KnowledgeExtractionException implements Exception {
  const KnowledgeExtractionException(this.message);

  final String message;

  @override
  String toString() => 'KnowledgeExtractionException: $message';
}

class ExtractionProgress {
  const ExtractionProgress({
    required this.index,
    required this.total,
    required this.chapterTitle,
  });

  /// 1 起始。
  final int index;
  final int total;
  final String chapterTitle;

  double get fraction => total == 0 ? 0 : index / total;
}

class ChapterExtractionResult {
  const ChapterExtractionResult({
    required this.chapterId,
    required this.chapterTitle,
    this.nodeCount = 0,
    this.skipped = false,
    this.failureMessage,
  });

  final String chapterId;
  final String chapterTitle;
  final int nodeCount;
  final bool skipped;
  final String? failureMessage;

  bool get succeeded => failureMessage == null && !skipped;
  bool get failed => failureMessage != null;
}

class ExtractionReport {
  const ExtractionReport({required this.chapters});

  final List<ChapterExtractionResult> chapters;

  int get successCount => chapters.where((item) => item.succeeded).length;
  int get failureCount => chapters.where((item) => item.failed).length;
  int get skippedCount => chapters.where((item) => item.skipped).length;
  int get nodeCount => chapters.fold(0, (sum, item) => sum + item.nodeCount);

  List<ChapterExtractionResult> get failures =>
      chapters.where((item) => item.failed).toList();
}

/// 按章节调用 AI 抽取知识点，单章失败只跳过该章，不影响其他章节。
class ExtractKnowledgeUseCase {
  const ExtractKnowledgeUseCase({
    required this.books,
    required this.chapters,
    required this.nodes,
    required this.parsers,
    required this.settings,
    required this.keys,
    required this.prompts,
    required this.ai,
    this.batchCharLimit = 8000,
    this.maxNodesPerChapter = 20,
  });

  final BookRepository books;
  final ChapterRepository chapters;
  final NodeRepository nodes;
  final BookParserFactory parsers;
  final AiSettingsStore settings;
  final AiKeyStore keys;
  final PromptLibrary prompts;
  final AiClient ai;
  final int batchCharLimit;
  final int maxNodesPerChapter;

  Future<ExtractionReport> call(
    String bookId, {
    Set<String>? chapterIds,
    void Function(ExtractionProgress progress)? onProgress,
  }) async {
    final config = await settings.read();
    if (!config.isConfigured) {
      throw const KnowledgeExtractionException('请先在设置中配置模型服务地址与模型名');
    }

    final source = await books.findSource(bookId);
    if (source == null) {
      throw const KnowledgeExtractionException('书籍不存在，请重新导入');
    }
    final parser = parsers.parserFor(source.format);
    if (parser == null) {
      throw const KnowledgeExtractionException('当前格式不支持知识点抽取');
    }

    final apiKey = await keys.readKey() ?? '';
    final connection = AiConnection(
      baseUrl: config.baseUrl.trim(),
      model: config.model.trim(),
      apiKey: apiKey,
      temperature: config.temperature,
      timeout: config.timeout,
    );

    final parsed = await parser.parse(source.filePath);
    final summaries = await chapters.watchByBook(bookId).first;
    final parsedByOrdinal = {
      for (final chapter in parsed.chapters) chapter.ordinal: chapter,
    };

    final onlySelected = chapterIds != null && chapterIds.isNotEmpty;
    final targets = <_ExtractionTarget>[];
    for (final summary in summaries) {
      if (onlySelected && !chapterIds.contains(summary.id)) {
        continue;
      }
      final parsedChapter = parsedByOrdinal[summary.ordinal];
      if (parsedChapter == null) {
        continue;
      }
      targets.add(_ExtractionTarget(summary, parsedChapter));
    }

    if (targets.isEmpty) {
      throw const KnowledgeExtractionException('没有找到可抽取的章节');
    }

    final template = await prompts.knowledgeExtraction();
    final results = <ChapterExtractionResult>[];

    for (var index = 0; index < targets.length; index++) {
      final target = targets[index];
      onProgress?.call(
        ExtractionProgress(
          index: index + 1,
          total: targets.length,
          chapterTitle: target.summary.title,
        ),
      );

      try {
        final nodeCount = await _extractChapter(
          bookId: bookId,
          target: target,
          template: template,
          connection: connection,
          treatEmptyAsFailure: onlySelected,
        );
        results.add(
          ChapterExtractionResult(
            chapterId: target.summary.id,
            chapterTitle: target.summary.title,
            nodeCount: nodeCount,
          ),
        );
      } on AiException catch (error) {
        if (error.kind == AiFailureKind.notConfigured ||
            error.statusCode == 401 ||
            error.statusCode == 403) {
          throw KnowledgeExtractionException(_authMessage(error));
        }
        results.add(
          ChapterExtractionResult(
            chapterId: target.summary.id,
            chapterTitle: target.summary.title,
            failureMessage: error.message,
          ),
        );
      } on Object catch (error) {
        results.add(
          ChapterExtractionResult(
            chapterId: target.summary.id,
            chapterTitle: target.summary.title,
            failureMessage: _messageOf(error),
          ),
        );
      }
    }

    return ExtractionReport(chapters: results);
  }

  Future<int> _extractChapter({
    required String bookId,
    required _ExtractionTarget target,
    required String template,
    required AiConnection connection,
    required bool treatEmptyAsFailure,
  }) async {
    final paragraphs = target.parsed.paragraphs
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();
    final fullText = paragraphs.join('\n');
    if (fullText.isEmpty) {
      if (treatEmptyAsFailure) {
        throw const KnowledgeExtractionException('本节没有可抽取的正文');
      }
      return 0;
    }

    final chunks = _splitIntoChunks(paragraphs);
    final extracted = <ExtractedKnowledgeNode>[];
    final seenTitles = <String>{};

    for (final chunk in chunks) {
      final prompt = template
          .replaceAll('{{chapter_title}}', target.summary.title)
          .replaceAll('{{chapter_text}}', chunk);
      final batch = await ai.completeJson<List<ExtractedKnowledgeNode>>(
        connection: connection,
        request: AiRequest(
          task: AiTask.knowledgeExtraction,
          bookId: bookId,
          idempotencyKey: _idempotencyKey(
            model: connection.model,
            chapterTitle: target.summary.title,
            text: chunk,
          ),
          systemPrompt: prompt,
          userPrompt: '请抽取本章知识点，只输出 JSON。',
        ),
        parse: (json) => _parseNodes(json, chunk),
      );

      for (final node in batch) {
        if (seenTitles.add(_normalize(node.title))) {
          extracted.add(node);
        }
      }
    }

    final limited = extracted.take(maxNodesPerChapter).toList();
    await nodes.replaceExtractedForChapter(
      bookId: bookId,
      chapterId: target.summary.id,
      anchorPath: target.summary.path,
      nodes: limited,
    );
    return limited.length;
  }

  List<ExtractedKnowledgeNode> _parseNodes(
    Map<String, Object?> json,
    String chapterText,
  ) {
    final rawNodes = json['nodes'];
    if (rawNodes is! List) {
      throw const AiSchemaException('nodes 必须为数组');
    }

    final normalizedText = _normalize(chapterText);
    final result = <ExtractedKnowledgeNode>[];
    for (var index = 0; index < rawNodes.length; index++) {
      final raw = rawNodes[index];
      if (raw is! Map) {
        throw AiSchemaException('nodes[$index] 必须为对象');
      }

      final title = _string(raw['title']);
      if (title == null) {
        throw AiSchemaException('nodes[$index].title 必须为非空字符串');
      }

      final anchorText = _string(raw['anchor_text']);
      if (anchorText == null) {
        throw AiSchemaException('nodes[$index].anchor_text 必须为非空字符串');
      }
      if (!normalizedText.contains(_normalize(anchorText))) {
        throw AiSchemaException('nodes[$index].anchor_text 未在正文中出现');
      }

      final rawLevel = raw['level'];
      if (rawLevel != null && rawLevel is! num) {
        throw AiSchemaException('nodes[$index].level 必须为数字');
      }
      final level = _clampLevel(rawLevel is num ? rawLevel.toInt() : 3);
      final summary = _string(raw['summary']);

      result.add(
        ExtractedKnowledgeNode(
          title: _clip(title, 20),
          summary: summary == null ? null : _clip(summary, 40),
          anchorText: _clip(anchorText, 40),
          level: level,
        ),
      );
    }
    return result;
  }

  List<String> _splitIntoChunks(List<String> paragraphs) {
    final chunks = <String>[];
    final buffer = StringBuffer();

    void flush() {
      if (buffer.isEmpty) {
        return;
      }
      chunks.add(buffer.toString());
      buffer.clear();
    }

    for (final paragraph in paragraphs) {
      if (paragraph.length > batchCharLimit) {
        flush();
        for (var start = 0; start < paragraph.length; start += batchCharLimit) {
          chunks.add(
            paragraph.substring(
              start,
              min(start + batchCharLimit, paragraph.length),
            ),
          );
        }
        continue;
      }

      final extra = buffer.isEmpty ? paragraph.length : paragraph.length + 1;
      if (buffer.length + extra > batchCharLimit) {
        flush();
      }
      if (buffer.isNotEmpty) {
        buffer.write('\n');
      }
      buffer.write(paragraph);
    }
    flush();

    return chunks;
  }

  String _idempotencyKey({
    required String model,
    required String chapterTitle,
    required String text,
  }) {
    return sha256
        .convert(utf8.encode('$model\n$chapterTitle\n$text'))
        .toString();
  }

  String? _string(Object? value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _clip(String value, int maxLength) {
    return value.length <= maxLength ? value : value.substring(0, maxLength);
  }

  int _clampLevel(int level) {
    if (level < 1) {
      return 1;
    }
    if (level > 3) {
      return 3;
    }
    return level;
  }

  String _normalize(String text) {
    return text
        .replaceAll(
          RegExp(
            r"[\s\u3000\u00A0，。、；：！？…—–·“”‘’（）《》〈〉【】「」『』,.;:!?()\[\]{}'`~@#$%^&*+=|\\/<>_-]+",
          ),
          '',
        )
        .toLowerCase();
  }

  String _authMessage(AiException error) {
    if (error.kind == AiFailureKind.notConfigured) {
      return error.message;
    }
    return '模型服务鉴权失败，请检查 API Key';
  }

  String _messageOf(Object error) {
    if (error is AiException) {
      return error.message;
    }
    if (error is AiSchemaException) {
      return error.message;
    }
    if (error is KnowledgeExtractionException) {
      return error.message;
    }
    return error.toString();
  }
}

class _ExtractionTarget {
  const _ExtractionTarget(this.summary, this.parsed);

  final ChapterSummary summary;
  final ChapterNode parsed;
}
