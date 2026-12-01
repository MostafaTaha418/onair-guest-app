import 'package:intl/intl.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// How long ago [date] was, in the app's language: minutes up to four weeks,
/// then the Cairo date.
String relativeTimeLabel(DateTime date, DateTime now, AppLocalizations l10n) {
  final elapsed = now.difference(date);
  if (elapsed.isNegative || elapsed.inMinutes < 1) {
    return l10n.notificationsJustNow;
  }
  if (elapsed.inHours < 1) {
    return l10n.notificationsMinutesAgo(elapsed.inMinutes);
  }
  if (elapsed.inDays < 1) {
    return l10n.notificationsHoursAgo(elapsed.inHours);
  }
  if (elapsed.inDays < 7) return l10n.notificationsDaysAgo(elapsed.inDays);
  if (elapsed.inDays < 28) {
    return l10n.notificationsWeeksAgo(elapsed.inDays ~/ 7);
  }
  return DateFormat(
    'd MMM – HH:mm',
    l10n.localeName,
  ).format(CairoTime.inCairo(date));
}

/// [relativeTimeLabel] for a screen reader: the visible minute and hour labels
/// are abbreviations it would spell out.
String relativeTimeSpoken(DateTime date, DateTime now, AppLocalizations l10n) {
  final elapsed = now.difference(date);
  if (elapsed.inMinutes >= 1 && elapsed.inHours < 1) {
    return l10n.notificationsMinutesAgoSpoken(elapsed.inMinutes);
  }
  if (elapsed.inHours >= 1 && elapsed.inDays < 1) {
    return l10n.notificationsHoursAgoSpoken(elapsed.inHours);
  }
  return relativeTimeLabel(date, now, l10n);
}
