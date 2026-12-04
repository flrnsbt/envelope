import 'dart:math' show max;
import 'dart:ui' show lerpDouble;

import 'package:envelope/envelope.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:envelope/src/ui/widgets/letter_action_bar.dart';
import 'package:flutter/widgets.dart';

class AnimatedEnvelopeWidget extends StatefulWidget {
  static const double defaultLetterSpread = 0.55;

  const new({
    super.key,
    this.envelopeUISettings = const EnvelopeUiSettings(),
    this.letterUiSettings = const LetterUiSettings(),
    this.width = EnvelopeWidget.defaultWidth,
    this.height = EnvelopeWidget.defaultHeight,
    this.fullLetterHeight = LetterWidget.defaultLetterFullHeight,
    this.waxSealSize = EnvelopeWidget.defaultWaxSealSize,
    this.waxSealPainter,
    this.drawRuledLines = true,
    this.drawFoldCrease = true,
    this.letterText,
    this.letterRichText,
    this.letterTextStyle,
    this.letterTextAlign = TextAlign.start,
    this.letterContent,
    this.letterContentMargin,
    this.letters,
    this.letterSpread = defaultLetterSpread,
    this.envelopeText,
    this.envelopeRichText,
    this.envelopeTextStyle,
    this.envelopeTextAlign = TextAlign.center,
    this.envelopeTextOffset,
    this.envelopeTextSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    this.envelopeTextMaxLines,
    this.envelopeTextOverflow,
    this.envelopeTextMaxWidth,
    this.envelopeFrontContent,
    this.animationDuration = const Duration(milliseconds: 3800),
    this.controller,
    this.enableOpenGesture = true,
    this.enableCloseGesture = true,
    this.letterGestureBuilder,
    @Deprecated('Use enableOpenGesture and enableCloseGesture instead')
    this.enableGestures,
    this.enableScaleAnimations = true,
    this.moveLetterToCenter = true,
    this.expandLayoutOnOpen = true,
    this.letterActions,
    this.letterActionBarAlignment = LetterActionBarAlignment.topRight,
    this.letterActionBarSpacing = 12.0,
    this.letterActionSpacing = 8.0,
  }) : assert(envelopeRichText == null || envelopeText == null),
       assert(letterRichText == null || letterText == null),
       assert(
         letterContent == null ||
             (letterText == null && letterRichText == null),
       ),
       assert(letterSpread >= 0);

  final EnvelopeUiSettings envelopeUISettings;
  final LetterUiSettings letterUiSettings;
  final double width;
  final double height;
  final double fullLetterHeight;
  final double waxSealSize;
  final WaxSealPainter? waxSealPainter;
  final bool drawRuledLines;
  final bool drawFoldCrease;
  final String? letterText;
  final InlineSpan? letterRichText;
  final TextStyle? letterTextStyle;
  final TextAlign letterTextAlign;
  final Widget? letterContent;

  /// Optional inset around the single-sheet [letterContent].
  final EdgeInsetsGeometry? letterContentMargin;

  /// Papers inside the envelope. When non-empty, each entry is revealed
  /// one after another — it slides out and unfolds before the next
  /// paper starts — and they finish spread out side by side at the
  /// center. When null or empty, the single-letter parameters
  /// ([letterText], [letterRichText], [letterContent], etc.) are used
  /// instead.
  final List<EnvelopeLetter>? letters;

  /// Horizontal spacing between adjacent opened papers, as a fraction
  /// of the letter width: the distance between the center of one paper
  /// and the next. `1.0` places pages edge to edge, values below `1.0`
  /// overlap them, and values above `1.0` leave clear gaps. Only applies
  /// when [letters] contains multiple papers. Must be at least `1.0`
  /// when multiple papers are combined with [letterActions] or per-sheet
  /// [EnvelopeLetter.actions].
  final double letterSpread;
  final String? envelopeText;
  final InlineSpan? envelopeRichText;
  final TextStyle? envelopeTextStyle;
  final TextAlign envelopeTextAlign;
  final Offset? envelopeTextOffset;

