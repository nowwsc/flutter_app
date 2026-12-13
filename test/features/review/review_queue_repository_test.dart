import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/review/data/review_queue_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftReviewQueueRepository queue;

  setUp(() async {
    database = AppDatabase.memory();
    queue = DriftReviewQueueRepository(database);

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
    String? title,
    MasteryData mastery = MasteryData.fragile,
    int deleted = 0,
    String? anchorText,
  }) {
    return database
        .into(database.nodes)
        .insert(
          NodesCompanion.insert(
            id: id,
            bookId: 'book-1',
            chapterId: 'ch-1',
            level: 3,
            title: title ?? '节点$id',
            anchorPath: '第一章/$id',
            anchorText: Value(anchorText),
            origin: NodeOriginData.extract,
            mastery: Value(mastery),
            deleted: Value(deleted),
            createdAt: 1,
            updatedAt: 1,
          ),
        );
  }

  Future<void> insertError(
    String nodeId, {
    required int occurredAt,
    String? question,
    String? anchorQuote,
  }) {
    return database
        .into(database.errorRecords)
        .insert(
          ErrorRecordsCompanion.insert(
            id: 'e-$nodeId-$occurredAt',
            bookId: 'book-1',
            nodeId: Value(nodeId),
            question: question ?? '题干$occurredAt',
            userAnswer: const Value('我的答案'),
            correctAnswer: const Value('正确答案'),
            aiAnchorQuote: Value(anchorQuote),
            inputMethod: InputMethodData.manual,
            occurredAt: occurredAt,
            createdAt: occurredAt,
          ),
        );
  }

  Future<void> insertReview(String nodeId, int reviewedAt) {
    return database
        .into(database.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            id: 'r-$nodeId-$reviewedAt',
            nodeId: nodeId,
            round: 1,
            result: ReviewResultData.right,
            reviewedAt: reviewedAt,
          ),
        );
  }

  test('错误次数降序、最近复习时间升序且未复习优先', () async {
    await insertNode('n1');
    await insertNode('n2');
    await insertNode('n3');
    await insertNode('n4');
    for (var i = 0; i < 3; i++) {
      await insertError('n1', occurredAt: i + 1);
      await insertError('n2', occurredAt: i + 1);
      await insertError('n3', occurredAt: i + 1);
    }
    await insertError('n4', occurredAt: 1);
    await insertReview('n1', 200);
    await insertReview('n2', 100);

    final entries = await queue.loadDaily();

    expect(entries.map((entry) => entry.nodeId), ['n3', 'n2', 'n1', 'n4']);
    expect(entries.first.errorCount, 3);
    expect(entries.first.lastReviewedAt, isNull);
  });

  test('排除已掌握、已删除与无错题的节点', () async {
    await insertNode('n1', mastery: MasteryData.learning);
    await insertNode('n2', mastery: MasteryData.mastered);
    await insertNode('n3', deleted: 1);
    await insertNode('n4');
    for (var i = 0; i < 2; i++) {
      await insertError('n1', occurredAt: i + 1);
      await insertError('n2', occurredAt: i + 1);
      await insertError('n3', occurredAt: i + 1);
    }

    final entries = await queue.loadDaily();

    expect(entries.map((entry) => entry.nodeId), ['n1']);
  });

  test('队列上限十条', () async {
    for (var i = 0; i < 12; i++) {
      await insertNode('n$i');
      await insertError('n$i', occurredAt: i + 1);
    }

    final entries = await queue.loadDaily();

    expect(entries, hasLength(10));
  });

  test('每条取最近一条错题，原文出处缺省回落到节点锚点', () async {
    await insertNode('n1', anchorText: '节点原文');
    await insertError(
      'n1',
      occurredAt: 10,
      question: '较旧题干',
      anchorQuote: '旧引用',
    );
    await insertError(
      'n1',
      occurredAt: 20,
      question: '较新题干',
      anchorQuote: '新引用',
    );
    await insertNode('n2', anchorText: '节点原文');
    await insertError('n2', occurredAt: 30, question: '没有引用的题干');

    final entries = await queue.loadDaily();
    final first = entries.firstWhere((entry) => entry.nodeId == 'n1');
    final second = entries.firstWhere((entry) => entry.nodeId == 'n2');

    expect(first.question, '较新题干');
    expect(first.anchorQuote, '新引用');
    expect(first.errorId, 'e-n1-20');
    expect(second.anchorQuote, '节点原文');
  });
}
