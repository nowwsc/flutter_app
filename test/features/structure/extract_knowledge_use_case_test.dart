import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/node_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/extract_knowledge_use_case.dart';
import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import '../../support/noop_prompt_library.dart';
import 'package:cuoti_wisdom_tree/services/parser/book_parser_factory.dart';
import 'package:cuoti_wisdom_tree/services/parser/txt/txt_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory workspace;
  late AppDatabase database;
  late DriftBookRepository books;
  late DriftChapterRepository chapters;
  late DriftNodeRepository nodes;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_extract_test_');
    database = AppDatabase.memory();
    books = DriftBookRepository(database);
    chapters = DriftChapterRepository(database);
    nodes = DriftNodeRepository(database);

    final file = File(p.join(workspace.path, 'book.txt'));
    await file.writeAsString(
      '第一章 总则\n第一条 正文内容足够长用于抽取。\n'
      '第二章 分则\n第二条 另一段正文内容足够长。\n'
      '第三章 附则\n第三条 最后一段正文内容。\n',
    );

    await books.insertBook(
      NewBook(
        id: 'book-1',
        title: '测试教材',
        format: BookFormat.txt,
        filePath: file.path,
        fileHash: 'hash-1',
        createdAt: 1700000000000,
      ),
    );
    final parsed = await const TxtParser().parse(file.path);
    await chapters.replaceForBook('book-1', parsed.chapters);
  });

  tearDown(() async {
    await database.close();
    await workspace.delete(recursive: true);
  });

  ExtractKnowledgeUseCase buildUseCase(
    _FakeAiClient ai, {
    AiSettings? settings,
    String? apiKey,
  }) {
    return ExtractKnowledgeUseCase(
      books: books,
      chapters: chapters,
      nodes: nodes,
      parsers: const BookParserFactory(),
      settings: _FakeSettingsStore(
        settings ??
            const AiSettings(
              baseUrl: 'https://api.example.com/v1',
              model: 'deepseek-chat',
            ),
      ),
      keys: _FakeKeyStore(apiKey),
      prompts: const _FakePromptLibrary(),
      ai: ai,
    );
  }

  test('三章抽取成功，层级截断到三级且锚点落库', () async {
    final ai = _FakeAiClient();
    final progress = <ExtractionProgress>[];

    final report = await buildUseCase(ai)('book-1', onProgress: progress.add);

    expect(report.successCount, 3);
    expect(report.failureCount, 0);
    expect(report.nodeCount, 6);
    expect(progress.map((item) => item.index), [1, 2, 3]);
    expect(progress.map((item) => item.total).toSet(), {3});
    expect(ai.calls, ['第一章 总则', '第二章 分则', '第三章 附则']);

    final rows = await database.select(database.nodes).get();
    expect(rows, hasLength(6));
    expect(rows.every((row) => row.origin == NodeOriginData.extract), isTrue);
    expect(rows.every((row) => row.level >= 1 && row.level <= 3), isTrue);
    expect(rows.any((row) => row.level == 3), isTrue);
    expect(rows.any((row) => row.level == 2), isTrue);

    final chapterRows = await database.select(database.chapters).get();
    for (final row in rows) {
      final chapter = chapterRows.singleWhere(
        (item) => item.id == row.chapterId,
      );
      expect(row.anchorPath, chapter.path);
    }
  });

  test('单章失败时跳过并继续其余章节', () async {
    final ai = _FakeAiClient(failTitles: {'第二章 分则'});

    final report = await buildUseCase(ai)('book-1');

    expect(report.successCount, 2);
    expect(report.failureCount, 1);
    expect(report.failures.single.chapterTitle, '第二章 分则');

    final rows = await database.select(database.nodes).get();
    expect(rows, hasLength(4));
    final failedChapter = await (database.select(
      database.chapters,
    )..where((row) => row.title.equals('第二章 分则'))).getSingle();
    expect(rows.any((row) => row.chapterId == failedChapter.id), isFalse);
  });

  test('未配置模型服务时直接报错且不调用模型', () async {
    final ai = _FakeAiClient();
    final useCase = buildUseCase(ai, settings: const AiSettings());

    await expectLater(
      useCase('book-1'),
      throwsA(isA<KnowledgeExtractionException>()),
    );
    expect(ai.calls, isEmpty);
  });

  test('重复抽取只替换 AI 节点，手动添加的知识点保留', () async {
    final summaries = await chapters.watchByBook('book-1').first;
    final manual = await nodes.addManual(
      bookId: 'book-1',
      chapterId: summaries.first.id,
      anchorPath: summaries.first.path,
      title: '手动知识点',
      summary: '用户自己整理',
    );

    await buildUseCase(_FakeAiClient(nodesPerChapter: 1))('book-1');

    final rows = await database.select(database.nodes).get();
    expect(
      rows.where((row) => row.origin == NodeOriginData.extract),
      hasLength(3),
    );
    expect(
      rows.where((row) => row.origin == NodeOriginData.user_kept),
      hasLength(1),
    );
    expect(rows.any((row) => row.id == manual.id), isTrue);
  });

  test('指定章节时只抽取该章', () async {
    final summaries = await chapters.watchByBook('book-1').first;
    final ai = _FakeAiClient();

    final report = await buildUseCase(ai)(
      'book-1',
      chapterIds: {summaries.last.id},
    );

    expect(report.chapters, hasLength(1));
    expect(ai.calls, ['第三章 附则']);
  });

  test('API Key 不会写入数据库', () async {
    final ai = _FakeAiClient();

    await buildUseCase(ai, apiKey: 'sk-super-secret')('book-1');

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')),
      isNot(contains('setting')),
    );

    final bookRows = await database.select(database.books).get();
    for (final row in bookRows) {
      expect(
        [row.id, row.title, row.filePath, row.fileHash].join('|'),
        isNot(contains('sk-super-secret')),
      );
    }

    final nodeRows = await database.select(database.nodes).get();
    for (final row in nodeRows) {
      expect(
        [row.title, row.summary, row.anchorPath, row.anchorText].join('|'),
        isNot(contains('sk-super-secret')),
      );
    }
  });
}

