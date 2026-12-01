abstract final class AppRoutes {
  static const home = '/home';
  static const search = '/search';
  static const bookings = '/bookings';
  static const favorites = '/favorites';
  static const account = '/account';

  /// «تغيير رقم الهاتف» (S005 US6); the redirect already treats it as an
  /// account screen for incomplete sessions.
  static const accountPhone = '/account/phone';
  static const accountSecurity = '/account/security';
  static const accountPassword = '/account/security/password';
  static const accountNotifications = '/account/notifications';
  static const accountDelete = '/account/delete';

  /// The full-screen notice a `suspended`/`deleted` account sees on
  /// account-gated routes (review fix 6).
  static const accountSuspended = '/account-suspended';
  static const splash = '/splash';
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const otp = '/auth/otp';
  static const completeProfile = '/auth/complete-profile';
  static const forgotPassword = '/auth/forgot-password';
  static const newPassword = '/auth/new-password';
  static const notAvailable = '/not-available';
  static const updateRequired = '/update-required';

  static const propertyPattern = '/property/:id';
  static const propertyGalleryPattern = '/property/:id/gallery';
  static const propertyReviewsPattern = '/property/:id/reviews';
  static const searchResults = '/search/results';
  static const filterResults = '/filter-results';

  /// Browsing one area's listings from Home. It lives above the shell so Back
  /// returns to Home, unlike `/search/results`, which stays on the Search tab.
  static const areaResults = '/area-results';
  static const homeAreas = '/home/areas';
  static const homeToday = '/home/today';
  static const homeNewest = '/home/newest';
  static const bookingEntryPattern = '/book/:propertyId/dates';
  static const bookingVerifyPattern = '/book/:propertyId/verify';
  static const bookingSummaryPattern = '/book/:propertyId/summary';
  static const notifications = '/notifications';
  static const supportNew = '/support/new';
  static const support = '/support';
  static const supportFaq = '/support/faq';
  static const bookingDetailsPattern = '/bookings/:id';
  static const remainingPaymentPattern = '/bookings/:id/remaining-payment';
  static const cashConfirmPattern = '/bookings/:id/cash-confirm';
  static const receiptPattern = '/bookings/:id/receipts/:paymentId';
  static const cancelBookingPattern = '/bookings/:id/cancel';
  static const damageClaimPattern = '/bookings/:id/damage-claim/:claimId';
  static const damageClaimResolverPattern = '/damage-claims/:claimId';
  static const bookingReviewPattern = '/bookings/:id/review';
  static const supportCasePattern = '/support/:caseId';

  /// The plain path of the payment-return location (the builder below adds
  /// the navigation-hint query).
  static const paymentReturnPath = '/payment/return';

  static final _uuidV4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static final _property = RegExp(r'^/property/([^/]+)$');
  static final _propertyGallery = RegExp(r'^/property/([^/]+)/gallery$');
  static final _propertyReviews = RegExp(r'^/property/([^/]+)/reviews$');
  static final _bookingEntry = RegExp(r'^/book/([^/]+)/dates$');
  static final _bookingVerify = RegExp(r'^/book/([^/]+)/verify$');
  static final _bookingSummary = RegExp(r'^/book/([^/]+)/summary$');
  static final _bookingDetails = RegExp(r'^/bookings/([^/]+)$');
  static final _remainingPayment = RegExp(
    r'^/bookings/([^/]+)/remaining-payment$',
  );
  static final _cashConfirm = RegExp(r'^/bookings/([^/]+)/cash-confirm$');
  static final _receipt = RegExp(
    r'^/bookings/([^/]+)/receipts/([^/]+)$',
  );
  static final _cancelBooking = RegExp(r'^/bookings/([^/]+)/cancel$');
  static final _damageClaim = RegExp(
    r'^/bookings/([^/]+)/damage-claim/([^/]+)$',
  );
  static final _damageClaimResolver = RegExp(r'^/damage-claims/([^/]+)$');
  static final _bookingReview = RegExp(r'^/bookings/([^/]+)/review$');
  static final _supportCase = RegExp(r'^/support/([^/]+)$');

  static bool isRegisteredLocation(String? location) {
    final uri = location == null ? null : Uri.tryParse(location);
    if (uri == null ||
        uri.scheme.isNotEmpty ||
        uri.hasAuthority ||
        uri.fragment.isNotEmpty ||
        !uri.path.startsWith('/') ||
        uri.path.startsWith('//')) {
      return false;
    }
    const staticPaths = {
      home,
      search,
      bookings,
      favorites,
      account,
      accountPhone,
      accountSecurity,
      accountPassword,
      accountNotifications,
      accountDelete,
      splash,
      login,
      register,
      otp,
      completeProfile,
      forgotPassword,
      newPassword,
      notAvailable,
      updateRequired,
      searchResults,
      filterResults,
      areaResults,
      homeAreas,
      homeToday,
      homeNewest,
      supportNew,
      support,
      supportFaq,
      notifications,
      paymentReturnPath,
    };
    return staticPaths.contains(uri.path) || _validDynamicPath(uri.path);
  }

  static bool isAuthLocation(String location) =>
      switch (Uri.tryParse(location)?.path) {
        login ||
        register ||
        otp ||
        completeProfile ||
        forgotPassword ||
        newPassword => true,
        _ => false,
      };

  static bool requiresAccount(String location) {
    final path = Uri.tryParse(location)?.path;
    if (path == bookings ||
        path == favorites ||
        path == account ||
        path == accountPhone ||
        path == accountSecurity ||
        path == accountPassword ||
        path == accountNotifications ||
        path == accountDelete ||
        path == support) {
      return true;
    }
    if (path == supportNew || path == notifications) return true;
    return path != null &&
        (_validMatch(_bookingDetails, path) ||
            _validMatch(_remainingPayment, path) ||
            _validMatch(_cashConfirm, path) ||
            _validMatch(_receipt, path, idCount: 2) ||
            _validMatch(_cancelBooking, path) ||
            _validMatch(_damageClaim, path, idCount: 2) ||
            _validMatch(_damageClaimResolver, path) ||
            _validMatch(_bookingReview, path) ||
            _validMatch(_supportCase, path) ||
            _validMatch(_bookingEntry, path) ||
            _validMatch(_bookingVerify, path) ||
            _validMatch(_bookingSummary, path) ||
            path == paymentReturnPath);
  }

  static bool isLinkablePath(String path) =>
      path == searchResults ||
      path == paymentReturnPath ||
      _validMatch(_property, path) ||
      _validMatch(_bookingDetails, path) ||
      _validMatch(_remainingPayment, path) ||
      _validMatch(_cashConfirm, path) ||
      _validMatch(_receipt, path, idCount: 2) ||
      _validMatch(_damageClaim, path, idCount: 2) ||
      _validMatch(_damageClaimResolver, path) ||
      _validMatch(_bookingReview, path) ||
      _validMatch(_supportCase, path);

  static bool _validDynamicPath(String path) =>
      _validMatch(_property, path) ||
      _validMatch(_propertyGallery, path) ||
      _validMatch(_propertyReviews, path) ||
      _validMatch(_bookingEntry, path) ||
      _validMatch(_bookingVerify, path) ||
      _validMatch(_bookingSummary, path) ||
      _validMatch(_bookingDetails, path) ||
      _validMatch(_remainingPayment, path) ||
      _validMatch(_cashConfirm, path) ||
      _validMatch(_receipt, path, idCount: 2) ||
      _validMatch(_cancelBooking, path) ||
      _validMatch(_damageClaim, path, idCount: 2) ||
      _validMatch(_damageClaimResolver, path) ||
      _validMatch(_bookingReview, path) ||
      _validMatch(_supportCase, path);

  // -- Builders for in-app navigation ---------------------------------------

  static String property(String id) => '/property/$id';
  static String propertyGallery(String id) => '/property/$id/gallery';
  static String propertyReviews(String id) => '/property/$id/reviews';
  static String bookingEntry(String propertyId) => '/book/$propertyId/dates';
  static String bookingVerify(
    String propertyId, {
    required String returnTo,
  }) => '/book/$propertyId/verify?returnTo=$returnTo';
  static String bookingSummary(String propertyId) =>
      '/book/$propertyId/summary';
  static String bookingDetails(String id) => '/bookings/$id';
  static String remainingPayment(String id) =>
      '/bookings/$id/remaining-payment';
  static String cashConfirm(String id) => '/bookings/$id/cash-confirm';
  static String receipt(String id, String paymentId) =>
      '/bookings/$id/receipts/$paymentId';
  static String cancelBooking(String id) => '/bookings/$id/cancel';
  static String bookingReview(String id) => '/bookings/$id/review';
  static String damageClaim(String id, String claimId) =>
      '/bookings/$id/damage-claim/$claimId';
  static String damageClaimResolver(String claimId) =>
      '/damage-claims/$claimId';
  static String bookingDetailsFocus(String id, String focus) =>
      '/bookings/$id?focus=$focus';
  static String paymentReturn({String? bookingId}) => bookingId == null
      ? paymentReturnPath
      : '$paymentReturnPath?booking=$bookingId';
  static String bookingsTab(String tab) => '/bookings?tab=$tab';
  static String areaResultsFor(String locationId) =>
      Uri(path: areaResults, queryParameters: {'loc': locationId}).toString();
  static String supportCase(String id) => '/support/$id';

  /// Where back leads from a screen that was opened with nothing under it (a
  /// deep link, a notification or `go`). Null for the tabs, for sign-in (its
  /// destination depends on where the guest came from) and for the screens
  /// that must not be backed out of.
  static String? parentOf(String path) =>
      switch (path.split('/').skip(1).toList()) {
        ['property', _] => home,
        ['book', final propertyId, _] => property(propertyId),
        ['bookings', _] || ['damage-claims', _] => bookings,
        ['bookings', final id, ...] => bookingDetails(id),
        ['payment', 'return'] => bookings,
        ['support'] => account,
        // A visitor reads the FAQ too, and support itself needs an account.
        ['support', 'faq'] => home,
        ['support', _] => support,
        ['account', 'security', 'password'] => accountSecurity,
        ['account', _] => account,
        ['favorites'] ||
        ['filter-results'] ||
        ['area-results'] ||
        ['home', _] ||
        ['not-available'] => home,
        ['auth', 'register'] || ['auth', 'forgot-password'] => login,
        ['auth', 'new-password'] => forgotPassword,
        _ => null,
      };

  static bool _validMatch(RegExp pattern, String path, {int idCount = 1}) {
    final match = pattern.firstMatch(path);
    if (match == null) return false;
    for (var index = 1; index <= idCount; index++) {
      if (!_uuidV4.hasMatch(match.group(index)!)) return false;
    }
    return true;
  }

  /// Public for the link parser and the notification router: only UUID v4
  /// identifiers from links and payloads are used (Constitution IV).
  static bool isUuidV4(String value) => _uuidV4.hasMatch(value);
}
