import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Gives a screen that has nothing under it a way back.
///
/// A deep link, a notification or `go` replaces the whole stack, so the app
/// bar would show no back button and the system back would close the app. While
/// its route is the first one, this registers a local history entry on it: the
/// app bar shows its normal back button, and any pop (that button, the system
/// back or `context.pop()`) goes to [parent]. A screen pushed on top of
/// another is left alone.
final class ParentBack extends StatefulWidget {
  const ParentBack({required this.parent, required this.child, super.key});

  final String parent;
  final Widget child;

  @override
  State<ParentBack> createState() => _ParentBackState();
}

final class _ParentBackState extends State<ParentBack> {
  LocalHistoryEntry? _entry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_entry != null || route == null || !route.isFirst) return;
    final entry = _entry = LocalHistoryEntry(onRemove: _openParent);
    // A route cannot change its history while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && route.isActive) route.addLocalHistoryEntry(entry);
    });
  }

  void _openParent() {
    // The navigator is in the middle of the pop that removed the entry.
    scheduleMicrotask(() {
      if (mounted) context.go(widget.parent);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
