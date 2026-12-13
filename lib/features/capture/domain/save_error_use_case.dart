import 'error_record.dart';

/// 保存错题。手册 5.3：只校验三个必填字段，
/// 知识点、错误类型、章节归属均可缺省，避免用户因选不出而放弃保存。
class SaveErrorUseCase {
  const SaveErrorUseCase({required this.repository});

  final ErrorRecordRepository repository;

  Future<ErrorRecord> call(ErrorRecordDraft draft) async {
    final errors = validateErrorDraft(draft);
    if (errors.isNotEmpty) {
      throw ErrorRecordValidationException(errors);
    }
    return repository.create(draft.normalized());
  }
}

/// 编辑错题，与保存共用同一套校验。
class UpdateErrorUseCase {
  const UpdateErrorUseCase({required this.repository});

  final ErrorRecordRepository repository;

  Future<void> call(String id, ErrorRecordDraft draft) async {
    final errors = validateErrorDraft(draft);
    if (errors.isNotEmpty) {
      throw ErrorRecordValidationException(errors);
    }
    await repository.update(id, draft.normalized());
  }
}
