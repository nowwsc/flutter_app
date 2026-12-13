import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ulid/ulid.dart';

import '../../../core/di/providers.dart';
import '../domain/sync_change.dart';
import '../domain/sync_exception.dart';
import '../domain/sync_settings.dart';

class SyncSettingsPage extends ConsumerStatefulWidget {
  const SyncSettingsPage({super.key});

  @override
  ConsumerState<SyncSettingsPage> createState() => _SyncSettingsPageState();
}

class _SyncSettingsPageState extends ConsumerState<SyncSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _baseUrlController = TextEditingController();
  final _remotePathController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passphraseController = TextEditingController();

  bool _enabled = false;
  bool _loading = true;
  bool _saving = false;
  bool _syncing = false;
  bool _obscurePassword = true;
  bool _obscurePassphrase = true;
  String? _deviceId;
  String? _secretError;
  String? _syncError;
  SyncResult? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _remotePathController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _passphraseController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    SyncSettings settings = const SyncSettings();
    String? password;
    String? passphrase;
    String? secretError;
    try {
      settings = await ref.read(syncSettingsStoreProvider).read();
    } on Object {
      // 配置读取失败时按默认值展示，允许用户直接覆盖保存。
    }
    try {
      final secrets = ref.read(syncSecretStoreProvider);
      password = await secrets.readPassword();
      passphrase = await secrets.readPassphrase();
    } on Object catch (error) {
      secretError = '无法读取系统钥匙串：$error';
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _enabled = settings.isEnabled;
      _baseUrlController.text = settings.baseUrl;
      _remotePathController.text = settings.remotePath;
      _usernameController.text = settings.username;
      _passwordController.text = password ?? '';
      _passphraseController.text = passphrase ?? '';
      _deviceId = settings.deviceId.isEmpty ? null : settings.deviceId;
      _secretError = secretError;
      _loading = false;
    });
  }

  Future<bool> _persist({required bool close}) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    setState(() => _saving = true);
    final deviceId = _deviceId?.trim().isNotEmpty == true
        ? _deviceId!
        : Ulid().toString();
    final settings = SyncSettings(
      provider: _enabled ? SyncProvider.webdav : SyncProvider.off,
      baseUrl: _baseUrlController.text.trim(),
      remotePath: _remotePathController.text.trim(),
      username: _usernameController.text.trim(),
      deviceId: deviceId,
    );

    try {
      // 关闭同步时保留钥匙串中的密码与口令，重新开启无需再次输入。
      if (_enabled) {
        final secrets = ref.read(syncSecretStoreProvider);
        await secrets.writePassword(_passwordController.text);
        await secrets.writePassphrase(_passphraseController.text);
      }
      await ref.read(syncSettingsStoreProvider).write(settings);
      ref.invalidate(syncSettingsProvider);
      if (!mounted) {
        return false;
      }
      setState(() {
        _deviceId = deviceId;
        _saving = false;
      });
      if (close) {
        context.pop(true);
      }
      return true;
    } on Object catch (error) {
      if (!mounted) {
        return false;
      }
      setState(() => _saving = false);
      _message('保存失败：$error');
      return false;
    }
  }

  Future<void> _syncNow() async {
    final saved = await _persist(close: false);
    if (!saved || !mounted) {
      return;
    }

    setState(() {
      _syncing = true;
      _syncError = null;
      _result = null;
    });
    try {
      final result = await ref.read(syncNowProvider)();
      if (!mounted) {
        return;
      }
      setState(() => _result = result);
    } on SyncException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _syncError = error.message);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _syncError = '同步失败，请检查网络与 WebDAV 配置');
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('WebDAV 同步')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '书籍、章节、知识点与错题会打包成加密增量写入你自己的 '
                      'WebDAV 目录。密码与同步口令只保存在系统钥匙串，'
                      '不进入数据库与同步包。',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('启用同步'),
                    subtitle: const Text('关闭时所有数据只保存在本机'),
                    value: _enabled,
                    onChanged: _saving || _syncing
                        ? null
                        : (value) => setState(() => _enabled = value),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _baseUrlController,
                    enabled: _enabled,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'WebDAV 地址',
                      hintText: 'https://dav.jianguoyun.com/dav/',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateBaseUrl,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _remotePathController,
                    enabled: _enabled,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: '远端目录',
                      hintText: 'cuoti-sync',
                      helperText: '两台设备填写同一个目录',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateRemotePath,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameController,
                    enabled: _enabled,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: '用户名',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    enabled: _enabled,
                    obscureText: _obscurePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: '密码',
                      helperText: '仅保存在系统钥匙串',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passphraseController,
                    enabled: _enabled,
                    obscureText: _obscurePassphrase,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: '同步口令',
                      helperText: '用于加密同步包，两台设备必须一致',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassphrase ? '显示口令' : '隐藏口令',
                        onPressed: () => setState(
                          () => _obscurePassphrase = !_obscurePassphrase,
                        ),
                        icon: Icon(
                          _obscurePassphrase
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: _validatePassphrase,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _deviceId == null ? '本机标识将在保存后生成' : '本机标识 $_deviceId',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  if (_secretError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _secretError!,
                      style: TextStyle(color: colors.error, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _saving || _syncing ? null : () => _persist(close: true),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('保存'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _saving || _syncing || !_enabled ? null : _syncNow,
                    icon: _syncing
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: Text(_syncing ? '正在同步…' : '立即同步'),
                  ),
                  if (_syncError != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _syncError!,
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 16),
                    _ResultCard(result: _result!),
                  ],
                ],
              ),
            ),
    );
  }

  String? _validateBaseUrl(String? value) {
    if (!_enabled) {
      return null;
    }
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '请填写 WebDAV 地址';
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return '请输入 http:// 或 https:// 开头的地址';
    }
    return null;
  }

  String? _validateRemotePath(String? value) {
    if (!_enabled) {
      return null;
    }
    if ((value?.trim() ?? '').isEmpty) {
      return '请填写远端目录';
    }
    return null;
  }

  String? _validatePassphrase(String? value) {
    if (!_enabled) {
      return null;
    }
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '请设置同步口令';
    }
    if (text.length < 6) {
      return '同步口令至少 6 位';
    }
    return null;
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final SyncResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                result.conflicts.isEmpty
                    ? Icons.cloud_done_outlined
                    : Icons.warning_amber_outlined,
                color: colors.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.summary,
                  style: TextStyle(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          for (final conflict in result.conflicts) ...[
            const SizedBox(height: 8),
            Text(
              conflict.message,
              style: TextStyle(
                color: colors.onSecondaryContainer,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
