import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';

final class OnAirTextField extends StatefulWidget {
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
    this.labelAbove = false,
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

  /// Puts [label] over the field, where it wraps: inside the field a long one
  /// is cut. It still names the field to a screen reader.
  final bool labelAbove;
  final int? minLines;
  final int? hintMaxLines;

  /// `none` turns [maxLength] into a hint that never blocks typing.
  final MaxLengthEnforcement? maxLengthEnforcement;
  final InputCounterWidgetBuilder? buildCounter;

  @override
  State<OnAirTextField> createState() => _OnAirTextFieldState();
}

/// Keeps a field named once it holds text: a hint that is the only name of a
/// field disappears with the first character (specs/008 FR-020).
final class FilledFieldName extends StatelessWidget {
  const FilledFieldName({
    required this.controller,
    required this.name,
    required this.child,
    super.key,
  });

  final TextEditingController controller;

  /// Null leaves the field named by its own decoration.
  final String? name;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        // The empty field is named by its visible hint: naming it here too
        // would say it twice.
        builder: (context, value, child) => Semantics(
          label: value.text.isEmpty ? null : name,
          child: child,
        ),
        child: child,
      );
}

final class _OnAirTextFieldState extends State<OnAirTextField> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void didUpdateWidget(OnAirTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.errorText;
    // Where announcements are supported (iOS) the framework does not mark the
    // error as a live region, so it is announced here. Android hears the
    // framework's live region; a second one said the error twice.
    if (error != null &&
        error != oldWidget.errorText &&
        MediaQuery.supportsAnnounceOf(context)) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        error,
        Directionality.of(context),
      ).ignore();
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(
        widget.pill ? 36 : Dimens.radiusField,
      ),
      borderSide: BorderSide(color: color),
    );
    final above = widget.labelAbove ? widget.label : null;
    final field = FilledFieldName(
      controller: _controller,
      name: widget.pill ? (widget.label ?? widget.hint) : null,
      child: TextField(
        controller: _controller,
        keyboardType: widget.keyboardType,
        enabled: widget.enabled,
        textInputAction: widget.textInputAction,
        obscureText: widget.obscureText,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        maxLength: widget.maxLength,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        maxLengthEnforcement: widget.maxLengthEnforcement,
        buildCounter: widget.buildCounter,
        style: context.textStyles.input.copyWith(color: colors.textPrimary),
        decoration: InputDecoration(
          labelText: widget.pill || above != null ? null : widget.label,
          hintText: widget.pill ? (widget.label ?? widget.hint) : widget.hint,
          hintMaxLines: widget.hintMaxLines,
          floatingLabelBehavior: widget.pill
              ? FloatingLabelBehavior.never
              : FloatingLabelBehavior.auto,
          prefixIcon: widget.prefixIcon == null
              ? null
              : Icon(widget.prefixIcon, color: colors.textSecondary, size: 22),
          suffixIcon: widget.suffix,
          contentPadding: widget.pill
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
          errorText: widget.errorText,
          errorMaxLines: 3,
          errorStyle: TextStyle(color: colors.errorText),
        ),
      ),
    );
    if (above == null) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read once, as the field's name.
        ExcludeSemantics(
          child: Text(
            above,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: Dimens.space8),
        Semantics(label: above, child: field),
      ],
    );
  }
}
