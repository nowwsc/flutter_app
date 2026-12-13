import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_detail_page.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/search/domain/error_search.dart';
import 'package:cuoti_wisdom_tree/features/search/presentation/search_page.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _node = KnowledgeNode(
  id: 'n1',
  bookId: 'b1',
  chapterId: 'c1',
  level: 3,
  title: '犯罪故意',
  anchorPath: '第一章 犯罪构成',
  origin: KnowledgeOrigin.extract,
);

final _hits = [
  SearchHit(
    record: ErrorRecord(
      id: 'e1',
      bookId: 'b1',
      question: '犯罪故意包括哪些要素',
      userAnswer: '直接故意',
      correctAnswer: '认识因素与意志因素',
      inputMethod: ErrorInputMethod.manual,
      occurredAt: DateTime(2026, 1, 10).millisecondsSinceEpoch,
      nodeId: 'n1',
      errorType: ErrorType.conceptConfusion,
    ),
    bookTitle: '刑法学',
    chapterTitle: '第一章 犯罪构成',
    node: _node,
  ),
  SearchHit(
    record: ErrorRecord(
      id: 'e2',
      bookId: 'b1',
      question: '故意杀人罪的构成',
      userAnswer: '故意',
      correctAnswer: '故意杀人',
      inputMethod: ErrorInputMethod.manual,
      occurredAt: DateTime(2026, 6, 1).millisecondsSinceEpoch,
      nodeId: 'n1',
      errorType: ErrorType.calculation,
    ),
    bookTitle: '刑法学',
    chapterTitle: '第一章 犯罪构成',
    node: _node,
  ),
];

class _FakeSearchRepository implements ErrorSearchRepository {
  final List<ErrorSearchQuery> queries = [];

  @override
  Future<List<SearchHit>> search(ErrorSearchQuery query) async {
    queries.add(query);
    if (query.errorType != null) {
      return _hits
          .where((hit) => hit.record.errorType == query.errorType)
          .toList();
    }
    return _hits;
  }
}

void main() {
  Future<_FakeSearchRepository> pumpSearch(WidgetTester tester) async {
    final repository = _FakeSearchRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          errorSearchRepositoryProvider.overrideWithValue(repository),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'b1',
                title: '刑法学',
                format: BookFormat.txt,
                parseStatus: BookParseStatus.ready,
              ),
            ]),
          ),
        ],
        child: const MaterialApp(home: SearchPage()),
      ),
    );
    await tester.pump();
    return repository;
  }

  testWidgets('输入关键词后按书籍与知识点分组展示', (tester) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), '故意');
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('共 2 条结果'), findsOneWidget);
    expect(find.text('刑法学（2）'), findsOneWidget);
    expect(find.text('犯罪故意'), findsOneWidget);
    expect(find.text('犯罪故意包括哪些要素'), findsOneWidget);
    expect(find.text('故意杀人罪的构成'), findsOneWidget);
  });

  testWidgets('点击结果进入错题详情', (tester) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), '故意');
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.tap(find.text('犯罪故意包括哪些要素'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ErrorDetailPage), findsOneWidget);
  });

  testWidgets('筛选错误类型后结果收窄并带上条件', (tester) async {
    final repository = await pumpSearch(tester);

    await tester.tap(find.byTooltip('筛选'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('计算失误'));
    await tester.pump();
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();

    expect(repository.queries.last.errorType, ErrorType.calculation);
    expect(find.text('故意杀人罪的构成'), findsOneWidget);
    expect(find.text('犯罪故意包括哪些要素'), findsNothing);
    expect(find.text('共 1 条结果'), findsOneWidget);
  });

  testWidgets('未输入条件时给出提示', (tester) async {
    await pumpSearch(tester);

    expect(find.text('输入关键词，或用右上角筛选'), findsOneWidget);
  });
}
