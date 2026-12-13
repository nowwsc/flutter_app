import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/crop_rect.dart';

/// 叠加在图片上的可交互裁剪框：整体拖动移动、四角拖动调整大小。
/// 裁剪坐标为相对比例，外部需用 AspectRatio 让显示区域与图片像素等比。
class CropEditor extends StatelessWidget {
  const CropEditor({
    required this.imagePath,
    required this.crop,
    required this.onChanged,
    super.key,
  });

  final String imagePath;
  final CropRect crop;
  final ValueChanged<CropRect> onChanged;

  static const _handleSize = 28.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final rect = Rect.fromLTWH(
          crop.left * w,
          crop.top * h,
          crop.width * w,
          crop.height * h,
        );

        return Stack(
          children: [
            Positioned.fill(
              child: Image.file(File(imagePath), fit: BoxFit.fill),
            ),
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _DimPainter(rect))),
            ),
            // 裁剪框主体：拖动移动。
            Positioned.fromRect(
              rect: rect,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (details) => onChanged(
                  crop.translate(details.delta.dx / w, details.delta.dy / h),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),
            _corner(rect, w, h, _Corner.topLeft),
            _corner(rect, w, h, _Corner.topRight),
            _corner(rect, w, h, _Corner.bottomLeft),
            _corner(rect, w, h, _Corner.bottomRight),
          ],
        );
      },
    );
  }

  Widget _corner(Rect rect, double w, double h, _Corner corner) {
    final center = switch (corner) {
      _Corner.topLeft => rect.topLeft,
      _Corner.topRight => rect.topRight,
      _Corner.bottomLeft => rect.bottomLeft,
      _Corner.bottomRight => rect.bottomRight,
    };
    return Positioned(
      left: center.dx - _handleSize / 2,
      top: center.dy - _handleSize / 2,
      width: _handleSize,
      height: _handleSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) => _resize(corner, details.delta, w, h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black26),
          ),
        ),
      ),
    );
  }

  void _resize(_Corner corner, Offset delta, double w, double h) {
    final dx = delta.dx / w;
    final dy = delta.dy / h;
    final next = switch (corner) {
      _Corner.topLeft => crop.copyWith(
        left: crop.left + dx,
        top: crop.top + dy,
        width: crop.width - dx,
        height: crop.height - dy,
      ),
      _Corner.topRight => crop.copyWith(
        top: crop.top + dy,
        width: crop.width + dx,
        height: crop.height - dy,
      ),
      _Corner.bottomLeft => crop.copyWith(
        left: crop.left + dx,
        width: crop.width - dx,
        height: crop.height + dy,
      ),
      _Corner.bottomRight => crop.copyWith(
        width: crop.width + dx,
        height: crop.height + dy,
      ),
    };
    onChanged(next.normalized());
  }
}

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _DimPainter extends CustomPainter {
  _DimPainter(this.hole);

  final Rect hole;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(hole);
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.5));
  }

  @override
  bool shouldRepaint(_DimPainter oldDelegate) => oldDelegate.hole != hole;
}
