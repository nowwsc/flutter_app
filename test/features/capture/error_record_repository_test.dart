import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/sync_entities.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/capture/data/error_record_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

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
            fileHash: 'hash-1',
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
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> insertNode(
    String id, {
    MasteryData mastery = MasteryData.unlearned,
    int errorCount = 0,
  }) async {
    await database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: id,
            bookId: 'book-1',
            chapterId: 'ch-1',
            level: 3,
            title: '知识点 $id',
            anchorPath: '第一章',
            origin: NodeOriginData.extract,
            mastery: Value(mastery),
            errorCount: Value(errorCount),
            createdAt: 1,
            updatedAt: 1,
          ),
        );
  }

  test('保存后立即可查到记录', () async {
    await insertNode('n1');

    final saved = await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.ocr,
        nodeId: 'n1',
        errorType: ErrorType.conceptConfusion,
        originalImage: '/tmp/a.jpg',
        ocrConfidence: 0.87,
      ),
    );

    final rows = await database.select(database.errorRecords).get();
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(row.id, saved.id);
    expect(row.question, '题干');
    expect(row.userAnswer, '我的答案');
    expect(row.correctAnswer, '正确答案');
    expect(row.nodeId, 'n1');
    expect(row.errorType, '概念混淆');
    expect(row.inputMethod, InputMethodData.ocr);
    expect(row.originalImage, '/tmp/a.jpg');
    expect(row.ocrConfidence, 0.87);
  });

  test('C09 断网时本地保存成功并标记待同步', () async {
    // 录入只写本地库，不依赖任何网络；同步由后继的同步代理完成。
    final saved = await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '离线录入的错题',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.manual,
      ),
    );

    final rows = await database.select(database.errorRecords).get();
    expect(rows.map((row) => row.id), contains(saved.id));

    final meta = await (database.select(database.syncMetas)..where(
          (row) =>
              row.entity.equals(SyncEntities.errorRecord) &
              row.entityId.equals(saved.id),
        ))
        .getSingle();
    expect(meta.dirty, 1, reason: '联网后应被同步代理推送');
  });

  test('保存后节点缓存与掌握度同步更新', () async {
    await insertNode('n1', errorCount: 2);

    await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n1',
      ),
    );

    final node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n1'))).getSingle();
    expect(node.errorCount, 3); // 原 2 + 1
    expect(node.lastErrorAt, isNotNull);
    expect(node.mastery, MasteryData.fragile); // 未学 → 易错
  });

  test('已处于学习中或已掌握的节点掌握度保持不变', () async {
    await insertNode('n-learning', mastery: MasteryData.learning);
    await insertNode('n-mastered', mastery: MasteryData.mastered);

    for (final nodeId in ['n-learning', 'n-mastered']) {
      await repository.create(
        ErrorRecordDraft(
          bookId: 'book-1',
          question: '题干',
          userAnswer: '我的答案',
          correctAnswer: '正确答案',
          inputMethod: ErrorInputMethod.manual,
          nodeId: nodeId,
        ),
      );
    }

    final rows = await database.select(database.nodes).get();
    final byId = {for (final row in rows) row.id: row};
    expect(byId['n-learning']!.mastery, MasteryData.learning);
    expect(byId['n-mastered']!.mastery, MasteryData.mastered);
    expect(byId['n-learning']!.errorCount, 1);
  });

  test('未指定知识点时仍可保存并进入待归类', () async {
    await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: '我的答案',
        correctAnswer: '正确答案',
        inputMethod: ErrorInputMethod.ocr,
      ),
    );

    final row = (await database.select(database.errorRecords).get()).single;
    expect(row.nodeId, isNull);
  });

  test('findById 不存在返回 null，存在返回记录', () async {
    expect(await repository.findById('missing'), isNull);

    await insertNode('n1');
    final saved = await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: 'a',
        correctAnswer: 'b',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n1',
      ),
    );

    final found = (await repository.findById(saved.id))!;
    expect(found.id, saved.id);
    expect(found.question, '题干');
    expect(found.diagnosisDoubt, isFalse);
    expect(found.aiDiagnosis, isNull);
  });

  test('saveDiagnosis 持久化诊断字段并重置存疑标记', () async {
    await insertNode('n1');
    final saved = await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: 'a',
        correctAnswer: 'b',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n1',
      ),
    );

    await repository.setDiagnosisDoubt(saved.id, true);
    await repository.saveDiagnosis(
      saved.id,
      errorType: ErrorType.calculation,
      diagnosis: '符号代错',
      advice: '重做一遍',
      anchorQuote: '力的单位是牛顿',
      confidence: 0.8,
    );

    final found = (await repository.findById(saved.id))!;
    expect(found.errorType, ErrorType.calculation);
    expect(found.aiDiagnosis, '符号代错');
    expect(found.aiAdvice, '重做一遍');
    expect(found.aiAnchorQuote, '力的单位是牛顿');
    expect(found.aiConfidence, 0.8);
    expect(found.diagnosisDoubt, isFalse);
  });

  test('setDiagnosisDoubt 切换存疑且保留诊断内容', () async {
    await insertNode('n1');
    final saved = await repository.create(
      ErrorRecordDraft(
        bookId: 'book-1',
        question: '题干',
        userAnswer: 'a',
        correctAnswer: 'b',
        inputMethod: ErrorInputMethod.manual,
        nodeId: 'n1',
      ),
    );

    await repository.saveDiagnosis(
      saved.id,
      errorType: ErrorType.other,
      diagnosis: 'd',
      advice: 'ad',
      anchorQuote: 'q',
      confidence: 0.5,
    );
    await repository.setDiagnosisDoubt(saved.id, true);
    var found = (await repository.findById(saved.id))!;
    expect(found.diagnosisDoubt, isTrue);
    expect(found.aiDiagnosis, 'd');

    await repository.setDiagnosisDoubt(saved.id, false);
    found = (await repository.findById(saved.id))!;
    expect(found.diagnosisDoubt, isFalse);
  });
}
