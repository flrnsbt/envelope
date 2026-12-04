import 'package:envelope/src/data/letter_ui_settings.dart';
import 'package:envelope/src/ui/widgets/letter_action_bar.dart';
import 'package:flutter/widgets.dart';

/// Describes a single sheet of paper inside an
/// [AnimatedEnvelopeWidget].
///
/// When [AnimatedEnvelopeWidget.letters] contains multiple entries, the
/// papers are revealed one after another: each slides out of the
/// envelope and unfolds before the next one starts, and they finish
/// spread out side by side at the center.
class EnvelopeLetter {
  const new({
    this.settings,
    this.text,
    this.richText,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.content,
    this.contentMargin,
    this.fullHeight,
    this.actions,
    this.actionBarAlignment,
    this.actionBarSpacing,
    this.actionSpacing,
  }) : assert(richText == null || text == null),
       assert(content == null || (text == null && richText == null)),
       assert(fullHeight == null || fullHeight > 0);

  /// Paper styling for this sheet. When null, the widget-level
  /// `letterUiSettings` is used.
  final LetterUiSettings? settings;

  /// Plain-text body of the letter.
  final String? text;

  /// Rich-text body of the letter. Cannot be combined with [text] or
  /// [content].
  final InlineSpan? richText;

  /// Text style applied to [text] or as the base style of [richText].
  final TextStyle? textStyle;

  /// Horizontal alignment of the letter text.
  final TextAlign textAlign;

  /// Optional widget shown on the letter instead of [text] (e.g. rich
  /// content such as an image or PDF viewer).
  final Widget? content;

  /// Optional inset around [content] within the sheet.
  final EdgeInsetsGeometry? contentMargin;

  /// Unfolded height of this sheet in logical pixels. When null, the
  /// widget-level `fullLetterHeight` is used.
  final double? fullHeight;

  /// Optional vertical action buttons shown alongside an outer corner
  /// of this sheet once it finishes unfolding.
  ///
  /// When [AnimatedEnvelopeWidget.letters] contains multiple entries,
  /// `letterSpread` must be `>= 1.0` so adjacent sheets do not overlap
  /// the action bars.
  final List<Widget>? actions;

  /// Which outer corner of this sheet anchors [actions]. When null, the
  /// widget-level `letterActionBarAlignment` is used.
  final LetterActionBarAlignment? actionBarAlignment;

  /// Horizontal gap between this sheet's outer edge and [actions]. When
  /// null, the widget-level `letterActionBarSpacing` is used.
  final double? actionBarSpacing;

  /// Vertical spacing between buttons inside [actions]. When null, the
  /// widget-level `letterActionSpacing` is used.
  final double? actionSpacing;
}
