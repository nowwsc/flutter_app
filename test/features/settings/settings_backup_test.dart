import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/settings/presentation/settings_page.dart';
import 'package:cuoti_wisdom_tree/services/backup/backup_file_picker.dart';
import 'package:cuoti_wisdom_tree/services/backup/backup_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeBackupService implements BackupService {
  final List<String> exportedTo = [];
  final List<String> restored = [];
  BackupException? exportError;

  @override
  Future<String> exportToDirectory(String directory) async {
    exportedTo.add(directory);
    final error = exportError;
    if (error != null) {
      throw error;
    }
    return '$directory/cuoti-backup-20261212-101500.sqlite';
  }

  @override
  Future<BackupSummary> inspect(String path) async => const BackupSummary(
    books: 1,
    chapters: 3,
    nodes: 12,
    errors: 45,
  );

  @override
  Future<BackupSummary> restoreFrom(String path) async {
    restored.add(path);
    return const BackupSummary(books: 1, chapters: 3, nodes: 12, errors: 45);
  }
}

class _FakeFilePicker implements BackupFilePicker {
  _FakeFilePicker(this.path);

  final String? path;

  @override
  Future<String?> pickBackupFile() async => path;
}

Future<_FakeBackupService> _pump(
  WidgetTester tester, {
  String? pickedPath = '/backups/cuoti.sqlite',
  BackupException? exportError,
}) async {
  final service = _FakeBackupService()..exportError = exportError;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        backupServiceProvider.overrideWithValue(service),
        backupFilePickerProvider.overrideWithValue(
          _FakeFilePicker(pickedPath),
        ),
        exportDirectoryProvider.overrideWithValue(() async => '/tmp/export'),
      ],
      child: const MaterialApp(home: SettingsPage()),
    ),
  );
  await tester.pump();
  return service;
}

void main() {
  testWidgets('导出数据后回显备份文件路径', (tester) async {
    final service = await _pump(tester);

    await tester.tap(find.text('导出全部数据'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(service.exportedTo, ['/tmp/export']);
    expect(
      find.textContaining('已导出到 /tmp/export/cuoti-backup-20261212-101500.sqlite'),
      findsOneWidget,
    );
  });

  testWidgets('导出失败时提示原因', (tester) async {
    await _pump(tester, exportError: const BackupException('导出失败，请检查存储空间'));

    await tester.tap(find.text('导出全部数据'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('导出失败，请检查存储空间'), findsOneWidget);
  });

  testWidgets('恢复前先展示备份内容并要求确认', (tester) async {
    final service = await _pump(tester);

    await tester.tap(find.text('从备份恢复'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('1 本书 · 3 章 · 12 个知识点 · 45 道错题'), findsOneWidget);
    expect(service.restored, isEmpty);

    await tester.tap(find.text('覆盖恢复'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(service.restored, ['/backups/cuoti.sqlite']);
    expect(find.text('已恢复 1 本书 · 3 章 · 12 个知识点 · 45 道错题'), findsOneWidget);
  });

  testWidgets('取消确认时不覆盖数据', (tester) async {
    final service = await _pump(tester);

    await tester.tap(find.text('从备份恢复'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('取消'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(service.restored, isEmpty);
  });

  testWidgets('未选择文件时不做任何操作', (tester) async {
    final service = await _pump(tester, pickedPath: null);

    await tester.tap(find.text('从备份恢复'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(service.restored, isEmpty);
    expect(find.text('覆盖恢复'), findsNothing);
  });
}
