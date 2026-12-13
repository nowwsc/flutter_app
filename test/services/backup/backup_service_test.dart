import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/services/backup/backup_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

Future<void> _seed(AppDatabase database, {String suffix = ''}) async {
  await database.batch((batch) {
    batch.insert(
      database.books,
      BooksCompanion.insert(
        id: 'b$suffix',
        title: '刑法学$suffix',
        format: BookFormatData.txt,
        filePath: '/books/b$suffix.txt',
        fileHash: 'hash$suffix',
        createdAt: 1,
        updatedAt: 1,
      ),
    );
    batch.insert(
      database.chapters,
      ChaptersCompanion.insert(
        id: 'c$suffix',
        bookId: 'b$suffix',
        level: 1,
        ordinal: 1,
        title: '第一章',
        path: '第一章',
        paragraphs: const Value('["第一段","第二段"]'),
      ),
    );
    batch.insert(
      database.nodes,
      NodesCompanion.insert(
        id: 'n$suffix',
        bookId: 'b$suffix',
        chapterId: 'c$suffix',
        level: 3,
        title: '可撤销合同',
        anchorPath: '第一章',
        origin: NodeOriginData.extract,
        mastery: const Value(MasteryData.fragile),
        errorCount: const Value(1),
        createdAt: 1,
        updatedAt: 1,
      ),
    );
    batch.insert(
      database.errorRecords,
      ErrorRecordsCompanion.insert(
        id: 'e$suffix',
        bookId: 'b$suffix',
        nodeId: Value('n$suffix'),
        question: '因欺诈订立的合同效力如何',
        userAnswer: const Value('有效'),
        correctAnswer: const Value('可撤销'),
        errorType: const Value('概念混淆'),
        inputMethod: InputMethodData.ocr,
        ocrConfidence: const Value(0.93),
        occurredAt: 1735689600000,
        createdAt: 1,
      ),
    );
    batch.insert(
      database.drafts,
      DraftsCompanion.insert(
        id: 'd$suffix',
        bookId: Value('b$suffix'),
        question: Value('写到一半的题干$suffix'),
        userAnswer: const Value('我的答案'),
        correctAnswer: const Value('正确答案'),
        updatedAt: 1,
      ),
    );
  });
}

Future<Map<String, int>> _counts(AppDatabase database) async {
  Future<int> count(String sql) async {
    final row = await database.customSelect(sql).getSingle();
    return row.read<int>('c');
  }

  return {
    'book': await count('SELECT COUNT(*) AS c FROM book'),
    'chapter': await count('SELECT COUNT(*) AS c FROM chapter'),
    'node': await count('SELECT COUNT(*) AS c FROM node'),
    'error': await count('SELECT COUNT(*) AS c FROM error_record'),
    'draft': await count('SELECT COUNT(*) AS c FROM draft'),
  };
}

