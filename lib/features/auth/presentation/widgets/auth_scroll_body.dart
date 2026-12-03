import 'package:flutter/material.dart';
import 'package:on_air/design_system/tokens/dimens.dart';

/// The scrolling body shared by the account entry screens: a centred column
/// capped at 480dp with 28dp side gutters. An optional [footer] sits at the
/// bottom edge when the content is short and scrolls after the content when
/// it is tall (large text, open keyboard, landscape).
final class AuthScrollBody extends StatelessWidget {
  const AuthScrollBody({
    required this.topSpace,
    required this.children,
    this.footer,
    super.key,
  });

  final double topSpace;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                28,
                topSpace,
                28,
                footer == null ? Dimens.space32 : 0,
              ),
              sliver: SliverList(delegate: SliverChildListDelegate(children)),
            ),
            if (footer != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      28,
                      Dimens.space16,
                      28,
                      Dimens.space12,
                    ),
                    child: footer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
