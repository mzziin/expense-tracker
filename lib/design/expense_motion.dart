import 'package:flutter/material.dart';

abstract final class ExpenseMotion {
  static const press = Duration(milliseconds: 150);
  static const change = Duration(milliseconds: 200);
  static const enter = Duration(milliseconds: 250);
  static const exit = Duration(milliseconds: 180);

  static const ease = Curves.easeOutCubic;
  static const close = Curves.easeInCubic;

  static bool enabled(BuildContext context) =>
      !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

  static Duration duration(BuildContext context, Duration value) =>
      enabled(context) ? value : Duration.zero;

  static AnimationStyle overlay(BuildContext context) => enabled(context)
      ? const AnimationStyle(
          duration: enter,
          reverseDuration: exit,
          curve: ease,
          reverseCurve: close,
        )
      : AnimationStyle.noAnimation;

  static AnimationStyle expansion(BuildContext context) => enabled(context)
      ? const AnimationStyle(duration: change, curve: ease, reverseCurve: close)
      : AnimationStyle.noAnimation;

  static ChipAnimationStyle chips(BuildContext context) {
    final speed = duration(context, press);
    return ChipAnimationStyle(
      selectAnimation: AnimationStyle(duration: speed, reverseDuration: speed),
      enableAnimation: AnimationStyle(duration: speed, reverseDuration: speed),
    );
  }

  static Widget pressContent(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    if (!enabled(context)) return child ?? const SizedBox.shrink();
    return AnimatedScale(
      scale: states.contains(WidgetState.pressed) ? .95 : 1,
      duration: press,
      curve: ease,
      child: child,
    );
  }
}

/// Fades the small, replaceable content without shifting sibling controls.
class MotionSwap extends StatelessWidget {
  const MotionSwap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ExpenseMotion.enabled(context)) return child;
    return AnimatedSwitcher(
      duration: ExpenseMotion.change,
      reverseDuration: ExpenseMotion.exit,
      switchInCurve: ExpenseMotion.ease,
      switchOutCurve: ExpenseMotion.close,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          for (final outgoing in previous)
            Positioned.fill(
              key: outgoing.key,
              child: IgnorePointer(child: ExcludeSemantics(child: outgoing)),
            ),
          ?current,
        ],
      ),
      child: child,
    );
  }
}
