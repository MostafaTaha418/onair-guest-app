import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lifts a Scaffold's bottom bar above the on-screen keyboard. A bar placed in
/// `bottomNavigationBar` otherwise stays at the screen edge, behind it.
///
/// When the room left over is shorter than the bar (landscape, large text) the
/// bar scrolls, keeping its end, where the send button is, in view. Inside a
/// Scaffold body the keyboard inset is already removed, so this changes nothing.
final class AboveKeyboard extends StatelessWidget {
  const AboveKeyboard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final open = keyboard > 0;
    final room =
        MediaQuery.sizeOf(context).height -
        keyboard -
        MediaQuery.paddingOf(context).top -
        kToolbarHeight;
    // The same widgets with and without the keyboard: a different tree would
    // rebuild the bar, and a rebuilt text field closes the keyboard it opened.
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: open ? math.max(room, 0) : double.infinity,
        ),
        child: SingleChildScrollView(
          reverse: true,
          physics: open ? null : const NeverScrollableScrollPhysics(),
          // Closed, the bar keeps its shadow above itself.
          clipBehavior: open ? Clip.hardEdge : Clip.none,
          child: child,
        ),
      ),
    );
  }
}
