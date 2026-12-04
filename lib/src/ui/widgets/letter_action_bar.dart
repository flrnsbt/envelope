import 'package:flutter/widgets.dart';

/// Which outer corner of the opened letter holds the vertical action bar.
enum LetterActionBarAlignment {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight;

  bool get isLeft => this == topLeft || this == bottomLeft;
  bool get isTop => this == topLeft || this == topRight;
}

/// Stationery-styled circular icon button designed for [AnimatedEnvelopeWidget.letterActions].
class LetterActionButton extends StatefulWidget {
  const LetterActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.backgroundColor = const Color(0xFFFFFDF8),
    this.borderColor = const Color(0xFFD6C8B0),
    this.iconColor = const Color(0xFF3B3128),
    this.shadowColor = const Color(0x261E160D),
    this.size = 40.0,
    this.iconSize = 20.0,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final Color shadowColor;
  final double size;
  final double iconSize;

  @override
  State<LetterActionButton> createState() => _LetterActionButtonState();
}

class _LetterActionButtonState extends State<LetterActionButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final scale = !enabled
        ? 1.0
        : _isPressed
        ? 0.94
        : (_isHovered ? 1.08 : 1.0);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: enabled
              ? () => setState(() => _isPressed = false)
              : null,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: Opacity(
              opacity: enabled ? 1.0 : 0.45,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.borderColor, width: 1.1),
                  boxShadow: [
                    BoxShadow(
                      color: widget.shadowColor,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  widget.icon,
                  size: widget.iconSize,
                  color: widget.iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical column of action buttons with staggered entrance animation.
class AnimatedLetterActionBar extends StatelessWidget {
  const AnimatedLetterActionBar({
    super.key,
    required this.animation,
    required this.actions,
    required this.alignment,
    this.itemSpacing = 8.0,
  });

  final Animation<double> animation;
  final List<Widget> actions;
  final LetterActionBarAlignment alignment;
  final double itemSpacing;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    final count = actions.length;
    final slideSign = alignment.isLeft ? 1.0 : -1.0;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final children = <Widget>[];
        for (var i = 0; i < count; i++) {
          final orderIndex = alignment.isTop ? i : (count - 1 - i);
          final start = count == 1 ? 0.0 : (orderIndex / count) * 0.45;
          final end = (start + 0.55).clamp(0.0, 1.0);
          final t = Curves.easeOutCubic.transform(
            ((animation.value - start) / (end - start)).clamp(0.0, 1.0),
          );

          children.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: i == count - 1 ? 0.0 : itemSpacing,
              ),
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(slideSign * 14.0 * (1.0 - t), 0.0),
                  child: Transform.scale(
                    scale: 0.85 + 0.15 * t,
                    child: actions[i],
                  ),
                ),
              ),
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: children,
        );
      },
    );
  }
}
