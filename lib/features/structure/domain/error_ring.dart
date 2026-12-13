/// 单个自然日内某节点的错题次数，对应手册表 6 的年轮聚合结果。
class ErrorRingDay {
  const ErrorRingDay({required this.day, required this.count});

  /// 本地日期，形如 2026-12-12。
  final String day;

  final int count;
}

/// 一个节点的年轮：按日期聚合的错题次数，不落盘、不读 node 冗余缓存。
class NodeErrorRing {
  const NodeErrorRing({required this.nodeId, required this.days});

  final String nodeId;

  /// 按日期升序。
  final List<ErrorRingDay> days;

  int get total => days.fold(0, (sum, item) => sum + item.count);

  int get activeDays => days.length;
}

abstract interface class ErrorRingRepository {
  /// 某本书内每个节点的每日错题次数，直接由 error_record 聚合。
  Stream<List<NodeErrorRing>> watchByBook(String bookId);
}
