import 'dart:math';

import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_top_flap_painter.dart';
import 'package:envelope/src/ui/painters/envelope/wax_seal_painter.dart';
import 'package:envelope/src/ui/painters/painter_helpers.dart';
import 'package:flutter/widgets.dart';

/// Back panel of the envelope: drop shadow and stationery paper.
///
/// Everything behind the letter — pair with [EnvelopeFrontPainter] and
/// place the letter between them to simulate a letter inside the pocket.
class EnvelopeBackPainter extends CustomPainter {
  final EnvelopeUiSettings settings;

  const EnvelopeBackPainter(this.settings);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(settings.cornerRadius),
    );

    // 1. Soft drop shadow beneath the envelope
    final shadowColor = settings.envelopeShadowColor;
    if (shadowColor != null && shadowColor.a > 0) {
      final shadowRRect = rrect
          .inflate(settings.envelopeShadowSpread)
          .shift(settings.envelopeShadowOffset);
      final shadowPaint = Paint()
        ..color = shadowColor
        ..style = PaintingStyle.fill;

      if (settings.envelopeShadowBlur > 0) {
        shadowPaint.maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          settings.envelopeShadowBlur,
        );
      }
      canvas.drawRRect(shadowRRect, shadowPaint);
    }

    // 2. Stationery paper body (interior back wall, slightly recessed
    //    at the top so the open pocket reads clearly when the flap opens)
    final interiorTop = Color.lerp(
      settings.secondaryColor,
      settings.borderColor,
      0.28,
    )!;
    canvas.drawRRect(
      rrect,
      createStationeryPaint(rect, interiorTop, settings.secondaryColor),
    );

    // 3. Outer border along the back panel (visible along the top edge
    //    when the front pocket opens)
    if (settings.borderWidth > 0 && settings.borderColor.a > 0) {
      final inset = settings.borderWidth / 2;
      final innerRect = rect.deflate(inset);
      final innerRadius = max(0.0, settings.cornerRadius - inset);
      canvas.drawRRect(
        RRect.fromRectAndRadius(innerRect, Radius.circular(innerRadius)),
        Paint()
          ..color = settings.borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = settings.borderWidth,
      );
    }
  }

  @override
  bool shouldRepaint(covariant EnvelopeBackPainter oldDelegate) {
    return oldDelegate.settings != settings;
  }
}

/// Front panel of the envelope: pocket shading, seams, inner frame,
/// outer border and the wax stain — everything on the surface facing
/// the viewer. Drawn over the letter so it looks inside the pocket.
class EnvelopeFrontPainter extends CustomPainter {
  final EnvelopeUiSettings settings;
  final double waxSealSize;
  final double waxSealProgress;
  final String? text;
  final InlineSpan? richText;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final Offset? textOffset;
  final double textSealSpacing;
  final int? textMaxLines;
  final TextOverflow? textOverflow;
  final double? textMaxWidth;

  static const double defaultTextSealSpacing = 20.0;

  static const _defaultTextStyle = TextStyle(
    fontSize: 20,
    height: 1.3,
    color: Color(0xFF3B3128),
  );

