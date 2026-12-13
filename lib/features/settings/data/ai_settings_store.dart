import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/ai_settings.dart';

/// 非密钥配置写入应用目录的 JSON 文件，不进入数据库。
class FileAiSettingsStore implements AiSettingsStore {
  const FileAiSettingsStore({
    this.directoryProvider = getApplicationSupportDirectory,
  });

  final Future<Directory> Function() directoryProvider;

  static const fileName = 'ai_settings.json';

  Future<File> _file() async {
    final directory = await directoryProvider();
    return File(p.join(directory.path, fileName));
  }

  @override
  Future<AiSettings> read() async {
    final file = await _file();
    if (!await file.exists()) {
      return const AiSettings();
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, Object?>) {
        return AiSettings.fromJson(decoded);
      }
    } on FormatException {
      // 配置损坏时回退到默认值，不阻塞导入与阅读。
    }
    return const AiSettings();
  }

  @override
  Future<void> write(AiSettings settings) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(settings.toJson()));
  }
}

/// API Key 仅写入系统钥匙串，永不进入数据库、同步包与日志。
class SecureAiKeyStore implements AiKeyStore {
  SecureAiKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const keyName = 'ai.apiKey';

  @override
  Future<String?> readKey() async {
    final value = await _storage.read(key: keyName);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  @override
  Future<void> writeKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await clearKey();
      return;
    }
    await _storage.write(key: keyName, value: trimmed);
  }

  @override
  Future<void> clearKey() {
    return _storage.delete(key: keyName);
  }
}