  /// Vertical spacing between the bottom of the wax seal and the
  /// envelope text when [envelopeTextOffset] is not explicitly provided.
  final double envelopeTextSealSpacing;
  final int? envelopeTextMaxLines;
  final TextOverflow? envelopeTextOverflow;
  final double? envelopeTextMaxWidth;

  /// Optional widget layered over the envelope front design.
  final Widget? envelopeFrontContent;
  final Duration animationDuration;

  /// Optional external [AnimatedEnvelopeController] driving the
  /// animation. When provided, the widget does not create or dispose a
  /// controller — the caller owns its lifecycle and can drive
  /// opening/closing programmatically (e.g. `controller.open()`).
  final AnimatedEnvelopeController? controller;

  /// Whether tapping a closed envelope starts the opening animation.
  final bool enableOpenGesture;

  /// Whether tapping a revealed letter starts the closing animation.
  final bool enableCloseGesture;

  /// Optionally wraps each animated letter to provide custom interactions,
  /// such as pinch-to-zoom. The builder receives the complete sheet widget.
  final Widget Function(Widget child)? letterGestureBuilder;

  /// Legacy gesture switch. When provided, its value overrides both
  /// [enableOpenGesture] and [enableCloseGesture].
  @Deprecated('Use enableOpenGesture and enableCloseGesture instead')
  final bool? enableGestures;

  /// Whether scale-based effects are enabled: the intro pop, the hover
  /// zoom and the letter's settle-scale. When false the widget only
  /// translates — no scaling anywhere.
  final bool enableScaleAnimations;

  /// Whether the letter travels to the center over the envelope after
  /// leaving it (the "camera move"). When false, the letter lifts out
  /// and unfolds in place, hovering just above the envelope.
  final bool moveLetterToCenter;

  /// Whether the widget's layout bounds expand vertically from [height]
  /// to [fullLetterHeight] once the letter emerges.
  ///
  /// When true (the default), surrounding layouts (such as a `ListView`
  /// or `Column`) make room for the unfolded sheet instead of overlapping,
  /// which shifts the envelope vertically within non-centered containers.
  /// When false, the widget keeps a fixed [width] x [height] layout box
  /// and lets the letter overflow without shifting the envelope. Note
  /// that pointer events are only delivered inside the layout bounds, so
  /// with this setting the overflowed parts of the letter (or of a
  /// multi-paper spread) do not receive gestures.
  final bool expandLayoutOnOpen;

  /// Optional vertical action buttons shown alongside an outer corner
  /// of the opened letter (animated in once the sheet finishes unfolding).
  ///
  /// Cannot be combined with overlapping [letters] (`letters.length > 1`
  /// and `letterSpread < 1.0`).
  final List<Widget>? letterActions;

  /// Which outer corner of the opened letter anchors [letterActions].
  final LetterActionBarAlignment letterActionBarAlignment;

  /// Horizontal gap between the letter's outer edge and [letterActions].
  final double letterActionBarSpacing;

  /// Vertical spacing between buttons inside [letterActions].
  final double letterActionSpacing;

  @override
  State<AnimatedEnvelopeWidget> createState() => _AnimatedEnvelopeWidgetState();
}

