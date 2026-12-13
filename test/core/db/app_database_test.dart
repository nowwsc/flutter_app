import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/node_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:ulid/ulid.dart';

void main() {
  test('首次启动创建核心表、索引并启用外键', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final tableNames = tables.map((row) => row.read<String>('name')).toSet();

    expect(
      tableNames,
      containsAll(<String>[
        'book',
        'chapter',
        'node',
        'error_record',
        'review_log',
        'variant',
        'sync_meta',
        'draft',
      ]),
    );

    final indexes = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
        )
        .get();
    expect(indexes, hasLength(8));

    final foreignKeys = await database
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data.values.single, 1);

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, 5);
  });

  test('二次启动保留数据且不重复建库', () async {
    final directory = await Directory.systemTemp.createTemp('cuoti_db_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'app.sqlite'));
    final now = DateTime.now().millisecondsSinceEpoch;
    final bookId = Ulid().toString();

    Future<AppDatabase> open() async {
      return AppDatabase.withExecutor(NativeDatabase(file));
    }

    var database = await open();
    await database
        .into(database.books)
        .insert(
          BooksCompanion.insert(
            id: bookId,
            title: '刑法学',
            format: BookFormatData.pdf,
            filePath: '/books/criminal-law.pdf',
            fileHash: 'sha256-test-value',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await database.close();

    database = await open();
    addTearDown(database.close);
    final books = await database.select(database.books).get();

    expect(books, hasLength(1));
    expect(books.single.id, bookId);
    expect(bookId, hasLength(26));
    expect(books.single.parseStatus, ParseStatusData.pending);

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, 5);
  });

  test('v1 库升级到 v5 时补齐 deleted、paragraphs、诊断列与 draft 表，历史数据仍可见',
      () async {
    final directory = await Directory.systemTemp.createTemp('cuoti_migrate_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'v1.sqlite'));

    // 直接用 sqlite3 建一个 v1 库：node 表没有 deleted 列。
    final raw = sqlite3.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 1');
    raw.execute(_v1Schema);
    raw.execute(
      "INSERT INTO book (id,title,format,file_path,file_hash,created_at,updated_at) "
      "VALUES ('b1','旧书','txt','/b.txt','h1',1,1)",
    );
    raw.execute(
      "INSERT INTO chapter (id,book_id,level,ordinal,title,path) "
      "VALUES ('c1','b1',1,1,'第一章','第一章')",
    );
    raw.execute(
      "INSERT INTO node (id,book_id,chapter_id,level,title,anchor_path,anchor_text,origin,created_at,updated_at) "
      "VALUES ('n1','b1','c1',1,'旧知识点','第一章','旧锚点','extract',1,1)",
    );
    raw.execute(
      "INSERT INTO error_record (id,book_id,node_id,question,input_method,occurred_at,created_at) "
      "VALUES ('e1','b1','n1','旧错题','manual',1,1)",
    );
    raw.close();

    // 经 drift 打开，触发 1 → 5 迁移。
    final database = AppDatabase.withExecutor(NativeDatabase(file));
    addTearDown(database.close);

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, 5);

    // v5 新增的 draft 表在老库升级后存在，且列与默认值与全新库一致。
    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')).toList(),
      contains('draft'),
    );
    final draftInfo = await database
        .customSelect('PRAGMA table_info(draft)')
        .get();
    expect(
      draftInfo.map((row) => row.data['name']).toSet(),
      containsAll([
        'id',
        'book_id',
        'question',
        'user_answer',
        'correct_answer',
        'error_type',
        'node_id',
        'image_path',
        'input_method',
        'updated_at',
      ]),
    );
    final questionDefault = draftInfo
        .firstWhere((row) => row.data['name'] == 'question')
        .data['dflt_value'];
    expect(questionDefault, '\'\'');

    // 迁移后的 draft 表能被 drift 正常读写，说明结构与全新库一致；
    // 省略 question 时走列默认值 ''，可被正常读出。
    await database.into(database.drafts).insert(
          DraftsCompanion.insert(id: 'd-migrated', updatedAt: 123),
        );
    final draftRows = await database.select(database.drafts).get();
    expect(draftRows, hasLength(1));
    expect(draftRows.single.id, 'd-migrated');
    expect(draftRows.single.question, '');

    // v4 补齐的诊断列：存在、默认值正确，历史行回填默认值。
    final info = await database
        .customSelect('PRAGMA table_info(error_record)')
        .get();
    final names = info.map((row) => row.data['name']).toSet();
    expect(
      names,
      containsAll([
        'ai_diagnosis',
        'ai_anchor_quote',
        'ai_confidence',
        'diagnosis_doubt',
      ]),
    );
    final doubtDefault = info
        .firstWhere((row) => row.data['name'] == 'diagnosis_doubt')
        .data['dflt_value'];
    expect(doubtDefault, '0');

    final legacy = await database
        .customSelect(
          "SELECT diagnosis_doubt, ai_diagnosis FROM error_record WHERE id = 'e1'",
        )
        .getSingle();
    expect(legacy.data['diagnosis_doubt'], 0);
    expect(legacy.data['ai_diagnosis'], isNull);

    // v3 补齐的原文段落列：历史章节回填为空数组。
    final chapterRows = await database.select(database.chapters).get();
    expect(chapterRows.single.paragraphs, '[]');

    final rows = await database.select(database.nodes).get();
    expect(rows, hasLength(1));
    expect(rows.single.title, '旧知识点');
    expect(rows.single.deleted, 0); // 历史行回填为 0

    final repo = DriftNodeRepository(database);
    final visible = await repo.watchByChapter('c1').first;
    expect(visible, hasLength(1));
    expect(visible.single.title, '旧知识点');
    expect(visible.single.deleted, isFalse);

    // 软删除后用相同指纹重新抽取，不应重建。
    await repo.softDeleteNode('n1');
    await repo.replaceExtractedForChapter(
      bookId: 'b1',
      chapterId: 'c1',
      anchorPath: '第一章',
      nodes: const [
        ExtractedKnowledgeNode(title: '旧知识点', anchorText: '旧锚点'),
      ],
    );
    expect(await repo.watchByChapter('c1').first, isEmpty);
  });

  test('v4 库直接升级到 v5 时创建 draft 表，历史数据保留', () async {
    final directory = await Directory.systemTemp.createTemp('cuoti_migrate_v4_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'v4.sqlite'));

    // 用 sqlite3 原生建一个 v4 库：先 v1 骨架，再补 v2/v3/v4 的列。
    final raw = sqlite3.sqlite3.open(file.path);
    raw.execute(_v1Schema);
    raw.execute('ALTER TABLE node ADD COLUMN deleted INTEGER NOT NULL DEFAULT 0');
    raw.execute(
      "ALTER TABLE chapter ADD COLUMN paragraphs TEXT NOT NULL DEFAULT '[]'",
    );
    raw.execute('ALTER TABLE error_record ADD COLUMN ai_diagnosis TEXT');
    raw.execute('ALTER TABLE error_record ADD COLUMN ai_anchor_quote TEXT');
    raw.execute('ALTER TABLE error_record ADD COLUMN ai_confidence REAL');
    raw.execute(
      'ALTER TABLE error_record ADD COLUMN diagnosis_doubt INTEGER NOT NULL DEFAULT 0',
    );
    raw.execute('PRAGMA user_version = 4');
    raw.execute(
      "INSERT INTO book (id,title,format,file_path,file_hash,created_at,updated_at) "
      "VALUES ('b1','旧书','txt','/b.txt','h1',1,1)",
    );
    raw.execute(
      "INSERT INTO chapter (id,book_id,level,ordinal,title,path,paragraphs) "
      "VALUES ('c1','b1',1,1,'第一章','第一章','[]')",
    );
    raw.execute(
      "INSERT INTO error_record (id,book_id,question,input_method,diagnosis_doubt,occurred_at,created_at) "
      "VALUES ('e1','b1','旧错题','manual',0,1,1)",
    );
    raw.close();

    // 经 drift 打开，触发 4 → 5 迁移（真实用户路径，只跑 step 5）。
    final database = AppDatabase.withExecutor(NativeDatabase(file));
    addTearDown(database.close);

    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data.values.single, 5);

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')).toList(),
      contains('draft'),
    );

    final draftInfo = await database
        .customSelect('PRAGMA table_info(draft)')
        .get();
    expect(
      draftInfo.map((row) => row.data['name']).toSet(),
      containsAll([
        'id',
        'book_id',
        'question',
        'user_answer',
        'correct_answer',
        'error_type',
        'node_id',
        'image_path',
        'input_method',
        'updated_at',
      ]),
    );

    // 历史数据仍在，v4 列可正常读出。
    final legacy = await database
        .customSelect(
          "SELECT diagnosis_doubt, ai_diagnosis FROM error_record WHERE id = 'e1'",
        )
        .getSingle();
    expect(legacy.data['diagnosis_doubt'], 0);
    expect(legacy.data['ai_diagnosis'], isNull);
  });
}

