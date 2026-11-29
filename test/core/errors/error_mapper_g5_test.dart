import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/errors/error_message.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

void main() {
  const cases = <String, (ErrorCode, String)>{
    'CHECKOUT_NOT_CONFIRMED': (
      ErrorCode.checkoutNotConfirmed,
      'reviewCheckoutNotConfirmed',
    ),
    'ALREADY_REVIEWED': (ErrorCode.alreadyReviewed, 'reviewAlreadySubmitted'),
    'COMMENT_TOO_LONG': (ErrorCode.commentTooLong, 'reviewCommentTooLong'),
    'COMMENT_TOO_SHORT': (ErrorCode.commentTooShort, 'reviewCommentTooShort'),
  };

  test('maps every review error code', () {
    for (final entry in cases.entries) {
      final error = ErrorMapper.fromCode(entry.key);
      expect(error.code, entry.value.$1, reason: entry.key);
      expect(error.messageKey, entry.value.$2, reason: entry.key);
      expect(ErrorMapper.hasCode(entry.key), isTrue, reason: entry.key);
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('renders the localized review messages ($locale)', () {
      final l10n = lookupAppLocalizations(locale);
      final expected = <String, String>{
        'CHECKOUT_NOT_CONFIRMED': l10n.reviewCheckoutNotConfirmed,
        'ALREADY_REVIEWED': l10n.reviewAlreadySubmitted,
        'COMMENT_TOO_LONG': l10n.reviewCommentTooLong,
        'COMMENT_TOO_SHORT': l10n.reviewCommentTooShort,
      };
      for (final entry in expected.entries) {
        expect(
          apiErrorMessage(ErrorMapper.fromCode(entry.key), l10n),
          entry.value,
          reason: entry.key,
        );
      }
    });
  }
}
