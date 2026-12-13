import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../services/ai/ai_client.dart';
import '../../../services/ai/prompt_library.dart';
import '../../capture/domain/error_record.dart';
import '../../settings/domain/ai_settings.dart';
import '../../structure/domain/anchor_match.dart';
import '../../structure/domain/chapter.dart';
import '../../structure/domain/knowledge_node.dart';
import 'error_diagnosis.dart';

/// T21 错题诊断：依据题干、两次答案、知识点释义与教材原文片段，
/// 产出结构化诊断（表 9 契约）。失败时抛 [AiException]/[AiSchemaException]/
/// [ErrorDiagnosisException]，由调用方降级为「无 AI 建议」。
class DiagnoseErrorUseCase {
  const DiagnoseErrorUseCase({
    required this.settings,
    required this.keys,
    required this.prompts,
    required this.ai,
    required this.chapters,
    this.contextCharLimit = 3000,
  });

  final AiSettingsStore settings;
  final AiKeyStore keys;
  final PromptLibrary prompts;
  final AiClient ai;
  final ChapterRepository chapters;
  final int contextCharLimit;

  Future<DiagnosisResult> call(
    ErrorRecord record, {
    KnowledgeNode? node,
  }) async {
    final config = await settings.read();
    if (!config.isConfigured) {
      throw const ErrorDiagnosisException(
        '请先在设置中配置模型服务地址与模型名',
      );
    }

    final nodeSummary = node?.summary ?? '';
    final context = await _buildContext(node?.chapterId);

    final apiKey = await keys.readKey() ?? '';
    final connection = AiConnection(
      baseUrl: config.baseUrl.trim(),
      model: config.model.trim(),
      apiKey: apiKey,
      temperature: config.temperature,
      timeout: config.timeout,
    );

    final template = await prompts.errorDiagnosis();
    final prompt = template
        .replaceAll('{{question}}', record.question)
        .replaceAll('{{user_answer}}', record.userAnswer)
        .replaceAll('{{correct_answer}}', record.correctAnswer)
        .replaceAll('{{node_summary}}', nodeSummary)
        .replaceAll('{{context}}', context);

    return ai.completeJson<DiagnosisResult>(
      connection: connection,
      request: AiRequest(
        task: AiTask.errorDiagnosis,
        bookId: record.bookId,
        idempotencyKey: _idempotencyKey(
          model: connection.model,
          record: record,
          nodeSummary: nodeSummary,
          context: context,
        ),
        systemPrompt: prompt,
        userPrompt: '请诊断这道错题，只输出 JSON。',
      ),
      parse: (json) => _parse(json, context),
    );
  }

  Future<String> _buildContext(String? chapterId) async {
    if (chapterId == null) {
      return '';
    }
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

  DiagnosisResult _parse(Map<String, Object?> json, String context) {
    final rawType = json['error_type'];
    if (rawType is! String) {
      throw const AiSchemaException('error_type 必须为字符串');
    }
    final errorType = _errorTypeOf(rawType);
    if (errorType == null) {
      throw AiSchemaException('error_type 取值非法：$rawType');
    }

    final diagnosis = _string(json['diagnosis']);
    if (diagnosis == null) {
      throw const AiSchemaException('diagnosis 必须为非空字符串');
    }
    final advice = _string(json['advice']);
    if (advice == null) {
      throw const AiSchemaException('advice 必须为非空字符串');
    }

    final anchorQuote = _string(json['anchor_quote']);
    if (anchorQuote == null) {
      throw const AiSchemaException('anchor_quote 必须为非空字符串');
    }
    final normalizedContext = normalizeAnchor(context);
    if (normalizedContext.isEmpty ||
        !normalizedContext.contains(normalizeAnchor(anchorQuote))) {
      throw const AiSchemaException('anchor_quote 未在教材原文片段中出现');
    }

    final rawConfidence = json['confidence'];
    if (rawConfidence is! num) {
      throw const AiSchemaException('confidence 必须为数字');
    }
    final confidence = rawConfidence.toDouble().clamp(0.0, 1.0);

    return DiagnosisResult(
      errorType: errorType,
      diagnosis: diagnosis,
      advice: advice,
      anchorQuote: anchorQuote,
      confidence: confidence.toDouble(),
    );
  }

  ErrorType? _errorTypeOf(String label) {
    for (final type in ErrorType.values) {
      if (type.label == label) {
        return type;
      }
    }
    return null;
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
            '$model\n${record.question}\n${record.userAnswer}'
            '\n${record.correctAnswer}\n$nodeSummary\n$context',
          ),
        )
        .toString();
  }
}
