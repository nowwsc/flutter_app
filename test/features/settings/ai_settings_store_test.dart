import 'dart:io';

import 'package:cuoti_wisdom_tree/features/settings/data/ai_settings_store.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory workspace;
  late FileAiSettingsStore store;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp(
      'cuoti_ai_settings_test_',
    );
    store = FileAiSettingsStore(directoryProvider: () async => workspace);
  });

  tearDown(() => workspace.delete(recursive: true));

  test('缺少配置文件时返回默认值', () async {
    final settings = await store.read();

    expect(settings.baseUrl, isEmpty);
    expect(settings.model, 'deepseek-chat');
    expect(settings.temperature, 0.2);
    expect(settings.timeout, const Duration(seconds: 60));
    expect(settings.isConfigured, isFalse);
  });

  test('配置写入后可往返读取', () async {
    const settings = AiSettings(
      baseUrl: 'https://api.deepseek.com/v1',
      model: 'deepseek-chat',
      temperature: 0.35,
      timeout: Duration(seconds: 30),
    );

    await store.write(settings);
    final restored = await store.read();

    expect(restored.baseUrl, settings.baseUrl);
    expect(restored.model, settings.model);
    expect(restored.temperature, settings.temperature);
    expect(restored.timeout, settings.timeout);
    expect(restored.isConfigured, isTrue);
  });

  test('配置文件只包含应用配置，不包含 API Key 字段', () async {
    await store.write(
      const AiSettings(
        baseUrl: 'https://api.deepseek.com/v1',
        model: 'deepseek-chat',
      ),
    );

    final file = File('${workspace.path}/${FileAiSettingsStore.fileName}');
    final content = await file.readAsString();

    expect(content, contains('baseUrl'));
    expect(content, contains('deepseek-chat'));
    expect(content.toLowerCase(), isNot(contains('apikey')));
    expect(content, isNot(contains('sk-')));
  });

  test('损坏的配置文件回退到默认值', () async {
    final file = File('${workspace.path}/${FileAiSettingsStore.fileName}');
    await file.writeAsString('{not-json');

    final settings = await store.read();

    expect(settings.baseUrl, isEmpty);
    expect(settings.model, 'deepseek-chat');
  });
}
