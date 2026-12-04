import 'dart:math';

import 'package:envelope/src/data/letter_ui_settings.dart';
import 'package:envelope/src/ui/painters/painter_helpers.dart';
import 'package:flutter/widgets.dart';

class LetterPainter extends CustomPainter {
  final LetterUiSettings settings;
  final bool drawRuledLines;
  final bool drawFoldCrease;
  final double foldedHeight;
  final double progress;
  final String? text;
  final InlineSpan? richText;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final double shadowOpacity;

  static const _defaultTextStyle = TextStyle(
    fontSize: 18,
    height: 1.5,
    color: Color(0xFF3B3128),
  );

  const LetterPainter(
    this.settings, {
    this.drawRuledLines = false,
    this.drawFoldCrease = true,
    required this.foldedHeight,
    required this.progress,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.shadowOpacity = 1.0,
  }) : assert(progress >= 0.0 && progress <= 1.0),
       assert(richText == null || text == null);

  /// Sheet silhouette with independently rounded top/bottom edges.
  Path _sheetPath(
    double left,
    double top,
    double right,
    double bottom, {
    required bool roundTop,
    required bool roundBottom,
    double radius = 0,
  }) {
    final rtl = roundTop ? min(radius, (bottom - top) / 2) : 0.0;
    final rbl = roundBottom ? min(radius, (bottom - top) / 2) : 0.0;
    return Path()
      ..moveTo(left, top + rtl)
      ..quadraticBezierTo(left, top, left + rtl, top)
      ..lineTo(right - rtl, top)
      ..quadraticBezierTo(right, top, right, top + rtl)
      ..lineTo(right, bottom - rbl)
      ..quadraticBezierTo(right, bottom, right - rbl, bottom)
      ..lineTo(left + rbl, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - rbl)
      ..close();
  }

  Paint _paperPaint(Rect sheetRect) =>
      createStationeryPaint(sheetRect, settings.color, settings.secondaryColor);

  void _drawRuledLines(Canvas canvas, Size size) {
    if (!drawRuledLines || settings.lineSpacing <= 4) return;

    final linePaint = Paint()
      ..color = settings.ruledLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final endY = size.height - settings.padding;
    for (
      double y = settings.padding + settings.lineSpacing;
      y < endY;
      y += settings.lineSpacing
    ) {
      canvas.drawLine(
        Offset(settings.padding, y),
        Offset(size.width - settings.padding, y),
        linePaint,
      );
    }
  }

  /// Draws the letter's text content inside the inner frame, vertically
  /// centered. Called inside each region's clip so the text splits at
  /// the fold and the upper part rotates with the flap.
  void _drawText(Canvas canvas, Size size) {
    final content = text;
    final rich = richText;
    if ((content == null || content.isEmpty) && rich == null) return;

    final frameInset = min(settings.padding * 0.55, 12.0);
    final margin = settings.padding + frameInset;
    final textRect = Rect.fromLTWH(
      margin,
      margin,
      size.width - margin * 2,
      size.height - margin * 2,
    );
    if (textRect.width <= 0 || textRect.height <= 0) return;

    final effectiveStyle = _defaultTextStyle.merge(textStyle);
    final span = rich != null
        ? TextSpan(style: effectiveStyle, children: [rich])
        : TextSpan(text: content, style: effectiveStyle);

    final textPainter = TextPainter(
      text: span,
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: textRect.width);

    final dy = max(0.0, (textRect.height - textPainter.height) / 2);
    textPainter.paint(canvas, Offset(textRect.left, textRect.top + dy));
  }

