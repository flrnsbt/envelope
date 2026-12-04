import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:envelope/src/ui/widgets/envelope_widget.dart';
import 'package:flutter/widgets.dart';

/// Front panel of the envelope (pocket, seams, frame, border, wax stain)
/// as a standalone layer. Draw it above the letter so the letter looks
/// like it sits inside the pocket.
class EnvelopeFrontWidget extends StatelessWidget {
  const new({
    super.key,
    this.uiSettings = const EnvelopeUiSettings(),
    this.width = EnvelopeWidget.defaultWidth,
    this.height = EnvelopeWidget.defaultHeight,
    this.waxSealSize = EnvelopeWidget.defaultWaxSealSize,
    this.waxSealProgress = 0,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.textOffset,
    this.textSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    this.textMaxLines,
    this.textOverflow,
    this.textMaxWidth,
    this.content,
  }) : assert(waxSealProgress >= 0 && waxSealProgress <= 1),
       assert(richText == null || text == null);

  final EnvelopeUiSettings uiSettings;
  final double width;
  final double height;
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

  /// Optional widget painted above the envelope front design.
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: EnvelopeFrontPainter(
        uiSettings,
        waxSealSize,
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
      child: content == null
          ? null
          : SizedBox(width: width, height: height, child: content),
    );
  }
}
