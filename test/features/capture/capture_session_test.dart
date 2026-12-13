import 'package:cuoti_wisdom_tree/features/capture/domain/capture_session.dart';
import 'package:cuoti_wisdom_tree/features/capture/domain/crop_rect.dart';
import 'package:cuoti_wisdom_tree/services/capture/camera_service.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_cropper.dart';
import 'package:cuoti_wisdom_tree/services/capture/image_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeCamera implements CameraService {
  _FakeCamera({this.available = true, this.failCapture = false});

  final bool available;
  final bool failCapture;
  bool initialized = false;
  bool disposed = false;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Widget? buildPreview() => null;

  @override
  Future<String> capture() async {
    if (failCapture) {
      throw StateError('camera failure');
    }
    return '/tmp/photo.jpg';
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class _FakeCropper extends ImageCropper {
  String? lastSource;
  double? lastLeft;

  @override
  Future<String> crop(
    String sourcePath, {
    required double left,
    required double top,
    required double width,
    required double height,
  }) async {
    lastSource = sourcePath;
    lastLeft = left;
    return '/tmp/photo_crop.jpg';
  }
}

class _FakeImageInfo implements ImageInfoReader {
  @override
  Future<(int width, int height)> read(String path) async => (100, 200);
}

void main() {
  group('CropRect', () {
    test('normalized 收敛越界与负值', () {
      const rect = CropRect(left: -0.2, top: 0.9, width: 2, height: 0.5);
      final n = rect.normalized();
      expect(n.left, 0);
      expect(n.width, 1);
      expect(n.top + n.height, lessThanOrEqualTo(1.0));
    });

    test('normalized 保证最小边长', () {
      const rect = CropRect(left: 0, top: 0, width: 0.01, height: 0.01);
      final n = rect.normalized();
      expect(n.width, CropRect.minSide);
      expect(n.height, CropRect.minSide);
    });

    test('translate 平移且不超出边界', () {
      const rect = CropRect(left: 0.5, top: 0.5, width: 0.5, height: 0.5);
      final moved = rect.translate(0.4, -1);
      expect(moved.left + moved.width, lessThanOrEqualTo(1.0));
      expect(moved.top, 0);
    });
  });

  group('CaptureSession', () {
    test('有相机时初始化进入预览', () async {
      final camera = _FakeCamera();
      final session = CaptureSession(
        camera: camera,
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      expect(camera.initialized, isTrue);
      expect(session.status, CaptureStatus.preview);
    });

    test('无相机时进入不可用并降级', () async {
      final session = CaptureSession(
        camera: _FakeCamera(available: false),
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      expect(session.status, CaptureStatus.unavailable);
    });

    test('拍照后进入已拍并读取宽高比', () async {
      final session = CaptureSession(
        camera: _FakeCamera(),
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      await session.capture();
      expect(session.status, CaptureStatus.captured);
      expect(session.imagePath, '/tmp/photo.jpg');
      expect(session.imageAspectRatio, 0.5);
      expect(session.crop, CropRect.full);
    });

    test('重拍回到预览并清空图片', () async {
      final session = CaptureSession(
        camera: _FakeCamera(),
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      await session.capture();
      session.retake();
      expect(session.status, CaptureStatus.preview);
      expect(session.imagePath, isNull);
    });

    test('确认按当前裁剪框返回裁剪结果', () async {
      final cropper = _FakeCropper();
      final session = CaptureSession(
        camera: _FakeCamera(),
        cropper: cropper,
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      await session.capture();
      session.updateCrop(
        const CropRect(left: 0.1, top: 0.1, width: 0.5, height: 0.5),
      );

      final result = await session.confirm();
      expect(result, '/tmp/photo_crop.jpg');
      expect(session.status, CaptureStatus.confirmed);
      expect(session.confirmedPath, '/tmp/photo_crop.jpg');
      expect(cropper.lastSource, '/tmp/photo.jpg');
      expect(cropper.lastLeft, 0.1);
    });

    test('拍照失败进入失败状态', () async {
      final session = CaptureSession(
        camera: _FakeCamera(failCapture: true),
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      await session.initialize();
      await session.capture();
      expect(session.status, CaptureStatus.failure);
      expect(session.errorMessage, isNotNull);
    });

    test('dispose 释放相机', () async {
      final camera = _FakeCamera();
      final session = CaptureSession(
        camera: camera,
        cropper: _FakeCropper(),
        imageInfo: _FakeImageInfo(),
      );
      session.dispose();
      expect(camera.disposed, isTrue);
    });
  });
}
