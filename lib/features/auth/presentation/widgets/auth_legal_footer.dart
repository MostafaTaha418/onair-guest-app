import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/core/config/legal_pages.dart';
import 'package:on_air/core/payments/in_app_browser.dart';
import 'package:on_air/design_system/theme/on_air_theme.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// «بتسجيلك في التطبيق أنت توافق على الشروط والأحكام وسياسة الخصوصية».
/// The two link labels open the website pages in the in-app browser.
final class AuthLegalFooter extends StatefulWidget {
  const AuthLegalFooter({super.key});

  @override
  State<AuthLegalFooter> createState() => _AuthLegalFooterState();
}

final class _AuthLegalFooterState extends State<AuthLegalFooter> {
  static const _termsMark = '';
  static const _privacyMark = '';

  late final TapGestureRecognizer _terms;
  late final TapGestureRecognizer _privacy;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _terms = TapGestureRecognizer()..onTap = () => _open(terms: true);
    _privacy = TapGestureRecognizer()..onTap = () => _open(terms: false);
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  Future<void> _open({required bool terms}) async {
    // A second tap while the browser is still opening is ignored.
    if (_opening) return;
    _opening = true;
    final language = Localizations.localeOf(context).languageCode;
    final url = terms
        ? LegalPages.terms(language)
        : LegalPages.privacy(language);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failure = AppLocalizations.of(context).authLegalOpenFailed;
    try {
      await context.read<InAppBrowser>().open(url, bookingId: '');
    } on Object {
      messenger?.showSnackBar(SnackBar(content: Text(failure)));
    } finally {
      _opening = false;
    }
  }

  /// A link label never wraps in the middle: its spaces do not break lines.
  static String _unbreakable(String label) => label.replaceAll(' ', ' ');

  List<InlineSpan> _spans(AppLocalizations l10n, TextStyle linkStyle) {
    final sentence = l10n.authLegalConsent(_termsMark, _privacyMark);
    final spans = <InlineSpan>[];
    final buffer = StringBuffer();
    void flush() {
      if (buffer.isEmpty) return;
      spans.add(TextSpan(text: buffer.toString()));
      buffer.clear();
    }

    for (final unit in sentence.characters) {
      switch (unit) {
        case _termsMark:
          flush();
          spans.add(
            TextSpan(
              text: _unbreakable(l10n.authLegalTerms),
              style: linkStyle,
              recognizer: _terms,
            ),
          );
        case _privacyMark:
          flush();
          spans.add(
            TextSpan(
              text: _unbreakable(l10n.authLegalPrivacy),
              style: linkStyle,
              recognizer: _privacy,
            ),
          );
        default:
          buffer.write(unit);
      }
    }
    flush();
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final base = context.textStyles.legalNote.copyWith(
      color: colors.textSecondary,
    );
    final link = base.copyWith(
      color: colors['textAccent'],
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: colors['textAccent'],
    );
    return Text.rich(
      key: const ValueKey('auth-legal-footer'),
      TextSpan(style: base, children: _spans(l10n, link)),
      textAlign: TextAlign.center,
    );
  }
}
