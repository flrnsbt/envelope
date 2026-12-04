import 'package:envelope/src/data/envelope_ui_settings.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_top_flap_painter.dart';
import 'package:envelope/src/ui/widgets/envelope_widget.dart';
import 'package:flutter/widgets.dart';

/// The envelope's top flap as a standalone layer.
///
/// Occupies the full envelope rectangle ([width] x [height]) but only
/// paints the triangular flap hinged on the top edge, so it can be
/// stacked between other layers (e.g. behind a letter sliding out).
class EnvelopeFlapWidget extends StatelessWidget {
  const new({
    super.key,
    this.uiSettings = const EnvelopeUiSettings(),
    this.width = EnvelopeWidget.defaultWidth,
    this.height = EnvelopeWidget.defaultHeight,
    this.progress = 0,
  }) : assert(progress >= 0 && progress <= 1);

  final EnvelopeUiSettings uiSettings;
  final double width;
  final double height;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Align(
        alignment: Alignment.topCenter,
        child: CustomPaint(
          size: Size(width, height / 2),
          painter: _FlapCustomPainter(uiSettings, progress),
        ),
      ),
    );
  }
}

class _FlapCustomPainter extends CustomPainter {
  _FlapCustomPainter(this.settings, this.progress)
    : _painter = EnvelopeTopFlapPainter(settings);

  final EnvelopeUiSettings settings;
  final double progress;
  final EnvelopeTopFlapPainter _painter;

  @override
  void paint(Canvas canvas, Size size) {
    _painter.paint(canvas, size, progress);
  }

  @override
  bool shouldRepaint(covariant _FlapCustomPainter oldDelegate) {
    return oldDelegate.settings != settings || oldDelegate.progress != progress;
  }
}