class _FakeAiClient implements AiClient {
  _FakeAiClient({this.failTitles = const {}, this.nodesPerChapter = 2});

  final Set<String> failTitles;
  final int nodesPerChapter;
  final List<String> calls = [];

  @override
  Future<T> completeJson<T>({
    required AiConnection connection,
    required AiRequest request,
    required AiResponseParser<T> parse,
  }) async {
    final prompt = request.systemPrompt;
    final title =
        RegExp(r'章节标题：(.*)').firstMatch(prompt)?.group(1)?.trim() ?? '';
    final text = prompt.substring(prompt.indexOf('正文：') + '正文：'.length);
    calls.add(title);

    if (failTitles.contains(title)) {
      throw const AiException(AiFailureKind.network, '模拟网络失败');
    }

    final anchor = text.trim().split('\n').first;
    final nodes = [
      for (var index = 0; index < nodesPerChapter; index++)
        <String, Object>{
          'title': '$title 知识点${index + 1}',
          'summary': '考查$title的第${index + 1}个要点',
          'anchor_text': anchor,
          'level': index == 0 ? 4 : 2,
        },
    ];
    return parse(<String, Object?>{'nodes': nodes});
  }
}

class _FakeSettingsStore implements AiSettingsStore {
  _FakeSettingsStore(this.value);

  AiSettings value;

  @override
  Future<AiSettings> read() async => value;

  @override
  Future<void> write(AiSettings settings) async {
    value = settings;
  }
}

class _FakeKeyStore implements AiKeyStore {
  _FakeKeyStore([this.key]);

  String? key;

  @override
  Future<void> clearKey() async {
    key = null;
  }

  @override
  Future<String?> readKey() async => key;

  @override
  Future<void> writeKey(String apiKey) async {
    key = apiKey.trim().isEmpty ? null : apiKey.trim();
  }
}

class _FakePromptLibrary with NoopPromptLibrary
    implements PromptLibrary {
  const _FakePromptLibrary();

  @override
  Future<String> knowledgeExtraction() async {
    return '章节标题：{{chapter_title}}\n正文：{{chapter_text}}';
  }

  @override
  Future<String> ocrExtraction() async => '识别要求：只输出 JSON。';
}
