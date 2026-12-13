import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/library/presentation/library_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 生成指定数量的书籍摘要，每本 [nodeCount] 个知识点，已掌握数逐本递增。
List<BookSummary> _books({required int count, required int nodeCount}) {
  return [
    for (var i = 0; i < count; i++)
      BookSummary(
        id: 'book-$i',
        title: '教材 $i',
        format: BookFormat.txt,
        parseStatus: BookParseStatus.ready,
        errorCount: i,
        nodeCount: nodeCount,
        masteredCount: i < nodeCount ? i : nodeCount,
      ),
  ];
}

Future<void> _pump(
  WidgetTester tester, {
  required List<BookSummary> books,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bookSummariesProvider.overrideWith((ref) => Stream.value(books)),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const LibraryPage()),
            GoRoute(
              path: '/library/books/:bookId',
              builder: (_, state) => Scaffold(
                body: Text('章节列表：${state.pathParameters['bookId']}'),
              ),
            ),
            GoRoute(
              path: '/library/capture',
              builder: (_, _) => const Scaffold(body: Text('录入')),
            ),
            GoRoute(
              path: '/library/search',
              builder: (_, _) => const Scaffold(body: Text('检索')),
            ),
          ],
        ),
      ),
    ),
  );
  // 等待 Stream.value 的数据发出，书架从加载态切到数据态。
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('十本书懒加载：屏外卡片不构建，滚动后出现并可点击切换', (
    tester,
  ) async {
    await _pump(tester, books: _books(count: 10, nodeCount: 20));

    // 默认视口（800x600）只能容纳前几本，最后一本「教材 9」不应被构建，
    // 证明 ListView 懒加载——十本书不会一次性全部构建导致卡顿。
    expect(find.text('教材 9'), findsNothing);

    // 第一本可见，并展示掌握进度。
    expect(find.text('教材 0'), findsOneWidget);
    expect(find.text('已掌握 0/20'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsWidgets);

    // 滚动到列表底部，屏外卡片被构建出来。
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('教材 9'), findsOneWidget);
    expect(find.text('已掌握 9/20'), findsOneWidget);

    // 点击卡片进入对应书籍的章节列表，完成多书切换。
    await tester.tap(find.text('教材 9'));
    await tester.pumpAndSettle();
    expect(find.text('章节列表：book-9'), findsOneWidget);
  });

  testWidgets('无知识点的书籍不展示进度条', (tester) async {
    await _pump(tester, books: const [
      BookSummary(
        id: 'b1',
        title: '空书',
        format: BookFormat.pdf,
        parseStatus: BookParseStatus.ready,
        errorCount: 0,
        nodeCount: 0,
        masteredCount: 0,
      ),
    ]);

    expect(find.text('空书'), findsOneWidget);
    expect(find.textContaining('0 道错题'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('已掌握'), findsNothing);
  });
}
