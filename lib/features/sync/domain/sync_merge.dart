import 'sync_change.dart';

enum MergeAction { apply, skip, keepLocal }

class MergeDecision {
  const MergeDecision(
    this.action, {
    this.conflict = false,
    this.conflictResolution = '',
  });

  const MergeDecision.apply({bool conflict = false, String resolution = ''})
    : this(MergeAction.apply, conflict: conflict, conflictResolution: resolution);

  const MergeDecision.skip({bool conflict = false, String resolution = ''})
    : this(MergeAction.skip, conflict: conflict, conflictResolution: resolution);

  const MergeDecision.keepLocal({String resolution = '结构仅在一端编辑，已保留本机版本'})
    : this(
        MergeAction.keepLocal,
        conflict: true,
        conflictResolution: resolution,
      );

  final MergeAction action;
  final bool conflict;
  final String conflictResolution;
}

/// 远端变更与本地状态的合并判定。
///
/// - 本地没有同步记录：直接采用远端。
/// - 远端时间不晚于本地：跳过，避免旧包覆盖新数据。
/// - 本地未修改：采用较新的远端。
/// - 两端都修改：结构树以本机为准；其余数据按时间取较新者，并提示冲突。
MergeDecision decideRemote({
  required SyncRecord remote,
  required LocalSyncState? local,
  required bool structure,
}) {
  if (local == null) {
    return const MergeDecision.apply();
  }
  if (remote.updatedAt <= local.updatedAt) {
    if (!local.dirty) {
      return const MergeDecision.skip();
    }
    return const MergeDecision.skip(
      conflict: true,
      resolution: '两端都有修改，已保留本机较新版本',
    );
  }
  if (!local.dirty) {
    return const MergeDecision.apply();
  }
  if (structure) {
    return const MergeDecision.keepLocal();
  }
  return const MergeDecision.apply(
    conflict: true,
    resolution: '两端都有修改，已合并为较新版本',
  );
}
