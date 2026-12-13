/// 同步通道。默认关闭，开启后通过用户自己的 WebDAV 目录交换增量包。
enum SyncProvider { off, webdav }

/// 可随设备迁移的同步配置，不含任何密钥。
class SyncSettings {
  const SyncSettings({
    this.provider = SyncProvider.off,
    this.baseUrl = '',
    this.remotePath = '',
    this.username = '',
    this.deviceId = '',
  });

  final SyncProvider provider;
  final String baseUrl;
  final String remotePath;
  final String username;

  /// 本机标识，用于区分同步包，避免读回自己的变更。
  final String deviceId;

  bool get isEnabled => provider == SyncProvider.webdav;

  bool get isConfigured =>
      isEnabled &&
      baseUrl.trim().isNotEmpty &&
      remotePath.trim().isNotEmpty &&
      deviceId.trim().isNotEmpty;

  SyncSettings copyWith({
    SyncProvider? provider,
    String? baseUrl,
    String? remotePath,
    String? username,
    String? deviceId,
  }) {
    return SyncSettings(
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      remotePath: remotePath ?? this.remotePath,
      username: username ?? this.username,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'provider': provider.name,
      'baseUrl': baseUrl,
      'remotePath': remotePath,
      'username': username,
      'deviceId': deviceId,
    };
  }

  factory SyncSettings.fromJson(Map<String, Object?> json) {
    const fallback = SyncSettings();
    final rawProvider = json['provider'];
    final provider = SyncProvider.values.firstWhere(
      (value) => value.name == rawProvider,
      orElse: () => fallback.provider,
    );
    return SyncSettings(
      provider: provider,
      baseUrl: json['baseUrl'] is String
          ? json['baseUrl']! as String
          : fallback.baseUrl,
      remotePath: json['remotePath'] is String
          ? json['remotePath']! as String
          : fallback.remotePath,
      username: json['username'] is String
          ? json['username']! as String
          : fallback.username,
      deviceId: json['deviceId'] is String
          ? json['deviceId']! as String
          : fallback.deviceId,
    );
  }
}

abstract interface class SyncSettingsStore {
  Future<SyncSettings> read();

  Future<void> write(SyncSettings settings);
}

/// WebDAV 密码与同步包口令只允许通过该接口读写，实现必须落在系统钥匙串。
abstract interface class SyncSecretStore {
  Future<String?> readPassword();

  Future<void> writePassword(String password);

  Future<String?> readPassphrase();

  Future<void> writePassphrase(String passphrase);
}
