import 'dart:io';

import 'package:cuoti_wisdom_tree/app.dart';
import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book_import.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/import_book_use_case.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/services/library/book_file_hasher.dart';
import 'package:cuoti_wisdom_tree/services/library/book_file_picker.dart';
import 'package:cuoti_wisdom_tree/services/library/book_file_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('重复导入时直接跳到已有书籍', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookRepositoryProvider.overrideWithValue(
            const _EmptyBookRepository(),
          ),
          bookFilePickerProvider.overrideWithValue(const _StubPicker()),
          chapterRepositoryProvider.overrideWithValue(
            const _EmptyChapterRepository(),
          ),
          importBookProvider.overrideWithValue(
            _FixedImportBook(const AlreadyImportedBook('book-existing')),
          ),
        ],
        child: const CuotiWisdomTreeApp(),
      ),
    );
    await _settle(tester);

    expect(find.text('从第一本教材开始'), findsOneWidget);

    await tester.tap(find.text('导入书籍'));
    await _settle(tester);

    expect(find.text('这本教材已在书架中'), findsOneWidget);
    expect(find.text('章节'), findsOneWidget);
  });

  testWidgets('取消选择时不发起导入', (tester) async {
    final importBook = _FixedImportBook(const ImportedBook('book-new'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookRepositoryProvider.overrideWithValue(
            const _EmptyBookRepository(),
          ),
          bookFilePickerProvider.overrideWithValue(const _CancellingPicker()),
          importBookProvider.overrideWithValue(importBook),
        ],
        child: const CuotiWisdomTreeApp(),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('导入书籍'));
    await _settle(tester);

    expect(importBook.calls, 0);
    expect(find.text('从第一本教材开始'), findsOneWidget);
  });
}

Future<void> _settle(WidgetTester tester) {
  return tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 2),
  );
}

class _StubPicker implements BookFilePicker {
  const _StubPicker();

  @override
  Future<PickedBookFile?> pick() async {
    return const PickedBookFile(path: '/tmp/民法讲义.pdf', name: '民法讲义.pdf');
  }
}

class _CancellingPicker implements BookFilePicker {
  const _CancellingPicker();

  @override
  Future<PickedBookFile?> pick() async => null;
}

class _FixedImportBook extends ImportBookUseCase {
  _FixedImportBook(this.outcome)
    : super(
        repository: const _EmptyBookRepository(),
        hasher: const CryptoBookFileHasher(),
        fileStore: const AppSupportBookFileStore(directoryProvider: _unused),
      );

  final BookImportOutcome outcome;
  int calls = 0;

  @override
  Future<BookImportOutcome> call(
    String sourcePath, {
    String? displayName,
  }) async {
    calls++;
    return outcome;
  }
}

Future<Directory> _unused() => throw UnimplementedError();

class _EmptyChapterRepository implements ChapterRepository {
  @override
  Stream<ChapterSummary?> watchById(String chapterId) => Stream.value(null);
  const _EmptyChapterRepository();

  @override
  Future<void> replaceForBook(
    String bookId,
    List<ChapterNode> chapters,
  ) async {}

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) {
    return Stream.value(const <ChapterSummary>[]);
  }
}

class _EmptyBookRepository implements BookRepository {
  const _EmptyBookRepository();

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
