import 'package:envelope/envelope.dart';
import 'package:envelope/src/ui/painters/letter_painter.dart';
import 'package:flutter/widgets.dart';

class LetterWidget extends StatelessWidget {
  static const double defaultLetterFullHeight = 707.0;

  @Deprecated('Use defaultLetterFullHeight instead')
  static const double defaulLetterFullHeight = defaultLetterFullHeight;

  const new({
    super.key,
    required this.settings,
    this.width = EnvelopeWidget.defaultWidth,
    this.fullHeight = defaultLetterFullHeight,
    this.drawRuledLines = false,
    this.drawFoldCrease = false,
    this.progress = 0.0,
    this.foldedHeight = EnvelopeWidget.defaultHeight,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.shadowOpacity = 1.0,
    this.content,
    this.contentMargin,
  }) : assert(progress >= 0.0 && progress <= 1.0),
       // Letter content is either text, richText, or a widget.
       assert(richText == null || text == null),
       assert(content == null || (text == null && richText == null));
  final LetterUiSettings settings;
  final double width;
  final double fullHeight;
  final double foldedHeight;
  final double progress;
  final bool drawRuledLines;
  final bool drawFoldCrease;
  final String? text;
  final InlineSpan? richText;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final double shadowOpacity;

  /// Optional widget shown on the letter instead of [text] (e.g. rich
  /// content). It is constrained to exactly the letter's size and
  /// fades in during the last 5% of the unfold so it only appears
  /// once the sheet is fully open.
  final Widget? content;

  /// Optional inset around [content] within the sheet.
  final EdgeInsetsGeometry? contentMargin;

  factory LetterWidget.unfolded({
    Key? key,
    required LetterUiSettings settings,
    double width = EnvelopeWidget.defaultWidth,
    double fullHeight = defaultLetterFullHeight,
    bool drawRuledLines = false,
    bool drawFoldCrease = false,
    String? text,
    InlineSpan? richText,
    TextStyle? textStyle,
    TextAlign textAlign = TextAlign.start,
    double shadowOpacity = 1.0,
    Widget? content,
    EdgeInsetsGeometry? contentMargin,
  }) {
    return LetterWidget(
      key: key,
      settings: settings,
      width: width,
      fullHeight: fullHeight,
      progress: 1.0,
      drawRuledLines: drawRuledLines,
      drawFoldCrease: drawFoldCrease,
      text: text,
      richText: richText,
      textStyle: textStyle,
      textAlign: textAlign,
      shadowOpacity: shadowOpacity,
      content: content,
      contentMargin: contentMargin,
    );
  }

  factory LetterWidget.folded({
    Key? key,
    required LetterUiSettings settings,
    double width = EnvelopeWidget.defaultWidth,
    double foldedHeight = EnvelopeWidget.defaultHeight,
    double fullHeight = defaultLetterFullHeight,
    bool drawRuledLines = false,
    bool drawFoldCrease = false,
    String? text,
    InlineSpan? richText,
    TextStyle? textStyle,
    TextAlign textAlign = TextAlign.start,
    double shadowOpacity = 1.0,
    Widget? content,
    EdgeInsetsGeometry? contentMargin,
  }) {
    return LetterWidget(
      key: key,
      settings: settings,
      width: width,
      fullHeight: fullHeight,
      foldedHeight: foldedHeight,
      progress: 0,
      drawRuledLines: drawRuledLines,
      drawFoldCrease: drawFoldCrease,
      text: text,
      richText: richText,
      textStyle: textStyle,
      textAlign: textAlign,
      shadowOpacity: shadowOpacity,
      content: content,
      contentMargin: contentMargin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = this.content;
    final contentOpacity = ((progress - 0.95) / 0.05).clamp(0.0, 1.0);
    return CustomPaint(
      size: Size(width, fullHeight),
      painter: LetterPainter(
        settings,
        drawRuledLines: drawRuledLines,
        drawFoldCrease: drawFoldCrease,
        progress: progress,
        foldedHeight: foldedHeight,
        text: content == null ? text : null,
        richText: content == null ? richText : null,
        textStyle: textStyle,
        textAlign: textAlign,
        shadowOpacity: shadowOpacity,
      ),
      child: content == null
          ? null
          : IgnorePointer(
              ignoring: contentOpacity <= 0.0,
              child: Opacity(
                opacity: contentOpacity,
                child: SizedBox(
                  width: width,
                  height: fullHeight,
                  child: contentMargin == null
                      ? content
                      : Padding(padding: contentMargin!, child: content),
                ),
              ),
            ),
    );
  }
}
