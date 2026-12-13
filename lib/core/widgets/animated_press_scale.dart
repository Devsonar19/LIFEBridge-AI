import 'package:flutter/material.dart';

/// Smooth `120ms` ease-out hover-lift and active press-scale micro-interaction
/// wrapper that honors reduced-motion preferences without intercepting taps.
class AnimatedPressScale extends StatefulWidget {
  /// Creates an animated hover/press wrapper around [child].
  const AnimatedPressScale({
    super.key,
    required this.child,
    this.enabled = true,
  });

  /// Interactive widget receiving hover lift and press-down spring motion.
  final Widget child;

  /// Disables hover and press motion when false (e.g. disabled buttons).
  final bool enabled;

  @override
  State<AnimatedPressScale> createState() => _AnimatedPressScaleState();
}

class _AnimatedPressScaleState extends State<AnimatedPressScale> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Duration duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 120);

    final double scale = (!widget.enabled || reduceMotion)
        ? 1.0
        : (_pressed ? 0.97 : 1.0);
    final Offset slideOffset = (!widget.enabled || reduceMotion)
        ? Offset.zero
        : (_hovered && !_pressed ? const Offset(0, -0.04) : Offset.zero);

    return MouseRegion(
      onEnter: widget.enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: widget.enabled
          ? (_) => setState(() {
              _hovered = false;
              _pressed = false;
            })
          : null,
      child: Listener(
        onPointerDown: widget.enabled
            ? (_) => setState(() => _pressed = true)
            : null,
        onPointerUp: widget.enabled
            ? (_) => setState(() => _pressed = false)
            : null,
        onPointerCancel: widget.enabled
            ? (_) => setState(() => _pressed = false)
            : null,
        child: AnimatedSlide(
          offset: slideOffset,
          duration: duration,
          curve: Curves.easeOut,
          child: AnimatedScale(
            scale: scale,
            duration: duration,
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
