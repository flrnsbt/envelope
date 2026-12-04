import 'dart:math' as math;

import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/painter_helpers.dart';
import 'package:flutter/widgets.dart';

class EnvelopeTopFlapPainter {
  final EnvelopeUiSettings settings;

  const EnvelopeTopFlapPainter(this.settings);

  /// Isosceles triangle with equal sides from (0, 0) and (width, 0)
  /// meeting at the centered apex (width / 2, height).
  Path _isoscelesFlapPath(Size size) {
    final halfWidth = size.width / 2;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(halfWidth, size.height)
      ..close();
  }

  void paint(Canvas canvas, Size size, double progress) {
    if (size.isEmpty) return;

    final t = Curves.easeInOutCubic.transform(progress.clamp(0.0, 1.0));
    final halfWidth = size.width / 2;
    final apex = Offset(halfWidth, size.height);
    final flapPath = _isoscelesFlapPath(size);

    // Pivot symmetrically around top-center (halfWidth, 0), unfolding to
    // ~165 deg so the open flap mirrors the full V-cutout below it.
    final angle = -t * (math.pi * 0.92);
    final transform = createHingeTransform(halfWidth, 0.0, angle);

    canvas.save();
    canvas.transform(transform.storage);

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Shadow beneath the opening flap (fades out once unfolded flat)
    if (t > 0 && t < 0.95) {
      final shadowAlpha = (0.28 * math.sin(t * math.pi)).clamp(0.0, 0.28);
      final shadowPaint = Paint()
        ..color = (settings.envelopeShadowColor ?? const Color(0x33000000))
            .withValues(alpha: shadowAlpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6.0 + 4.0 * t);

      canvas.save();
      canvas.translate(0.0, 3.0 * t);
      canvas.drawPath(flapPath, shadowPaint);
      canvas.restore();
    }

    // Flap fill matching stationery tone
    canvas.drawPath(
      flapPath,
      createStationeryPaint(rect, settings.color, settings.secondaryColor),
    );

    // Subtle directional shading as the flap reveals its inner side
    if (t > 0) {
      final tiltShade = Paint()
        ..color = settings.borderColor.withValues(alpha: 0.14 * t);
      canvas.drawPath(flapPath, tiltShade);
    }

    // Equal left and right edges of the isosceles triangle
    final edgeStrokePaint = Paint()
      ..color = settings.borderColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    final leftEdge = Path()
      ..moveTo(0, 0)
      ..lineTo(apex.dx, apex.dy);
    final rightEdge = Path()
      ..moveTo(size.width, 0)
      ..lineTo(apex.dx, apex.dy);

    canvas.drawPath(leftEdge, edgeStrokePaint);
    canvas.drawPath(rightEdge, edgeStrokePaint);

    // Subtle hinge crease along the top base when open
    if (t > 0.2) {
      canvas.drawLine(
        Offset.zero,
        Offset(size.width, 0),
        Paint()
          ..color = settings.borderColor.withValues(alpha: 0.45 * t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Highlight along both angled edges
    final highlightPaint = Paint()
      ..color = settings.color.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.save();
    canvas.translate(0.0, 1.1);
    canvas.drawPath(leftEdge, highlightPaint);
    canvas.drawPath(rightEdge, highlightPaint);
    canvas.restore();

    canvas.restore();
  }
}
