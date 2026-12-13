import 'package:path/path.dart' as p;

enum BookFormat { epub, pdf, txt, docx }

enum BookParseStatus { pending, parsing, ready, failed }

class BookSummary {
  const BookSummary({
    required this.id,
    required this.title,
    required this.format,
    required this.parseStatus,
    this.author,
    this.errorCount = 0,
    this.nodeCount = 0,
    this.masteredCount = 0,
  });

  final String id;
  final String title;
  final String? author;
  final BookFormat format;
  final BookParseStatus parseStatus;
  final int errorCount;

  /// 本书未软删除的知识点总数，用于卡片进度展示。
  final int nodeCount;

  /// 已掌握（mastery = mastered）的知识点数量。
  final int masteredCount;

  /// 掌握进度，0.0–1.0；无知识点时为 null（不展示进度条）。
  double? get progressFraction {
    if (nodeCount <= 0) {
      return null;
    }
    final value = masteredCount / nodeCount;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }
}

class NewBook {
  const NewBook({
    required this.id,
    required this.title,
    required this.format,
    required this.filePath,
    required this.fileHash,
    required this.createdAt,
  });

  final String id;
  final String title;
  final BookFormat format;
  final String filePath;
  final String fileHash;
  final int createdAt;
}

/// 解析所需的书籍信息。
class BookSource {
  const BookSource({
    required this.id,
    required this.format,
    required this.filePath,
    required this.parseStatus,
  });

  final String id;
  final BookFormat format;
  final String filePath;
  final BookParseStatus parseStatus;
}

class ParseBookException implements Exception {
  const ParseBookException(this.message);

  final String message;

  @override
  String toString() => 'ParseBookException: $message';
}

BookFormat? bookFormatFromFileName(String fileName) {
  return switch (p.extension(fileName).toLowerCase()) {
    '.epub' => BookFormat.epub,
    '.pdf' => BookFormat.pdf,
    '.txt' => BookFormat.txt,
    '.docx' => BookFormat.docx,
    _ => null,
  };
}

abstract interface class BookRepository {
  Stream<List<BookSummary>> watchBooks();

  Future<String?> findBookIdByFileHash(String fileHash);

  Future<void> insertBook(NewBook book);

  Future<BookSource?> findSource(String bookId);

  Future<void> updateParseResult(
    String bookId, {
    required BookParseStatus status,
    double? quality,
    String? title,
    String? author,
  });
}
