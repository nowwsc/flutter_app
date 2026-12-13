import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';

/// 为测试中的 fake 提示词库提供所有方法的空实现，直接 `with` 即可。
mixin NoopPromptLibrary implements PromptLibrary {
  @override
  Future<String> knowledgeExtraction() async => '';

  @override
  Future<String> ocrExtraction() async => '';

  @override
  Future<String> errorDiagnosis() async => '';

  @override
  Future<String> bookQuestion() async => '';

  @override
  Future<String> variantTraining() async => '';
}
