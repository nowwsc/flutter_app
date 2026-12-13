import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/sync_settings.dart';

/// 同步配置写入应用目录的 JSON 文件，密码与口令不落在文件中。
class FileSyncSettingsStore implements SyncSettingsStore {
  const FileSyncSettingsStore({
    this.directoryProvider = getApplicationSupportDirectory,
  });

  final Future<Directory> Function() directoryProvider;

  static const fileName = 'sync_settings.json';

  Future<File> _file() async {
    final directory = await directoryProvider();
    return File(p.join(directory.path, fileName));
  }

  @override
  Future<SyncSettings> read() async {
    final file = await _file();
    if (!await file.exists()) {
      return const SyncSettings();
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, Object?>) {
        return SyncSettings.fromJson(decoded);
      }
    } on FormatException {
      // 配置损坏时回退到关闭同步，不阻塞其他功能。
    }
    return const SyncSettings();
  }

  @override
  Future<void> write(SyncSettings settings) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(settings.toJson()));
  }
}

/// WebDAV 密码与同步包口令只写入系统钥匙串。
class SecureSyncSecretStore implements SyncSecretStore {
  SecureSyncSecretStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const passwordKey = 'sync.password';
  static const passphraseKey = 'sync.passphrase';

  @override
  Future<String?> readPassword() => _read(passwordKey);

  @override
  Future<void> writePassword(String password) {
    return _write(passwordKey, password);
  }

  @override
  Future<String?> readPassphrase() => _read(passphraseKey);

  @override
  Future<void> writePassphrase(String passphrase) {
    return _write(passphraseKey, passphrase);
  }

  Future<String?> _read(String key) async {
    final value = await _storage.read(key: key);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  Future<void> _write(String key, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: trimmed);
  }
}
