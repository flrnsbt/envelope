import 'package:envelope/src/ui/painters/envelope/wax_seal_painter.dart';
import 'package:flutter/widgets.dart';

/// Creates a vertical linear-gradient [Paint] for stationery paper surfaces.
Paint createStationeryPaint(Rect rect, Color topColor, Color bottomColor) {
  return Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [topColor, bottomColor],
    ).createShader(rect);
}

/// Creates a perspective-projected X-axis rotation [Matrix4] around
/// `(pivotX, pivotY)`.
Matrix4 createHingeTransform(double pivotX, double pivotY, double angle) {
  return Matrix4.identity()
    ..translateByDouble(pivotX, pivotY, 0.0, 1.0)
    ..setEntry(3, 2, 0.0015)
    ..rotateX(angle)
    ..translateByDouble(-pivotX, -pivotY, 0.0, 1.0);
}

/// Safely compares two [WaxSealPainter] instances across potential subclasses.
bool waxSealPainterChanged(
  WaxSealPainter oldPainter,
  WaxSealPainter newPainter,
) {
  return oldPainter.runtimeType != newPainter.runtimeType ||
      newPainter.shouldRepaint(oldPainter);
}
