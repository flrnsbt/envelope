import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:envelope/src/ui/widgets/envelope_widget.dart';
import 'package:flutter/widgets.dart';

/// Back panel of the envelope (shadow + paper) as a standalone layer.
///
/// Stack a letter above this and [EnvelopeFrontWidget] below it to
/// simulate a letter resting inside the pocket.
class EnvelopeBackWidget extends StatelessWidget {
  const new({
    super.key,
    this.uiSettings = const EnvelopeUiSettings(),
    this.width = EnvelopeWidget.defaultWidth,
    this.height = EnvelopeWidget.defaultHeight,
  });

  final EnvelopeUiSettings uiSettings;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: EnvelopeBackPainter(uiSettings),
    );
  }
}
