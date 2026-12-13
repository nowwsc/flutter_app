import 'package:drift/drift.dart';

import '../../../../core/db/repositories/base_repository.dart';
import '../domain/error_ring.dart';

/// 手册表 6 的年轮聚合：按节点与本地日期分组，结果不落盘、不读缓存字段。
class DriftErrorRingRepository extends BaseRepository
    implements ErrorRingRepository {
  const DriftErrorRingRepository(super.db);

  @override
  Stream<List<NodeErrorRing>> watchByBook(String bookId) {
    return db
        .customSelect(
          '''
SELECT e.node_id AS node_id,
       date(e.occurred_at / 1000, 'unixepoch', 'localtime') AS day,
       COUNT(*) AS cnt
FROM error_record e
WHERE e.book_id = ? AND e.node_id IS NOT NULL
GROUP BY e.node_id, day
ORDER BY day ASC
''',
          variables: [Variable.withString(bookId)],
          readsFrom: {db.errorRecords},
        )
        .watch()
        .map(_toRings);
  }

  List<NodeErrorRing> _toRings(List<QueryRow> rows) {
    final daysByNode = <String, List<ErrorRingDay>>{};
    for (final row in rows) {
      final nodeId = row.read<String>('node_id');
      daysByNode
          .putIfAbsent(nodeId, () => [])
          .add(
            ErrorRingDay(
              day: row.read<String>('day'),
              count: row.read<int>('cnt'),
            ),
          );
    }
    return [
      for (final entry in daysByNode.entries)
        NodeErrorRing(nodeId: entry.key, days: entry.value),
    ];
  }
}
