import 'dart:io';

import 'package:image/image.dart' as img;

/// 读取图片像素尺寸的能力，供裁剪坐标与显示区域精确映射。
abstract interface class ImageInfoReader {
  Future<(int width, int height)> read(String path);
}

class PackageImageInfoReader implements ImageInfoReader {
  @override
  Future<(int width, int height)> read(String path) async {
    final bytes = await File(path).readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw StateError('无法解析图片尺寸');
    }
    return (image.width, image.height);
  }
}
