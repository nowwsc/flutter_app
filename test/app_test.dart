import 'package:cuoti_wisdom_tree/app.dart';
import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/review/domain/review_queue.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('空书架与三个主导航标签可用', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookRepositoryProvider.overrideWithValue(
            const _EmptyBookRepository(),
          ),
          reviewQueueRepositoryProvider.overrideWithValue(
            const _EmptyReviewQueueRepository(),
          ),
        ],
        child: const CuotiWisdomTreeApp(),
      ),
    );
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );

    expect(find.text('从第一本教材开始'), findsOneWidget);
    expect(find.text('支持 EPUB、PDF、TXT、DOCX'), findsOneWidget);

    await tester.tap(find.text('复习'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );
    expect(find.text('今日暂无可复习的错题'), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );
    expect(find.text('模型服务'), findsOneWidget);
    expect(find.text('本地优先'), findsOneWidget);
  });
}

class _EmptyReviewQueueRepository implements ReviewQueueRepository {
  const _EmptyReviewQueueRepository();

  @override
  Future<List<ReviewQueueEntry>> loadDaily({
    int limit = reviewQueueDailyLimit,
  }) async {
    return const [];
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
