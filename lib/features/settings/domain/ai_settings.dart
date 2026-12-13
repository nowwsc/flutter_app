/// 可随设备迁移的 AI 应用配置，不含任何密钥。
class AiSettings {
  const AiSettings({
    this.baseUrl = '',
    this.model = 'deepseek-chat',
    this.temperature = 0.2,
    this.timeout = const Duration(seconds: 60),
  });

  final String baseUrl;
  final String model;
  final double temperature;
  final Duration timeout;

  bool get isConfigured => baseUrl.trim().isNotEmpty && model.trim().isNotEmpty;

  AiSettings copyWith({
    String? baseUrl,
    String? model,
    double? temperature,
    Duration? timeout,
  }) {
    return AiSettings(
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      temperature: temperature ?? this.temperature,
      timeout: timeout ?? this.timeout,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'baseUrl': baseUrl,
      'model': model,
      'temperature': temperature,
      'timeoutMs': timeout.inMilliseconds,
    };
  }

  factory AiSettings.fromJson(Map<String, Object?> json) {
    const fallback = AiSettings();
    final timeoutMs = json['timeoutMs'];
    return AiSettings(
      baseUrl: json['baseUrl'] is String
          ? json['baseUrl']! as String
          : fallback.baseUrl,
      model: json['model'] is String
          ? json['model']! as String
          : fallback.model,
      temperature: json['temperature'] is num
          ? (json['temperature']! as num).toDouble()
          : fallback.temperature,
      timeout: timeoutMs is num && timeoutMs > 0
          ? Duration(milliseconds: timeoutMs.toInt())
          : fallback.timeout,
    );
  }
}

abstract interface class AiSettingsStore {
  Future<AiSettings> read();

  Future<void> write(AiSettings settings);
}

/// API Key 只允许通过该接口读写，实现必须落在系统钥匙串。
abstract interface class AiKeyStore {
  Future<String?> readKey();

  Future<void> writeKey(String apiKey);

  Future<void> clearKey();
}

class AiConfigurationException implements Exception {
  const AiConfigurationException(this.message);

  final String message;

  @override
  String toString() => 'AiConfigurationException: $message';
}
