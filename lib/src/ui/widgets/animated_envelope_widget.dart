import 'dart:ui' show lerpDouble;

import 'package:envelope/envelope.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:envelope/src/ui/widgets/letter_action_bar.dart';
import 'package:flutter/widgets.dart';

class AnimatedEnvelopeWidget extends StatefulWidget {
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
    this.envelopeText,
    this.envelopeRichText,
    this.envelopeTextStyle,
    this.envelopeTextAlign = TextAlign.center,
    this.envelopeTextOffset,
    this.envelopeTextSealSpacing = EnvelopeFrontPainter.defaultTextSealSpacing,
    this.envelopeTextMaxLines,
    this.envelopeTextOverflow,
    this.envelopeTextMaxWidth,
    this.animationDuration = const Duration(milliseconds: 3800),
    this.controller,
    this.enableGestures = true,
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
       );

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
  final Duration animationDuration;

  /// Optional external [AnimatedEnvelopeController] driving the
  /// animation. When provided, the widget does not create or dispose a
  /// controller — the caller owns its lifecycle and can drive
  /// opening/closing programmatically (e.g. `controller.open()`).
  final AnimatedEnvelopeController? controller;

  /// Whether tap gestures are enabled: tapping the envelope toggles the
  /// animation and tapping the revealed letter closes it. When false,
  /// the widget is driven only by [controller] (or stays static).
  final bool enableGestures;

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
  /// and lets the letter overflow without shifting the envelope.
  final bool expandLayoutOnOpen;

  /// Optional vertical action buttons shown alongside an outer corner
  /// of the opened letter (animated in once the sheet finishes unfolding).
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
  static const _liftCurve = Interval(0.35, 0.55, curve: Curves.easeInOutCubic);
  static const _centerCurve = Interval(
    0.55,
    0.70,
    curve: Curves.easeInOutCubic,
  );
  static const _unfoldCurve = Interval(
    0.72,
    0.97,
    curve: Curves.easeInOutCubic,
  );

  static const _letterGap = 10.0;

  late AnimatedEnvelopeController _controller;
  late final AnimationController _barController;
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _letterLayerLink = LayerLink();
  bool _ownsController = false;
  bool _isHovered = false;
  bool _actionsVisible = false;
  bool _hasOverlay = false;

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 160),
    )..addStatusListener(_handleBarStatus);
    _adoptController(widget.controller);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActionBarVisibility();
    });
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

  void _handleBarStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.dismissed &&
        !_actionsVisible &&
        _overlayController.isShowing) {
      _overlayController.hide();
    }
  }

  void _syncActionBarVisibility() {
    final actions = widget.letterActions;
    final hasActions = actions != null && actions.isNotEmpty;
    final shouldShow = hasActions && _controller.value >= 0.92;
    if (shouldShow == _actionsVisible) return;

    _actionsVisible = shouldShow;
    if (shouldShow) {
      if (_hasOverlay && !_overlayController.isShowing) {
        _overlayController.show();
      }
      _barController.forward();
    } else {
      _barController.reverse();
    }
  }

  @override
  void didUpdateWidget(AnimatedEnvelopeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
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

    if (oldWidget.letterActions != widget.letterActions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncActionBarVisibility();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncActionBarVisibility);
    if (_ownsController) _controller.dispose();
    _barController.removeStatusListener(_handleBarStatus);
    _barController.dispose();
    super.dispose();
  }

  double _computeLetterOffsetY(double lift, double center) {
    // hiddenDy: folded letter (bottom panel of its canvas) is centered inside
    // the envelope. stageDy: unfolded sheet clears the top of the envelope.
    final foldCount = (widget.fullLetterHeight / widget.height).ceil().clamp(
      1,
      8,
    );
    final foldedStackHeight = widget.fullLetterHeight / foldCount;
    final hiddenDy = (foldedStackHeight - widget.fullLetterHeight) / 2;
    final stageDy = -(widget.height + widget.fullLetterHeight) / 2 - _letterGap;

    var dy = lerpDouble(hiddenDy, stageDy, lift)!;
    if (widget.moveLetterToCenter) {
      dy = lerpDouble(dy, 0.0, center)!;
    }
    return dy;
  }

  Widget _buildLetterLayer({
    required double dy,
    required double letterScale,
    required double center,
    required double unfold,
    required bool visible,
  }) {
    final canTapToClose = widget.enableGestures && _controller.value > 0.85;
    final actions = widget.letterActions;
    final hasActions = actions != null && actions.isNotEmpty;

    Widget letterBody = LetterWidget(
      settings: widget.letterUiSettings,
      width: widget.width,
      foldedHeight: widget.height,
      fullHeight: widget.fullLetterHeight,
      progress: unfold,
      drawRuledLines: widget.drawRuledLines,
      drawFoldCrease: widget.drawFoldCrease,
      text: widget.letterText,
      richText: widget.letterRichText,
      textStyle: widget.letterTextStyle,
      textAlign: widget.letterTextAlign,
      content: widget.letterContent,
      // Shadow fades in while the letter moves to center —
      // invisible inside the envelope so it doesn't show through.
      shadowOpacity: center.clamp(0.0, 1.0),
    );

    if (hasActions) {
      if (_hasOverlay) {
        letterBody = CompositedTransformTarget(
          link: _letterLayerLink,
          child: letterBody,
        );
      } else {
        final align = widget.letterActionBarAlignment;
        letterBody = Stack(
          clipBehavior: Clip.none,
          children: [
            letterBody,
            Positioned(
              top: align.isTop ? 0.0 : null,
              bottom: align.isTop ? null : 0.0,
              right: align.isLeft
                  ? widget.width + widget.letterActionBarSpacing
                  : null,
              left: align.isLeft
                  ? null
                  : widget.width + widget.letterActionBarSpacing,
              child: IgnorePointer(
                ignoring: !_actionsVisible,
                child: AnimatedLetterActionBar(
                  animation: _barController,
                  actions: actions,
                  alignment: align,
                  itemSpacing: widget.letterActionSpacing,
                ),
              ),
            ),
          ],
        );
      }
    }

    final letter = Visibility(
      maintainState: true,
      visible: visible,
      child: GestureDetector(
        onTap: canTapToClose ? _controller.close : null,
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: letterScale, child: letterBody),
        ),
      ),
    );

    if (widget.expandLayoutOnOpen) return letter;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: OverflowBox(
        minWidth: widget.width,
        maxWidth: widget.width,
        minHeight: widget.fullLetterHeight,
        maxHeight: widget.fullLetterHeight,
        child: letter,
      ),
    );
  }

  Widget _buildActionBarOverlay(BuildContext context) {
    final actions = widget.letterActions;
    if (actions == null || actions.isEmpty) return const SizedBox.shrink();

    final align = widget.letterActionBarAlignment;
    final (targetAnchor, followerAnchor, dx) = switch (align) {
      LetterActionBarAlignment.topLeft => (
        Alignment.topLeft,
        Alignment.topRight,
        -widget.letterActionBarSpacing,
      ),
      LetterActionBarAlignment.topRight => (
        Alignment.topRight,
        Alignment.topLeft,
        widget.letterActionBarSpacing,
      ),
      LetterActionBarAlignment.bottomLeft => (
        Alignment.bottomLeft,
        Alignment.bottomRight,
        -widget.letterActionBarSpacing,
      ),
      LetterActionBarAlignment.bottomRight => (
        Alignment.bottomRight,
        Alignment.bottomLeft,
        widget.letterActionBarSpacing,
      ),
    };

    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _letterLayerLink,
        showWhenUnlinked: false,
        targetAnchor: targetAnchor,
        followerAnchor: followerAnchor,
        offset: Offset(dx, 0.0),
        child: IgnorePointer(
          ignoring: !_actionsVisible,
          child: AnimatedLetterActionBar(
            animation: _barController,
            actions: actions,
            alignment: align,
            itemSpacing: widget.letterActionSpacing,
          ),
        ),
      ),
    );
  }

  /// Orders layers to match physical depth:
  /// - Flap closed/swinging: back < letter < front < flap < seal.
  /// - Flap open, letter inside: back < flap < letter < front < seal.
  /// - Letter clear of the pocket: letter moves to the very front.
  List<Widget> _buildOrderedLayers({
    required Widget back,
    required Widget letter,
    required Widget front,
    required Widget flap,
    required Widget seal,
    required bool flapOpen,
    required bool letterOut,
  }) {
    return [
      back,
      if (flapOpen) ...[
        flap,
        if (!letterOut) letter,
        front,
        seal,
      ] else ...[
        if (!letterOut) letter,
        front,
        flap,
        seal,
      ],
      if (letterOut) letter,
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
        final lift = _liftCurve.transform(t);
        final center = _centerCurve.transform(t);
        final unfold = _unfoldCurve.transform(t);

        final dy = _computeLetterOffsetY(lift, center);
        final letterScale = widget.enableScaleAnimations
            ? lerpDouble(0.94, 1.0, center)!
            : 1.0;

        final flapOpen = flapProgress > 0.98;
        final letterOut = lift > 0.98;
        final letterVisible =
            lift > 0.001 ||
            center > 0.001 ||
            unfold > 0.001 ||
            flapProgress > 0.001;

        final layers = _buildOrderedLayers(
          back: EnvelopeBackWidget(
            uiSettings: widget.envelopeUISettings,
            width: widget.width,
            height: widget.height,
          ),
          letter: _buildLetterLayer(
            dy: dy,
            letterScale: letterScale,
            center: center,
            unfold: unfold,
            visible: letterVisible,
          ),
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
          letterOut: letterOut,
        );

        return GestureDetector(
          onTap: widget.enableGestures ? _controller.toggle : null,
          child: MouseRegion(
            cursor: widget.enableGestures && _isHovered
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
                children: layers,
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
