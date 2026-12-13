import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/save_error_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) => Stream.value(const []);

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}
  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async => const [];
  final List<ErrorRecordDraft> drafts = [];

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async {
    drafts.add(draft);
    return ErrorRecord(
      id: 'e-${drafts.length}',
      bookId: draft.bookId,
      question: draft.question,
      userAnswer: draft.userAnswer,
      correctAnswer: draft.correctAnswer,
      inputMethod: draft.inputMethod,
      occurredAt: 1,
      nodeId: draft.nodeId,
      errorType: draft.errorType,
    );
  }
}

ErrorRecordDraft _draft({
  String bookId = 'book-1',
  String question = '题干',
  String userAnswer = '我的答案',
  String correctAnswer = '正确答案',
  String? nodeId,
}) {
  return ErrorRecordDraft(
    bookId: bookId,
    question: question,
    userAnswer: userAnswer,
    correctAnswer: correctAnswer,
    inputMethod: ErrorInputMethod.ocr,
    nodeId: nodeId,
  );
}

void main() {
  late _FakeRepository repository;
  late SaveErrorUseCase useCase;

  setUp(() {
    repository = _FakeRepository();
    useCase = SaveErrorUseCase(repository: repository);
  });

  test('三个必填字段为空时抛出校验错误且不落库', () async {
    await expectLater(
      useCase(
        _draft(question: '  ', userAnswer: '', correctAnswer: '\n'),
      ),
      throwsA(
        isA<ErrorRecordValidationException>().having(
          (error) => error.errors.keys,
          'errors',
          containsAll([
            ErrorField.question,
            ErrorField.userAnswer,
            ErrorField.correctAnswer,
          ]),
        ),
      ),
    );
    expect(repository.drafts, isEmpty);
  });

  test('未选择教材时提示选择教材', () async {
    await expectLater(
      useCase(_draft(bookId: '  ')),
      throwsA(
        isA<ErrorRecordValidationException>().having(
          (error) => error.errors[ErrorField.book],
          'book',
          '请选择教材',
        ),
      ),
    );
    expect(repository.drafts, isEmpty);
  });

  test('保存前去除首尾空白，空白可选项归一为 null', () async {
    final saved = await useCase(
      _draft(
        question: '  题干  ',
        userAnswer: ' 我的答案 ',
        correctAnswer: '正确答案\n',
        nodeId: '   ',
      ),
    );

    final draft = repository.drafts.single;
    expect(draft.question, '题干');
    expect(draft.userAnswer, '我的答案');
    expect(draft.correctAnswer, '正确答案');
    expect(draft.nodeId, isNull);
    expect(saved.id, 'e-1');
  });

  test('知识点与错误类型缺省也能保存', () async {
    await useCase(_draft());

    final draft = repository.drafts.single;
    expect(draft.nodeId, isNull);
    expect(draft.errorType, isNull);
  });
}
