import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/legacy.dart' show ChangeNotifierProvider;
import 'package:http/http.dart' as http;

import '../../features/library/data/book_repository.dart';
import '../../features/library/domain/book.dart';
import '../../features/library/domain/import_book_use_case.dart';
import '../../features/library/domain/parse_book_use_case.dart';
import '../../features/capture/data/draft_repository.dart';
import '../../features/capture/data/error_record_repository.dart';
import '../../features/capture/domain/capture_session.dart';
import '../../features/capture/domain/draft.dart';
import '../../features/capture/domain/error_record.dart';
import '../../features/capture/domain/recognize_error_use_case.dart';
import '../../features/capture/domain/save_error_use_case.dart';
import '../../features/diagnosis/domain/diagnose_error_use_case.dart';
import '../../features/qa/domain/ask_book_use_case.dart';
import '../../features/qa/domain/book_context_retriever.dart';
import '../../features/review/data/review_log_repository.dart';
import '../../features/review/data/review_queue_repository.dart';
import '../../features/review/data/variant_repository.dart';
import '../../features/review/domain/generate_variant_use_case.dart';
import '../../features/review/domain/review_log.dart';
import '../../features/review/domain/review_queue.dart';
import '../../features/review/domain/variant_repository.dart';
import '../../features/search/data/error_search_repository.dart';
import '../../features/search/domain/error_search.dart';
import '../../features/settings/data/ai_settings_store.dart';
import '../../features/settings/domain/ai_settings.dart';
import '../../features/structure/data/chapter_repository.dart';
import '../../features/structure/data/error_ring_repository.dart';
import '../../features/structure/data/node_repository.dart';
import '../../features/structure/domain/chapter.dart';
import '../../features/structure/domain/error_ring.dart';
import '../../features/structure/domain/extract_knowledge_use_case.dart';
import '../../features/structure/domain/knowledge_node.dart';
import '../../features/sync/data/sync_codec.dart';
import '../../features/sync/data/sync_delta_store.dart';
import '../../features/sync/data/sync_settings_store.dart';
import '../../features/sync/data/webdav_client.dart';
import '../../features/sync/domain/sync_now_use_case.dart';
import '../../features/sync/domain/sync_settings.dart';
import '../../services/ai/ai_client.dart';
import '../../services/ai/openai_compatible_ai_client.dart';
import '../../services/ai/prompt_library.dart';
import '../../services/capture/camera_service.dart';
import '../../services/capture/gallery_image_picker.dart';
import '../../services/capture/image_cropper.dart';
import '../../services/capture/image_info.dart';
import '../../services/capture/plugin_camera_service.dart';
import '../../services/backup/backup_file_picker.dart';
import '../../services/backup/backup_service.dart';
import '../../services/library/book_file_hasher.dart';
import '../../services/library/book_file_picker.dart';
import '../../services/library/book_file_store.dart';
import '../../services/ocr/ai_vision_ocr_service.dart';
import '../../services/ocr/ocr_service.dart';
import '../../services/share/platform_share_inbox.dart';
import '../../services/share/share_inbox.dart';
import '../../services/parser/book_parser_factory.dart';
import '../db/app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return DriftBookRepository(ref.watch(appDatabaseProvider));
});

final bookSummariesProvider = StreamProvider<List<BookSummary>>((ref) {
  return ref.watch(bookRepositoryProvider).watchBooks();
});

final chapterRepositoryProvider = Provider<ChapterRepository>((ref) {
  return DriftChapterRepository(ref.watch(appDatabaseProvider));
});

final bookChaptersProvider =
    StreamProvider.family<List<ChapterSummary>, String>((ref, bookId) {
      return ref.watch(chapterRepositoryProvider).watchByBook(bookId);
    });

/// 单章（含原文段落），阅读页与原文定位使用。
final chapterByIdProvider = StreamProvider.family<ChapterSummary?, String>((
  ref,
  chapterId,
) {
  return ref.watch(chapterRepositoryProvider).watchById(chapterId);
});

final nodeRepositoryProvider = Provider<NodeRepository>((ref) {
  return DriftNodeRepository(ref.watch(appDatabaseProvider));
});

final chapterNodesProvider = StreamProvider.family<List<KnowledgeNode>, String>(
  (ref, chapterId) {
    return ref.watch(nodeRepositoryProvider).watchByChapter(chapterId);
  },
);

final bookNodesProvider = StreamProvider.family<List<KnowledgeNode>, String>((
  ref,
  bookId,
) {
  return ref.watch(nodeRepositoryProvider).watchByBook(bookId);
});

final errorRingRepositoryProvider = Provider<ErrorRingRepository>((ref) {
  return DriftErrorRingRepository(ref.watch(appDatabaseProvider));
});

/// T26 年轮：节点 × 本地日期的错题聚合，供树视图渲染枝干粗细。
final bookErrorRingsProvider =
    StreamProvider.family<Map<String, NodeErrorRing>, String>((ref, bookId) {
      return ref
          .watch(errorRingRepositoryProvider)
          .watchByBook(bookId)
          .map((rings) => {for (final ring in rings) ring.nodeId: ring});
    });

