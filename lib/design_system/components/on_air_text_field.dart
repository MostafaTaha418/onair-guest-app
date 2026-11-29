import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';

final class OnAirTextField extends StatelessWidget {
  const OnAirTextField({
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.enabled = true,
    this.textInputAction,
    this.obscureText = false,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.prefixIcon,
    this.suffix,
    this.pill = false,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.hintMaxLines,
    this.maxLengthEnforcement,
    this.buildCounter,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool enabled;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool pill;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final int? hintMaxLines;

  /// `none` turns [maxLength] into a hint that never blocks typing.
  final MaxLengthEnforcement? maxLengthEnforcement;
  final InputCounterWidgetBuilder? buildCounter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(pill ? 36 : Dimens.radiusField),
      borderSide: BorderSide(color: color),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          enabled: enabled,
          textInputAction: textInputAction,
          obscureText: obscureText,
          autofillHints: autofillHints,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          maxLength: maxLength,
          maxLines: maxLines,
          minLines: minLines,
          maxLengthEnforcement: maxLengthEnforcement,
          buildCounter: buildCounter,
          style: context.textStyles.input.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            labelText: pill ? null : label,
            hintText: pill ? (label ?? hint) : hint,
            hintMaxLines: hintMaxLines,
            floatingLabelBehavior: pill
                ? FloatingLabelBehavior.never
                : FloatingLabelBehavior.auto,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, color: colors.textSecondary, size: 22),
            suffixIcon: suffix,
            contentPadding: pill
                ? const EdgeInsets.symmetric(horizontal: 22, vertical: 21)
                : null,
            hintStyle: context.textStyles.placeholder.copyWith(
              color: colors['placeholder'],
            ),
            filled: true,
            fillColor: colors['inputFill'],
            border: border(colors['inputBorder']),
            enabledBorder: border(colors['inputBorder']),
            focusedBorder: border(colors['inputFocus']),
            errorBorder: border(colors['inputError']),
            focusedErrorBorder: border(colors['inputErrorFocus']),
            errorText: errorText,
            errorMaxLines: 3,
            errorStyle: TextStyle(color: colors.errorText),
          ),
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            label: errorText,
            child: const SizedBox.shrink(),
          ),
      ],
    );
  }
}
