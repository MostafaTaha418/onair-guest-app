import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/time/relative_time.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

void main() {
  final now = DateTime.utc(2026, 11, 29, 12);
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  String ago(Duration elapsed, AppLocalizations l10n) =>
      relativeTimeLabel(now.subtract(elapsed), now, l10n);

  test('Arabic counts one, two, a few and many correctly', () {
    expect(ago(const Duration(days: 1), ar), 'من يوم');
    expect(ago(const Duration(days: 2), ar), 'من يومين');
    expect(ago(const Duration(days: 6), ar), 'من 6 أيام');
    expect(ago(const Duration(days: 7), ar), 'من أسبوع');
    expect(ago(const Duration(days: 14), ar), 'من أسبوعين');
    expect(ago(const Duration(days: 21), ar), 'من 3 أسابيع');
  });

  test('English uses the singular for one', () {
    expect(ago(const Duration(days: 1), en), '1 day ago');
    expect(ago(const Duration(days: 3), en), '3 days ago');
    expect(ago(const Duration(days: 7), en), '1 week ago');
  });

  test('shorter spans and the future are in the app language', () {
    expect(ago(const Duration(seconds: 20), ar), ar.notificationsJustNow);
    expect(ago(-const Duration(minutes: 5), ar), ar.notificationsJustNow);
    expect(ago(const Duration(hours: 3), ar), ar.notificationsHoursAgo(3));
    expect(ago(const Duration(hours: 3), ar), isNot(contains('h')));
  });
}
