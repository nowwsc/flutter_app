import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../services/backup/backup_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _busy = false;

  Future<void> _openAiSettings() async {
    final saved = await context.push<bool>('/settings/ai');
    if (saved == true && mounted) {
      _message('模型配置已保存');
    }
  }

  Future<void> _openSyncSettings() async {
    final saved = await context.push<bool>('/settings/sync');
    if (saved == true && mounted) {
      _message('同步配置已保存');
    }
  }

  /// 导出整库为一份 SQLite 文件，路径直接回显，方便拷到另一台设备。
  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final directory = await ref.read(exportDirectoryProvider)();
      final path = await ref
          .read(backupServiceProvider)
          .exportToDirectory(directory);
      _message('已导出到 $path');
    } on BackupException catch (error) {
      _message(error.message);
    } on Object {
      _message('导出失败，请重试');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restore() async {
    final path = await ref.read(backupFilePickerProvider).pickBackupFile();
    if (path == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    try {
      final service = ref.read(backupServiceProvider);
      // 先读备份内容，确认文件有效再让用户确认覆盖。
      final summary = await service.inspect(path);
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('从备份恢复'),
          content: Text('将用备份覆盖当前全部数据（${summary.label}）。\n当前数据不可找回，建议先导出一份。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('覆盖恢复'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }

      setState(() => _busy = true);
      final restored = await service.restoreFrom(path);
      _message('已恢复 ${restored.label}');
    } on BackupException catch (error) {
      _message(error.message);
    } on Object {
      _message('恢复失败，请重试');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final syncSettings = ref.watch(syncSettingsProvider).value;
    final syncSubtitle = syncSettings != null && syncSettings.isEnabled
        ? '已开启 · ${syncSettings.baseUrl}'
        : '默认关闭，书籍与错题仅保存在本地';

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionLabel(label: 'AI 模型'),
          ListTile(
            leading: const Icon(Icons.smart_toy_outlined),
            title: const Text('模型服务'),
            subtitle: const Text('OpenAI 兼容协议 · 点击配置模型与密钥'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openAiSettings,
          ),
          const _SectionLabel(label: '同步与数据'),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: const Text('WebDAV 同步'),
            subtitle: Text(syncSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openSyncSettings,
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('导出全部数据'),
            subtitle: const Text('生成可在其他设备恢复的 SQLite 文件'),
            trailing: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: _busy ? null : _export,
          ),
          ListTile(
            leading: const Icon(Icons.restore_outlined),
            title: const Text('从备份恢复'),
            subtitle: const Text('选择本应用导出的 SQLite 文件恢复全部数据'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _busy ? null : _restore,
          ),
          const _SectionLabel(label: '隐私'),
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('本地优先'),
            subtitle: Text('API Key 与同步密码将仅保存在系统钥匙串'),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