final aiSettingsStoreProvider = Provider<AiSettingsStore>((ref) {
  return const FileAiSettingsStore();
});

final aiKeyStoreProvider = Provider<AiKeyStore>((ref) {
  return SecureAiKeyStore();
});

final aiSettingsProvider = FutureProvider<AiSettings>((ref) {
  return ref.watch(aiSettingsStoreProvider).read();
});

final promptLibraryProvider = Provider<PromptLibrary>((ref) {
  return const AssetPromptLibrary();
});

final aiClientProvider = Provider<AiClient>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return OpenAiCompatibleAiClient(httpClient: client);
});

final extractKnowledgeProvider = Provider<ExtractKnowledgeUseCase>((ref) {
  return ExtractKnowledgeUseCase(
    books: ref.watch(bookRepositoryProvider),
    chapters: ref.watch(chapterRepositoryProvider),
    nodes: ref.watch(nodeRepositoryProvider),
    parsers: ref.watch(bookParserFactoryProvider),
    settings: ref.watch(aiSettingsStoreProvider),
    keys: ref.watch(aiKeyStoreProvider),
    prompts: ref.watch(promptLibraryProvider),
    ai: ref.watch(aiClientProvider),
  );
});

/// T20 书籍问答的原文上下文检索器。
final bookContextRetrieverProvider = Provider<BookContextRetriever>((ref) {
  return BookContextRetriever(chapters: ref.watch(chapterRepositoryProvider));
});

/// T21 错题诊断用例。
final diagnoseErrorProvider = Provider<DiagnoseErrorUseCase>((ref) {
  return DiagnoseErrorUseCase(
    settings: ref.watch(aiSettingsStoreProvider),
    keys: ref.watch(aiKeyStoreProvider),
    prompts: ref.watch(promptLibraryProvider),
    ai: ref.watch(aiClientProvider),
    chapters: ref.watch(chapterRepositoryProvider),
  );
});

/// T20 书籍问答用例。
final askBookProvider = Provider<AskBookUseCase>((ref) {
  return AskBookUseCase(
    settings: ref.watch(aiSettingsStoreProvider),
    keys: ref.watch(aiKeyStoreProvider),
    prompts: ref.watch(promptLibraryProvider),
    ai: ref.watch(aiClientProvider),
    retriever: ref.watch(bookContextRetrieverProvider),
  );
});

final variantRepositoryProvider = Provider<VariantRepository>((ref) {
  return DriftVariantRepository(ref.watch(appDatabaseProvider));
});

final reviewLogRepositoryProvider = Provider<ReviewLogRepository>((ref) {
  return DriftReviewLogRepository(ref.watch(appDatabaseProvider));
});

/// T23 复习队列：按手册 4.4 口径每日聚合。
final reviewQueueRepositoryProvider = Provider<ReviewQueueRepository>((ref) {
  return DriftReviewQueueRepository(ref.watch(appDatabaseProvider));
});

/// T22 变式题生成用例。
final generateVariantProvider = Provider<GenerateVariantUseCase>((ref) {
  return GenerateVariantUseCase(
    settings: ref.watch(aiSettingsStoreProvider),
    keys: ref.watch(aiKeyStoreProvider),
    prompts: ref.watch(promptLibraryProvider),
    ai: ref.watch(aiClientProvider),
    chapters: ref.watch(chapterRepositoryProvider),
    variants: ref.watch(variantRepositoryProvider),
  );
});

final bookFileHasherProvider = Provider<BookFileHasher>((ref) {
  return const CryptoBookFileHasher();
});

final bookFileStoreProvider = Provider<BookFileStore>((ref) {
  return const AppSupportBookFileStore();
});

final bookFilePickerProvider = Provider<BookFilePicker>((ref) {
  return const SystemBookFilePicker();
});

final importBookProvider = Provider<ImportBookUseCase>((ref) {
  return ImportBookUseCase(
    repository: ref.watch(bookRepositoryProvider),
    hasher: ref.watch(bookFileHasherProvider),
    fileStore: ref.watch(bookFileStoreProvider),
  );
});

final bookParserFactoryProvider = Provider<BookParserFactory>((ref) {
  return const BookParserFactory();
});

final parseBookProvider = Provider<ParseBookUseCase>((ref) {
  return ParseBookUseCase(
    books: ref.watch(bookRepositoryProvider),
    chapters: ref.watch(chapterRepositoryProvider),
    parsers: ref.watch(bookParserFactoryProvider),
    extractor: (bookId) => ref.read(extractKnowledgeProvider)(bookId),
  );
});

final cameraServiceProvider = Provider<CameraService>(
  (ref) => PluginCameraService(),
);

final imageCropperProvider = Provider<ImageCropper>((ref) => ImageCropper());

