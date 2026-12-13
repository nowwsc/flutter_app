import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book_import.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/import_book_use_case.dart';
import 'package:cuoti_wisdom_tree/services/library/book_file_hasher.dart';
import 'package:cuoti_wisdom_tree/services/library/book_file_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory workspace;
  late Directory library;
  late AppDatabase database;
  late DriftBookRepository repository;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_import_test_');
    library = Directory(p.join(workspace.path, 'app-support'));
    database = AppDatabase.memory();
    repository = DriftBookRepository(database);
  });

  tearDown(() async {
    await database.close();
    await workspace.delete(recursive: true);
  });

  ImportBookUseCase buildUseCase({
    int maxFileSizeBytes = defaultMaxBookFileSizeBytes,
  }) {
    return ImportBookUseCase(
      repository: repository,
      hasher: const CryptoBookFileHasher(),
      fileStore: AppSupportBookFileStore(
        directoryProvider: () async => library,
      ),
      maxFileSizeBytes: maxFileSizeBytes,
    );
  }

  Future<File> writeSource(String name, String content) async {
    final file = File(p.join(workspace.path, name));
    await file.writeAsString(content);
    return file;
  }

  test('导入新教材时复制文件并写入待解析记录', () async {
    final source = await writeSource('民法讲义.pdf', 'pdf-body-1');

    final outcome = await buildUseCase()(source.path);

    expect(outcome, isA<ImportedBook>());
    final books = await database.select(database.books).get();
    expect(books, hasLength(1));

    final book = books.single;
    expect(book.id, outcome.bookId);
    expect(book.title, '民法讲义');
    expect(book.format, BookFormatData.pdf);
    expect(book.parseStatus, ParseStatusData.pending);
    expect(book.fileHash, hasLength(64));
    expect(book.filePath, endsWith('${book.id}.pdf'));
    expect(book.filePath, isNot(source.path));
    expect(await File(book.filePath).readAsString(), 'pdf-body-1');
    expect(p.isWithin(library.path, book.filePath), isTrue);
  });

  test('同一文件二次导入直接返回已有书籍且不重复复制', () async {
    final source = await writeSource('刑法笔记.epub', 'epub-body');
    final useCase = buildUseCase();

    final first = await useCase(source.path);
    final second = await useCase(source.path, displayName: '刑法笔记（另一份拷贝）.epub');

    expect(first, isA<ImportedBook>());
    expect(second, isA<AlreadyImportedBook>());
    expect(second.bookId, first.bookId);

    final books = await database.select(database.books).get();
    expect(books, hasLength(1));

    final storedFiles = Directory(p.join(library.path, 'books')).listSync();
    expect(storedFiles, hasLength(1));
  });

  test('内容相同但文件名不同的教材同样判为重复', () async {
    final first = await writeSource('a.txt', 'shared-content');
    final second = await writeSource('b.txt', 'shared-content');
    final useCase = buildUseCase();

    final firstOutcome = await useCase(first.path);
    final secondOutcome = await useCase(second.path);

    expect(secondOutcome, isA<AlreadyImportedBook>());
    expect(secondOutcome.bookId, firstOutcome.bookId);
    expect(await database.select(database.books).get(), hasLength(1));
  });

  test('不支持的格式被拒绝且不落库', () async {
    final source = await writeSource('扫描件.mobi', 'mobi-body');

    await expectLater(
      buildUseCase()(source.path),
      throwsA(
        isA<BookImportException>().having(
          (error) => error.failure,
          'failure',
          BookImportFailure.unsupportedFormat,
        ),
      ),
    );
    expect(await database.select(database.books).get(), isEmpty);
  });

  test('超过体积上限的文件被拒绝并提示拆分', () async {
    final source = await writeSource('大部头.pdf', 'x' * 64);

    await expectLater(
      buildUseCase(maxFileSizeBytes: 8)(source.path),
      throwsA(
        isA<BookImportException>()
            .having(
              (error) => error.failure,
              'failure',
              BookImportFailure.fileTooLarge,
            )
            .having((error) => error.message, 'message', contains('请拆分')),
      ),
    );
    expect(await database.select(database.books).get(), isEmpty);
  });

  test('文件不存在时给出可读错误', () async {
    await expectLater(
      buildUseCase()(p.join(workspace.path, '不存在.pdf')),
      throwsA(
        isA<BookImportException>().having(
          (error) => error.failure,
          'failure',
          BookImportFailure.unreadableFile,
        ),
      ),
    );
  });

  test('写入失败时清理已复制的文件', () async {
    final source = await writeSource('清理测试.docx', 'docx-body');

    final failing = ImportBookUseCase(
      repository: _FailingBookRepository(),
      hasher: const CryptoBookFileHasher(),
      fileStore: AppSupportBookFileStore(
        directoryProvider: () async => library,
      ),
    );

    await expectLater(failing(source.path), throwsA(isA<StateError>()));
    final booksDirectory = Directory(p.join(library.path, 'books'));
    expect(
      booksDirectory.existsSync()
          ? booksDirectory.listSync()
          : <FileSystemEntity>[],
      isEmpty,
    );
  });
}

class _FailingBookRepository implements BookRepository {
  @override
  Future<String?> findBookIdByFileHash(String fileHash) async => null;

  @override
  Future<BookSource?> findSource(String bookId) async => null;

  @override
  Future<void> insertBook(NewBook book) async {
    throw StateError('database is full');
  }

  @override
  Future<void> updateParseResult(
    String bookId, {
    required BookParseStatus status,
    double? quality,
    String? title,
    String? author,
  }) async {}

  @override
  Stream<List<BookSummary>> watchBooks() => const Stream.empty();
}
