import '../../../core/db/sync_entities.dart';
import '../data/sync_codec.dart';
import '../data/sync_delta_store.dart';
import '../data/webdav_client.dart';
import '../domain/sync_change.dart';
import '../domain/sync_exception.dart';
import '../domain/sync_merge.dart';
import '../domain/sync_settings.dart';

typedef WebDavClientFactory =
    WebDavClient Function(SyncSettings settings, String password);

abstract interface class SyncNow {
  Future<SyncResult> call();
}

/// 一次手动同步：先拉取其他设备的增量包并合并，再推送本机变更。
class SyncNowUseCase implements SyncNow {
  const SyncNowUseCase({
    required this.settingsStore,
    required this.secretStore,
    required this.deltaStore,
    required this.codec,
    required this.clientFactory,
  });

  final SyncSettingsStore settingsStore;
  final SyncSecretStore secretStore;
  final SyncDeltaStore deltaStore;
  final SyncCodec codec;
  final WebDavClientFactory clientFactory;

  static const _filePrefix = 'cuoti-sync-';
  static const _fileSuffix = '.sync';

  @override
  Future<SyncResult> call() async {
    final settings = await settingsStore.read();
    if (!settings.isEnabled) {
      throw const SyncException('同步未开启');
    }
    if (!settings.isConfigured) {
      throw const SyncException('同步配置不完整，请填写地址、远端目录并保存');
    }

    final deviceId = settings.deviceId.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '',
    );
    if (deviceId.isEmpty) {
      throw const SyncException('同步配置缺少设备标识，请重新保存');
    }
    final passphrase = await secretStore.readPassphrase() ?? '';
    if (passphrase.isEmpty) {
      throw const SyncException('请先设置同步口令');
    }

    final password = await secretStore.readPassword() ?? '';
    final client = clientFactory(settings, password);
    try {
      final remotePath = settings.remotePath.trim();
      await client.ensureDirectory(remotePath);
      final fileNames = await client.listFileNames(remotePath);

      final localStates = await deltaStore.localStates();
      final planned = <String, SyncRecord>{};
      final decisions = <String, MergeDecision>{};

      for (final fileName in fileNames) {
        if (fileName == ownFileName(deviceId) ||
            !fileName.startsWith(_filePrefix) ||
            !fileName.endsWith(_fileSuffix)) {
          continue;
        }

        final bytes = await client.download(remotePath, fileName);
        final package = await codec.decode(bytes, passphrase);
        if (package.deviceId == deviceId) {
          continue;
        }

        for (final record in package.records) {
          if (!SyncEntities.isKnown(record.entity)) {
            continue;
          }
          final existing = planned[record.key];
          if (existing != null && existing.updatedAt >= record.updatedAt) {
            continue;
          }

          final decision = decideRemote(
            remote: record,
            local: localStates[record.key],
            structure: SyncEntities.isStructure(record.entity),
          );
          decisions[record.key] = decision;
          if (decision.action == MergeAction.apply) {
            planned[record.key] = record;
          } else {
            planned.remove(record.key);
          }
        }
      }

      final toApply = planned.values.toList()
        ..sort(
          (a, b) => SyncEntities.orderOf(a.entity).compareTo(
            SyncEntities.orderOf(b.entity),
          ),
        );
      final applied = await deltaStore.applyRemote(toApply);

      final pending = await deltaStore.exportPending();
      if (pending.isNotEmpty) {
        final package = SyncPackage(
          deviceId: deviceId,
          exportedAt: DateTime.now().millisecondsSinceEpoch,
          records: pending,
        );
        final bytes = await codec.encode(package, passphrase);
        await client.upload(remotePath, ownFileName(deviceId), bytes);
        await deltaStore.markPushed(pending);
      }

      final conflicts = <SyncConflict>[];
      for (final entry in decisions.entries) {
        if (!entry.value.conflict) {
          continue;
        }
        final separator = entry.key.indexOf(':');
        final entity = entry.key.substring(0, separator);
        final id = entry.key.substring(separator + 1);
        final description =
            await deltaStore.describe(entity, id) ?? SyncEntities.label(entity);
        conflicts.add(
          SyncConflict(
            entity: entity,
            id: id,
            description: description,
            resolution: entry.value.conflictResolution,
          ),
        );
      }
      conflicts.sort((a, b) {
        final byEntity = SyncEntities.orderOf(
          a.entity,
        ).compareTo(SyncEntities.orderOf(b.entity));
        return byEntity != 0 ? byEntity : a.id.compareTo(b.id);
      });

      return SyncResult(
        pushed: pending.length,
        merged: applied.upserted,
        deleted: applied.deleted,
        conflicts: conflicts,
        finishedAt: DateTime.now().millisecondsSinceEpoch,
      );
    } finally {
      client.close();
    }
  }

  static String ownFileName(String deviceId) => '$_filePrefix$deviceId$_fileSuffix';
}
