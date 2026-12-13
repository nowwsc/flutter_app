import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/review/data/review_log_repository.dart';
import 'package:cuoti_wisdom_tree/features/review/data/variant_repository.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_log.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftVariantRepository variants;
  late DriftReviewLogRepository reviewLogs;

  setUp(() async {
    database = AppDatabase.memory();
    variants = DriftVariantRepository(database);
    reviewLogs = DriftReviewLogRepository(database);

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
    await database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: 'n1',
            bookId: 'book-1',
            chapterId: 'ch-1',
            level: 3,
            title: '犯罪故意',
            anchorPath: '第一章/犯罪故意',
            origin: NodeOriginData.extract,
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await database
        .into(database.errorRecords)
        .insert(
          ErrorRecordsCompanion.insert(
            id: 'e1',
            bookId: 'book-1',
            nodeId: const Value('n1'),
            question: '犯罪故意包括哪些要素',
            inputMethod: InputMethodData.manual,
            occurredAt: 1,
            createdAt: 1,
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> seedRightReview(int reviewedAt) {
    return database
        .into(database.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            id: 'seed-$reviewedAt',
            nodeId: 'n1',
            round: 1,
            result: ReviewResultData.right,
            reviewedAt: reviewedAt,
          ),
        );
  }

  Future<MasteryData> nodeMastery() async {
    final node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n1'))).getSingle();
    return node.mastery;
  }

  test('变式题落库后可按来源错题取回最新一条', () async {
    await variants.create(
      nodeId: 'n1',
      sourceErrorId: 'e1',
      question: '题干一',
      answer: '答案一',
    );
    final latest = await variants.create(
      nodeId: 'n1',
      sourceErrorId: 'e1',
      question: '题干二',
      answer: '答案二',
      explanation: '解析二',
    );

    expect(latest.id, isNotNull);
    final found = await variants.latestForError('e1');
    expect(found, isNotNull);
    expect(found!.question, '题干二');
    expect(found.answer, '答案二');
    expect(found.explanation, '解析二');
  });

  test('自评写入 review_log 并回写错题复习字段', () async {
    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );

    final logs = await (database.select(
      database.reviewLogs,
    )..where((row) => row.nodeId.equals('n1'))).get();
    expect(logs, hasLength(1));
    expect(logs.single.round, 1);
    expect(logs.single.result, ReviewResultData.right);
    expect(logs.single.errorId, 'e1');

    final record = await (database.select(
      database.errorRecords,
    )..where((row) => row.id.equals('e1'))).getSingle();
    expect(record.reviewCount, 1);
    expect(record.lastResult, ReviewResultData.right);
    expect(record.lastReviewedAt, isNotNull);
  });

  test('多次自评轮次递增且结果取最近一次', () async {
    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );
    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.wrong,
    );

    final logs =
        await (database.select(database.reviewLogs)
              ..where((row) => row.nodeId.equals('n1'))
              ..orderBy([(row) => OrderingTerm.asc(row.round)]))
            .get();
    expect(logs.map((row) => row.round), [1, 2]);

    final record = await (database.select(
      database.errorRecords,
    )..where((row) => row.id.equals('e1'))).getSingle();
    expect(record.reviewCount, 2);
    expect(record.lastResult, ReviewResultData.wrong);
  });

  test('待归类错题只回写复习字段，不写 review_log', () async {
    await reviewLogs.record(errorId: 'e1', result: ReviewResult.wrong);

    final logs = await database.select(database.reviewLogs).get();
    expect(logs, isEmpty);

    final record = await (database.select(
      database.errorRecords,
    )..where((row) => row.id.equals('e1'))).getSingle();
    expect(record.reviewCount, 1);
    expect(record.lastResult, ReviewResultData.wrong);
  });

  test('自评不会时节点回到易错', () async {
    await (database.update(database.nodes)..where((row) => row.id.equals('n1')))
        .write(const NodesCompanion(mastery: Value(MasteryData.learning)));

    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.wrong,
    );

    final node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n1'))).getSingle();
    expect(node.mastery, MasteryData.fragile);
  });

  test('自评会时保持节点原掌握度', () async {
    await (database.update(database.nodes)..where((row) => row.id.equals('n1')))
        .write(const NodesCompanion(mastery: Value(MasteryData.learning)));

    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );

    final node = await (database.select(
      database.nodes,
    )..where((row) => row.id.equals('n1'))).getSingle();
    expect(node.mastery, MasteryData.learning);
  });

  test('连续答对跨日达标后节点转已掌握', () async {
    await (database.update(database.nodes)..where((row) => row.id.equals('n1')))
        .write(const NodesCompanion(mastery: Value(MasteryData.learning)));
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    await seedRightReview(
      midnight
          .subtract(const Duration(days: 2))
          .add(const Duration(hours: 9))
          .millisecondsSinceEpoch,
    );
    await seedRightReview(
      midnight
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 9))
          .millisecondsSinceEpoch,
    );

    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );

    expect(await nodeMastery(), MasteryData.mastered);
  });

  test('同日连续答对不转已掌握', () async {
    await (database.update(database.nodes)..where((row) => row.id.equals('n1')))
        .write(const NodesCompanion(mastery: Value(MasteryData.learning)));
    final now = DateTime.now();
    await seedRightReview(
      now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
    );
    await seedRightReview(
      now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
    );

    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );

    expect(await nodeMastery(), MasteryData.learning);
  });

  test('答错中断连续计数后不转已掌握', () async {
    await (database.update(database.nodes)..where((row) => row.id.equals('n1')))
        .write(const NodesCompanion(mastery: Value(MasteryData.learning)));
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    await seedRightReview(
      midnight
          .subtract(const Duration(days: 2))
          .add(const Duration(hours: 9))
          .millisecondsSinceEpoch,
    );
    await seedRightReview(
      midnight
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 9))
          .millisecondsSinceEpoch,
    );

    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.wrong,
    );
    await reviewLogs.record(
      nodeId: 'n1',
      errorId: 'e1',
      result: ReviewResult.right,
    );

    expect(await nodeMastery(), MasteryData.fragile);
  });
}
