import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

/// 验收「密钥不入库」：数据库模式里不存在任何可存放密钥的列，
/// API Key 只能走系统钥匙串，不会被导出/同步带走。
void main() {
  test('数据库没有任何列可存放 API Key 等密钥', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    final tableRows = await db
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    const forbidden = ['key', 'token', 'secret', 'password', 'credential'];

    for (final table in tableRows) {
      final tableName = table.read<String>('name');
      final columns =
          await db.customSelect('PRAGMA table_info($tableName)').get();
      for (final column in columns) {
        final columnName = column.read<String>('name').toLowerCase();
        for (final word in forbidden) {
          expect(
            columnName,
            isNot(contains(word)),
            reason:
                '表 $tableName 的列 ${column.read<String>('name')} 可能存放密钥，'
                '违反「密钥不入库」',
          );
        }
      }
    }
  });
}
