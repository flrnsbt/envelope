import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract class WaxSealPainter {
  const WaxSealPainter();

  void paint(Canvas canvas, Size size, double progress);

  bool shouldRepaint(covariant WaxSealPainter oldDelegate);
}

class DefaultWaxSealPainter extends WaxSealPainter {
  final Color baseColor;
  final Color highlightColor;
  final Color shadowColor;
  final int lobes;
  final int seed;

  const DefaultWaxSealPainter({
    this.baseColor = const Color(0xFF9E1B1B),
    this.highlightColor = const Color(0xFFD64545),
    this.shadowColor = const Color(0xFF520808),
    this.lobes = 16,
    this.seed = 42,
  });

  @override
  void paint(Canvas canvas, Size size, double progress) {
    if (size.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;
    final rand = math.Random(seed);

    // Ease out/in phases for cracking, lifting, and fading
    final p = Curves.easeInOut.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    final liftY = -maxRadius * 0.28 * p;
    final scale = 1.0 + (0.14 * p);

    canvas.save();
    canvas.translate(center.dx, center.dy + liftY);
    canvas.scale(scale, scale);
    canvas.translate(-center.dx, -center.dy);

    final blobPath = _createWaxBlobPath(center, maxRadius * 0.94, lobes, rand);

    // 1. Drop shadow (fades faster as seal lifts)
    canvas.save();
    canvas.translate(maxRadius * 0.04, maxRadius * (0.07 + 0.12 * p));
    final dropShadowPaint = Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.33 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, maxRadius * 0.08);
    canvas.drawPath(blobPath, dropShadowPaint);
    canvas.restore();

    // 2. Base wax body with top-left directional lighting
    final waxBodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 1.15,
        colors: [
          highlightColor.withValues(alpha: opacity),
          baseColor.withValues(alpha: opacity),
          shadowColor.withValues(alpha: opacity),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawPath(blobPath, waxBodyPaint);

    // 3. Specular rim highlight along the outer melted lip
    final rimHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = maxRadius * 0.045
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          highlightColor.withValues(alpha: 0.75 * opacity),
          baseColor.withValues(alpha: 0.0),
          shadowColor.withValues(alpha: 0.65 * opacity),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawPath(blobPath, rimHighlightPaint);

    // 4. Recessed inner stamp basin
    final stampRadius = maxRadius * 0.66;
    final basinPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.3, 0.3),
        radius: 1.0,
        colors: [
          highlightColor.withValues(alpha: 0.45 * opacity),
          baseColor.withValues(alpha: opacity),
          shadowColor.withValues(alpha: 0.85 * opacity),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: stampRadius));
    canvas.drawCircle(center, stampRadius, basinPaint);

    // 5. Embossed inner ring border
    final ringStroke = maxRadius * 0.045;
    canvas.drawCircle(
      center.translate(ringStroke * 0.35, ringStroke * 0.35),
      stampRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke
        ..color = shadowColor.withValues(alpha: 0.7 * opacity),
    );
    canvas.drawCircle(
      center.translate(-ringStroke * 0.25, -ringStroke * 0.25),
      stampRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke * 0.85
        ..color = highlightColor.withValues(alpha: 0.65 * opacity),
    );

    // 6. Central embossed emblem
    _drawEmbossedEmblem(canvas, center, stampRadius * 0.58, opacity);

    // 7. Stress crack lines appearing as progress advances (0.25 -> 1.0)
    if (p > 0.25) {
      final crackProgress = ((p - 0.25) / 0.75).clamp(0.0, 1.0);
      _drawStressCracks(
        canvas,
        center,
        maxRadius * 0.92,
        crackProgress,
        opacity,
      );
    }

    canvas.restore();
  }

  void _drawStressCracks(
    Canvas canvas,
    Offset center,
    double radius,
    double t,
    double opacity,
  ) {
    final crackPaint = Paint()
      ..color = shadowColor.withValues(alpha: 0.85 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.024
      ..strokeCap = StrokeCap.round;

    final angles = [-0.65, 1.15, 2.75];
    for (final angle in angles) {
      final start = Offset(
        center.dx + math.cos(angle) * radius * 0.15,
        center.dy + math.sin(angle) * radius * 0.15,
      );
      final mid = Offset(
        center.dx + math.cos(angle + 0.12) * radius * 0.52 * t,
        center.dy + math.sin(angle + 0.12) * radius * 0.52 * t,
      );
      final end = Offset(
        center.dx + math.cos(angle - 0.08) * radius * 0.92 * t,
        center.dy + math.sin(angle - 0.08) * radius * 0.92 * t,
      );

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
      canvas.drawPath(path, crackPaint);
    }
  }

  Path _createWaxBlobPath(
    Offset center,
    double radius,
    int lobeCount,
    math.Random rand,
  ) {
    final path = Path();
    const totalSteps = 180;

    final phase1 = rand.nextDouble() * math.pi * 2;
    final phase2 = rand.nextDouble() * math.pi * 2;

    for (int i = 0; i <= totalSteps; i++) {
      final theta = (i / totalSteps) * math.pi * 2;

      final wobble =
          math.sin(theta * lobeCount + phase1) * (radius * 0.032) +
          math.cos(theta * 3 + phase2) * (radius * 0.038) +
          math.sin(theta * 5) * (radius * 0.018);

      final r = radius + wobble;
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  void _drawEmbossedEmblem(
    Canvas canvas,
    Offset center,
    double r,
    double opacity,
  ) {
    final emblemPath = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(
        center.dx + r * 0.28,
        center.dy - r * 0.28,
        center.dx + r,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + r * 0.28,
        center.dy + r * 0.28,
        center.dx,
        center.dy + r,
      )
      ..quadraticBezierTo(
        center.dx - r * 0.28,
        center.dy + r * 0.28,
        center.dx - r,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - r * 0.28,
        center.dy - r * 0.28,
        center.dx,
        center.dy - r,
      )
      ..close();

    final offset = r * 0.06;

    canvas.save();
    canvas.translate(offset, offset);
    canvas.drawPath(
      emblemPath,
      Paint()..color = shadowColor.withValues(alpha: 0.75 * opacity),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(-offset * 0.7, -offset * 0.7);
    canvas.drawPath(
      emblemPath,
      Paint()..color = highlightColor.withValues(alpha: 0.75 * opacity),
    );
    canvas.restore();

    canvas.drawPath(
      emblemPath,
      Paint()..color = baseColor.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(covariant DefaultWaxSealPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.lobes != lobes ||
        oldDelegate.seed != seed;
  }
}
