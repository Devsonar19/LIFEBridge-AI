import 'package:flutter/material.dart';

/// Ensures reduced-motion preferences are honored when running animations.
Duration effectiveAnimationDuration(BuildContext context, Duration base) {
  if (MediaQuery.disableAnimationsOf(context)) {
    return Duration.zero;
  }
  return base;
}

/// Ensures at least 48x48 dp interactive hit target for WCAG AA compliance.
Widget minTouchTarget({
  required Widget child,
  String? semanticLabel,
  bool isButton = true,
}) {
  final Widget constrained = ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    child: child,
  );
  if (semanticLabel == null) return constrained;
  return Semantics(
    label: semanticLabel,
    button: isButton,
    child: constrained,
  );
}
