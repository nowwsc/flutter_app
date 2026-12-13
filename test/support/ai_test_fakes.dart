import 'package:cuoti_wisdom_tree/features/settings/domain/ai_settings.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/chapter.dart';
import 'package:cuoti_wisdom_tree/services/ai/ai_client.dart';

/// 模拟 AiClient：返回预设 JSON 或抛出错误；parse 抛出 AiSchemaException
/// 时按真实客户端行为转为 AiException(invalidResponse)。
class FakeAiClient implements AiClient {
  Map<String, Object?>? response;
  Object? error;
  final List<AiRequest> requests = [];
  String? lastSystemPrompt;

  @override
  Future<T> completeJson<T>({
    required AiConnection connection,
    required AiRequest request,
    required AiResponseParser<T> parse,
  }) async {
    requests.add(request);
    lastSystemPrompt = request.systemPrompt;
    if (error != null) {
      throw error!;
    }
    final json = response;
    if (json == null) {
      throw const AiException(AiFailureKind.invalidResponse, '无响应');
    }
    try {
      return parse(json);
    } on AiSchemaException catch (e) {
      throw AiException(AiFailureKind.invalidResponse, e.message);
    }
  }
}

class FakeChapterRepository implements ChapterRepository {
  FakeChapterRepository({this.chapters = const []});

  List<ChapterSummary> chapters;

  @override
  Stream<List<ChapterSummary>> watchByBook(String bookId) =>
      Stream.value(chapters);

  @override
  Stream<ChapterSummary?> watchById(String chapterId) {
    for (final chapter in chapters) {
      if (chapter.id == chapterId) {
        return Stream.value(chapter);
      }
    }
    return Stream.value(null);
  }

  @override
  Future<void> replaceForBook(
    String bookId,
    List<ChapterNode> chapters,
  ) async {}
}

class FakeAiSettingsStore implements AiSettingsStore {
  FakeAiSettingsStore({
    this.settings = const AiSettings(baseUrl: 'https://api.test', model: 'm'),
  });

  AiSettings settings;

  @override
  Future<AiSettings> read() async => settings;

  @override
  Future<void> write(AiSettings settings) async {
    this.settings = settings;
  }
}

class FakeAiKeyStore implements AiKeyStore {
  FakeAiKeyStore({this.key = 'test-key'});

  String? key;

  @override
  Future<String?> readKey() async => key;

  @override
  Future<void> writeKey(String apiKey) async {
    key = apiKey;
  }

  @override
  Future<void> clearKey() async {
    key = null;
  }
}
