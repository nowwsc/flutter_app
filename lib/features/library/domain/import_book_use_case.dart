import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:ulid/ulid.dart';

import '../../../../services/library/book_file_hasher.dart';
import '../../../../services/library/book_file_store.dart';
import '../domain/book.dart';
import '../domain/book_import.dart';

class ImportBookUseCase {
  const ImportBookUseCase({
    required this.repository,
    required this.hasher,
    required this.fileStore,
    this.maxFileSizeBytes = defaultMaxBookFileSizeBytes,
  });

  final BookRepository repository;
  final BookFileHasher hasher;
  final BookFileStore fileStore;
  final int maxFileSizeBytes;

  Future<BookImportOutcome> call(
    String sourcePath, {
    String? displayName,
  }) async {
    final fileName = displayName ?? p.basename(sourcePath);
    final format = bookFormatFromFileName(fileName);
    if (format == null) {
      throw BookImportException(
        BookImportFailure.unsupportedFormat,
        fileName: fileName,
      );
    }

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw BookImportException(
        BookImportFailure.unreadableFile,
        fileName: fileName,
      );
    }

    if (await source.length() > maxFileSizeBytes) {
      throw BookImportException(
        BookImportFailure.fileTooLarge,
        fileName: fileName,
        maxFileSizeBytes: maxFileSizeBytes,
      );
    }

    final fileHash = await hasher.sha256(sourcePath);
    final existingBookId = await repository.findBookIdByFileHash(fileHash);
    if (existingBookId != null) {
      return AlreadyImportedBook(existingBookId);
    }

    final bookId = Ulid().toString();
    final storedPath = await fileStore.stash(
      sourcePath,
      bookId: bookId,
      extension: format.name,
    );

    try {
      await repository.insertBook(
        NewBook(
          id: bookId,
          title: _titleOf(fileName),
          format: format,
          filePath: storedPath,
          fileHash: fileHash,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (_) {
      await fileStore.remove(storedPath);
      rethrow;
    }

    return ImportedBook(bookId);
  }

  String _titleOf(String fileName) {
    final title = p.basenameWithoutExtension(fileName).trim();
    return title.isEmpty ? '未命名书籍' : title;
  }
}
