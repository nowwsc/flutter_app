import 'package:cuoti_wisdom_tree/features/sync/domain/sync_change.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_merge.dart';
import 'package:flutter_test/flutter_test.dart';

SyncRecord _record({int updatedAt = 200, SyncOperation? operation}) {
  return SyncRecord(
    entity: 'error_record',
    id: 'e1',
    operation: operation ?? SyncOperation.upsert,
    updatedAt: updatedAt,
    row: {'id': 'e1'},
  );
}

void main() {
  test('本地没有同步记录时采用远端', () {
    final decision = decideRemote(
      remote: _record(),
      local: null,
      structure: false,
    );

    expect(decision.action, MergeAction.apply);
    expect(decision.conflict, isFalse);
  });

  test('本地未修改时采用较新的远端并跳过较旧的远端', () {
    const local = LocalSyncState(dirty: false, updatedAt: 100);

    expect(
      decideRemote(remote: _record(updatedAt: 150), local: local, structure: false)
          .action,
      MergeAction.apply,
    );
    expect(
      decideRemote(remote: _record(updatedAt: 100), local: local, structure: false)
          .action,
      MergeAction.skip,
    );
    expect(
      decideRemote(remote: _record(updatedAt: 90), local: local, structure: false)
          .action,
      MergeAction.skip,
    );
  });

  test('结构树两端都改时保留本机并提示冲突', () {
    const local = LocalSyncState(dirty: true, updatedAt: 100);

    final decision = decideRemote(
      remote: _record(updatedAt: 200),
      local: local,
      structure: true,
    );

    expect(decision.action, MergeAction.keepLocal);
    expect(decision.conflict, isTrue);
    expect(decision.conflictResolution, contains('本机'));
  });

  test('数据两端都改时取较新版本并提示冲突', () {
    const local = LocalSyncState(dirty: true, updatedAt: 100);

    final newer = decideRemote(
      remote: _record(updatedAt: 200),
      local: local,
      structure: false,
    );
    expect(newer.action, MergeAction.apply);
    expect(newer.conflict, isTrue);
    expect(newer.conflictResolution, contains('较新'));

    final older = decideRemote(
      remote: _record(updatedAt: 50),
      local: local,
      structure: false,
    );
    expect(older.action, MergeAction.skip);
    expect(older.conflict, isTrue);
    expect(older.conflictResolution, contains('本机'));
  });
}
