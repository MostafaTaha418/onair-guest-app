import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

/// Text a person wrote. It reads in its own direction, so an English sentence
/// keeps its punctuation in an Arabic screen and the other way round.
final class UserText extends StatelessWidget {
  const UserText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    textDirection: _directionOf(text),
  );

  static final _letter = RegExp(r'\p{L}', unicode: true);

  /// Null (digits or symbols only) follows the screen.
  static TextDirection? _directionOf(String text) {
    if (!_letter.hasMatch(text)) return null;
    return intl.Bidi.detectRtlDirectionality(text)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  /// Keeps [part] in one piece inside a longer line of another direction
  /// (Unicode first-strong isolate).
  static String isolate(String part) => '\u2068$part\u2069';
}