const _v1Schema = '''
CREATE TABLE book (
  id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, author TEXT, edition TEXT,
  format TEXT NOT NULL, file_path TEXT NOT NULL, file_hash TEXT NOT NULL,
  page_count INTEGER, parse_status TEXT NOT NULL DEFAULT 'pending',
  parse_quality REAL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE UNIQUE INDEX idx_book_hash ON book(file_hash);
CREATE TABLE chapter (
  id TEXT NOT NULL PRIMARY KEY, book_id TEXT NOT NULL REFERENCES book(id) ON DELETE CASCADE,
  parent_id TEXT REFERENCES chapter(id) ON DELETE CASCADE, level INTEGER NOT NULL,
  ordinal INTEGER NOT NULL, title TEXT NOT NULL, start_page INTEGER, end_page INTEGER,
  path TEXT NOT NULL
);
CREATE INDEX idx_chapter_book ON chapter(book_id, ordinal);
CREATE TABLE node (
  id TEXT NOT NULL PRIMARY KEY, book_id TEXT NOT NULL REFERENCES book(id) ON DELETE CASCADE,
  chapter_id TEXT NOT NULL REFERENCES chapter(id) ON DELETE CASCADE,
  parent_id TEXT REFERENCES node(id) ON DELETE CASCADE,
  level INTEGER NOT NULL CHECK (level BETWEEN 1 AND 3),
  title TEXT NOT NULL, summary TEXT, anchor_path TEXT NOT NULL, anchor_text TEXT,
  anchor_page INTEGER, mastery TEXT NOT NULL DEFAULT 'unlearned',
  origin TEXT NOT NULL, error_count INTEGER NOT NULL DEFAULT 0,
  last_error_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE INDEX idx_node_book ON node(book_id, chapter_id);
CREATE INDEX idx_node_mastery ON node(mastery);
CREATE TABLE error_record (
  id TEXT NOT NULL PRIMARY KEY, book_id TEXT NOT NULL REFERENCES book(id) ON DELETE CASCADE,
  node_id TEXT REFERENCES node(id) ON DELETE SET NULL,
  question TEXT NOT NULL, user_answer TEXT, correct_answer TEXT, error_type TEXT,
  input_method TEXT NOT NULL, original_image TEXT, ocr_confidence REAL,
  anchor_page INTEGER, occurred_at INTEGER NOT NULL, review_count INTEGER NOT NULL DEFAULT 0,
  last_result TEXT, last_reviewed_at INTEGER, ai_advice TEXT, created_at INTEGER NOT NULL
);
CREATE INDEX idx_error_node ON error_record(node_id, occurred_at);
CREATE INDEX idx_error_book ON error_record(book_id, occurred_at);
CREATE TABLE sync_meta (
  entity TEXT NOT NULL, entity_id TEXT NOT NULL,
  dirty INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL,
  PRIMARY KEY (entity, entity_id)
);
''';