void main() {
  late Directory workspace;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_backup_');
  });

  tearDown(() async {
    await workspace.delete(recursive: true);
  });

  test('导出的文件是可直接打开的 SQLite 库，内容完整', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await _seed(database);

    final path = await SqliteBackupService(database).exportToDirectory(
      workspace.path,
    );

    expect(path, endsWith('.sqlite'));
    expect(await File(path).exists(), isTrue);
    expect(p.basename(path), startsWith('cuoti-backup-'));

    final exported = sqlite3.open(path, mode: OpenMode.readOnly);
    addTearDown(exported.close);
    final tables = {
      for (final row in exported.select(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      ))
        row['name'] as String,
    };
    expect(
      tables,
      containsAll(['book', 'chapter', 'node', 'error_record', 'draft']),
    );
    expect(
      exported.select('SELECT COUNT(*) AS c FROM book').first['c'],
      1,
    );
  });

  test('另一台设备导入后数据与导出时一致', () async {
    final source = AppDatabase.memory();
    addTearDown(source.close);
    await _seed(source);
    final path = await SqliteBackupService(source).exportToDirectory(
      workspace.path,
    );

    final target = AppDatabase.memory();
    addTearDown(target.close);
    final summary = await SqliteBackupService(target).restoreFrom(path);

    expect(summary.books, 1);
    expect(summary.errors, 1);
    expect(await _counts(target), await _counts(source));

    final node = await target.select(target.nodes).getSingle();
    expect(node.title, '可撤销合同');
    expect(node.mastery, MasteryData.fragile);
    expect(node.errorCount, 1);

    final chapter = await target.select(target.chapters).getSingle();
    expect(chapter.paragraphs, '["第一段","第二段"]');

    final error = await target.select(target.errorRecords).getSingle();
    expect(error.question, '因欺诈订立的合同效力如何');
    expect(error.ocrConfidence, 0.93);
    expect(error.inputMethod, InputMethodData.ocr);

    // 未完成的草稿也随备份恢复。
    final draft = await target.select(target.drafts).getSingle();
    expect(draft.question, '写到一半的题干');
    expect(draft.userAnswer, '我的答案');
    expect(draft.correctAnswer, '正确答案');
    expect(draft.bookId, 'b');
  });

  test('恢复会覆盖当前已有数据', () async {
    final source = AppDatabase.memory();
    addTearDown(source.close);
    await _seed(source);
    final path = await SqliteBackupService(source).exportToDirectory(
      workspace.path,
    );

    final target = AppDatabase.memory();
    addTearDown(target.close);
    await _seed(target, suffix: '-old');

    await SqliteBackupService(target).restoreFrom(path);

    final books = await target.select(target.books).get();
    expect(books.map((book) => book.id), ['b']);
    expect(await _counts(target), {
      'book': 1,
      'chapter': 1,
      'node': 1,
      'error': 1,
      'draft': 1,
    });
  });

  test('非本应用的文件会被拒绝', () async {
    final file = File(p.join(workspace.path, 'random.sqlite'));
    await file.writeAsString('not a database');

    final database = AppDatabase.memory();
    addTearDown(database.close);

    expect(
      () => SqliteBackupService(database).inspect(file.path),
      throwsA(isA<BackupException>()),
    );
  });

  test('备份文件不存在时给出明确错误', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    expect(
      () => SqliteBackupService(database).restoreFrom(
        p.join(workspace.path, 'missing.sqlite'),
      ),
      throwsA(
        isA<BackupException>().having(
          (error) => error.message,
          'message',
          contains('不存在'),
        ),
      ),
    );
  });

  test('inspect 只统计不写入', () async {
    final source = AppDatabase.memory();
    addTearDown(source.close);
    await _seed(source);
    final path = await SqliteBackupService(source).exportToDirectory(
      workspace.path,
    );

    final target = AppDatabase.memory();
    addTearDown(target.close);

    final summary = await SqliteBackupService(target).inspect(path);
    expect(summary.label, '1 本书 · 1 章 · 1 个知识点 · 1 道错题');
    expect(await _counts(target), {
      'book': 0,
      'chapter': 0,
      'node': 0,
      'error': 0,
      'draft': 0,
    });
  });

  test('恢复旧版备份（不含 draft 表）时清空本地草稿且不报错', () async {
    // 用 sqlite3 直接造一份只有核心表、没有 draft 的旧备份。
    final path = p.join(workspace.path, 'legacy.sqlite');
    final legacy = sqlite3.open(path);
    legacy.execute(
      'CREATE TABLE book (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, '
      'format TEXT NOT NULL, file_path TEXT NOT NULL, file_hash TEXT NOT NULL, '
      'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)',
    );
    legacy.execute(
      'CREATE TABLE chapter (id TEXT NOT NULL PRIMARY KEY, book_id TEXT NOT NULL, '
      'level INTEGER NOT NULL, ordinal INTEGER NOT NULL, title TEXT NOT NULL, '
      'path TEXT NOT NULL)',
    );
    legacy.execute(
      'CREATE TABLE node (id TEXT NOT NULL PRIMARY KEY, book_id TEXT NOT NULL, '
      'chapter_id TEXT NOT NULL, level INTEGER NOT NULL, title TEXT NOT NULL, '
      'anchor_path TEXT NOT NULL, origin TEXT NOT NULL, created_at INTEGER NOT NULL, '
      'updated_at INTEGER NOT NULL)',
    );
    legacy.execute(
      'CREATE TABLE error_record (id TEXT NOT NULL PRIMARY KEY, '
      'book_id TEXT NOT NULL, question TEXT NOT NULL, input_method TEXT NOT NULL, '
      'occurred_at INTEGER NOT NULL, created_at INTEGER NOT NULL)',
    );
    legacy.execute(
      "INSERT INTO book (id,title,format,file_path,file_hash,created_at,updated_at) "
      "VALUES ('b-legacy','旧备份','txt','/old.txt','h-old',1,1)",
    );
    legacy.close();

    final target = AppDatabase.memory();
    addTearDown(target.close);
    await _seed(target); // 目标端此时已有一份未完成草稿

    final summary = await SqliteBackupService(target).restoreFrom(path);
    expect(summary.books, 1);

    // 旧备份没有 draft 表：草稿被清空而非报错，核心数据来自旧备份。
    expect(await target.select(target.drafts).get(), isEmpty);
    expect(
      (await target.select(target.books).getSingle()).title,
      '旧备份',
    );
  });
}
