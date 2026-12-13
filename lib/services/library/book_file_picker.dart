import 'package:file_picker/file_picker.dart';

class PickedBookFile {
  const PickedBookFile({required this.path, required this.name});

  final String path;
  final String name;
}

abstract interface class BookFilePicker {
  Future<PickedBookFile?> pick();
}

class SystemBookFilePicker implements BookFilePicker {
  const SystemBookFilePicker();

  static const _extensions = ['epub', 'pdf', 'txt', 'docx'];

  @override
  Future<PickedBookFile?> pick() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: '选择教材文件',
      type: FileType.custom,
      allowedExtensions: _extensions,
    );
    if (files.isEmpty) {
      return null;
    }

    final file = files.first;
    final path = file.path;
    if (path == null) {
      return null;
    }
    return PickedBookFile(path: path, name: file.name);
  }
}
