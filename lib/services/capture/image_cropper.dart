import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

class ImageCropException implements Exception {
  ImageCropException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 使用纯 Dart 的 image 包按相对比例裁剪图片，跨端可用。
class ImageCropper {
  /// [left]/[top]/[width]/[height] 均为相对图片宽高的 0..1 比例。
  /// 若裁剪区域即整图，直接返回原路径，避免重编码。
  Future<String> crop(
    String sourcePath, {
    required double left,
    required double top,
    required double width,
    required double height,
  }) async {
    final bytes = await File(sourcePath).readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw ImageCropException('无法解析图片');
    }

    final w = image.width;
    final h = image.height;
    final x = (left * w).round().clamp(0, w - 1);
    final y = (top * h).round().clamp(0, h - 1);
    final cropWidth = (width * w).round().clamp(1, w - x);
    final cropHeight = (height * h).round().clamp(1, h - y);

    if (x == 0 && y == 0 && cropWidth == w && cropHeight == h) {
      return sourcePath;
    }

    final cropped = img.copyCrop(
      image,
      x: x,
      y: y,
      width: cropWidth,
      height: cropHeight,
    );
    final directory = p.dirname(sourcePath);
    final name = p.basenameWithoutExtension(sourcePath);
    final outPath = p.join(directory, '${name}_crop.jpg');
    await File(outPath).writeAsBytes(img.encodeJpg(cropped));
    return outPath;
  }
}
