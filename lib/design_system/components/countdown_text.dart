import 'package:flutter/material.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';

/// Announces its child once a wait ends: the control that replaces a countdown
/// («resend») would otherwise appear in silence (specs/008 FR-020).
final class AnnounceWhenReady extends StatefulWidget {
  const AnnounceWhenReady({
    required this.ready,
    required this.child,
    super.key,
  });

  final bool ready;
  final Widget child;

  @override
  State<AnnounceWhenReady> createState() => _AnnounceWhenReadyState();
}

final class _AnnounceWhenReadyState extends State<AnnounceWhenReady> {
  /// A control that was ready from the start has nothing to announce.
  late bool _waited = !widget.ready;

  @override
  Widget build(BuildContext context) {
    if (!widget.ready) _waited = true;
    return Semantics(
      liveRegion: widget.ready && _waited,
      child: widget.child,
    );
  }
}

/// A countdown that rebuilds only its own text (Constitution VIII): the
/// `StreamBuilder` sits inside a `RepaintBoundary`, so the screen never
/// rebuilds on a tick.
final class CountdownText extends StatelessWidget {
  const CountdownText({
    required this.remaining,
    required this.format,
    this.style,
    this.builder,
    super.key,
  });

  final Stream<Duration> remaining;
  final String Function(Duration) format;
  final TextStyle? style;

  /// Draws each tick itself instead of one [Text] from [format], for a
  /// countdown that styles the time apart from the words around it.
  final Widget Function(BuildContext context, Duration remaining)? builder;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: StreamBuilder<Duration>(
      stream: remaining,
      builder: (context, snapshot) {
        final left = snapshot.data;
        if (left == null) return const SizedBox.shrink();
        // The ticks stay silent; the end is announced (specs/008 FR-020).
        return Semantics(
          liveRegion: left == Duration.zero,
          child:
              builder?.call(context, left) ??
              Text(
                format(left),
                style:
                    style ??
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.textPrimary,
                    ),
              ),
        );
      },
    ),
  );
}
