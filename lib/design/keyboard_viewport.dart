import 'package:flutter/material.dart';

/// Resizes an overlay with the platform keyboard without an extra animation.
class KeyboardViewport extends StatelessWidget {
  const KeyboardViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child,
      ),
    );
  }
}
