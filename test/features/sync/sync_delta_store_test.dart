import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/sync_meta_writer.dart';
import 'package:cuoti_wisdom_tree/features/capture/data/error_record_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/node_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/features/sync/data/sync_delta_store.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_change.dart';
import 'package:flutter_test/flutter_test.dart';

class _Seed {
  const _Seed({required this.chapterId, required this.nodeId, required this.errorId});

  final String chapterId;
  final String nodeId;
  final String errorId;
}

Future<_Seed> _seed(AppDatabase db, {String bookId = 'b1', int at = 100}) async {
  final books = DriftBookRepository(db);
  await books.insertBook(
    NewBook(
      id: bookId,
      title: '刑法学',
      format: BookFormat.txt,
      filePath: '/books/$bookId.txt',
      fileHash: 'hash-$bookId',
      createdAt: at,
    ),
  );
  final chapters = DriftChapterRepository(db);
  await chapters.replaceForBook(bookId, const [
    ChapterNode(
      title: '第一章',
      level: 1,
      ordinal: 1,
      path: '第一章',
      paragraphs: ['正文'],
    ),
  ]);
  final chapter = (await chapters.watchByBook(bookId).first).single;
  final node = await DriftNodeRepository(db).addManual(
    bookId: bookId,
    chapterId: chapter.id,
    anchorPath: '第一章',
    title: '极限',
  );
  final error = await DriftErrorRecordRepository(db).create(
    ErrorRecordDraft(
      bookId: bookId,
      nodeId: node.id,
      question: '求极限',
      userAnswer: '1',
      correctAnswer: '0',
      inputMethod: ErrorInputMethod.manual,
    ),
  );
  return _Seed(
    chapterId: chapter.id,
    nodeId: node.id,
    errorId: error.id,
  );
}

void main() {
  late AppDatabase source;
  late AppDatabase target;
  late DriftSyncDeltaStore sourceStore;
  late DriftSyncDeltaStore targetStore;

  setUp(() {
    source = AppDatabase.memory();
    target = AppDatabase.memory();
    sourceStore = DriftSyncDeltaStore(source);
    targetStore = DriftSyncDeltaStore(target);
  });

  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('待推送记录按父表到子表排序，并可在另一库应用', () async {
    final seed = await _seed(source);

    final records = await sourceStore.exportPending();

    expect(
      [for (final record in records) record.entity],
      ['book', 'chapter', 'node', 'error_record'],
    );
    expect(records.every((record) => record.operation == SyncOperation.upsert), isTrue);

    final applied = await targetStore.applyRemote(records);

    expect(applied.upserted, records.length);
    expect(applied.deleted, 0);
    expect((await target.select(target.books).get()).single.title, '刑法学');
    expect(
      (await target.select(target.errorRecords).get()).single.question,
      '求极限',
    );
    expect(
      (await target.select(target.nodes).get()).single.id,
      seed.nodeId,
    );

    final states = await targetStore.localStates();
    expect(states.values.every((state) => state.dirty == false), isTrue);
    expect(await targetStore.exportPending(), isEmpty);
  });

  test('物理删除通过 sync_meta 推导为 delete 记录', () async {
    final seed = await _seed(source);
    await targetStore.applyRemote(await sourceStore.exportPending());

    await DriftErrorRecordRepository(source).delete(seed.errorId);
    final pending = await sourceStore.exportPending();

    final deletion = pending.singleWhere(
      (record) =>
          record.entity == 'error_record' &&
          record.operation == SyncOperation.delete,
    );
    expect(deletion.id, seed.errorId);
    expect(deletion.row, isNull);

    await targetStore.applyRemote([deletion]);

    expect(
      await DriftErrorRecordRepository(target).findById(seed.errorId),
      isNull,
    );
  });

  test('推送成功只清除本次导出的时间戳', () async {
    final seed = await _seed(source);
    final records = await sourceStore.exportPending();
    final bookRecord = records.firstWhere((record) => record.entity == 'book');

    await sourceStore.markPushed(records);
    expect(await sourceStore.exportPending(), isEmpty);

    await SyncMetaWriter(source).markDirty(
      'book',
      'b1',
      at: bookRecord.updatedAt + 10,
    );
    await sourceStore.markPushed([bookRecord]);

    final state = (await sourceStore.localStates())['book:b1'];
    expect(state?.dirty, isTrue);
    expect(seed.chapterId, isNotEmpty);
  });

  test('章节重解析后旧章节产生删除记录', () async {
    final seed = await _seed(source);
    final chapters = DriftChapterRepository(source);

    await chapters.replaceForBook('b1', const [
      ChapterNode(
        title: '绪论',
        level: 1,
        ordinal: 1,
        path: '绪论',
        paragraphs: ['新正文'],
      ),
    ]);

    final pending = await sourceStore.exportPending();
    final removals = [
      for (final record in pending)
        if (record.entity == 'chapter' &&
            record.operation == SyncOperation.delete)
          record,
    ];
    expect(removals.map((record) => record.id), contains(seed.chapterId));
    expect(
      pending.any(
        (record) =>
            record.entity == 'chapter' &&
            record.operation == SyncOperation.upsert,
      ),
      isTrue,
    );
  });

  test('应用远端书籍时保留本机文件路径', () async {
    final records = await _seed(source).then((_) => sourceStore.exportPending());
    await DriftBookRepository(target).insertBook(
      NewBook(
        id: 'b1',
        title: '旧标题',
        format: BookFormat.txt,
        filePath: '/target/b1.txt',
        fileHash: 'target-hash',
        createdAt: 50,
      ),
    );

    await targetStore.applyRemote([
      records.firstWhere((record) => record.entity == 'book'),
    ]);

    final book = (await target.select(target.books).get()).single;
    expect(book.title, '刑法学');
    expect(book.filePath, '/target/b1.txt');
    expect(book.fileHash, 'target-hash');
  });

  test('冲突提示能取到书名与知识点名', () async {
    final seed = await _seed(source);

    expect(await sourceStore.describe('book', 'b1'), '书籍《刑法学》');
    expect(await sourceStore.describe('node', seed.nodeId), '知识点「极限」');
    expect(await sourceStore.describe('error_record', seed.errorId), contains('错题'));
  });
}
