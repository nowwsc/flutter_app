import '../../features/library/domain/book.dart';
import 'book_parser.dart';
import 'docx/docx_parser.dart';
import 'epub/epub_parser.dart';
import 'pdf/pdf_parser.dart';
import 'txt/txt_parser.dart';

/// 按书籍格式选择解析器。
class BookParserFactory {
  const BookParserFactory();

  BookParser? parserFor(BookFormat format) {
    return switch (format) {
      BookFormat.epub => const EpubParser(),
      BookFormat.pdf => const PdfParser(),
      BookFormat.txt => const TxtParser(),
      BookFormat.docx => const DocxParser(),
    };
  }
}
