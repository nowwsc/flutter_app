import 'dart:io';

import 'package:cuoti_wisdom_tree/services/capture/image_cropper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  late Directory workspace;

  setUp(() async {
    workspace = await Directory.systemTemp.createTemp('cuoti_crop_');
  });

  tearDown(() async {
    await workspace.delete(recursive: true);
  });

  Future<String> writeImage(int width, int height) async {
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(200, 30, 30));
    final path = p.join(workspace.path, 'photo.png');
    await File(path).writeAsBytes(img.encodePng(image));
    return path;
  }

  test('整图裁剪直接返回原路径', () async {
    final path = await writeImage(100, 200);
    final result = await ImageCropper().crop(
      path,
      left: 0,
      top: 0,
      width: 1,
      height: 1,
    );
    expect(result, path);
  });

  test('按比例裁剪出正确的像素尺寸', () async {
    final path = await writeImage(200, 100);
    final result = await ImageCropper().crop(
      path,
      left: 0.25,
      top: 0.1,
      width: 0.5,
      height: 0.5,
    );
    expect(result, isNot(path));
    final cropped = img.decodeImage(await File(result).readAsBytes());
    // 200*0.5=100 宽，100*0.5=50 高。
    expect(cropped!.width, 100);
    expect(cropped.height, 50);
  });

  test('无法解析的图片抛出异常', () async {
    final path = p.join(workspace.path, 'broken.png');
    await File(path).writeAsBytes([0, 1, 2, 3]);
    expect(
      () => ImageCropper().crop(path, left: 0, top: 0, width: 0.5, height: 0.5),
      throwsA(isA<ImageCropException>()),
    );
  });
}
