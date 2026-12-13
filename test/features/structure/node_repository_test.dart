import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/node_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/services/parser/txt/txt_parser.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory workspace;
  late AppDatabase database;
  late DriftBookRepository books;
  late DriftChapterRepository chapters;
  late DriftNodeRepository nodes;
  late String chapterId;
  var errSeq = 0;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_node_repo_');
    database = AppDatabase.memory();
    books = DriftBookRepository(database);
    chapters = DriftChapterRepository(database);
    nodes = DriftNodeRepository(database);

    final file = File(p.join(workspace.path, 'book.txt'));
    await file.writeAsString('第一章 总则\n第一条 正文内容。\n');
    await books.insertBook(
      NewBook(
        id: 'book-1',
        title: '测试教材',
        format: BookFormat.txt,
        filePath: file.path,
        fileHash: 'hash-node',
        createdAt: 1700000000000,
      ),
    );
    final parsed = await const TxtParser().parse(file.path);
    await chapters.replaceForBook('book-1', parsed.chapters);
    final summaries = await chapters.watchByBook('book-1').first;
    chapterId = summaries.first.id;
  });

  tearDown(() async {
    await database.close();
    await workspace.delete(recursive: true);
  });

  Future<String> insertNode({
    required String title,
    String? parentId,
    int level = 1,
    String anchorText = '锚点',
    NodeOriginData origin = NodeOriginData.extract,
    MasteryData mastery = MasteryData.unlearned,
  }) async {
    final id = 'node-${title.hashCode.abs()}';
    await database.into(database.nodes).insert(
          NodesCompanion.insert(
            id: id,
            bookId: 'book-1',
            chapterId: chapterId,
            parentId: Value(parentId),
            level: level,
            title: title,
            anchorPath: '第一章 总则',
            anchorText: Value(anchorText),
            origin: origin,
            mastery: Value(mastery),
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    return id;
  }

  Future<void> insertErrors(String nodeId, int count) async {
    for (var i = 0; i < count; i++) {
      final seq = errSeq++;
      await database.into(database.errorRecords).insert(
            ErrorRecordsCompanion.insert(
              id: 'err-$seq',
              bookId: 'book-1',
              nodeId: Value(nodeId),
              question: '题目 $seq',
              inputMethod: InputMethodData.manual,
              occurredAt: 1700000000000 + seq,
              createdAt: 1700000000000 + seq,
            ),
          );
    }
  }

  test('watchByBook 返回掌握度与实时错误聚合，并过滤已删除节点', () async {
    final unlearned = await insertNode(title: '未学节点');
    final fragile =
        await insertNode(title: '易错节点', mastery: MasteryData.fragile);
    final mastered =
        await insertNode(title: '掌握节点', mastery: MasteryData.mastered);
    final deleted = await insertNode(title: '已删节点');

    // 只写 error_record，不更新 node.error_count 缓存，验证实时聚合。
    await insertErrors(fragile, 3);
    await insertErrors(mastered, 1);
    await nodes.softDeleteNode(deleted);

    final list = await nodes.watchByBook('book-1').first;
    final byId = {for (final n in list) n.id: n};

    expect(byId.keys, {unlearned, fragile, mastered}); // 已删节点被过滤
    expect(byId[unlearned]!.mastery, KnowledgeMastery.unlearned);
    expect(byId[unlearned]!.errorCount, 0);
    expect(byId[fragile]!.mastery, KnowledgeMastery.fragile);
    expect(byId[fragile]!.errorCount, 3); // 来自 error_record 实时计数
    expect(byId[mastered]!.mastery, KnowledgeMastery.mastered);
    expect(byId[mastered]!.errorCount, 1);

    // 追加一条错题后，实时计数随数据变化。
    await insertErrors(fragile, 1);
    final after = await nodes.watchByBook('book-1').first;
    expect(
      after.firstWhere((n) => n.id == fragile).errorCount,
      4,
    );
  });

  test('watchByChapter 过滤已软删除的节点', () async {
    final visibleId = await insertNode(title: '可见节点');
    final hiddenId = await insertNode(title: '已删节点');
    await nodes.softDeleteNode(hiddenId);

    final list = await nodes.watchByChapter(chapterId).first;
    expect(list.map((n) => n.id), [visibleId]);
    expect(list.single.deleted, isFalse);
  });

  test('softDeleteNode 级联软删除所有后代节点', () async {
    final root = await insertNode(title: '根', level: 1);
    final child = await insertNode(title: '子', parentId: root, level: 2);
    final grandchild =
        await insertNode(title: '孙', parentId: child, level: 3);

    await nodes.softDeleteNode(root);

    expect(await nodes.watchByChapter(chapterId).first, isEmpty);

    final rows = await database.select(database.nodes).get();
    expect(rows.map((r) => r.id).toSet(), {root, child, grandchild});
    expect(rows.every((r) => r.deleted == 1), isTrue);
  });

  test('restoreNode 恢复节点及其后代', () async {
    final root = await insertNode(title: '根', level: 1);
    final child = await insertNode(title: '子', parentId: root, level: 2);
    await nodes.softDeleteNode(root);

    await nodes.restoreNode(root);

    final list = await nodes.watchByChapter(chapterId).first;
    expect(list.map((n) => n.id).toSet(), {root, child});

    final rows = await database.select(database.nodes).get();
    expect(rows.every((r) => r.deleted == 0), isTrue);
  });

  test('重新抽取时跳过与墓碑指纹相同的候选，但保留新候选', () async {
    await insertNode(title: '保留节点', anchorText: '锚点A');
    final tombstone = await insertNode(title: '已删节点', anchorText: '锚点B');
    await nodes.softDeleteNode(tombstone);

    await nodes.replaceExtractedForChapter(
      bookId: 'book-1',
      chapterId: chapterId,
      anchorPath: '第一章 总则',
      nodes: const [
        ExtractedKnowledgeNode(title: '已删节点', anchorText: '锚点B'),
        ExtractedKnowledgeNode(title: '全新节点', anchorText: '锚点C'),
      ],
    );

    final list = await nodes.watchByChapter(chapterId).first;
    final titles = list.map((n) => n.title).toSet();
    expect(titles, contains('全新节点'));
    expect(titles, isNot(contains('已删节点')));
    // 墓碑仍物理存在，且未被复活。
    final tombstoneRow = await (database.select(database.nodes)
          ..where((row) => row.id.equals(tombstone)))
        .getSingle();
    expect(tombstoneRow.deleted, 1);
    // 未匹配的旧 extract 节点被替换掉。
    expect(titles, isNot(contains('保留节点')));
  });

  test('手动添加的节点在重新抽取后保留', () async {
    final manual = await insertNode(
      title: '手动整理',
      origin: NodeOriginData.user_kept,
    );

    await nodes.replaceExtractedForChapter(
      bookId: 'book-1',
      chapterId: chapterId,
      anchorPath: '第一章 总则',
      nodes: const [
        ExtractedKnowledgeNode(title: 'AI 节点', anchorText: '锚点'),
      ],
    );

    final list = await nodes.watchByChapter(chapterId).first;
    expect(list.map((n) => n.id), contains(manual));
    expect(list.map((n) => n.title), contains('AI 节点'));
  });
}