  void _drawInnerFrame(Canvas canvas, Size size) {
    final frameInset = min(settings.padding * 0.55, 12.0);
    if (size.width <= frameInset * 2 || size.height <= frameInset * 2) return;

    final frameRect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(frameInset);
    final frameRRect = RRect.fromRectAndRadius(
      frameRect,
      Radius.circular(max(0.0, settings.cornerRadius - frameInset * 0.5)),
    );
    canvas.drawRRect(
      frameRRect,
      Paint()
        ..color = settings.innerBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  void _drawBorder(
    Canvas canvas, {
    required double left,
    required double top,
    required double right,
    required double bottom,
    required bool roundTop,
    required bool roundBottom,
    bool insetTop = true,
    bool insetBottom = true,
  }) {
    if (settings.borderWidth <= 0 || settings.borderColor.a <= 0) return;

    final inset = settings.borderWidth / 2;
    final radius = max(0.0, settings.cornerRadius - inset);
    final path = _sheetPath(
      left + inset,
      top + (insetTop ? inset : 0),
      right - inset,
      bottom - (insetBottom ? inset : 0),
      roundTop: roundTop,
      roundBottom: roundBottom,
      radius: radius,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = settings.borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = settings.borderWidth,
    );
  }

  Matrix4 _foldMatrix(double hingeY, double angle) =>
      createHingeTransform(0.0, hingeY, angle);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = Curves.easeInOutCubic.transform(progress.clamp(0.0, 1.0));
    final w = size.width;
    final h = size.height;
    final sheetRect = Rect.fromLTWH(0, 0, w, h);
    final radius = settings.cornerRadius;

    // The sheet is folded accordion-style into as many panels as needed
    // so the folded stack is never taller than `foldedHeight`.
    final foldCount = foldedHeight > 0
        ? (h / foldedHeight).ceil().clamp(1, 8)
        : 1;
    final panelH = h / foldCount;

    // Local unfold progress for the fold at hinge j (1..foldCount-1,
    // hinge j sits at the bottom edge of panel j). Folds open bottom-up,
    // one step at a time: each fold gets its own slice of the progress
    // with a short rest before the next one starts.
    double foldT(int j) {
      if (foldCount <= 1) return 1.0;
      final segment = 1.0 / (foldCount - 1);
      final local = (t - (j - 1) * segment) / segment;
      // 15% rest at the start of each segment, fold moves over 70%,
      // 15% rest before the next fold begins.
      return ((local - 0.15) / 0.7).clamp(0.0, 1.0);
    }

    // Alternate the swing direction per fold so panels stack flat.
    double foldAngle(int j) {
      final eased = Curves.easeInOutCubic.transform(foldT(j));
      return (1.0 - eased) * pi * (j.isOdd ? 1.0 : -1.0);
    }

    void drawPanel(int i, double top, double bottom) {
      final isTopPanel = i == foldCount - 1;
      final isBottomPanel = i == 0;
      final panelPath = _sheetPath(
        0,
        top,
        w,
        bottom,
        roundTop: isTopPanel,
        roundBottom: isBottomPanel,
        radius: radius,
      );

      // Drop shadow (rotates with the panel, fades in once the letter
      // is out of the envelope)
      final shadowColor = settings.shadowColor;
      if (shadowOpacity > 0 && shadowColor != null && shadowColor.a > 0) {
        canvas.save();
        canvas.translate(settings.shadowOffset.dx, settings.shadowOffset.dy);
        canvas.drawPath(
          panelPath,
          Paint()
            ..color = shadowColor.withValues(
              alpha: shadowColor.a * shadowOpacity,
            )
            ..style = PaintingStyle.fill
            ..maskFilter = settings.shadowBlur > 0
                ? MaskFilter.blur(BlurStyle.normal, settings.shadowBlur)
                : null,
        );
        canvas.restore();
      }

      // Panel paper
      canvas.drawPath(panelPath, _paperPaint(sheetRect));

      canvas.save();
      canvas.clipPath(panelPath);

      _drawRuledLines(canvas, size);
      _drawText(canvas, size);

      // Cast shadow + crease just below the hinge above this panel
      if (i < foldCount - 1) {
        final foldProgress = foldT(i + 1);
        final creaseShadowAlpha = sin(foldProgress * pi) * 0.28;
        if (creaseShadowAlpha > 0.005) {
          final shadowHeight = min(14.0, panelH * 0.35);
          final creaseShadowRect = Rect.fromLTWH(0, top, w, shadowHeight);
          canvas.drawRect(
            creaseShadowRect,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  (settings.shadowColor ?? const Color(0x33000000)).withValues(
                    alpha: creaseShadowAlpha,
                  ),
                  const Color(0x00000000),
                ],
              ).createShader(creaseShadowRect),
          );
        }

        if (drawFoldCrease) {
          final creaseStrength = 0.55 - (0.25 * foldProgress);
          canvas.drawLine(
            Offset(0, top),
            Offset(w, top),
            Paint()
              ..color = settings.borderColor.withValues(alpha: creaseStrength)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
          canvas.drawLine(
            Offset(0, top + 1.0),
            Offset(w, top + 1.0),
            Paint()
              ..color = settings.color.withValues(alpha: 0.9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
        }
      }

      _drawInnerFrame(canvas, size);
      canvas.restore();

      // Border: only the sheet's outer edges are inset/rounded; hinge
      // edges stay coincident so side borders remain continuous.
      _drawBorder(
        canvas,
        left: 0,
        top: top,
        right: w,
        bottom: bottom,
        roundTop: isTopPanel,
        roundBottom: isBottomPanel,
        insetTop: isTopPanel,
        insetBottom: isBottomPanel,
      );
    }

    // Panels are drawn bottom-up; each fold's transform accumulates so
    // upper panels inherit the rotation of every fold below them.
    canvas.save();
    var bottom = h;
    for (var i = 0; i < foldCount; i++) {
      if (i > 0) {
        canvas.transform(_foldMatrix(h - i * panelH, foldAngle(i)).storage);
      }
      final top = bottom - panelH;
      drawPanel(i, top, bottom);
      bottom = top;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LetterPainter oldDelegate) {
    return oldDelegate.settings != settings ||
        oldDelegate.drawRuledLines != drawRuledLines ||
        oldDelegate.drawFoldCrease != drawFoldCrease ||
        oldDelegate.foldedHeight != foldedHeight ||
        oldDelegate.progress != progress ||
        oldDelegate.text != text ||
        oldDelegate.richText != richText ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.textAlign != textAlign ||
        oldDelegate.shadowOpacity != shadowOpacity;
  }
}
