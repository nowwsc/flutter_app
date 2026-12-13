import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/parse_book_use_case.dart';
import 'package:cuoti_wisdom_tree/features/library/presentation/library_page.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/services/parser/book_parser_factory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 记录被恢复解析的书籍 id，不执行真实解析。
class _RecordingParseBook extends ParseBookUseCase {
  _RecordingParseBook(this.calls)
    : super(
        books: const _StubBookRepository(),
        chapters: const _StubChapterRepository(),
        parsers: const BookParserFactory(),
      );

  final List<String> calls;

  @override
  Future<ParsedBook?> call(String bookId) async {
    calls.add(bookId);
    return null;
  }
}

class _StubBookRepository implements BookRepository {
  const _StubBookRepository();

  @override
  Future<String?> findBookIdByFileHash(String fileHash) async => null;

  @override
  Future<BookSource?> findSource(String bookId) async => null;

  @override
  Future<void> insertBook(NewBook book) async {}

  @override
  Future<void> updateParseResult(
    String bookId, {
    required BookParseStatus status,
    double? quality,
    String? title,
    String? author,
  }) async {}

  @override
  Stream<List<BookSummary>> watchBooks() {
    return Stream.value(const <BookSummary>[]);
  }
}

class _StubChapterRepository implements ChapterRepository {
  const _StubChapterRepository();

  @override
  Future<void> replaceForBook(String bookId, List<ChapterNode> chapters) async {}

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) {
    return Stream.value(const <ChapterSummary>[]);
  }

  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(null);
}

void main() {
  testWidgets('启动时恢复中断的解析，已完成的书不重复解析', (tester) async {
    final calls = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'p1',
                title: '解析中断',
                format: BookFormat.pdf,
                parseStatus: BookParseStatus.parsing,
              ),
              BookSummary(
                id: 'p2',
                title: '待解析',
                format: BookFormat.txt,
                parseStatus: BookParseStatus.pending,
              ),
              BookSummary(
                id: 'r1',
                title: '已完成',
                format: BookFormat.epub,
                parseStatus: BookParseStatus.ready,
              ),
            ]),
          ),
          parseBookProvider.overrideWithValue(_RecordingParseBook(calls)),
        ],
        child: const MaterialApp(home: LibraryPage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // pending 与 parsing 各恢复一次，ready 不重复解析。
    expect(calls, ['p1', 'p2']);

    // 后续刷新不会重复触发。
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, ['p1', 'p2']);
  });
}
