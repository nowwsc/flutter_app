import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';

/// 为测试中的 fake 仓储补齐 T21 新增方法的空实现，避免每个 fake 重复样板。
mixin NoopErrorDiagnosisRepository implements ErrorRecordRepository {
  @override
  Future<void> saveDiagnosis(
    String id, {
    required ErrorType? errorType,
    required String? diagnosis,
    required String? advice,
    required String? anchorQuote,
    required double? confidence,
  }) async {}

  @override
  Future<void> setDiagnosisDoubt(String id, bool doubt) async {}

  @override
  Future<ErrorRecord?> findById(String id) async => null;
}
