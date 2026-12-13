import 'dart:async';
import 'dart:io';

import 'package:cuoti_wisdom_tree/app.dart';
import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/draft.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/capture_page.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_entry_page.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/services/capture/camera_service.dart';
import 'package:cuoti_wisdom_tree/services/capture/gallery_image_picker.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_cropper.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_info.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_result.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_service.dart';
import 'package:cuoti_wisdom_tree/services/share/share_inbox.dart';
import 'package:cuoti_wisdom_tree/services/share/shared_payload.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class _FakeShareInbox implements ShareInbox {
  _FakeShareInbox(this.controller);

  final StreamController<SharedPayload> controller;

  @override
  Stream<SharedPayload> watch() => controller.stream;
}

class _FakeErrorRepository with NoopErrorDiagnosisRepository
    implements ErrorRecordRepository {
  @override
  Stream<List<ErrorRecord>> watchByNode(String nodeId) => Stream.value(const []);

  @override
  Future<void> update(String id, ErrorRecordDraft draft) async {}

  @override
  Future<void> delete(String id) async {}
  @override
  Future<List<ErrorRecord>> fetchByNodes(List<String> nodeIds) async => const [];
  final List<ErrorRecordDraft> drafts = [];

  @override
  Future<ErrorRecord> create(ErrorRecordDraft draft) async {
    drafts.add(draft);
    return ErrorRecord(
      id: 'e-1',
      bookId: draft.bookId,
      question: draft.question,
      userAnswer: draft.userAnswer,
      correctAnswer: draft.correctAnswer,
      inputMethod: draft.inputMethod,
      occurredAt: 1,
      nodeId: draft.nodeId,
      errorType: draft.errorType,
    );
  }
}

class _FakeNodeRepository implements NodeRepository {
  @override
  Future<void> updateAnchor({
    required String id,
    required String anchorText,
    int? anchorPage,
  }) async {}
  @override
  Stream<List<KnowledgeNode>> watchByBook(String bookId) =>
      Stream.value(const []);

  @override
  Stream<List<KnowledgeNode>> watchByChapter(String chapterId) =>
      Stream.value(const []);

  @override
  Future<void> softDeleteNode(String id) async {}

  @override
  Future<void> restoreNode(String id) async {}

  @override
  Future<KnowledgeNode> addManual({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required String title,
    String? summary,
  }) async => throw UnimplementedError();

  @override
  Future<void> replaceExtractedForChapter({
    required String bookId,
    required String chapterId,
    required String anchorPath,
    required List<ExtractedKnowledgeNode> nodes,
  }) async {}
}

class _FakeCamera implements CameraService {
  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<void> initialize() async {}

  @override
  Widget? buildPreview() => null;

  @override
  Future<String> capture() async => throw UnimplementedError();

  @override
  Future<void> dispose() async {}
}

class _FakeCropper extends ImageCropper {
  @override
  Future<String> crop(
    String sourcePath, {
    required double left,
    required double top,
    required double width,
    required double height,
  }) async => sourcePath;
}

class _FakeImageInfo implements ImageInfoReader {
  @override
  Future<(int width, int height)> read(String path) async => (100, 200);
}

class _FakeGallery implements GalleryImagePicker {
  @override
  Future<String?> pickImage() async => null;
}

class _FakeOcr implements OcrService {
  @override
  Future<OcrResult> recognize(String imagePath) async =>
      const OcrResult(lines: [OcrLine(text: '识别文本', confidence: 0.9)]);
}

class _FakeDraftRepository implements DraftRepository {
  Draft? _draft;

  @override
  Future<Draft?> loadLatest() async => _draft;

  @override
  Future<void> save(Draft draft) async {
    _draft = draft;
  }

  @override
  Future<void> clear() async {
    _draft = null;
  }
}

void main() {
  late Directory workspace;
  late StreamController<SharedPayload> shares;
  late _FakeErrorRepository repository;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_share_');
    shares = StreamController<SharedPayload>.broadcast();
    repository = _FakeErrorRepository();
  });

  tearDown(() async {
    await shares.close();
    await workspace.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shareInboxProvider.overrideWithValue(_FakeShareInbox(shares)),
          errorRecordRepositoryProvider.overrideWithValue(repository),
          nodeRepositoryProvider.overrideWithValue(_FakeNodeRepository()),
          cameraServiceProvider.overrideWithValue(_FakeCamera()),
          galleryImagePickerProvider.overrideWithValue(_FakeGallery()),
          imageCropperProvider.overrideWithValue(_FakeCropper()),
          imageInfoReaderProvider.overrideWithValue(_FakeImageInfo()),
          ocrServiceProvider.overrideWithValue(_FakeOcr()),
          draftRepositoryProvider.overrideWithValue(_FakeDraftRepository()),
          bookSummariesProvider.overrideWith(
            (ref) => Stream.value(const [
              BookSummary(
                id: 'book-1',
                title: '刑法学',
                format: BookFormat.txt,
                parseStatus: BookParseStatus.ready,
              ),
            ]),
          ),
        ],
        child: const CuotiWisdomTreeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('分享文本直接进入表单并预填题干', (tester) async {
    await pumpApp(tester);

    shares.add(const SharedPayload(text: '分享来的题干'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorEntryPage), findsOneWidget);
    final question = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(question.controller!.text, '分享来的题干');
  });

  testWidgets('分享图片进入裁剪与识别流程', (tester) async {
    await tester.runAsync(() async {
      await pumpApp(tester);

      final image = img.Image(width: 100, height: 200);
      img.fill(image, color: img.ColorRgb8(10, 10, 10));
      final path = p.join(workspace.path, 'shared.png');
      await File(path).writeAsBytes(img.encodePng(image));

      shares.add(SharedPayload(imagePath: path));
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.byType(CapturePage), findsOneWidget);
      // 分享的图片跳过相机，直接进入裁剪确认。
      expect(find.text('确认'), findsOneWidget);
    });
  });

  testWidgets('分享内容为空时提示并转手动输入', (tester) async {
    await pumpApp(tester);

    shares.add(const SharedPayload());
    await tester.pumpAndSettle();

    expect(find.text('分享内容为空，已转手动输入'), findsOneWidget);
    expect(find.byType(ErrorEntryPage), findsOneWidget);
  });

  testWidgets('分享文本保存后来源记为 share', (tester) async {
    await pumpApp(tester);

    shares.add(const SharedPayload(text: '分享来的题干'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '我的答案');
    await tester.enterText(fields.at(2), '正确答案');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(repository.drafts, hasLength(1));
    expect(repository.drafts.single.inputMethod, ErrorInputMethod.share);
    expect(repository.drafts.single.question, '分享来的题干');
  });
}
