import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'camera_service.dart';

/// 基于 camera 插件的拍照实现，仅移动端启用；桌面端无相机时降级。
class PluginCameraService implements CameraService {
  CameraController? _controller;

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return false;
    }
    try {
      final cameras = await availableCameras();
      return cameras.isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> initialize() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw CameraException('no-camera', '没有可用相机');
    }
    final controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    _controller = controller;
  }

  @override
  Widget? buildPreview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return null;
    }
    return CameraPreview(controller);
  }

  @override
  Future<String> capture() async {
    final controller = _controller;
    if (controller == null) {
      throw CameraException('not-initialized', '相机尚未初始化');
    }
    final file = await controller.takePicture();
    return file.path;
  }

  @override
  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
