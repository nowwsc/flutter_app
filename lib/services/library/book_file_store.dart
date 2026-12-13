import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract interface class BookFileStore {
  Future<String> stash(
    String sourcePath, {
    required String bookId,
    required String extension,
  });

  Future<void> remove(String storedPath);
}

class AppSupportBookFileStore implements BookFileStore {
  const AppSupportBookFileStore({
    this.directoryProvider = getApplicationSupportDirectory,
  });

  final Future<Directory> Function() directoryProvider;

  @override
  Future<String> stash(
    String sourcePath, {
    required String bookId,
    required String extension,
  }) async {
    final directory = Directory(
      p.join((await directoryProvider()).path, 'books'),
    );
    await directory.create(recursive: true);

    final target = File(p.join(directory.path, '$bookId.$extension'));
    return (await File(sourcePath).copy(target.path)).path;
  }

  @override
  Future<void> remove(String storedPath) async {
    final file = File(storedPath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
