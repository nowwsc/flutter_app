import 'dart:io';

import 'package:cuoti_wisdom_tree/core/di/providers.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/draft.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/error_record.dart';
import '../../support/noop_error_repository.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/capture_page.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/error_entry_page.dart';
import 'package:cuoti_wisdom_tree/features/capture/presentation/ocr_review_page.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';
import 'package:cuoti_wisdom_tree/services/capture/camera_service.dart';
import 'package:cuoti_wisdom_tree/services/capture/gallery_image_picker.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_cropper.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_info.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_result.dart';
import 'package:cuoti_wisdom_tree/services/ocr/ocr_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class _FakeCamera implements CameraService {
  _FakeCamera({required this.available, this.photoPath});

  final bool available;
  final String? photoPath;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> initialize() async {}

  @override
  Widget? buildPreview() =>
      const ColoredBox(color: Colors.black, child: SizedBox.expand());

  @override
  Future<String> capture() async => photoPath!;

  @override
  Future<void> dispose() async {}
}

class _FakeGallery implements GalleryImagePicker {
  _FakeGallery(this.path);

  final String? path;

  @override
  Future<String?> pickImage() async => path;
}

class _FakeCropper extends ImageCropper {
  @override
  Future<String> crop(
    String sourcePath, {
    required double left,
    required double top,
    required double width,
    required double height,
  }) async {
    return '$sourcePath-cropped';
  }
}

class _FakeImageInfo implements ImageInfoReader {
  @override
  Future<(int width, int height)> read(String path) async => (100, 200);
}

class _FakeOcr implements OcrService {
  const _FakeOcr(this.result);

  final OcrResult result;

  @override
  Future<OcrResult> recognize(String imagePath) async => result;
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

void main() {
  late Directory workspace;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_capture_page_');
  });

  tearDown(() async {
    await workspace.delete(recursive: true);
  });

  Future<String> writePhoto() async {
    final image = img.Image(width: 100, height: 200);
    img.fill(image, color: img.ColorRgb8(40, 120, 40));
    final path = p.join(workspace.path, 'photo.png');
    await File(path).writeAsBytes(img.encodePng(image));
    return path;
  }

  /// 有界推进帧，避免 CircularProgressIndicator 的无限动画让 pumpAndSettle 挂起。
  /// 每次 pump 都会让出事件循环，使真实文件 I/O 回调得以完成。
  Future<void> pumpFrames(WidgetTester tester, [int times = 10]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openCapture(
    WidgetTester tester, {
    required CameraService camera,
    GalleryImagePicker? gallery,
    _FakeErrorRepository? errorRepository,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraServiceProvider.overrideWithValue(camera),
          galleryImagePickerProvider.overrideWithValue(
            gallery ?? _FakeGallery(null),
          ),
          imageCropperProvider.overrideWithValue(_FakeCropper()),
          imageInfoReaderProvider.overrideWithValue(_FakeImageInfo()),
          ocrServiceProvider.overrideWithValue(
            _FakeOcr(
              const OcrResult(
                lines: [OcrLine(text: '识别出的题干', confidence: 0.95)],
              ),
            ),
          ),
          errorRecordRepositoryProvider.overrideWithValue(
            errorRepository ?? _FakeErrorRepository(),
          ),
          draftRepositoryProvider.overrideWithValue(_FakeDraftRepository()),
          nodeRepositoryProvider.overrideWithValue(_FakeNodeRepository()),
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
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => const CapturePage()),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester);
  }

  testWidgets('拍照→确认后进入识别结果页', (tester) async {
    await tester.runAsync(() async {
      final photo = await writePhoto();
      await openCapture(
        tester,
        camera: _FakeCamera(available: true, photoPath: photo),
      );

      // 预览：快门按钮可见。
      expect(find.byKey(const ValueKey('capture-shutter')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('capture-shutter')));
      await pumpFrames(tester);

      // 已拍：重拍与确认可见，裁剪编辑器渲染。
      expect(find.text('重拍'), findsOneWidget);
      expect(find.text('确认'), findsOneWidget);

      await tester.tap(find.text('确认'));
      for (var i = 0; i < 20 && find.byType(OcrReviewPage).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await pumpFrames(tester, 5);

      // 手册 P06 出口：识别完成进 P07。
      expect(find.byType(OcrReviewPage), findsOneWidget);
      expect(find.text('识别出的题干'), findsOneWidget);
    });
  });

  testWidgets('重拍回到相机预览', (tester) async {
    await tester.runAsync(() async {
      final photo = await writePhoto();
      await openCapture(
        tester,
        camera: _FakeCamera(available: true, photoPath: photo),
      );

      await tester.tap(find.byKey(const ValueKey('capture-shutter')));
      await pumpFrames(tester);
      expect(find.text('重拍'), findsOneWidget);

      await tester.tap(find.text('重拍'));
      await pumpFrames(tester);

      expect(find.byKey(const ValueKey('capture-shutter')), findsOneWidget);
      expect(find.text('确认'), findsNothing);
    });
  });

  testWidgets('无相机时从相册选择进入裁剪', (tester) async {
    await tester.runAsync(() async {
      final photo = await writePhoto();
      await openCapture(
        tester,
        camera: _FakeCamera(available: false),
        gallery: _FakeGallery(photo),
      );

      expect(find.text('此设备没有可用相机'), findsOneWidget);

      await tester.tap(find.text('从相册选择'));
      await pumpFrames(tester);

      expect(find.text('确认'), findsOneWidget);
      expect(find.text('重拍'), findsOneWidget);
    });
  });

  testWidgets('无相机时手动输入进入表单并保存为手动来源', (tester) async {
    await tester.runAsync(() async {
      final repository = _FakeErrorRepository();
      await openCapture(
        tester,
        camera: _FakeCamera(available: false),
        errorRepository: repository,
      );

      await tester.tap(find.text('手动输入'));
      await pumpFrames(tester);
      expect(find.byType(ErrorEntryPage), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '手打题干');
      await tester.enterText(fields.at(1), '我的答案');
      await tester.enterText(fields.at(2), '正确答案');
      await tester.tap(find.text('保存'));
      await pumpFrames(tester);

      expect(repository.drafts, hasLength(1));
      expect(repository.drafts.single.inputMethod, ErrorInputMethod.manual);
      expect(repository.drafts.single.question, '手打题干');
    });
  });
}
