const defaultMaxBookFileSizeBytes = 200 * 1024 * 1024;

sealed class BookImportOutcome {
  const BookImportOutcome(this.bookId);

  final String bookId;
}

final class ImportedBook extends BookImportOutcome {
  const ImportedBook(super.bookId);
}

final class AlreadyImportedBook extends BookImportOutcome {
  const AlreadyImportedBook(super.bookId);
}

enum BookImportFailure { unsupportedFormat, fileTooLarge, unreadableFile }

class BookImportException implements Exception {
  const BookImportException(
    this.failure, {
    required this.fileName,
    this.maxFileSizeBytes,
  });

  final BookImportFailure failure;
  final String fileName;
  final int? maxFileSizeBytes;

  String get message {
    return switch (failure) {
      BookImportFailure.unsupportedFormat =>
        '「$fileName」格式不支持，请选择 EPUB、PDF、TXT 或 DOCX 文件',
      BookImportFailure.fileTooLarge =>
        '「$fileName」超过 ${_limitInMegabytes()} MB，请拆分后再导入',
      BookImportFailure.unreadableFile => '无法读取「$fileName」，请确认文件仍然存在',
    };
  }

  int _limitInMegabytes() {
    final limit = maxFileSizeBytes;
    if (limit == null) {
      return 0;
    }
    return (limit / (1024 * 1024)).round();
  }

  @override
  String toString() => 'BookImportException(${failure.name}, $fileName)';
}