class _AnimatedEnvelopeWidgetState extends State<AnimatedEnvelopeWidget>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  static const _waxSealCurve = Interval(
    0.00,
    0.15,
    curve: Curves.easeInOutCubic,
  );
  static const _flapCurve = Interval(0.17, 0.33, curve: Curves.easeInOutCubic);

  /// The reveal portion of the timeline is split into one equal slot
  /// per paper; inside each slot the paper lifts out of the envelope,
  /// travels to center, then unfolds. Fractions are local to a slot.
  static const _revealStart = 0.35;
  static const _revealEnd = 0.97;
  static const _liftSlotEnd = 0.40;
  static const _centerSlotStart = 0.45;
  static const _centerSlotEnd = 0.70;
  static const _unfoldSlotStart = 0.75;

  static const _letterGap = 10.0;

  /// Small vertical cascade and tilt between spread papers so the row
  /// stays readable and doesn't look mechanically aligned.
  static const _paperStackSpacing = 8.0;
  static const _paperTiltStep = 0.02;

  /// Extra layout padding around a multi-paper spread so tilted corners
  /// stay within the Stack's hit-testable bounds.
  static const _spreadHorizontalPadding = 16.0;
  static const _spreadVerticalPadding = 24.0;

  late AnimatedEnvelopeController _controller;
  late final _ActionBarEntry _envelopeBar;
  final List<_ActionBarEntry> _letterBars = [];
  final OverlayPortalController _overlayController = OverlayPortalController();
  bool _ownsController = false;
  bool _isHovered = false;
  bool _hasOverlay = false;

  @override
  void initState() {
    super.initState();
    _assertNoActionsOnOverlappingLetters();
    _envelopeBar = _ActionBarEntry(vsync: this, onDismissed: _maybeHideOverlay);
    _syncBarControllers();
    _adoptController(widget.controller);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActionBarVisibility();
    });
  }

  void _assertNoActionsOnOverlappingLetters() {
    final letters = widget.letters;
    if (letters == null || letters.length <= 1 || widget.letterSpread >= 1.0) {
      return;
    }
    final hasEnvelopeActions =
        widget.letterActions != null && widget.letterActions!.isNotEmpty;
    final hasSheetActions = letters.any(
      (letter) =>
          (letter.actions != null && letter.actions!.isNotEmpty) ||
          letter.actionBarAlignment != null ||
          letter.actionBarSpacing != null ||
          letter.actionSpacing != null,
    );
    assert(
      !hasEnvelopeActions && !hasSheetActions,
      'Action bars cannot be used when multiple letters overlap '
      '(letterSpread < 1.0).',
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hasOverlay = Overlay.maybeOf(context, rootOverlay: true) != null;
  }

  void _adoptController(AnimatedEnvelopeController? controller) {
    if (controller != null) {
      _controller = controller;
      _ownsController = false;
    } else {
      _controller = AnimatedEnvelopeController(
        vsync: this,
        duration: widget.animationDuration,
      );
      _ownsController = true;
    }
    _controller.addListener(_syncActionBarVisibility);
  }

  void _syncBarControllers() {
    final targetCount = _letterSpecs.length;
    while (_letterBars.length < targetCount) {
      _letterBars.add(
        _ActionBarEntry(vsync: this, onDismissed: _maybeHideOverlay),
      );
    }
    while (_letterBars.length > targetCount) {
      _letterBars.removeLast().dispose();
    }
  }

  void _maybeHideOverlay() {
    if (!mounted || !_overlayController.isShowing) return;
    final anyActive =
        _envelopeBar.isActive || _letterBars.any((bar) => bar.isActive);
    if (!anyActive) {
      _overlayController.hide();
    }
  }

  void _syncActionBarVisibility() {
    final specs = _letterSpecs;
    final count = specs.length;
    final t = _controller.value;

    final envelopeActions = widget.letterActions;
    final hasEnvelopeActions =
        envelopeActions != null && envelopeActions.isNotEmpty;
    final lastUnfold = _slotPhase(count - 1, count, t, _unfoldSlotStart, 1.0);
    final showEnvelopeBar = hasEnvelopeActions && lastUnfold >= 0.75;
    _envelopeBar.setVisible(showEnvelopeBar);

    var anyVisible = showEnvelopeBar;
    for (var i = 0; i < count && i < _letterBars.length; i++) {
      final sheetActions = specs[i].actions;
      final hasSheetActions = sheetActions != null && sheetActions.isNotEmpty;
      final sheetUnfold = _slotPhase(i, count, t, _unfoldSlotStart, 1.0);
      final showSheetBar = hasSheetActions && sheetUnfold >= 0.75;
      _letterBars[i].setVisible(showSheetBar);
      if (showSheetBar) anyVisible = true;
    }

    if (anyVisible && _hasOverlay && !_overlayController.isShowing) {
      _overlayController.show();
    } else if (!anyVisible) {
      _maybeHideOverlay();
    }
  }

  @override
  void didUpdateWidget(AnimatedEnvelopeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _assertNoActionsOnOverlappingLetters();
    _syncBarControllers();
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_syncActionBarVisibility);
      if (_ownsController) _controller.dispose();
      _adoptController(widget.controller);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncActionBarVisibility();
      });
    } else if (_ownsController &&
        oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }

    if (oldWidget.letterActions != widget.letterActions ||
        oldWidget.letters != widget.letters) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncActionBarVisibility();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncActionBarVisibility);
    if (_ownsController) _controller.dispose();
    _envelopeBar.dispose();
    for (final bar in _letterBars) {
      bar.dispose();
    }
    super.dispose();
  }

  /// Effective list of papers: [AnimatedEnvelopeWidget.letters] when
  /// provided, otherwise a single paper built from the legacy
  /// single-letter parameters.
  List<EnvelopeLetter> get _letterSpecs {
    final letters = widget.letters;
    if (letters != null && letters.isNotEmpty) return letters;
    return [
      EnvelopeLetter(
        settings: widget.letterUiSettings,
        text: widget.letterText,
        richText: widget.letterRichText,
        textStyle: widget.letterTextStyle,
        textAlign: widget.letterTextAlign,
        content: widget.letterContent,
        contentMargin: widget.letterContentMargin,
      ),
    ];
  }

  /// Progress of one phase ([start]..[end], fractions of a letter's
  /// slot) for the paper at [index] out of [count] at timeline value
  /// [t].
  double _slotPhase(int index, int count, double t, double start, double end) {
    final slot = (_revealEnd - _revealStart) / count;
    final local = ((t - (_revealStart + index * slot)) / slot).clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(
      ((local - start) / (end - start)).clamp(0.0, 1.0),
    );
  }

  double _computeLetterOffsetY(double lift, double center, double fullHeight) {
    // hiddenDy: folded letter (bottom panel of its canvas) is centered inside
    // the envelope. stageDy: unfolded sheet clears the top of the envelope.
    final foldCount = (fullHeight / widget.height).ceil().clamp(1, 8);
    final foldedStackHeight = fullHeight / foldCount;
    final hiddenDy = (foldedStackHeight - fullHeight) / 2;
    final stageDy = -(widget.height + fullHeight) / 2 - _letterGap;

    var dy = lerpDouble(hiddenDy, stageDy, lift)!;
    if (widget.moveLetterToCenter) {
      dy = lerpDouble(dy, 0.0, center)!;
    }
    return dy;
  }

  Widget _buildLetterLayer({
    required EnvelopeLetter spec,
    required int index,
    required int count,
    required double lift,
    required double center,
    required double unfold,
    required bool visible,
    required bool attachEnvelopeActions,
    required bool mergeEnvelopeActions,
    required double maxFullHeight,
  }) {
    final canTapToClose =
        (widget.enableGestures ?? widget.enableCloseGesture) &&
        _controller.value > 0.85;
    final fullHeight = spec.fullHeight ?? widget.fullLetterHeight;

    // Papers spread out side by side once they reach the center so
    // each sheet stays readable; inside the envelope they stay aligned.
    final fan = count > 1 ? center : 0.0;
    final dx =
        (index - (count - 1) / 2) * widget.width * widget.letterSpread * fan;
    // Shorter sheets shift up so all top edges align in the spread.
    final dy =
        _computeLetterOffsetY(lift, center, fullHeight) +
        (-(maxFullHeight - fullHeight) / 2 + index * _paperStackSpacing) * fan;
    final letterScale = widget.enableScaleAnimations
        ? lerpDouble(0.94, 1.0, center)!
        : 1.0;
    final tilt = count > 1
        ? (index - (count - 1) / 2) * _paperTiltStep * fan
        : 0.0;
    final spreadWidth =
        widget.width * (1 + (count - 1) * widget.letterSpread) +
        _spreadHorizontalPadding;
    final spreadHeight =
        maxFullHeight +
        (count - 1) * _paperStackSpacing +
        _spreadVerticalPadding;
    final layerWidth = widget.expandLayoutOnOpen && count > 1
        ? spreadWidth
        : widget.width;
    final layerHeight = widget.expandLayoutOnOpen && count > 1
        ? spreadHeight
        : fullHeight;

    Widget letterBody = LetterWidget(
      settings: spec.settings ?? widget.letterUiSettings,
      width: widget.width,
      foldedHeight: widget.height,
      fullHeight: fullHeight,
      progress: unfold,
      drawRuledLines: widget.drawRuledLines,
      drawFoldCrease: widget.drawFoldCrease,
      text: spec.text,
      richText: spec.richText,
      textStyle: spec.textStyle,
      textAlign: spec.textAlign,
      content: spec.content,
      contentMargin: spec.contentMargin ?? widget.letterContentMargin,
      // Shadow fades in while the letter moves to center —
      // invisible inside the envelope so it doesn't show through.
      shadowOpacity: center.clamp(0.0, 1.0),
    );

    final letterGestureBuilder = widget.letterGestureBuilder;
    if (letterGestureBuilder != null) {
      letterBody = letterGestureBuilder(letterBody);
    }

    letterBody = _attachActionBars(
      letterBody: letterBody,
      spec: spec,
      sheetBar: index < _letterBars.length ? _letterBars[index] : null,
      attachEnvelopeActions: attachEnvelopeActions,
      mergeEnvelopeActions: mergeEnvelopeActions,
    );

    final letter = Visibility(
      key: ValueKey(index),
      maintainState: true,
      visible: visible,
      child: SizedBox(
        width: layerWidth,
        height: layerHeight,
        child: Center(
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scale: letterScale,
              child: Transform.rotate(
                angle: tilt,
                child: GestureDetector(
                  onTap: canTapToClose ? _controller.close : null,
                  child: letterBody,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.expandLayoutOnOpen) return letter;

    return SizedBox(
      key: ValueKey(index),
      width: widget.width,
      height: widget.height,
      child: OverflowBox(
        minWidth: widget.width,
        maxWidth: widget.width,
        minHeight: fullHeight,
        maxHeight: fullHeight,
        child: letter,
      ),
    );
  }

  bool _shouldMergeEnvelopeWithOuterSheet(List<EnvelopeLetter> specs) {
    final envelopeActions = widget.letterActions;
    if (envelopeActions == null || envelopeActions.isEmpty) return false;
    final outerIndex = widget.letterActionBarAlignment.isLeft
        ? 0
        : specs.length - 1;
    final outerSpec = specs[outerIndex];
    final outerActions = outerSpec.actions;
    if (outerActions == null || outerActions.isEmpty) return false;
    return (outerSpec.actionBarAlignment ?? widget.letterActionBarAlignment) ==
        widget.letterActionBarAlignment;
  }

  Widget _attachActionBars({
    required Widget letterBody,
    required EnvelopeLetter spec,
    required _ActionBarEntry? sheetBar,
    required bool attachEnvelopeActions,
    required bool mergeEnvelopeActions,
  }) {
    final envelopeActions = widget.letterActions;
    final hasEnvelopeActions =
        attachEnvelopeActions &&
        !mergeEnvelopeActions &&
        envelopeActions != null &&
        envelopeActions.isNotEmpty;
    final hasMergedEnvelopeActions =
        mergeEnvelopeActions &&
        envelopeActions != null &&
        envelopeActions.isNotEmpty;
    final sheetActions = spec.actions;
    final hasSheetActions =
        sheetBar != null && sheetActions != null && sheetActions.isNotEmpty;

    if (!hasEnvelopeActions && !hasSheetActions) return letterBody;

    if (_hasOverlay) {
      var target = letterBody;
      if (hasSheetActions) {
        target = CompositedTransformTarget(
          key: ValueKey(sheetBar.layerLink),
          link: sheetBar.layerLink,
          child: target,
        );
      }
      if (hasEnvelopeActions) {
        target = CompositedTransformTarget(
          key: ValueKey(_envelopeBar.layerLink),
          link: _envelopeBar.layerLink,
          child: target,
        );
      }
      return target;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        letterBody,
        if (hasSheetActions)
          _buildInlineActionBar(
            bar: sheetBar,
            actions: sheetActions,
            align: spec.actionBarAlignment ?? widget.letterActionBarAlignment,
            barSpacing: spec.actionBarSpacing ?? widget.letterActionBarSpacing,
            itemSpacing: spec.actionSpacing ?? widget.letterActionSpacing,
            outerBar: hasMergedEnvelopeActions ? _envelopeBar : null,
            outerActions: hasMergedEnvelopeActions ? envelopeActions : null,
            outerItemSpacing: widget.letterActionSpacing,
          ),
        if (hasEnvelopeActions)
          _buildInlineActionBar(
            bar: _envelopeBar,
            actions: envelopeActions,
            align: widget.letterActionBarAlignment,
            barSpacing: widget.letterActionBarSpacing,
            itemSpacing: widget.letterActionSpacing,
          ),
      ],
    );
  }

  Widget _buildInlineActionBar({
    required _ActionBarEntry bar,
    required List<Widget> actions,
    required LetterActionBarAlignment align,
    required double barSpacing,
    required double itemSpacing,
    _ActionBarEntry? outerBar,
    List<Widget>? outerActions,
    double? outerItemSpacing,
  }) {
    return Positioned(
      top: align.isTop ? 0.0 : null,
      bottom: align.isTop ? null : 0.0,
      right: align.isLeft ? widget.width + barSpacing : null,
      left: align.isLeft ? null : widget.width + barSpacing,
      child: _buildBarCluster(
        bar: bar,
        actions: actions,
        align: align,
        itemSpacing: itemSpacing,
        outerBar: outerBar,
        outerActions: outerActions,
        outerItemSpacing: outerItemSpacing,
      ),
    );
  }

  Widget _buildBarCluster({
    required _ActionBarEntry bar,
    required List<Widget> actions,
    required LetterActionBarAlignment align,
    required double itemSpacing,
    _ActionBarEntry? outerBar,
    List<Widget>? outerActions,
    double? outerItemSpacing,
  }) {
    final primary = _buildActionBarContent(
      bar: bar,
      actions: actions,
      align: align,
      itemSpacing: itemSpacing,
    );
    if (outerBar == null || outerActions == null || outerActions.isEmpty) {
      return primary;
    }

    final outer = _buildActionBarContent(
      bar: outerBar,
      actions: outerActions,
      align: align,
      itemSpacing: outerItemSpacing ?? itemSpacing,
    );
    final gap = SizedBox(width: outerItemSpacing ?? itemSpacing);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align.isTop
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: align.isLeft ? [outer, gap, primary] : [primary, gap, outer],
    );
  }

  Widget _buildActionBarContent({
    required _ActionBarEntry bar,
    required List<Widget> actions,
    required LetterActionBarAlignment align,
    required double itemSpacing,
  }) {
    return ListenableBuilder(
      listenable: bar,
      builder: (context, child) =>
          IgnorePointer(ignoring: !bar.visible, child: child),
      child: AnimatedLetterActionBar(
        animation: bar.animation,
        actions: actions,
        alignment: align,
        itemSpacing: itemSpacing,
      ),
    );
  }

  Widget _buildActionBarOverlay(BuildContext context) {
    final specs = _letterSpecs;
    final envelopeActions = widget.letterActions;
    final mergeWithOuter = _shouldMergeEnvelopeWithOuterSheet(specs);
    final outerIndex = widget.letterActionBarAlignment.isLeft
        ? 0
        : specs.length - 1;
    final followers = <Widget>[];

    for (var i = 0; i < specs.length && i < _letterBars.length; i++) {
      final sheetActions = specs[i].actions;
      if (sheetActions == null || sheetActions.isEmpty) continue;
      final attachOuterHere = mergeWithOuter && i == outerIndex;
      followers.add(
        _buildOverlayFollower(
          bar: _letterBars[i],
          actions: sheetActions,
          align: specs[i].actionBarAlignment ?? widget.letterActionBarAlignment,
          barSpacing:
              specs[i].actionBarSpacing ?? widget.letterActionBarSpacing,
          itemSpacing: specs[i].actionSpacing ?? widget.letterActionSpacing,
          outerBar: attachOuterHere ? _envelopeBar : null,
          outerActions: attachOuterHere ? envelopeActions : null,
          outerItemSpacing: widget.letterActionSpacing,
        ),
      );
    }

    if (!mergeWithOuter &&
        envelopeActions != null &&
        envelopeActions.isNotEmpty) {
      followers.add(
        _buildOverlayFollower(
          bar: _envelopeBar,
          actions: envelopeActions,
          align: widget.letterActionBarAlignment,
          barSpacing: widget.letterActionBarSpacing,
          itemSpacing: widget.letterActionSpacing,
        ),
      );
    }

    if (followers.isEmpty) return const SizedBox.shrink();
    return Stack(children: followers);
  }

  Widget _buildOverlayFollower({
    required _ActionBarEntry bar,
    required List<Widget> actions,
    required LetterActionBarAlignment align,
    required double barSpacing,
    required double itemSpacing,
    _ActionBarEntry? outerBar,
    List<Widget>? outerActions,
    double? outerItemSpacing,
  }) {
    final (targetAnchor, followerAnchor, dx) = switch (align) {
      LetterActionBarAlignment.topLeft => (
        Alignment.topLeft,
        Alignment.topRight,
        -barSpacing,
      ),
      LetterActionBarAlignment.topRight => (
        Alignment.topRight,
        Alignment.topLeft,
        barSpacing,
      ),
      LetterActionBarAlignment.bottomLeft => (
        Alignment.bottomLeft,
        Alignment.bottomRight,
        -barSpacing,
      ),
      LetterActionBarAlignment.bottomRight => (
        Alignment.bottomRight,
        Alignment.bottomLeft,
        barSpacing,
      ),
    };

    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: bar.layerLink,
        showWhenUnlinked: false,
        targetAnchor: targetAnchor,
        followerAnchor: followerAnchor,
        offset: Offset(dx, 0.0),
        child: _buildBarCluster(
          bar: bar,
          actions: actions,
          align: align,
          itemSpacing: itemSpacing,
          outerBar: outerBar,
          outerActions: outerActions,
          outerItemSpacing: outerItemSpacing,
        ),
      ),
    );
  }

  /// Orders layers to match physical depth:
  /// - Flap closed/swinging: back < papers < front < flap < seal.
  /// - Flap open, papers inside: back < flap < papers < front < seal.
  /// - Papers clear of the pocket: they move to the very front, in
  ///   reveal order so later papers paint above earlier ones.
  List<Widget> _buildOrderedLayers({
    required Widget back,
    required List<Widget> insideLetters,
    required List<Widget> outLetters,
    required Widget front,
    required Widget flap,
    required Widget seal,
    required bool flapOpen,
  }) {
    return [
      back,
      if (flapOpen) ...[
        flap,
        ...insideLetters,
        front,
        seal,
      ] else ...[
        ...insideLetters,
        front,
        flap,
        seal,
      ],
      ...outLetters,
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final content = AnimatedBuilder(
      animation: _controller.animation,
      builder: (context, _) {
        final t = _controller.value;
        final waxSealProgress = _waxSealCurve.transform(t);
        final flapProgress = _flapCurve.transform(t);
        final flapOpen = flapProgress > 0.98;

        final specs = _letterSpecs;
        final count = specs.length;
        // Anchor the envelope-level action bar to the outermost paper of the
        // spread so left alignments attach to the leftmost sheet and right
        // alignments attach to the rightmost sheet.
        final envelopeActionIndex = widget.letterActionBarAlignment.isLeft
            ? 0
            : count - 1;
        final mergeWithOuter = _shouldMergeEnvelopeWithOuterSheet(specs);
        final maxFullHeight = specs
            .map((spec) => spec.fullHeight ?? widget.fullLetterHeight)
            .reduce(max);
        final insideLetters = <Widget>[];
        final outLetters = <Widget>[];
        var anyPaperActive = false;
        for (var i = 0; i < count; i++) {
          final lift = _slotPhase(i, count, t, 0.0, _liftSlotEnd);
          final center = _slotPhase(
            i,
            count,
            t,
            _centerSlotStart,
            _centerSlotEnd,
          );
          final unfold = _slotPhase(i, count, t, _unfoldSlotStart, 1.0);
          if (lift > 0.001 || center > 0.001 || unfold > 0.001) {
            anyPaperActive = true;
          }
          final visible =
              lift > 0.001 ||
              center > 0.001 ||
              unfold > 0.001 ||
              flapProgress > 0.001;
          final letter = _buildLetterLayer(
            spec: specs[i],
            index: i,
            count: count,
            lift: lift,
            center: center,
            unfold: unfold,
            visible: visible,
            attachEnvelopeActions: i == envelopeActionIndex,
            mergeEnvelopeActions: i == envelopeActionIndex && mergeWithOuter,
            maxFullHeight: maxFullHeight,
          );
          // A paper joins the front-most group once its lift finishes,
          // matching the single-letter depth ordering.
          (lift > 0.98 ? outLetters : insideLetters).add(letter);
        }

        final layers = _buildOrderedLayers(
          back: EnvelopeBackWidget(
            uiSettings: widget.envelopeUISettings,
            width: widget.width,
            height: widget.height,
          ),
          insideLetters: insideLetters,
          outLetters: outLetters,
          front: EnvelopeFrontWidget(
            uiSettings: widget.envelopeUISettings,
            width: widget.width,
            height: widget.height,
            waxSealSize: widget.waxSealSize,
            waxSealProgress: waxSealProgress,
            text: widget.envelopeText,
            richText: widget.envelopeRichText,
            textStyle: widget.envelopeTextStyle,
            textAlign: widget.envelopeTextAlign,
            textOffset: widget.envelopeTextOffset,
            textSealSpacing: widget.envelopeTextSealSpacing,
            textMaxLines: widget.envelopeTextMaxLines,
            textOverflow: widget.envelopeTextOverflow,
            textMaxWidth: widget.envelopeTextMaxWidth,
            content: widget.envelopeFrontContent,
          ),
          flap: EnvelopeFlapWidget(
            uiSettings: widget.envelopeUISettings,
            width: widget.width,
            height: widget.height,
            progress: flapProgress,
          ),
          seal: WaxSealWidget(
            waxSealSize: widget.waxSealSize,
            waxSealPainter: widget.waxSealPainter,
            progress: waxSealProgress,
            width: widget.width,
            height: widget.height,
          ),
          flapOpen: flapOpen,
        );

        // Hit testing is gated by each RenderBox's bounds, so papers
        // painted outside the envelope's layout box (the horizontal
        // spread, tilt, and cascade) would not receive pointer events.
        // An invisible spacer grows the Stack's bounds to cover the
        // whole spread while any paper is out; it is omitted while the
        // envelope is closed so the layout keeps its sealed footprint.
        final Widget? spreadSpacer;
        if (widget.expandLayoutOnOpen && count > 1 && anyPaperActive) {
          spreadSpacer = SizedBox(
            width:
                widget.width * (1 + (count - 1) * widget.letterSpread) +
                _spreadHorizontalPadding,
            height:
                maxFullHeight +
                (count - 1) * _paperStackSpacing +
                _spreadVerticalPadding,
          );
        } else {
          spreadSpacer = null;
        }

        final legacyGestures = widget.enableGestures;
        final canTapToOpen =
            legacyGestures ?? (widget.enableOpenGesture && _controller.isClosed);
        final canTapToClose =
            (legacyGestures ?? widget.enableCloseGesture) &&
            _controller.value > 0.85;
        final onTap = legacyGestures == null
            ? (canTapToOpen ? _controller.open : null)
            : (legacyGestures ? _controller.toggle : null);
        return GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            cursor: (canTapToOpen || canTapToClose) && _isHovered
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: AnimatedScale(
              scale: widget.enableScaleAnimations && _isHovered ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [...layers, ?spreadSpacer],
              ),
            ),
          ),
        );
      },
    );

    if (!_hasOverlay) return content;

    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: _buildActionBarOverlay,
      child: content,
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _ActionBarEntry extends ChangeNotifier {
  _ActionBarEntry({
    required TickerProvider vsync,
    required VoidCallback onDismissed,
  }) : animation = AnimationController(
         vsync: vsync,
         duration: const Duration(milliseconds: 260),
         reverseDuration: const Duration(milliseconds: 160),
       ) {
    animation.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && !visible) {
        onDismissed();
      }
    });
  }

  final AnimationController animation;
  final LayerLink layerLink = LayerLink();
  bool visible = false;

  bool get isActive => visible || animation.status != AnimationStatus.dismissed;

  void setVisible(bool next) {
    if (next == visible) return;
    visible = next;
    if (next) {
      animation.forward();
    } else {
      animation.reverse();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }
}
