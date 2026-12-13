import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../services/capture/camera_service.dart';
import '../../../services/capture/image_cropper.dart';
import '../../../services/capture/image_info.dart';
import 'crop_rect.dart';

enum CaptureStatus {
  initializing,
  preview,
  capturing,
  captured,
  cropping,
  confirmed,
  unavailable,
  failure,
}

/// 拍照录入的领域状态机：初始化 → 预览 → 已拍 → 裁剪确认。
/// 表现层只读写本对象，不直接接触相机或图片插件。
class CaptureSession extends ChangeNotifier {
  CaptureSession({
    required this.camera,
    required this.cropper,
    required this.imageInfo,
  });

  final CameraService camera;
  final ImageCropper cropper;
  final ImageInfoReader imageInfo;

  CaptureStatus _status = CaptureStatus.initializing;
  CaptureStatus get status => _status;

  String? _imagePath;
  String? get imagePath => _imagePath;

  String? _confirmedPath;
  String? get confirmedPath => _confirmedPath;

  CropRect _crop = CropRect.full;
  CropRect get crop => _crop;

  /// 已拍图片宽高比（宽/高），用于把裁剪框精确映射到图片像素。
  double? _imageAspectRatio;
  double? get imageAspectRatio => _imageAspectRatio;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _status = CaptureStatus.initializing;
    notifyListeners();
    try {
      if (await camera.isAvailable()) {
        await camera.initialize();
        _status = CaptureStatus.preview;
      } else {
        _status = CaptureStatus.unavailable;
      }
    } on Object {
      _status = CaptureStatus.unavailable;
    }
    notifyListeners();
  }

  Widget? buildPreview() => camera.buildPreview();

  Future<void> capture() async {
    if (_status != CaptureStatus.preview) {
      return;
    }
    _status = CaptureStatus.capturing;
    notifyListeners();
    try {
      final path = await camera.capture();
      await _enterCaptured(path);
    } on Object {
      _errorMessage = '拍照失败，请重试';
      _status = CaptureStatus.failure;
      notifyListeners();
    }
  }

  /// 无相机时，从相册选择的图片直接进入裁剪。
  Future<void> usePickedImage(String path) async {
    await _enterCaptured(path);
  }

  Future<void> _enterCaptured(String path) async {
    _imagePath = path;
    _confirmedPath = null;
    _crop = CropRect.full;
    _imageAspectRatio = null;
    _status = CaptureStatus.captured;
    notifyListeners();
    try {
      final (width, height) = await imageInfo.read(path);
      if (_imagePath == path && height > 0) {
        _imageAspectRatio = width / height;
        notifyListeners();
      }
    } on Object {
      // 尺寸读取失败不阻塞裁剪，按自由比例展示。
    }
  }

  void retake() {
    _imagePath = null;
    _confirmedPath = null;
    _crop = CropRect.full;
    _imageAspectRatio = null;
    _status = CaptureStatus.preview;
    notifyListeners();
  }

  /// 从识别页返回后回到已拍状态，保留图片与裁剪框以便继续调整。
  void reopenCaptured() {
    if (_imagePath == null) {
      return;
    }
    _confirmedPath = null;
    _status = CaptureStatus.captured;
    notifyListeners();
  }

  void updateCrop(CropRect rect) {
    _crop = rect.normalized();
    notifyListeners();
  }

  /// 按当前裁剪框裁剪图片，返回裁剪后的文件路径。
  Future<String> confirm() async {
    final path = _imagePath;
    if (path == null) {
      throw StateError('尚未拍照');
    }
    _status = CaptureStatus.cropping;
    notifyListeners();
    try {
      final cropped = await cropper.crop(
        path,
        left: _crop.left,
        top: _crop.top,
        width: _crop.width,
        height: _crop.height,
      );
      _confirmedPath = cropped;
      _status = CaptureStatus.confirmed;
      notifyListeners();
      return cropped;
    } on Object {
      _errorMessage = '裁剪失败，请重试';
      _status = CaptureStatus.captured;
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    unawaited(camera.dispose());
    super.dispose();
  }
}
