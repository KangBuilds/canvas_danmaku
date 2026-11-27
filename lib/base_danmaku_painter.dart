import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

abstract base class BaseDanmakuPainter extends CustomPainter {
  final int length;
  final double fontSize;
  final int fontWeight;
  final double strokeWidth;
  final bool running;
  final double _tick;
  final ValueListenable<double>? repaint;

  /// Applied to each danmaku as it is drawn: an `Opacity` over the layers
  /// would draw them offscreen first, every frame.
  final double opacity;

  double get tick => repaint?.value ?? _tick;

  static final Paint _paint = Paint()
    ..filterQuality = FilterQuality.low;

  const BaseDanmakuPainter({
    required this.length,
    required this.fontSize,
    required this.fontWeight,
    required this.strokeWidth,
    required this.running,
    required double tick,
    this.repaint,
    this.opacity = 1.0,
  }) : _tick = tick,
        super(repaint: repaint);

  static void paintImg(
    Canvas canvas,
    DanmakuItem item,
    double dx,
    double dy, [
    double opacity = 1.0,
  ]) {
    final img = item.image!;
    // An image is drawn with the paint's alpha
    final paint = _paint..color = Color.fromRGBO(0, 0, 0, opacity);
    if (img.width == item.width.ceil()) {
      canvas.drawImage(img, Offset(dx, dy), paint);
    } else {
      final src =
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      final dst = Rect.fromLTWH(dx, dy, item.width, item.height);
      canvas.drawImageRect(img, src, dst, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BaseDanmakuPainter oldDelegate) {
    return (running && length != 0) ||
        oldDelegate.length != length ||
        oldDelegate.fontSize != fontSize ||
        oldDelegate.fontWeight != fontWeight ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.opacity != opacity;
  }
}
