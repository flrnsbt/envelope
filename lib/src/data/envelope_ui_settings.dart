import 'package:flutter/widgets.dart';

class EnvelopeUiSettings {
  final Color color;
  final Color secondaryColor;
  final Color borderColor;
  final Color innerBorderColor;
  final double borderWidth;
  final double cornerRadius;
  final Color? envelopeShadowColor;
  final double envelopeShadowBlur;
  final Offset envelopeShadowOffset;
  final double envelopeShadowSpread;

  const EnvelopeUiSettings({
    this.color = const Color(0xFFFBF7EE),
    this.secondaryColor = const Color(0xFFF1E8D6),
    this.borderColor = const Color(0xFFD6C8B0),
    this.innerBorderColor = const Color(0xFFE7DEC9),
    this.borderWidth = 1.2,
    this.cornerRadius = 10.0,
    this.envelopeShadowColor = const Color(0x2E1E160D),
    this.envelopeShadowBlur = 18.0,
    this.envelopeShadowOffset = const Offset(0, 10),
    this.envelopeShadowSpread = -2.0,
  });

  EnvelopeUiSettings copyWith({
    Color? color,
    Color? secondaryColor,
    Color? borderColor,
    Color? innerBorderColor,
    double? borderWidth,
    double? cornerRadius,
    Color? envelopeShadowColor,
    bool clearEnvelopeShadow = false,
    double? envelopeShadowBlur,
    Offset? envelopeShadowOffset,
    double? envelopeShadowSpread,
  }) {
    return EnvelopeUiSettings(
      color: color ?? this.color,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      borderColor: borderColor ?? this.borderColor,
      innerBorderColor: innerBorderColor ?? this.innerBorderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      envelopeShadowColor: clearEnvelopeShadow
          ? null
          : (envelopeShadowColor ?? this.envelopeShadowColor),
      envelopeShadowBlur: envelopeShadowBlur ?? this.envelopeShadowBlur,
      envelopeShadowOffset: envelopeShadowOffset ?? this.envelopeShadowOffset,
      envelopeShadowSpread: envelopeShadowSpread ?? this.envelopeShadowSpread,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnvelopeUiSettings &&
        other.color == color &&
        other.secondaryColor == secondaryColor &&
        other.borderColor == borderColor &&
        other.innerBorderColor == innerBorderColor &&
        other.borderWidth == borderWidth &&
        other.cornerRadius == cornerRadius &&
        other.envelopeShadowColor == envelopeShadowColor &&
        other.envelopeShadowBlur == envelopeShadowBlur &&
        other.envelopeShadowOffset == envelopeShadowOffset &&
        other.envelopeShadowSpread == envelopeShadowSpread;
  }

  @override
  int get hashCode => Object.hash(
    color,
    secondaryColor,
    borderColor,
    innerBorderColor,
    borderWidth,
    cornerRadius,
    envelopeShadowColor,
    envelopeShadowBlur,
    envelopeShadowOffset,
    envelopeShadowSpread,
  );
}
