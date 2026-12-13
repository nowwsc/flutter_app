import 'dart:convert';
import 'dart:io';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/chapter_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/data/node_repository.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/extract_knowledge_use_case.dart';
import 'package:cuoti_wisdom_tree/services/ai/openai_compatible_ai_client.dart';
import 'package:cuoti_wisdom_tree/services/ai/prompt_library.dart';
import '../../support/noop_prompt_library.dart';
import 'package:cuoti_wisdom_tree/services/parser/book_parser_factory.dart';
import 'package:cuoti_wisdom_tree/services/parser/txt/txt_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// 用本地假 OpenAI 服务串起 HTTP、JSON 校验、章节映射与落库。
void main() {
  late HttpServer server;
  late http.Client httpClient;
  late Directory workspace;
  late AppDatabase database;
  late DriftBookRepository books;
  late DriftChapterRepository chapters;
  late DriftNodeRepository nodes;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body) as Map<String, Object?>;
      final messages = decoded['messages']! as List;
      final prompt = (messages.first as Map)['content']! as String;
      final title =
          RegExp(r'章节标题：(.*)').firstMatch(prompt)?.group(1)?.trim() ?? '';
      final text = prompt.substring(prompt.indexOf('正文：') + '正文：'.length);
      final anchor = text.trim().split('\n').first;

      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': jsonEncode({
                    'nodes': [
                      {
                        'title': '$title 知识点一',
                        'summary': '考查$title的第一个要点',
                        'anchor_text': anchor,
                        'level': 4,
                      },
                      {
                        'title': '$title 知识点二',
                        'summary': '考查$title的第二个要点',
                        'anchor_text': anchor,
                        'level': 2,
                      },
                    ],
                  }),
                },
              },
            ],
          }),
        );
      await request.response.close();
    });

    httpClient = http.Client();
    workspace = await Directory.systemTemp.createTemp('cuoti_extract_e2e_');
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
        fileHash: 'hash-e2e',
        createdAt: 1700000000000,
      ),
    );
    await chapters.replaceForBook(
      'book-1',
      (await const TxtParser().parse(file.path)).chapters,
    );
  });

  tearDown(() async {
    httpClient.close();
    await server.close(force: true);
    await database.close();
    await workspace.delete(recursive: true);
  });

  test('三章都通过真实 HTTP 调用抽取成功并落库', () async {
    final useCase = ExtractKnowledgeUseCase(
      books: books,
      chapters: chapters,
      nodes: nodes,
      parsers: const BookParserFactory(),
      settings: _SettingsStore(
        AiSettings(
          baseUrl: 'http://127.0.0.1:${server.port}/v1',
          model: 'mock-model',
        ),
      ),
      keys: const _KeyStore('sk-integration'),
      prompts: const _PromptLibrary(),
      ai: OpenAiCompatibleAiClient(
        httpClient: httpClient,
        retryDelays: const [],
      ),
    );

    final report = await useCase('book-1');

    expect(report.successCount, 3);
    expect(report.failureCount, 0);
    expect(report.nodeCount, 6);

    final rows = await database.select(database.nodes).get();
    expect(rows, hasLength(6));
    expect(rows.every((row) => row.level <= 3), isTrue);
    expect(rows.every((row) => row.origin == NodeOriginData.extract), isTrue);
  });

  test('C05 删除一个节点后重新抽取，该节点不会被重建', () async {
    final useCase = ExtractKnowledgeUseCase(
      books: books,
      chapters: chapters,
      nodes: nodes,
      parsers: const BookParserFactory(),
      settings: _SettingsStore(
        AiSettings(
          baseUrl: 'http://127.0.0.1:${server.port}/v1',
          model: 'mock-model',
        ),
      ),
      keys: const _KeyStore('sk-integration'),
      prompts: const _PromptLibrary(),
      ai: OpenAiCompatibleAiClient(
        httpClient: httpClient,
        retryDelays: const [],
      ),
    );

    await useCase('book-1');

    final summaries = await chapters.watchByBook('book-1').first;
    final firstChapter = summaries.first;
    final before = await nodes.watchByChapter(firstChapter.id).first;
    final target = before.singleWhere(
      (node) => node.title.endsWith('知识点一'),
    );
    expect(target.title, '${firstChapter.title} 知识点一');

    // 用户删除该节点（软删除）。
    await nodes.softDeleteNode(target.id);
    expect(
      (await nodes.watchByChapter(firstChapter.id).first)
          .map((node) => node.title),
      isNot(contains(target.title)),
    );

    // 重新抽取：模型返回相同候选，但已删节点不应复活。
    await useCase('book-1');

    final after = await nodes.watchByChapter(firstChapter.id).first;
    final titles = after.map((node) => node.title).toSet();
    expect(titles, isNot(contains(target.title)));
    expect(titles, contains('${firstChapter.title} 知识点二'));

    // 墓碑仍物理存在，确保下次增量抽取也不会重建。
    final tombstone = await (database.select(database.nodes)
          ..where((row) => row.id.equals(target.id)))
        .getSingle();
    expect(tombstone.deleted, 1);
  });
}

class _SettingsStore implements AiSettingsStore {
  _SettingsStore(this.value);

  AiSettings value;

  @override
  Future<AiSettings> read() async => value;

  @override
  Future<void> write(AiSettings settings) async {
    value = settings;
  }
}

class _KeyStore implements AiKeyStore {
  const _KeyStore(this.key);

  final String key;

  @override
  Future<void> clearKey() async {}

  @override
  Future<String?> readKey() async => key;

  @override
  Future<void> writeKey(String apiKey) async {}
}

class _PromptLibrary with NoopPromptLibrary implements PromptLibrary {
  const _PromptLibrary();

  @override
  Future<String> knowledgeExtraction() async {
    return '章节标题：{{chapter_title}}\n正文：{{chapter_text}}';
  }

  @override
  Future<String> ocrExtraction() async => '识别要求：只输出 JSON。';
}
