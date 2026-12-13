import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../features/settings/domain/ai_settings.dart';
import '../ai/ai_client.dart';
import '../ai/prompt_library.dart';
import 'ocr_result.dart';
import 'ocr_service.dart';

/// 通过 OpenAI 兼容的多模态接口识别图片文字。
/// 之所以走视觉模型而非端上 OCR：手册要求返回逐行置信度以标记可疑段落，
/// 系统 ML Kit 的 Flutter 封装并不暴露该值，而视觉模型可在 JSON 中直接给出。
class AiVisionOcrService implements OcrService {
  const AiVisionOcrService({
    required this.ai,
    required this.settings,
    required this.keys,
    required this.prompts,
  });

  final AiClient ai;
  final AiSettingsStore settings;
  final AiKeyStore keys;
  final PromptLibrary prompts;

  @override
  Future<OcrResult> recognize(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw const OcrException('图片文件不存在，请重新拍摄');
    }

    final configured = await settings.read();
    if (!configured.isConfigured) {
      throw const OcrException('尚未配置模型服务，可先手动输入', unavailable: true);
    }

    final apiKey = await keys.readKey() ?? '';
    final bytes = await file.readAsBytes();
    final prompt = await prompts.ocrExtraction();

    try {
      return await ai.completeJson<OcrResult>(
        connection: AiConnection(
          baseUrl: configured.baseUrl,
          model: configured.model,
          apiKey: apiKey,
          temperature: 0,
          timeout: configured.timeout,
        ),
        request: AiRequest(
          task: AiTask.ocrExtraction,
          bookId: '',
          // 同一张图片复用识别结果，避免重复计费。
          idempotencyKey: sha256.convert(bytes).toString(),
          systemPrompt: prompt,
          userPrompt: '请识别这张图片中的题目文字，按行输出。',
          imageDataUrl: _dataUrl(imagePath, bytes),
        ),
        parse: OcrResult.fromJson,
      );
    } on AiException catch (error) {
      if (error.kind == AiFailureKind.notConfigured) {
        throw OcrException(error.message, unavailable: true, cause: error);
      }
      throw OcrException(_messageOf(error), cause: error);
    } on OcrSchemaException catch (error) {
      throw OcrException('识别结果格式异常，请重试', cause: error);
    }
  }

  String _dataUrl(String path, List<int> bytes) {
    final mime = p.extension(path).toLowerCase() == '.png'
        ? 'image/png'
        : 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }

  String _messageOf(AiException error) {
    return switch (error.kind) {
      AiFailureKind.notConfigured => error.message,
      AiFailureKind.timeout => '识别超时，请重试或手动输入',
      AiFailureKind.network => '无法连接模型服务，请检查网络',
      AiFailureKind.http => '模型服务返回异常（${error.statusCode ?? '未知'}）',
      AiFailureKind.invalidResponse => '识别结果格式异常，请重试',
    };
  }
}
