import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:envelope/src/ui/painters/envelope/wax_seal_painter.dart';
import 'package:flutter/widgets.dart';

class EnvelopeWidget extends StatelessWidget {
  static const double defaultWidth = 500;
  static const double defaultHeight = 280;
  static const double defaultWaxSealSize = 70;

  const new({
    super.key,
    this.uiSettings = const EnvelopeUiSettings(),
    this.width = defaultWidth,
    this.height = defaultHeight,
    this.waxSealSize = defaultWaxSealSize,
    this.waxSealPainter,
    this.waxSealProgress = 0,
    this.flapProgress = 0,
    this.drawTopFlap = true,
    this.drawWaxSeal = true,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.textOffset,
    this.textSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    this.textMaxLines,
    this.textOverflow,
    this.textMaxWidth,
  }) : assert(waxSealProgress >= 0 && waxSealProgress <= 1),
       assert(flapProgress >= 0 && flapProgress <= 1),
       assert(richText == null || text == null);

  factory EnvelopeWidget.opened({
    Key? key,
    EnvelopeUiSettings uiSettings = const EnvelopeUiSettings(),
    double width = defaultWidth,
    double height = defaultHeight,
    double waxSealSize = defaultWaxSealSize,
    WaxSealPainter? waxSealPainter,
    bool drawTopFlap = true,
    bool drawWaxSeal = true,
    String? text,
    InlineSpan? richText,
    TextStyle? textStyle,
    TextAlign textAlign = TextAlign.center,
    Offset? textOffset,
    double textSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    int? textMaxLines,
    TextOverflow? textOverflow,
    double? textMaxWidth,
  }) {
    return EnvelopeWidget(
      key: key,
      uiSettings: uiSettings,
      width: width,
      height: height,
      waxSealSize: waxSealSize,
      waxSealPainter: waxSealPainter,
      waxSealProgress: 1,
      flapProgress: 1,
      drawTopFlap: drawTopFlap,
      drawWaxSeal: drawWaxSeal,
      text: text,
      richText: richText,
      textStyle: textStyle,
      textAlign: textAlign,
      textOffset: textOffset,
      textSealSpacing: textSealSpacing,
      textMaxLines: textMaxLines,
      textOverflow: textOverflow,
      textMaxWidth: textMaxWidth,
    );
  }

  factory EnvelopeWidget.closed({
    Key? key,
    EnvelopeUiSettings uiSettings = const EnvelopeUiSettings(),
    double width = defaultWidth,
    double height = defaultHeight,
    double waxSealSize = defaultWaxSealSize,
    WaxSealPainter? waxSealPainter,
    bool drawTopFlap = true,
    bool drawWaxSeal = true,
    String? text,
    InlineSpan? richText,
    TextStyle? textStyle,
    TextAlign textAlign = TextAlign.center,
    Offset? textOffset,
    double textSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    int? textMaxLines,
    TextOverflow? textOverflow,
    double? textMaxWidth,
  }) {
    return EnvelopeWidget(
      key: key,
      uiSettings: uiSettings,
      width: width,
      height: height,
      waxSealSize: waxSealSize,
      waxSealPainter: waxSealPainter,
      waxSealProgress: 0,
      flapProgress: 0,
      drawTopFlap: drawTopFlap,
      drawWaxSeal: drawWaxSeal,
      text: text,
      richText: richText,
      textStyle: textStyle,
      textAlign: textAlign,
      textOffset: textOffset,
      textSealSpacing: textSealSpacing,
      textMaxLines: textMaxLines,
      textOverflow: textOverflow,
      textMaxWidth: textMaxWidth,
    );
  }

  final EnvelopeUiSettings uiSettings;
  final double width;
  final double height;
  final double waxSealSize;
  final WaxSealPainter? waxSealPainter;
  final double waxSealProgress;
  final double flapProgress;
  final bool drawTopFlap;
  final bool drawWaxSeal;
  final String? text;
  final InlineSpan? richText;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final Offset? textOffset;
  final double textSealSpacing;
  final int? textMaxLines;
  final TextOverflow? textOverflow;
  final double? textMaxWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: EnvelopePainter(
        uiSettings,
        waxSealSize,
        waxSealPainter: waxSealPainter,
        waxSealProgress: waxSealProgress,
        flapProgress: flapProgress,
        drawTopFlap: drawTopFlap,
        drawWaxSeal: drawWaxSeal,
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
    );
  }
}
