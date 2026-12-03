/// The public legal pages on the OnAir website (Arabic at the root, English
/// under `/en/`). The sign-in screens link to them directly, so they work even
/// before `app_config` carries the URLs.
abstract final class LegalPages {
  static const _host = 'on-air.website';

  static Uri terms(String languageCode) => _page(languageCode, 'terms');

  static Uri privacy(String languageCode) => _page(languageCode, 'privacy');

  static Uri _page(String languageCode, String page) => Uri(
    scheme: 'https',
    host: _host,
    path: languageCode == 'en' ? '/en/$page/' : '/$page/',
  );
}
