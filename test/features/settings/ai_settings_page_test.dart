import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/settings/presentation/ai_settings_page.dart';

class _FakeSettingsStore implements AiSettingsStore {
  _FakeSettingsStore(this.current);

  AiSettings current;
  final List<AiSettings> writes = [];

  @override
  Future<AiSettings> read() async => current;

  @override
  Future<void> write(AiSettings settings) async {
    writes.add(settings);
    current = settings;
  }
}

class _FakeKeyStore implements AiKeyStore {
  _FakeKeyStore(this.current);

  String? current;
  final List<String> writes = [];
  int clears = 0;

  @override
  Future<String?> readKey() async => current;

  @override
  Future<void> writeKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await clearKey();
      return;
    }
    writes.add(trimmed);
    current = trimmed;
  }

  @override
  Future<void> clearKey() async {
    clears++;
    current = null;
  }
}

class _Host extends ConsumerStatefulWidget {
  const _Host();

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host> {
  String? _result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () async {
                final value = await context.push<bool>('/settings/ai');
                setState(() => _result = 'result:${value ?? 'null'}');
              },
              child: const Text('打开设置'),
            ),
            if (_result != null) Text(_result!),
          ],
        ),
      ),
    );
  }
}

Future<(_FakeSettingsStore, _FakeKeyStore)> _pump(
  WidgetTester tester, {
  AiSettings? initial,
  String? initialKey,
}) async {
  final settingsStore = _FakeSettingsStore(initial ?? const AiSettings());
  final keyStore = _FakeKeyStore(initialKey);

  // 设置页内容较高，加大视口让 ListView 底部的「保存」按钮被构建出来。
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        aiSettingsStoreProvider.overrideWithValue(settingsStore),
        aiKeyStoreProvider.overrideWithValue(keyStore),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(path: '/', builder: (_, state) => const _Host()),
            GoRoute(
              path: '/settings/ai',
              builder: (_, state) => const AiSettingsPage(),
            ),
          ],
        ),
      ),
    ),
  );
  // 进入设置页并等待异步加载完成（加载态有转圈，不能 pumpAndSettle）。
  await tester.tap(find.text('打开设置'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return (settingsStore, keyStore);
}

void main() {
  testWidgets('保存后新模型写入配置、密钥写入钥匙串并返回成功', (
    tester,
  ) async {
    final (settingsStore, keyStore) = await _pump(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');
    await tester.enterText(find.byType(TextFormField).at(2), 'sk-secret-123');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = settingsStore.writes.single;
    expect(saved.baseUrl, 'https://api.example.com/v1');
    expect(saved.model, 'gpt-new');
    expect(keyStore.writes, ['sk-secret-123']);
    expect(find.text('result:true'), findsOneWidget);
  });

  testWidgets('密钥不进入配置内容', (tester) async {
    final (settingsStore, _) = await _pump(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');
    await tester.enterText(find.byType(TextFormField).at(2), 'sk-secret-123');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final json = settingsStore.writes.single.toJson().toString();
    expect(json, isNot(contains('sk-secret')));
    expect(json.toLowerCase(), isNot(contains('apikey')));
    expect(json.toLowerCase(), isNot(contains('api_key')));
  });

  testWidgets('未修改密钥时不重复写入钥匙串', (tester) async {
    final (_, keyStore) = await _pump(tester, initialKey: 'sk-old');

    await tester.enterText(find.byType(TextFormField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');
    // API Key 字段保持原值不变。
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(keyStore.writes, isEmpty);
    expect(keyStore.clears, 0);
  });

  testWidgets('清空密钥时清除钥匙串', (tester) async {
    final (_, keyStore) = await _pump(tester, initialKey: 'sk-old');

    await tester.enterText(find.byType(TextFormField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');
    await tester.enterText(find.byType(TextFormField).at(2), '');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(keyStore.writes, isEmpty);
    expect(keyStore.clears, 1);
  });

  testWidgets('温度与超时随保存写入配置', (tester) async {
    final (settingsStore, _) = await _pump(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'https://api.example.com/v1');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');

    // 把温度拖到右侧约 0.8。
    final slider = find.byType(Slider);
    final topLeft = tester.getTopLeft(slider);
    final size = tester.getSize(slider);
    await tester.tapAt(
      Offset(topLeft.dx + size.width * 0.8, topLeft.dy + size.height / 2),
    );
    await tester.pump();

    // 切换超时到 120 秒。
    await tester.tap(find.text('60 秒'));
    await tester.pump();
    await tester.tap(find.text('120 秒'));
    await tester.pump();

    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = settingsStore.writes.single;
    expect(saved.temperature, greaterThan(0.5));
    expect(saved.timeout, const Duration(seconds: 120));
  });

  testWidgets('服务地址非法时不保存', (tester) async {
    final (settingsStore, keyStore) = await _pump(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-a-url');
    await tester.enterText(find.byType(TextFormField).at(1), 'gpt-new');
    await tester.tap(find.text('保存'));
    await tester.pump();

    expect(settingsStore.writes, isEmpty);
    expect(keyStore.writes, isEmpty);
    expect(find.text('请输入 http:// 或 https:// 开头的地址'), findsOneWidget);
  });
}
