import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_change.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_exception.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_now_use_case.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_settings.dart';
import 'package:cuoti_wisdom_tree/features/sync/presentation/sync_settings_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSettingsStore implements SyncSettingsStore {
  _FakeSettingsStore(this.settings);

  SyncSettings settings;
  int writes = 0;

  @override
  Future<SyncSettings> read() async => settings;

  @override
  Future<void> write(SyncSettings settings) async {
    this.settings = settings;
    writes += 1;
  }
}

class _FakeSecretStore implements SyncSecretStore {
  _FakeSecretStore({this.passphrase = 'abcdef'});

  String? password = 'dav-password';
  String? passphrase;
  int passphraseWrites = 0;

  @override
  Future<String?> readPassword() async => password;

  @override
  Future<void> writePassword(String password) async {
    this.password = password;
  }

  @override
  Future<String?> readPassphrase() async => passphrase;

  @override
  Future<void> writePassphrase(String passphrase) async {
    this.passphrase = passphrase;
    passphraseWrites += 1;
  }
}

class _FakeSyncNow implements SyncNow {
  _FakeSyncNow(this.result);

  final SyncResult result;
  int calls = 0;

  @override
  Future<SyncResult> call() async {
    calls += 1;
    return result;
  }
}

const _enabledSettings = SyncSettings(
  provider: SyncProvider.webdav,
  baseUrl: 'https://dav.example.com/dav/',
  remotePath: 'cuoti-sync',
  username: 'user',
  deviceId: 'device-a',
);

Future<(_FakeSettingsStore, _FakeSecretStore, _FakeSyncNow)> _pump(
  WidgetTester tester, {
  SyncSettings settings = _enabledSettings,
  SyncResult? result,
  String passphrase = 'abcdef',
}) async {
  _useTallViewport(tester);
  final settingsStore = _FakeSettingsStore(settings);
  final secretStore = _FakeSecretStore(passphrase: passphrase);
  final syncNow = _FakeSyncNow(
    result ??
        const SyncResult(
          pushed: 2,
          merged: 1,
          deleted: 0,
          conflicts: [],
          finishedAt: 1,
        ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncSettingsStoreProvider.overrideWithValue(settingsStore),
        syncSecretStoreProvider.overrideWithValue(secretStore),
        syncNowProvider.overrideWithValue(syncNow),
      ],
      child: const MaterialApp(home: SyncSettingsPage()),
    ),
  );
  await tester.pumpAndSettle();
  return (settingsStore, secretStore, syncNow);
}

void main() {
  testWidgets('启用同步后缺少必填项时给出校验提示', (tester) async {
    await _pump(
      tester,
      settings: const SyncSettings(),
      passphrase: '',
    );

    await tester.tap(find.text('启用同步'));
    await tester.pump();

    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pump();

    expect(find.text('请填写 WebDAV 地址'), findsOneWidget);
    expect(find.text('请填写远端目录'), findsOneWidget);
    expect(find.text('请设置同步口令'), findsOneWidget);
  });

  testWidgets('立即同步保存配置并展示摘要与冲突', (tester) async {
    final (settingsStore, secretStore, syncNow) = await _pump(
      tester,
      result: const SyncResult(
        pushed: 2,
        merged: 1,
        deleted: 0,
        conflicts: [
          SyncConflict(
            entity: 'book',
            id: 'b1',
            description: '书籍《刑法学》',
            resolution: '结构仅在一端编辑，已保留本机版本',
          ),
        ],
        finishedAt: 1,
      ),
    );

    await tester.ensureVisible(find.text('立即同步'));
    await tester.tap(find.text('立即同步'));
    await tester.pumpAndSettle();

    expect(settingsStore.writes, 1);
    expect(secretStore.passphraseWrites, 1);
    expect(syncNow.calls, 1);
    expect(find.textContaining('推送 2 项'), findsOneWidget);
    expect(
      find.textContaining('书籍《刑法学》：结构仅在一端编辑，已保留本机版本'),
      findsOneWidget,
    );
  });

  testWidgets('同步失败时展示错误信息', (tester) async {
    _useTallViewport(tester);
    final settingsStore = _FakeSettingsStore(_enabledSettings);
    final secretStore = _FakeSecretStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncSettingsStoreProvider.overrideWithValue(settingsStore),
          syncSecretStoreProvider.overrideWithValue(secretStore),
          syncNowProvider.overrideWithValue(_ThrowingSyncNow()),
        ],
        child: const MaterialApp(home: SyncSettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('立即同步'));
    await tester.tap(find.text('立即同步'));
    await tester.pumpAndSettle();

    expect(find.text('WebDAV 认证失败，请检查用户名与密码'), findsOneWidget);
  });
}

class _ThrowingSyncNow implements SyncNow {
  @override
  Future<SyncResult> call() async {
    throw const SyncException('WebDAV 认证失败，请检查用户名与密码');
  }
}

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
