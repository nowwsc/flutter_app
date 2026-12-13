/// 从系统分享进入应用的内容：文本或图片，二者择一。
class SharedPayload {
  const SharedPayload({this.text, this.imagePath});

  final String? text;
  final String? imagePath;

  /// 没有可用内容时，调用方应提示并转手动输入。
  bool get isEmpty => normalized().text == null && normalized().imagePath == null;

  SharedPayload normalized() {
    return SharedPayload(text: _clean(text), imagePath: _clean(imagePath));
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
