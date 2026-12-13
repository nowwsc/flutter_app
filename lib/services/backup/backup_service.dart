import 'dart:io';

import 'package:drift/drift.dart' show Table, TableInfo, Variable;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../core/db/app_database.dart';

class BackupException implements Exception {
  const BackupException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'BackupException: $message';
}

/// 一次备份涉及的数据量，用于导出与恢复后的确认提示。
class BackupSummary {
  const BackupSummary({
    required this.books,
    required this.chapters,
    required this.nodes,
    required this.errors,
  });

  final int books;
  final int chapters;
  final int nodes;
  final int errors;

  String get label => '$books 本书 · $chapters 章 · $nodes 个知识点 · $errors 道错题';
}

abstract interface class BackupService {
  /// 导出整库为一份 SQLite 文件，返回文件绝对路径。
  Future<String> exportToDirectory(String directory);

  /// 校验备份文件并返回其中的数据量，用于恢复前确认。
  Future<BackupSummary> inspect(String path);

  /// 用备份覆盖当前数据。
  Future<BackupSummary> restoreFrom(String path);
}

/// 整库导出与恢复。
/// 导出用 `VACUUM INTO` 生成干净的单文件库（含 WAL 中未合并的数据）；
/// 恢复按表逐行覆盖，保证内存库与文件库行为一致，也便于测试。
class SqliteBackupService implements BackupService {
  const SqliteBackupService(this.db);

  final AppDatabase db;

  /// 依赖顺序：先父表后子表，删除时反向进行，避免触发外键约束。
  /// draft 无外键、独立于书籍，放在最后；草稿也随备份一起恢复。
  static const _tables = [
    'book',
    'chapter',
    'node',
    'error_record',
    'review_log',
    'variant',
    'sync_meta',
    'draft',
  ];

  @override
  Future<String> exportToDirectory(String directory) async {
    final dir = Directory(directory);
    await dir.create(recursive: true);

    final path = p.join(dir.path, 'cuoti-backup-${_stamp()}.sqlite');
    try {
      await db.customStatement('VACUUM INTO ?', [path]);
    } on Object catch (error) {
      throw BackupException('导出失败，请检查存储空间', error);
    }

    if (!await File(path).exists()) {
      throw const BackupException('导出失败：未生成文件');
    }
    return path;
  }

  @override
  Future<BackupSummary> inspect(String path) async {
    if (!await File(path).exists()) {
      throw const BackupException('备份文件不存在');
    }

    Database? backup;
    try {
      backup = sqlite3.open(path, mode: OpenMode.readOnly);
      final tables = _tableNames(backup);
      if (!tables.contains('error_record') || !tables.contains('book')) {
        throw const BackupException('这不是本应用的备份文件');
      }
      return _summaryOf(backup);
    } on SqliteException catch (error) {
      throw BackupException('无法读取备份文件，可能已损坏', error);
    } finally {
      backup?.close();
    }
  }

  @override
  Future<BackupSummary> restoreFrom(String path) async {
    final summary = await inspect(path);
    final backup = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      await db.transaction(() async {
        for (final table in _tables.reversed) {
          await db.customStatement('DELETE FROM $table');
        }
        for (final table in _tables) {
          await _copyTable(backup, table);
        }
      });
    } on BackupException {
      rethrow;
    } on Object catch (error) {
      throw BackupException('恢复失败，当前数据可能未完整写入', error);
    } finally {
      backup.close();
    }
    // 恢复绕过 drift 的写入 API，需要手动通知流式查询刷新。
    db.markTablesUpdated(_allTables);
    return summary;
  }

  /// 只复制两边都存在的列，旧备份缺少的新列走默认值。
  Future<void> _copyTable(Database backup, String table) async {
    if (!_tableNames(backup).contains(table)) {
      return;
    }
    final rows = backup.select('SELECT * FROM $table');
    if (rows.isEmpty) {
      return;
    }

    final liveColumns = await _columnsOf(table);
    for (final row in rows) {
      final columns = row.keys.where(liveColumns.contains).toList();
      if (columns.isEmpty) {
        continue;
      }
      final placeholders = List.filled(columns.length, '?').join(', ');
      await db.customInsert(
        'INSERT OR REPLACE INTO $table (${columns.join(', ')}) '
        'VALUES ($placeholders)',
        variables: [
          for (final column in columns) Variable<Object>(row[column]),
        ],
      );
    }
  }

  Iterable<TableInfo<Table, dynamic>> get _allTables => [
    db.books,
    db.chapters,
    db.nodes,
    db.errorRecords,
    db.reviewLogs,
    db.variants,
    db.syncMetas,
    db.drafts,
  ];

  Future<Set<String>> _columnsOf(String table) async {
    final rows = await db.customSelect('PRAGMA table_info($table)').get();
    return {for (final row in rows) row.read<String>('name')};
  }

  Set<String> _tableNames(Database backup) {
    final rows = backup.select(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    return {for (final row in rows) row['name'] as String};
  }

  BackupSummary _summaryOf(Database backup) {
    int count(String table) {
      final result = backup.select('SELECT COUNT(*) AS c FROM $table');
      return result.first['c'] as int;
    }

    return BackupSummary(
      books: count('book'),
      chapters: count('chapter'),
      nodes: count('node'),
      errors: count('error_record'),
    );
  }

  String _stamp() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }
}
