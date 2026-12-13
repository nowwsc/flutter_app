import 'package:flutter/services.dart';

abstract interface class PromptLibrary {
  Future<String> knowledgeExtraction();

  Future<String> ocrExtraction();

  /// 错题诊断提示词（T21），变量见模板内 {{...}}。
  Future<String> errorDiagnosis();

  /// 书籍问答提示词（T20），变量见模板内 {{...}}。
  Future<String> bookQuestion();

  /// 变式训练提示词（T22），变量见模板内 {{...}}。
  Future<String> variantTraining();
}

/// 提示词放在 assets/prompts 下，调整模板不需要改代码。
class AssetPromptLibrary implements PromptLibrary {
  const AssetPromptLibrary({this.bundle});

  final AssetBundle? bundle;

  @override
  Future<String> knowledgeExtraction() {
    return (bundle ?? rootBundle).loadString(
      'assets/prompts/knowledge_extraction.txt',
    );
  }

  @override
  Future<String> ocrExtraction() {
    return (bundle ?? rootBundle).loadString('assets/prompts/ocr_extract.txt');
  }

  @override
  Future<String> errorDiagnosis() {
    return (bundle ?? rootBundle).loadString(
      'assets/prompts/error_diagnosis.txt',
    );
  }

  @override
  Future<String> bookQuestion() {
    return (bundle ?? rootBundle).loadString('assets/prompts/book_question.txt');
  }

  @override
  Future<String> variantTraining() {
    return (bundle ?? rootBundle).loadString(
      'assets/prompts/variant_training.txt',
    );
  }
}
