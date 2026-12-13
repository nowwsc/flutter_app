import 'package:file_picker/file_picker.dart';

/// 选择备份文件。抽成接口是为了让页面在测试里可注入。
abstract interface class BackupFilePicker {
  Future<String?> pickBackupFile();
}

class PlatformBackupFilePicker implements BackupFilePicker {
  const PlatformBackupFilePicker();

  @override
  Future<String?> pickBackupFile() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: '选择备份文件',
      type: FileType.any,
    );
    return files.isEmpty ? null : files.first.path;
  }
}
