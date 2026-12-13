import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../services/ai/ai_client.dart';
import '../../../services/ai/prompt_library.dart';
import '../../capture/domain/error_record.dart';
import '../../settings/domain/ai_settings.dart';
import '../../structure/domain/anchor_match.dart';
import '../../structure/domain/chapter.dart';
import '../../structure/domain/knowledge_node.dart';
import 'variant_question.dart';
import 'variant_repository.dart';

/// T22 变式题生成：依据节点释义、原题与教材原文，生成同知识点的变式题并落库。
///
/// 失败分三类（手册 6.4）：结构不符由 [AiClient] 带错误提示重试一次；
/// 网络/超时按客户端策略重试；内容越界抛 [VariantOutOfScopeException]，
/// 不重试直接丢弃。调用方据此降级为「退回原题重做」。
class GenerateVariantUseCase {
  const GenerateVariantUseCase({
    required this.settings,
    required this.keys,
    required this.prompts,
    required this.ai,
    required this.chapters,
    required this.variants,
    this.contextCharLimit = 3000,
  });

  final AiSettingsStore settings;
  final AiKeyStore keys;
  final PromptLibrary prompts;
  final AiClient ai;
  final ChapterRepository chapters;
  final VariantRepository variants;
  final int contextCharLimit;

  Future<GeneratedVariant> call(
    ErrorRecord record, {
    KnowledgeNode? node,
  }) async {
    if (node == null) {
      throw const VariantGenerationException('该错题尚未归类到知识点，无法生成变式题');
    }

    final config = await settings.read();
    if (!config.isConfigured) {
      throw const VariantGenerationException('请先在设置中配置模型服务地址与模型名');
    }

    final nodeSummary = node.summary ?? '';
    final context = await _buildContext(node.chapterId);
    if (context.isEmpty) {
      throw const VariantGenerationException('该知识点所在章节没有原文，无法校验变式题');
    }

    final apiKey = await keys.readKey() ?? '';
    final connection = AiConnection(
      baseUrl: config.baseUrl.trim(),
      model: config.model.trim(),
      apiKey: apiKey,
      temperature: config.temperature,
      timeout: config.timeout,
    );

    final template = await prompts.variantTraining();
    final prompt = template
        .replaceAll('{{node_summary}}', nodeSummary)
        .replaceAll('{{question}}', record.question)
        .replaceAll('{{answer}}', record.correctAnswer)
        .replaceAll('{{context}}', context);

    final generated = await ai.completeJson<GeneratedVariant>(
      connection: connection,
      request: AiRequest(
        task: AiTask.variantGeneration,
        bookId: record.bookId,
        idempotencyKey: _idempotencyKey(
          model: connection.model,
          record: record,
          nodeSummary: nodeSummary,
          context: context,
        ),
        systemPrompt: prompt,
        userPrompt: '请生成一道变式题，只输出 JSON。',
      ),
      parse: _parse,
    );

    // 内容越界在拿到结构合法的结果后判定，直接丢弃不重试（手册 6.4）。
    final anchorQuote = generated.anchorQuote!;
    if (!normalizeAnchor(context).contains(normalizeAnchor(anchorQuote))) {
      throw const VariantOutOfScopeException('变式题引用了教材原文之外的内容');
    }

    return variants.create(
      nodeId: node.id,
      sourceErrorId: record.id,
      question: generated.question,
      answer: generated.answer,
      explanation: generated.explanation,
    );
  }

  Future<String> _buildContext(String chapterId) async {
    final chapter = await chapters.watchById(chapterId).first;
    if (chapter == null) {
      return '';
    }
    final paragraphs = chapter.paragraphs
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();
    if (paragraphs.isEmpty) {
      return '';
    }
    final full = paragraphs.join('\n');
    return full.length <= contextCharLimit
        ? full
        : full.substring(0, contextCharLimit);
  }

  /// 只做结构校验：结构不符交由客户端带错误提示重试一次。
  GeneratedVariant _parse(Map<String, Object?> json) {
    final question = _string(json['question']);
    if (question == null) {
      throw const AiSchemaException('question 必须为非空字符串');
    }
    final answer = _string(json['answer']);
    if (answer == null) {
      throw const AiSchemaException('answer 必须为非空字符串');
    }
    final anchorQuote = _string(json['anchor_quote']);
    if (anchorQuote == null) {
      throw const AiSchemaException('anchor_quote 必须为非空字符串');
    }
    return GeneratedVariant(
      question: question,
      answer: answer,
      explanation: _string(json['explanation']),
      anchorQuote: anchorQuote,
    );
  }

  String? _string(Object? value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _idempotencyKey({
    required String model,
    required ErrorRecord record,
    required String nodeSummary,
    required String context,
  }) {
    return sha256
        .convert(
          utf8.encode(
            '$model\n${record.question}\n${record.correctAnswer}'
            '\n$nodeSummary\n$context',
          ),
        )
        .toString();
  }
}
