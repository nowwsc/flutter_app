enum SyncOperation { upsert, delete }

/// 本地同步状态，dirty 表示自上次推送后又被修改。
class LocalSyncState {
  const LocalSyncState({required this.dirty, required this.updatedAt});

  final bool dirty;
  final int updatedAt;
}

/// 一条可同步的实体变更。删除记录只带 id 与时间，不带行数据。
class SyncRecord {
  const SyncRecord({
    required this.entity,
    required this.id,
    required this.operation,
    required this.updatedAt,
    this.row,
  });

  final String entity;
  final String id;
  final SyncOperation operation;
  final int updatedAt;
  final Map<String, Object?>? row;

  String get key => '$entity:$id';

  Map<String, Object?> toJson() {
    return {
      'entity': entity,
      'id': id,
      'operation': operation.name,
      'updatedAt': updatedAt,
      if (row != null) 'row': row,
    };
  }

  factory SyncRecord.fromJson(Map<String, Object?> json) {
    final entity = json['entity'];
    final id = json['id'];
    final operation = json['operation'];
    final updatedAt = json['updatedAt'];
    if (entity is! String ||
        entity.isEmpty ||
        id is! String ||
        id.isEmpty ||
        updatedAt is! num) {
      throw const FormatException('同步记录缺少必要字段');
    }

    final op = SyncOperation.values.firstWhere(
      (value) => value.name == operation,
      orElse: () => throw const FormatException('未知的同步操作'),
    );
    final rawRow = json['row'];
    if (op == SyncOperation.upsert && rawRow is! Map) {
      throw const FormatException('更新记录缺少行数据');
    }
    return SyncRecord(
      entity: entity,
      id: id,
      operation: op,
      updatedAt: updatedAt.toInt(),
      row: rawRow is Map
          ? {for (final entry in rawRow.entries) entry.key.toString(): entry.value}
          : null,
    );
  }
}

/// 单台设备推送的一份增量包。
class SyncPackage {
  const SyncPackage({
    required this.deviceId,
    required this.exportedAt,
    required this.records,
    this.version = currentVersion,
  });

  static const currentVersion = 1;

  final int version;
  final String deviceId;
  final int exportedAt;
  final List<SyncRecord> records;

  Map<String, Object?> toJson() {
    return {
      'version': version,
      'deviceId': deviceId,
      'exportedAt': exportedAt,
      'records': [for (final record in records) record.toJson()],
    };
  }

  factory SyncPackage.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    final deviceId = json['deviceId'];
    final exportedAt = json['exportedAt'];
    final rawRecords = json['records'];
    if (version is! num || version > currentVersion) {
      throw const FormatException('同步包版本不受支持');
    }
    if (deviceId is! String || deviceId.isEmpty || rawRecords is! List) {
      throw const FormatException('同步包格式不正确');
    }
    return SyncPackage(
      version: version.toInt(),
      deviceId: deviceId,
      exportedAt: exportedAt is num ? exportedAt.toInt() : 0,
      records: [
        for (final item in rawRecords)
          if (item is Map)
            SyncRecord.fromJson({
              for (final entry in item.entries) entry.key.toString(): entry.value,
            })
          else
            throw const FormatException('同步记录格式不正确'),
      ],
    );
  }
}

class SyncConflict {
  const SyncConflict({
    required this.entity,
    required this.id,
    required this.description,
    required this.resolution,
  });

  final String entity;
  final String id;
  final String description;
  final String resolution;

  String get message => '$description：$resolution';
}

class SyncResult {
  const SyncResult({
    required this.pushed,
    required this.merged,
    required this.deleted,
    required this.conflicts,
    required this.finishedAt,
  });

  final int pushed;
  final int merged;
  final int deleted;
  final List<SyncConflict> conflicts;
  final int finishedAt;

  bool get hasChanges => pushed + merged + deleted > 0;

  String get summary {
    final parts = <String>[];
    if (pushed > 0) {
      parts.add('推送 $pushed 项');
    }
    if (merged > 0) {
      parts.add('合并 $merged 项');
    }
    if (deleted > 0) {
      parts.add('删除 $deleted 项');
    }
    if (parts.isEmpty) {
      parts.add('已是最新');
    }
    if (conflicts.isNotEmpty) {
      parts.add('冲突 ${conflicts.length} 处');
    }
    return parts.join(' · ');
  }
}
