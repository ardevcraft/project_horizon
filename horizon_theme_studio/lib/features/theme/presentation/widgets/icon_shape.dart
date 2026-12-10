import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../domain/entities/style_config.dart';

/// Outline of each launcher icon shape inside [size]. `system` returns
/// `null`: the app's own shape is kept.
Path? iconShapePath(IconShape shape, Size size) {
  final rect = Offset.zero & size;
  final w = size.width;
  switch (shape) {
    case IconShape.system:
      return null;
    case IconShape.circle:
      return Path()..addOval(rect);
    case IconShape.roundedSquare:
      return Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(w * 0.22)));
    case IconShape.teardrop:
      final r = Radius.circular(w / 2);
      return Path()
        ..addRRect(RRect.fromRectAndCorners(
          rect,
          topLeft: r,
          topRight: r,
          bottomLeft: r,
          bottomRight: Radius.circular(w * 0.12),
        ));
    case IconShape.squircle:
      return _superellipse(size, 4);
  }
}

Path _superellipse(Size size, double n) {
  final a = size.width / 2;
  final b = size.height / 2;
  final path = Path();
  const steps = 96;
  for (var i = 0; i <= steps; i++) {
    final t = 2 * math.pi * i / steps;
    final c = math.cos(t);
    final s = math.sin(t);
    final x = a + a * c.sign * math.pow(c.abs(), 2 / n).toDouble();
    final y = b + b * s.sign * math.pow(s.abs(), 2 / n).toDouble();
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path..close();
}

/// Clips [child] to an icon shape; `null` or `system` leaves it unclipped.
class IconShapeClip extends StatelessWidget {
  const IconShapeClip({super.key, required this.shape, required this.child});

  final IconShape? shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = shape;
    if (s == null || s == IconShape.system) return child;
    return ClipPath(clipper: _ShapeClipper(s), child: child);
  }
}

class _ShapeClipper extends CustomClipper<Path> {
  const _ShapeClipper(this.shape);
  final IconShape shape;

  @override
  Path getClip(Size size) => iconShapePath(shape, size) ?? (Path()..addRect(Offset.zero & size));

  @override
  bool shouldReclip(_ShapeClipper oldClipper) => oldClipper.shape != shape;
}
