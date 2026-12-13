import 'package:drift/drift.dart';

typedef MigrationStep = Future<void> Function(Migrator migrator);

abstract final class DatabaseMigrations {
  static const latestVersion = 5;

  static final Map<int, MigrationStep> _steps = {
    // v2: node 表增加软删除标记，已有行回填 0。
    2: (migrator) async {
      await migrator.database.customStatement(
        'ALTER TABLE node ADD COLUMN deleted INTEGER NOT NULL DEFAULT 0',
      );
    },
    // v3: chapter 表保存原文段落（JSON 数组），供原文定位与双向跳转使用。
    3: (migrator) async {
      await migrator.database.customStatement(
        "ALTER TABLE chapter ADD COLUMN paragraphs TEXT NOT NULL DEFAULT '[]'",
      );
    },
    // v4: error_record 表增加错题诊断的结构化字段与存疑标记（T21）。
    4: (migrator) async {
      await migrator.database.customStatement(
        'ALTER TABLE error_record ADD COLUMN ai_diagnosis TEXT',
      );
      await migrator.database.customStatement(
        'ALTER TABLE error_record ADD COLUMN ai_anchor_quote TEXT',
      );
      await migrator.database.customStatement(
        'ALTER TABLE error_record ADD COLUMN ai_confidence REAL',
      );
      await migrator.database.customStatement(
        'ALTER TABLE error_record ADD COLUMN diagnosis_doubt INTEGER NOT NULL DEFAULT 0',
      );
    },
    // v5: 新增录入草稿表，崩溃后重进可恢复未保存的错题表单（发布清单）。
    5: (migrator) async {
      await migrator.database.customStatement(
        'CREATE TABLE IF NOT EXISTS draft ('
        'id TEXT NOT NULL, book_id TEXT, question TEXT NOT NULL DEFAULT \'\', '
        'user_answer TEXT, correct_answer TEXT, error_type TEXT, '
        'node_id TEXT, image_path TEXT, input_method TEXT, '
        'updated_at INTEGER NOT NULL, PRIMARY KEY (id))',
      );
      await migrator.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_draft_updated ON draft (updated_at)',
      );
    },
  };

  static Future<void> upgrade(Migrator migrator, int from, int to) async {
    for (var version = from + 1; version <= to; version++) {
      final step = _steps[version];
      if (step == null) {
        throw StateError('Missing database migration for version $version.');
      }
      await step(migrator);
    }
  }
}
