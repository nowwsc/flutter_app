import 'package:file_picker/file_picker.dart';

/// 从相册/文件系统选择图片，作为无相机设备的录入降级路径。
abstract interface class GalleryImagePicker {
  Future<String?> pickImage();
}

class FilePickerGalleryImagePicker implements GalleryImagePicker {
  @override
  Future<String?> pickImage() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) {
      return null;
    }
    return files.first.path;
  }
}
