import 'dart:math' as math;

import 'package:envelope/src/ui/painters/envelope/wax_seal_painter.dart';
import 'package:envelope/src/ui/painters/painter_helpers.dart';
import 'package:envelope/src/ui/widgets/envelope_widget.dart';
import 'package:flutter/widgets.dart';

/// The wax seal as a standalone layer.
///
/// Occupies the full envelope rectangle ([width] x [height]) but only
/// paints the centered seal, so it can be stacked between other layers.
class WaxSealWidget extends StatelessWidget {
  const new({
    super.key,
    this.waxSealSize = EnvelopeWidget.defaultWaxSealSize,
    this.waxSealPainter,
    this.progress = 0,
    this.width = EnvelopeWidget.defaultWidth,
    this.height = EnvelopeWidget.defaultHeight,
  }) : assert(progress >= 0 && progress <= 1);

  final double waxSealSize;
  final WaxSealPainter? waxSealPainter;
  final double progress;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final sealSize = math.min(waxSealSize, math.min(width, height));

    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: CustomPaint(
          size: Size.square(sealSize),
          painter: _SealCustomPainter(
            waxSealPainter ?? const DefaultWaxSealPainter(),
            progress,
          ),
        ),
      ),
    );
  }
}

class _SealCustomPainter extends CustomPainter {
  _SealCustomPainter(this.sealPainter, this.progress);

  final WaxSealPainter sealPainter;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    sealPainter.paint(canvas, size, progress);
  }

  @override
  bool shouldRepaint(covariant _SealCustomPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        waxSealPainterChanged(oldDelegate.sealPainter, sealPainter);
  }
}
