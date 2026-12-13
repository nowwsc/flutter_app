import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../services/ai/ai_client.dart';
import '../../../services/ai/prompt_library.dart';
import '../../settings/domain/ai_settings.dart';
import '../../structure/domain/anchor_match.dart';
import 'book_context_retriever.dart';
import 'book_qa.dart';

/// T20 书籍问答：依据检索到的原文片段让 AI 回答并给出引用；
/// 超范围返回固定「本书未涉及该内容」；AI 失败退化为关键词检索。
class AskBookUseCase {
  const AskBookUseCase({
    required this.settings,
    required this.keys,
    required this.prompts,
    required this.ai,
    required this.retriever,
  });

  final AiSettingsStore settings;
  final AiKeyStore keys;
  final PromptLibrary prompts;
  final AiClient ai;
  final BookContextRetriever retriever;

  Future<QaResult> call(String bookId, String question) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return const QaKeywordFallback([]);
    }

    final config = await settings.read();
    final context = await retriever.retrieve(bookId, trimmed);

    // 未配置模型或无原文可取时，直接降级关键词检索（手册 6.4）。
    if (!config.isConfigured || context.isEmpty) {
      return QaKeywordFallback(await retriever.search(bookId, trimmed));
    }

    final apiKey = await keys.readKey() ?? '';
    final connection = AiConnection(
      baseUrl: config.baseUrl.trim(),
      model: config.model.trim(),
      apiKey: apiKey,
      temperature: config.temperature,
      timeout: config.timeout,
    );

    final template = await prompts.bookQuestion();
    final prompt = template
        .replaceAll('{{question}}', trimmed)
        .replaceAll('{{context}}', context.text);

    try {
      final answer = await ai.completeJson<QaAnswer>(
        connection: connection,
        request: AiRequest(
          task: AiTask.bookQuestion,
          bookId: bookId,
          idempotencyKey: _idempotencyKey(
            model: connection.model,
            question: trimmed,
            context: context.text,
          ),
          systemPrompt: prompt,
          userPrompt: '请依据原文回答，只输出 JSON。',
        ),
        parse: (json) => _parse(json, context),
      );
      return QaAiAnswer(answer);
    } on AiException {
      return QaKeywordFallback(await retriever.search(bookId, trimmed));
    }
  }

  QaAnswer _parse(Map<String, Object?> json, BookContext context) {
    final inScope = json['in_scope'];
    if (inScope is! bool) {
      throw const AiSchemaException('in_scope 必须为布尔值');
    }

    final answer = _string(json['answer']);
    if (answer == null) {
      throw const AiSchemaException('answer 必须为非空字符串');
    }

    if (!inScope) {
      if (answer != kOutOfScopeAnswer) {
        throw const AiSchemaException(
          '超范围时 answer 必须固定为「本书未涉及该内容」',
        );
      }
      return const QaAnswer(
        answer: kOutOfScopeAnswer,
        citations: [],
        inScope: false,
      );
    }

    final rawCitations = json['citations'];
    if (rawCitations is! List) {
      throw const AiSchemaException('citations 必须为数组');
    }
    final normalizedContext = normalizeAnchor(context.text);
    final citations = <QaCitation>[];
    for (var index = 0; index < rawCitations.length; index++) {
      final raw = rawCitations[index];
      if (raw is! Map) {
        throw AiSchemaException('citations[$index] 必须为对象');
      }
      final sentence = _string(raw['sentence'] ?? raw['text']);
      final chapter = _string(raw['chapter']);
      if (sentence == null) {
        throw AiSchemaException('citations[$index].sentence 必填');
      }
      if (chapter == null) {
        throw AiSchemaException('citations[$index].chapter 必填');
      }
      if (!normalizedContext.contains(normalizeAnchor(sentence))) {
        throw AiSchemaException(
          'citations[$index].sentence 未在原文片段中出现',
        );
      }
      citations.add(QaCitation(sentence: sentence, chapter: chapter));
    }

    return QaAnswer(
      answer: answer,
      citations: citations,
      inScope: true,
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
    required String question,
    required String context,
  }) {
    return sha256
        .convert(utf8.encode('$model\n$question\n$context'))
        .toString();
  }
}
