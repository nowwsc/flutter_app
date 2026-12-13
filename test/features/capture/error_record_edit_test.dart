import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/capture/data/error_record_repository.dart';
import 'package:drift/drift.dart' show Value;

void main() {
  late AppDatabase database;
  late DriftErrorRecordRepository repository;

  setUp(() async {
    database = AppDatabase.memory();
    repository = DriftErrorRecordRepository(database);
    await database
        .into(database.books)
        .insert(
          BooksCompanion.insert(
            id: 'book-1',
            title: '刑法学',
            format: BookFormatData.txt,
            filePath: '/books/x.txt',
            fileHash: 'hash-t16',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await database
        .into(database.chapters)
        .insert(
          ChaptersCompanion.insert(
            id: 'ch-1',
            bookId: 'book-1',
            level: 1,
            ordinal: 1,
            title: '第一章',
            path: '第一章',
          ),
        );
    await database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: 'n-1',
            bookId: 'book-1',
            chapterId: 'ch-1',
            level: 3,
            title: '可撤销合同',
            anchorPath: '第一章',
            origin: NodeOriginData.extract,
            mastery: const Value(MasteryData.fragile),
            errorCount: const Value(2),
            createdAt: 1,
            updatedAt: 1,
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  Future<ErrorRecord> insertError({
    String id = 'e-1',
    String question = '题干一',
  }) {
    return repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: question,
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n-1',
        errorType: ErrorType.conceptConfusion,
      ),
    );
  }

  test('按节点监听错题，最近发生在前', () async {
    await insertError(id: 'e-1');
    await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干二',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n-1',
      ),
    );

    final errors = await repository.watchByNode('n-1').first;
    expect(errors, hasLength(2));
    expect(errors.first.question, '题干二'); // 后插入的发生时间更晚
  });

  test('编辑错题后列表内容随之更新', () async {
    final saved = await insertError();

    final updates = repository.watchByNode('n-1').skip(1).first;
    await repository.update(
      saved.id,
      const ErrorRecordDraft(
        bookId: 'book-1',
        question: '改过的题干',
        userAnswer: '改过的答案',
        correctAnswer: '改过的正解',
        inputMethod: ErrorInputMethod.manual,
        errorType: ErrorType.calculation,
      ),
    );

    final errors = await updates;
    expect(errors.single.question, '改过的题干');
    expect(errors.single.userAnswer, '改过的答案');
    expect(errors.single.correctAnswer, '改过的正解');
    expect(errors.single.errorType, ErrorType.calculation);
  });

  test('删除错题同时回退节点错误次数', () async {
    final saved = await insertError();
    var node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n-1'))).getSingle();
    expect(node.errorCount, 3); // 原 2 + 1

    await repository.delete(saved.id);

    expect(await database.select(database.errorRecords).get(), isEmpty);
    node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n-1'))).getSingle();
    expect(node.errorCount, 2);
  });

  test('删除最后一题时清空最近错误时间', () async {
    await database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: 'n-2',
            bookId: 'book-1',
            chapterId: 'ch-1',
            level: 3,
            title: '新知识点',
            anchorPath: '第一章',
            origin: NodeOriginData.extract,
            errorCount: const Value(0),
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    final saved = await repository.create(
      const ErrorRecordDraft(
        bookId: 'book-1',
        question: '唯一一题',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n-2',
      ),
    );
    await repository.delete(saved.id);

    final node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n-2'))).getSingle();
    expect(node.errorCount, 0);
    expect(node.lastErrorAt, isNull);
  });
}