final imageInfoReaderProvider = Provider<ImageInfoReader>(
  (ref) => PackageImageInfoReader(),
);

final galleryImagePickerProvider = Provider<GalleryImagePicker>(
  (ref) => FilePickerGalleryImagePicker(),
);

final captureSessionProvider =
    ChangeNotifierProvider.autoDispose<CaptureSession>((ref) {
      return CaptureSession(
        camera: ref.watch(cameraServiceProvider),
        cropper: ref.watch(imageCropperProvider),
        imageInfo: ref.watch(imageInfoReaderProvider),
      );
    });

final ocrServiceProvider = Provider<OcrService>((ref) {
  return AiVisionOcrService(
    ai: ref.watch(aiClientProvider),
    settings: ref.watch(aiSettingsStoreProvider),
    keys: ref.watch(aiKeyStoreProvider),
    prompts: ref.watch(promptLibraryProvider),
  );
});

final recognizeErrorProvider = Provider<RecognizeErrorUseCase>((ref) {
  return RecognizeErrorUseCase(ocr: ref.watch(ocrServiceProvider));
});

final errorRecordRepositoryProvider = Provider<ErrorRecordRepository>((ref) {
  return DriftErrorRecordRepository(ref.watch(appDatabaseProvider));
});

final draftRepositoryProvider = Provider<DraftRepository>((ref) {
  return DriftDraftRepository(ref.watch(appDatabaseProvider));
});

final saveErrorProvider = Provider<SaveErrorUseCase>((ref) {
  return SaveErrorUseCase(repository: ref.watch(errorRecordRepositoryProvider));
});

final updateErrorProvider = Provider<UpdateErrorUseCase>((ref) {
  return UpdateErrorUseCase(
    repository: ref.watch(errorRecordRepositoryProvider),
  );
});

/// 某节点的错题列表，编辑与删除后自动刷新。
final errorRecordsByNodeProvider =
    StreamProvider.family<List<ErrorRecord>, String>((ref, nodeId) {
      return ref.watch(errorRecordRepositoryProvider).watchByNode(nodeId);
    });

final errorSearchRepositoryProvider = Provider<ErrorSearchRepository>((ref) {
  return DriftErrorSearchRepository(ref.watch(appDatabaseProvider));
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return SqliteBackupService(ref.watch(appDatabaseProvider));
});

final backupFilePickerProvider = Provider<BackupFilePicker>((ref) {
  return const PlatformBackupFilePicker();
});

/// 导出目录，默认应用文档目录；测试可覆盖为临时目录。
final exportDirectoryProvider = Provider<Future<String> Function()>((ref) {
  return () async => (await getApplicationDocumentsDirectory()).path;
});

/// 检索结果。空条件直接返回空列表，不发查询。
final errorSearchProvider =
    FutureProvider.family<List<SearchHit>, ErrorSearchQuery>((ref, query) {
      return ref.watch(errorSearchRepositoryProvider).search(query);
    });

/// 按节点批量读取错题，参数为逗号拼接的节点 id。
/// 用字符串做 family 键，避免 List 以引用比较导致重复重建。
final errorRecordsByNodesProvider =
    FutureProvider.family<List<ErrorRecord>, String>((ref, nodeIdsKey) {
      final ids = nodeIdsKey.isEmpty ? const <String>[] : nodeIdsKey.split(',');
      return ref.watch(errorRecordRepositoryProvider).fetchByNodes(ids);
    });

/// 系统分享仅在移动端可用，桌面端退化为空收件箱。
final shareInboxProvider = Provider<ShareInbox>((ref) {
  final mobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  return mobile ? const PlatformShareInbox() : const NoopShareInbox();
});

final syncSettingsStoreProvider = Provider<SyncSettingsStore>((ref) {
  return const FileSyncSettingsStore();
});

final syncSecretStoreProvider = Provider<SyncSecretStore>((ref) {
  return SecureSyncSecretStore();
});

final syncSettingsProvider = FutureProvider<SyncSettings>((ref) {
  return ref.watch(syncSettingsStoreProvider).read();
});

final syncDeltaStoreProvider = Provider<SyncDeltaStore>((ref) {
  return DriftSyncDeltaStore(ref.watch(appDatabaseProvider));
});

final syncCodecProvider = Provider<SyncCodec>((ref) => SyncCodec());

final webDavClientFactoryProvider = Provider<WebDavClientFactory>((ref) {
  return (settings, password) => HttpWebDavClient(
    baseUrl: settings.baseUrl,
    username: settings.username,
    password: password,
  );
});

final syncNowProvider = Provider<SyncNow>((ref) {
  return SyncNowUseCase(
    settingsStore: ref.watch(syncSettingsStoreProvider),
    secretStore: ref.watch(syncSecretStoreProvider),
    deltaStore: ref.watch(syncDeltaStoreProvider),
    codec: ref.watch(syncCodecProvider),
    clientFactory: ref.watch(webDavClientFactoryProvider),
  );
});
