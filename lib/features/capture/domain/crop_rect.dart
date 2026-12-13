/// 裁剪区域，四个值均为相对图片宽高的 0..1 比例。
class CropRect {
  const CropRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  /// 默认裁剪框：对准整张图片。
  static const full = CropRect(left: 0, top: 0, width: 1, height: 1);

  /// 最小边长比例，避免裁剪框被拖到不可见。
  static const minSide = 0.1;

  final double left;
  final double top;
  final double width;
  final double height;

  bool get isFull => left == 0 && top == 0 && width == 1 && height == 1;

  CropRect copyWith({
    double? left,
    double? top,
    double? width,
    double? height,
  }) {
    return CropRect(
      left: left ?? this.left,
      top: top ?? this.top,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  /// 归一化到合法范围：边长不小于 [minSide]，且不超出图片边界。
  CropRect normalized() {
    final w = width.clamp(minSide, 1.0);
    final h = height.clamp(minSide, 1.0);
    final l = left.clamp(0.0, 1.0 - w);
    final t = top.clamp(0.0, 1.0 - h);
    return CropRect(left: l, top: t, width: w, height: h);
  }

  /// 平移（增量为相对比例）。
  CropRect translate(double dx, double dy) {
    return copyWith(left: left + dx, top: top + dy).normalized();
  }

  @override
  bool operator ==(Object other) {
    return other is CropRect &&
        other.left == left &&
        other.top == top &&
        other.width == width &&
        other.height == height;
  }

  @override
  int get hashCode => Object.hash(left, top, width, height);
}
