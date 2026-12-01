import 'package:flutter/material.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/design_system/motion/app_motion.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/design_system/tokens/dimens.dart';
import 'package:on_air/design_system/typography/on_air_text_styles.dart';

/// A question that opens its answer. One node that says whether it is open:
/// the framework's expansion tile put a separate «collapsed» stop before every
/// question on Android (specs/008 A11Y-31).
final class FaqTile extends StatefulWidget {
  const FaqTile({required this.question, required this.answer, super.key});

  final String question;
  final String answer;

  @override
  State<FaqTile> createState() => _FaqTileState();
}

final class _FaqTileState extends State<FaqTile> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      // Two nodes: merged into the card, the answer was read before the
      // question.
      semanticContainer: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              expanded: _open,
              child: ListTile(
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: Dimens.space16,
                ),
                title: Text(
                  widget.question,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.onAirExtraBold,
                ),
                trailing: AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: duration,
                  curve: AppMotion.curve,
                  child: Icon(AppIcons.expandMore, color: colors.textSecondary),
                ),
                onTap: () => setState(() => _open = !_open),
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      Dimens.space16,
                      0,
                      Dimens.space16,
                      Dimens.space16,
                    ),
                    child: Semantics(
                      container: true,
                      child: Text(widget.answer),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
