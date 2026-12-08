import 'package:flutter/material.dart';

abstract final class ExpenseMotion {
  static const enter = Duration(milliseconds: 200);
  static const exit = Duration(milliseconds: 160);
  static const ease = Curves.easeOutCubic;

  static bool enabled(BuildContext context) =>
      !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

  static Duration duration(BuildContext context, Duration value) =>
      enabled(context) ? value : Duration.zero;

  static AnimationStyle overlay(BuildContext context) => enabled(context)
      ? const AnimationStyle(
          duration: enter,
          reverseDuration: exit,
          curve: ease,
          reverseCurve: Curves.easeInCubic,
        )
      : AnimationStyle.noAnimation;

  static AnimationStyle expansion(BuildContext context) => enabled(context)
      ? const AnimationStyle(
          duration: Duration(milliseconds: 180),
          curve: ease,
          reverseCurve: Curves.easeInCubic,
        )
      : AnimationStyle.noAnimation;
}
