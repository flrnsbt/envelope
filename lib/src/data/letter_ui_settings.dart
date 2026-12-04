import 'package:flutter/widgets.dart';

class LetterUiSettings {
  final Color color;
  final Color secondaryColor;
  final Color borderColor;
  final Color innerBorderColor;
  final Color ruledLineColor;
  final double borderWidth;
  final double cornerRadius;
  final double padding;
  final double lineSpacing;
  final Color? shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;
  final double shadowSpread;

  const LetterUiSettings({
    this.color = const Color(0xFFFFFDF8),
    this.secondaryColor = const Color(0xFFF6EFE0),
    this.borderColor = const Color(0xFFD9CCB4),
    this.innerBorderColor = const Color(0xFFEAE0CC),
    this.ruledLineColor = const Color(0xFFE6DCC8),
    this.borderWidth = 1.0,
    this.cornerRadius = 8.0,
    this.padding = 20.0,
    this.lineSpacing = 24.0,
    this.shadowColor = const Color(0x241E160D),
    this.shadowBlur = 12.0,
    this.shadowOffset = const Offset(0, 6),
    this.shadowSpread = -1.0,
  });

  LetterUiSettings copyWith({
    Color? color,
    Color? secondaryColor,
    Color? borderColor,
    Color? innerBorderColor,
    Color? ruledLineColor,
    double? borderWidth,
    double? cornerRadius,
    double? padding,
    double? lineSpacing,
    Color? shadowColor,
    bool clearShadow = false,
    double? shadowBlur,
    Offset? shadowOffset,
    double? shadowSpread,
  }) {
    return LetterUiSettings(
      color: color ?? this.color,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      borderColor: borderColor ?? this.borderColor,
      innerBorderColor: innerBorderColor ?? this.innerBorderColor,
      ruledLineColor: ruledLineColor ?? this.ruledLineColor,
      borderWidth: borderWidth ?? this.borderWidth,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      padding: padding ?? this.padding,
      lineSpacing: lineSpacing ?? this.lineSpacing,
      shadowColor: clearShadow ? null : (shadowColor ?? this.shadowColor),
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      shadowSpread: shadowSpread ?? this.shadowSpread,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LetterUiSettings &&
        other.color == color &&
        other.secondaryColor == secondaryColor &&
        other.borderColor == borderColor &&
        other.innerBorderColor == innerBorderColor &&
        other.ruledLineColor == ruledLineColor &&
        other.borderWidth == borderWidth &&
        other.cornerRadius == cornerRadius &&
        other.padding == padding &&
        other.lineSpacing == lineSpacing &&
        other.shadowColor == shadowColor &&
        other.shadowBlur == shadowBlur &&
        other.shadowOffset == shadowOffset &&
        other.shadowSpread == shadowSpread;
  }

  @override
  int get hashCode => Object.hash(
    color,
    secondaryColor,
    borderColor,
    innerBorderColor,
    ruledLineColor,
    borderWidth,
    cornerRadius,
    padding,
    lineSpacing,
    shadowColor,
    shadowBlur,
    shadowOffset,
    shadowSpread,
  );
}