  const EnvelopeFrontPainter(
    this.settings,
    this.waxSealSize, {
    this.waxSealProgress = 0.0,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.textOffset,
    this.textSealSpacing = defaultTextSealSpacing,
    this.textMaxLines,
    this.textOverflow,
    this.textMaxWidth,
  }) : assert(waxSealProgress >= 0 && waxSealProgress <= 1),
       assert(richText == null || text == null);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(settings.cornerRadius),
    );

    // 1. Front panel: the whole envelope face EXCEPT the top triangle
    //    (the flap's footprint), clipped to the rounded envelope silhouette.
    final rawFrontPath = Path()
      ..moveTo(0, 0)
      ..lineTo(center.dx, center.dy)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final frontPath = Path.combine(
      PathOperation.intersect,
      rawFrontPath,
      Path()..addRRect(rrect),
    );

    // Subtle pocket-depth shadow cast onto the interior back wall behind
    // the V-cutout edges so the missing triangle reads clearly when open.
    final cutoutShadowPaint = Paint()
      ..color = (settings.envelopeShadowColor ?? const Color(0x33000000))
          .withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    final upperVPath = Path()
      ..moveTo(0, 0)
      ..lineTo(center.dx, center.dy)
      ..lineTo(size.width, 0);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.translate(0, -1.5);
    canvas.drawPath(upperVPath, cutoutShadowPaint);
    canvas.restore();

    canvas.drawPath(
      frontPath,
      createStationeryPaint(rect, settings.color, settings.secondaryColor),
    );

    // 2. Lower pocket plane meeting at center
    final pocketPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(center.dx, center.dy)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.save();
    canvas.clipPath(frontPath);
    canvas.drawPath(
      pocketPath,
      Paint()..color = settings.secondaryColor.withValues(alpha: 0.55),
    );

    // 3. Lower flap seams + upper V-cutout borders converging on center
    final seamShadowPaint = Paint()
      ..color = settings.borderColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    final seamHighlightPaint = Paint()
      ..color = settings.color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final lowerSeams = [
      (Offset(0, size.height), center),
      (Offset(size.width, size.height), center),
    ];

    for (final (start, end) in lowerSeams) {
      canvas.drawLine(start, end, seamShadowPaint);
      canvas.save();
      canvas.translate(0, 1.1);
      canvas.drawLine(start, end, seamHighlightPaint);
      canvas.restore();
    }

    // 4. Delicate inner stationery frame (clipped so it stops at the V-cutout)
    final frameInset = min(size.shortestSide * 0.05, 14.0);
    if (size.width > frameInset * 2 && size.height > frameInset * 2) {
      final frameRect = rect.deflate(frameInset);
      final frameRadius = max(0.0, settings.cornerRadius - frameInset * 0.6);
      final frameRRect = RRect.fromRectAndRadius(
        frameRect,
        Radius.circular(frameRadius),
      );
      canvas.drawRRect(
        frameRRect,
        Paint()
          ..color = settings.innerBorderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // 5. Crisp outer border around the front pocket
    if (settings.borderWidth > 0 && settings.borderColor.a > 0) {
      final inset = settings.borderWidth / 2;
      final innerRect = rect.deflate(inset);
      final innerRadius = max(0.0, settings.cornerRadius - inset);
      final borderRRect = RRect.fromRectAndRadius(
        innerRect,
        Radius.circular(innerRadius),
      );

      canvas.drawRRect(
        borderRRect,
        Paint()
          ..color = settings.borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = settings.borderWidth,
      );
    }
    canvas.restore();

    // Crisp border & highlight along the missing top triangle's V-cutout
    final cutoutBorderPaint = Paint()
      ..color = settings.borderColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.15, settings.borderWidth)
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawPath(upperVPath, cutoutBorderPaint);
    canvas.clipPath(frontPath);
    canvas.translate(0, 1.1);
    canvas.drawPath(upperVPath, seamHighlightPaint);
    canvas.restore();

    // 6. Optional text written on the envelope (e.g. recipient),
    //    clipped to the envelope face
    _drawText(canvas, size, frontPath);

    // 7. Wax stain left behind as the seal breaks apart
    final effectiveSealSize = min(size.shortestSide, waxSealSize);
    if (effectiveSealSize > 0 && waxSealProgress > 0.01) {
      final stainRadius = effectiveSealSize * 0.85;
      canvas.drawCircle(
        center,
        stainRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.lerp(
                settings.borderColor,
                const Color(0xFF4A3826),
                0.45,
              )!.withValues(alpha: 0.18 * waxSealProgress),
              const Color(0x00000000),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: stainRadius)),
      );
    }
  }

  void _drawText(Canvas canvas, Size size, Path clip) {
    final content = text;
    final rich = richText;
    if ((content == null || content.isEmpty) && rich == null) return;

    final effectiveStyle = _defaultTextStyle.merge(textStyle);
    final span = rich != null
        ? TextSpan(style: effectiveStyle, children: [rich])
        : TextSpan(text: content, style: effectiveStyle);

    final textPainter = TextPainter(
      text: span,
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
      maxLines: textMaxLines,
      ellipsis: textOverflow == TextOverflow.ellipsis ? '…' : null,
    )..layout(maxWidth: textMaxWidth ?? size.width * 0.78);

    // Default placement sits below the wax seal with `textSealSpacing` gap.
    final effectiveSealSize = min(size.shortestSide, waxSealSize);
    final sealBottom =
        size.height / 2 + (effectiveSealSize > 0 ? effectiveSealSize / 2 : 0.0);
    final centerOffset =
        textOffset ??
        Offset(
          size.width / 2,
          sealBottom + textSealSpacing + textPainter.height / 2,
        );

    canvas.save();
    canvas.clipPath(clip);
    textPainter.paint(
      canvas,
      Offset(
        centerOffset.dx - textPainter.width / 2,
        centerOffset.dy - textPainter.height / 2,
      ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EnvelopeFrontPainter oldDelegate) {
    return oldDelegate.settings != settings ||
        oldDelegate.waxSealSize != waxSealSize ||
        oldDelegate.waxSealProgress != waxSealProgress ||
        oldDelegate.text != text ||
        oldDelegate.richText != richText ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.textAlign != textAlign ||
        oldDelegate.textOffset != textOffset ||
        oldDelegate.textSealSpacing != textSealSpacing ||
        oldDelegate.textMaxLines != textMaxLines ||
        oldDelegate.textOverflow != textOverflow ||
        oldDelegate.textMaxWidth != textMaxWidth;
  }
}

/// Full envelope painter composing back panel, front panel, top flap
/// and wax seal into a single layer.
class EnvelopePainter extends CustomPainter {
  final EnvelopeUiSettings settings;
  final double waxSealSize;
  final WaxSealPainter waxSealPainter;
  final EnvelopeTopFlapPainter topFlapPainter;
  final EnvelopeBackPainter backPainter;
  final EnvelopeFrontPainter frontPainter;
  final bool drawTopFlap;
  final bool drawWaxSeal;
  final double waxSealProgress;
  final double flapProgress;
  final String? text;
  final InlineSpan? richText;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final Offset? textOffset;
  final double textSealSpacing;
  final int? textMaxLines;
  final TextOverflow? textOverflow;
  final double? textMaxWidth;

  EnvelopePainter(
    this.settings,
    this.waxSealSize, {
    this.drawTopFlap = true,
    this.drawWaxSeal = true,
    WaxSealPainter? waxSealPainter,
    this.waxSealProgress = 0.0,
    this.flapProgress = 0.0,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.textOffset,
    this.textSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    this.textMaxLines,
    this.textOverflow,
    this.textMaxWidth,
  }) : topFlapPainter = EnvelopeTopFlapPainter(settings),
       backPainter = EnvelopeBackPainter(settings),
       frontPainter = EnvelopeFrontPainter(
         settings,
         drawWaxSeal ? waxSealSize : 0.0,
         waxSealProgress: waxSealProgress,
         text: text,
         richText: richText,
         textStyle: textStyle,
         textAlign: textAlign,
         textOffset: textOffset,
         textSealSpacing: textSealSpacing,
         textMaxLines: textMaxLines,
         textOverflow: textOverflow,
         textMaxWidth: textMaxWidth,
       ),
       waxSealPainter = waxSealPainter ?? const DefaultWaxSealPainter(),
       assert(waxSealProgress >= 0 && waxSealProgress <= 1),
       assert(flapProgress >= 0 && flapProgress <= 1),
       assert(richText == null || text == null);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    backPainter.paint(canvas, size);
    frontPainter.paint(canvas, size);

    // Upper triangle flap via EnvelopeTopFlapPainter
    if (drawTopFlap) {
      topFlapPainter.paint(
        canvas,
        Size(size.width, size.height / 2),
        flapProgress,
      );
    }

    // Centered wax seal over the flap intersection
    final effectiveSealSize = min(size.shortestSide, waxSealSize);
    if (drawWaxSeal && effectiveSealSize > 0) {
      canvas.save();
      canvas.translate(
        (size.width - effectiveSealSize) / 2,
        (size.height - effectiveSealSize) / 2,
      );
      waxSealPainter.paint(
        canvas,
        Size.square(effectiveSealSize),
        waxSealProgress,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant EnvelopePainter oldDelegate) {
    return oldDelegate.settings != settings ||
        oldDelegate.waxSealSize != waxSealSize ||
        oldDelegate.drawTopFlap != drawTopFlap ||
        oldDelegate.drawWaxSeal != drawWaxSeal ||
        oldDelegate.waxSealProgress != waxSealProgress ||
        oldDelegate.flapProgress != flapProgress ||
        oldDelegate.text != text ||
        oldDelegate.richText != richText ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.textAlign != textAlign ||
        oldDelegate.textOffset != textOffset ||
        oldDelegate.textSealSpacing != textSealSpacing ||
        oldDelegate.textMaxLines != textMaxLines ||
        oldDelegate.textOverflow != textOverflow ||
        oldDelegate.textMaxWidth != textMaxWidth ||
        waxSealPainterChanged(oldDelegate.waxSealPainter, waxSealPainter);
  }
}
