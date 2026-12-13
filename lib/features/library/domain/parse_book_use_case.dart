import '../../structure/domain/chapter.dart';
import '../../structure/domain/extract_knowledge_use_case.dart';
import '../../../services/parser/book_parser_factory.dart';
import '../domain/book.dart';

/// 解析一本书：抽取章节结构并落库，同时维护 book.parse_status。
/// 解析成功置为 ready 后，若已装配抽取用例，则后台自动触发一次知识点抽取；
/// AI 未配置或调用失败时静默跳过，不影响解析结果。
class ParseBookUseCase {
  const ParseBookUseCase({
    required this.books,
    required this.chapters,
    required this.parsers,
    this.extractor,
  });

  final BookRepository books;
  final ChapterRepository chapters;
  final BookParserFactory parsers;

  /// 可选的抽取回调。为 null 时不自动抽取（例如未配置 AI 的环境或测试）。
  final Future<void> Function(String bookId)? extractor;

  Future<ParsedBook?> call(String bookId) async {
    final source = await books.findSource(bookId);
    if (source == null) {
      throw ParseBookException('书籍不存在：$bookId');
    }

    final parser = parsers.parserFor(source.format);
    if (parser == null) {
      return null;
    }

    await books.updateParseResult(bookId, status: BookParseStatus.parsing);
    try {
      final parsed = await parser.parse(source.filePath);
      await chapters.replaceForBook(bookId, parsed.chapters);
      await books.updateParseResult(
        bookId,
        status: BookParseStatus.ready,
        quality: parsed.quality,
        title: parsed.title.isEmpty ? null : parsed.title,
        author: parsed.author,
      );
      // 解析结果先返回，抽取在后台异步进行，失败不回滚 ready 状态。
      _triggerAutoExtract(bookId);
      return parsed;
    } on Object {
      await books.updateParseResult(bookId, status: BookParseStatus.failed);
      rethrow;
    }
  }

  void _triggerAutoExtract(String bookId) {
    final useCase = extractor;
    if (useCase == null) {
      return;
    }
    // 不 await：让调用方先拿到解析结果。异常一律吞掉，保证主流程可用。
    () async {
      try {
        await useCase(bookId);
      } on KnowledgeExtractionException {
        // 未配置 AI、没有可抽取章节等：静默跳过。
      } on Object {
        // 网络、解析等任何失败：不影响已完成的解析。
      }
    }();
  }
}
