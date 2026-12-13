import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/features/capture/data/draft_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/draft.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('保存后可取回最近草稿，字段往返完整', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = DriftDraftRepository(database);

    expect(await repository.loadLatest(), isNull);

    await repository.save(
      const Draft(
        id: 'd1',
        question: '题干',
        bookId: 'b1',
        userAnswer: 'A',
        correctAnswer: 'B',
        errorType: ErrorType.calculation,
        nodeId: 'n1',
        imagePath: '/img.jpg',
        inputMethod: ErrorInputMethod.manual,
        updatedAt: 100,
      ),
    );

    final loaded = await repository.loadLatest();
    expect(loaded, isNotNull);
    expect(loaded!.question, '题干');
    expect(loaded.bookId, 'b1');
    expect(loaded.userAnswer, 'A');
    expect(loaded.correctAnswer, 'B');
    expect(loaded.errorType, ErrorType.calculation);
    expect(loaded.nodeId, 'n1');
    expect(loaded.imagePath, '/img.jpg');
    expect(loaded.inputMethod, ErrorInputMethod.manual);
  });

  test('再次保存替换旧草稿，全局只留一份', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = DriftDraftRepository(database);

    await repository.save(
      const Draft(id: 'd1', question: '第一份', updatedAt: 1),
    );
    await repository.save(
      const Draft(id: 'd2', question: '第二份', updatedAt: 2),
    );

    final loaded = await repository.loadLatest();
    expect(loaded!.id, 'd2');
    expect(loaded.question, '第二份');

    final rows = await database.select(database.drafts).get();
    expect(rows, hasLength(1));
  });

  test('清空后取不到草稿', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = DriftDraftRepository(database);

    await repository.save(const Draft(id: 'd1', question: 'q', updatedAt: 1));
    expect(await repository.loadLatest(), isNotNull);

    await repository.clear();
    expect(await repository.loadLatest(), isNull);
  });
}
