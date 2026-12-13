import 'package:material_ui/material_ui.dart';

/// 拍照能力抽象。表现层经领域 CaptureSession 间接使用，不直接接触相机插件。
abstract interface class CameraService {
  /// 是否有可用系统相机（桌面端通常为 false）。
  Future<bool> isAvailable();

  /// 初始化相机并准备预览，失败时抛异常由领域层降级。
  Future<void> initialize();

  /// 相机预览组件；未初始化或不可用时返回 null。
  Widget? buildPreview();

  /// 拍一张照片，返回图片文件路径。
  Future<String> capture();

  Future<void> dispose();
}
