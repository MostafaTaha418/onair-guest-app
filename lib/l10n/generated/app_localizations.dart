import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'OnAir'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @bookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get bookings;

  /// No description provided for @favorites.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get favorites;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get account;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بيك'**
  String get welcome;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get retry;

  /// No description provided for @emptyState.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بيانات لعرضها دلوقتي.'**
  String get emptyState;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل'**
  String get loading;

  /// No description provided for @offline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت.'**
  String get offline;

  /// No description provided for @referenceNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم المرجع: {ref}'**
  String referenceNumber(String ref);

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get phoneNumber;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @verificationCode.
  ///
  /// In ar, this message translates to:
  /// **'كود التأكيد'**
  String get verificationCode;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الكود'**
  String get sendCode;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول مرة أخرى.'**
  String get errorUnauthenticated;

  /// No description provided for @authPhoneCountryNotSupported.
  ///
  /// In ar, this message translates to:
  /// **'حاليًا ندعم أرقام الموبايل المصرية فقط. تقدر تسجّل بالبريد الإلكتروني.'**
  String get authPhoneCountryNotSupported;

  /// No description provided for @authOtpInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الكود غير صحيح. راجع الرسالة وجرّب تاني.'**
  String get authOtpInvalid;

  /// No description provided for @authOtpExpired.
  ///
  /// In ar, this message translates to:
  /// **'الكود انتهت صلاحيته. اطلب كود جديد.'**
  String get authOtpExpired;

  /// No description provided for @authRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير. جرّب تاني بعد {time}.'**
  String authRateLimited(String time);

  /// No description provided for @errorValidationFailed.
  ///
  /// In ar, this message translates to:
  /// **'راجع البيانات المكتوبة.'**
  String get errorValidationFailed;

  /// No description provided for @authTermsChanged.
  ///
  /// In ar, this message translates to:
  /// **'الشروط اتحدّثت. راجعها ووافق عليها للمتابعة.'**
  String get authTermsChanged;

  /// No description provided for @authProfileIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بياناتك للمتابعة.'**
  String get authProfileIncomplete;

  /// No description provided for @appUpdateRequired.
  ///
  /// In ar, this message translates to:
  /// **'لازم تحدّث التطبيق للمتابعة.'**
  String get appUpdateRequired;

  /// No description provided for @bookingPhoneNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'أكّد رقم موبايلك قبل الحجز.'**
  String get bookingPhoneNotVerified;

  /// No description provided for @bookingEmailNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'أكّد بريدك قبل الحجز.'**
  String get bookingEmailNotVerified;

  /// No description provided for @bookingDatesUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ دي مش متاحة.'**
  String get bookingDatesUnavailable;

  /// No description provided for @bookingGuestsExceeded.
  ///
  /// In ar, this message translates to:
  /// **'عدد الضيوف أكبر من المسموح.'**
  String get bookingGuestsExceeded;

  /// No description provided for @bookingQuoteExpired.
  ///
  /// In ar, this message translates to:
  /// **'السعر اتحدّث. راجع الملخص من جديد.'**
  String get bookingQuoteExpired;

  /// No description provided for @propertyNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'الشقة دي مش متاحة حاليًا.'**
  String get propertyNotAvailable;

  /// No description provided for @errorActionNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'الإجراء ده مش متاح دلوقتي.'**
  String get errorActionNotAllowed;

  /// No description provided for @stayCollectorNotAuthorized.
  ///
  /// In ar, this message translates to:
  /// **'الشخص ده مش مفوّض يستلم فلوس للشقة دي. متسلّمش كاش وكلّم OnAir.'**
  String get stayCollectorNotAuthorized;

  /// No description provided for @errorUnexpected.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة غير متوقعة. رقم المرجع: {ref}'**
  String errorUnexpected(String ref);

  /// No description provided for @errorNoConnection.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت.'**
  String get errorNoConnection;

  /// No description provided for @errorUnexpectedNoRef.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة غير متوقعة. جرّب تاني.'**
  String get errorUnexpectedNoRef;

  /// No description provided for @listSeparator.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// No description provided for @errorCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء العملية.'**
  String get errorCancelled;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة.'**
  String get authInvalidCredentials;

  /// No description provided for @authCodeSent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا لك كود التأكيد.'**
  String get authCodeSent;

  /// No description provided for @authRecoverySent.
  ///
  /// In ar, this message translates to:
  /// **'لو البريد مسجّل، هتوصلك رسالة الاستعادة.'**
  String get authRecoverySent;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @notAvailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح حاليًا'**
  String get notAvailable;

  /// No description provided for @searchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ البحث عن مكان إقامتك.'**
  String get searchEmpty;

  /// No description provided for @bookingsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتك هتظهر هنا.'**
  String get bookingsEmpty;

  /// No description provided for @favoritesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الأماكن المفضلة هتظهر هنا.'**
  String get favoritesEmpty;

  /// No description provided for @favoriteAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إلى المفضلة'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المفضلة'**
  String get favoriteRemove;

  /// No description provided for @favoriteSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديث المفضلة. جرّب مرة أخرى.'**
  String get favoriteSaveFailed;

  /// No description provided for @favoriteAddedAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'اتضافت للمفضلة'**
  String get favoriteAddedAnnouncement;

  /// No description provided for @favoriteRemovedAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'اتشالت من المفضلة'**
  String get favoriteRemovedAnnouncement;

  /// No description provided for @favoritesLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المفضلة. جرّب مرة أخرى.'**
  String get favoritesLoadFailed;

  /// No description provided for @favoritesUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متاحة حاليًا'**
  String get favoritesUnavailable;

  /// No description provided for @actionRateStay.
  ///
  /// In ar, this message translates to:
  /// **'قيّم إقامتك'**
  String get actionRateStay;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم إقامتك'**
  String get reviewTitle;

  /// No description provided for @reviewPrompt.
  ///
  /// In ar, this message translates to:
  /// **'إيه رأيك في إقامتك؟'**
  String get reviewPrompt;

  /// No description provided for @reviewStarLabel.
  ///
  /// In ar, this message translates to:
  /// **'{rating} من 5'**
  String reviewStarLabel(int rating);

  /// No description provided for @reviewCommentLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعليقك (اختياري)'**
  String get reviewCommentLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In ar, this message translates to:
  /// **'احكي لنا عن المكان والنظافة والاستضافة.'**
  String get reviewCommentHint;

  /// No description provided for @reviewCommentCounter.
  ///
  /// In ar, this message translates to:
  /// **'{count}/{max} حرف'**
  String reviewCommentCounter(int count, int max);

  /// No description provided for @reviewSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get reviewSubmit;

  /// No description provided for @reviewThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا! هيظهر تقييمك بعد المراجعة'**
  String get reviewThanks;

  /// No description provided for @reviewYourReview.
  ///
  /// In ar, this message translates to:
  /// **'تقييمك'**
  String get reviewYourReview;

  /// No description provided for @reviewStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get reviewStatusPending;

  /// No description provided for @reviewStatusPublished.
  ///
  /// In ar, this message translates to:
  /// **'منشور'**
  String get reviewStatusPublished;

  /// No description provided for @reviewStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'غير مقبول'**
  String get reviewStatusRejected;

  /// No description provided for @reviewBackToBooking.
  ///
  /// In ar, this message translates to:
  /// **'ارجع للحجز'**
  String get reviewBackToBooking;

  /// No description provided for @reviewCheckoutNotConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تقيّم بعد تأكيد انتهاء إقامتك.'**
  String get reviewCheckoutNotConfirmed;

  /// No description provided for @reviewAlreadySubmitted.
  ///
  /// In ar, this message translates to:
  /// **'قيّمت الإقامة دي قبل كده.'**
  String get reviewAlreadySubmitted;

  /// No description provided for @reviewCommentTooLong.
  ///
  /// In ar, this message translates to:
  /// **'التعليق أطول من المسموح. اختصره وجرّب تاني.'**
  String get reviewCommentTooLong;

  /// No description provided for @reviewCommentTooShort.
  ///
  /// In ar, this message translates to:
  /// **'التعليق قصير. زوّده أو سيبه فاضي.'**
  String get reviewCommentTooShort;

  /// No description provided for @accountEmpty.
  ///
  /// In ar, this message translates to:
  /// **'بيانات حسابك هتظهر هنا.'**
  String get accountEmpty;

  /// No description provided for @authLoginTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بيك في OnAir'**
  String get authLoginTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك'**
  String get authRegisterTitle;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم موبايل مصري صحيح من 11 رقم.'**
  String get authPhoneInvalid;

  /// No description provided for @authEmailComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل بالبريد الإلكتروني هيتاح قريبًا.'**
  String get authEmailComingSoon;

  /// No description provided for @authTermsPrefix.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة أنت توافق على'**
  String get authTermsPrefix;

  /// No description provided for @terms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacy;

  /// No description provided for @authNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'لسه معندكش حساب؟'**
  String get authNoAccount;

  /// No description provided for @authHasAccount.
  ///
  /// In ar, this message translates to:
  /// **'عندك حساب بالفعل؟'**
  String get authHasAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authCreateAccount;

  /// No description provided for @authCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود التأكيد'**
  String get authCodeTitle;

  /// No description provided for @authCodeDescription.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا كود من 6 أرقام إلى {phone}'**
  String authCodeDescription(String phone);

  /// No description provided for @authResend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الكود'**
  String get authResend;

  /// No description provided for @authResendIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {time}'**
  String authResendIn(String time);

  /// No description provided for @authCompleteProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بياناتك'**
  String get authCompleteProfileTitle;

  /// No description provided for @authNameInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الاسم لازم يكون من حرفين إلى 80 حرف.'**
  String get authNameInvalid;

  /// No description provided for @authAcceptTerms.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط والأحكام وسياسة الخصوصية'**
  String get authAcceptTerms;

  /// No description provided for @authTermsRequired.
  ///
  /// In ar, this message translates to:
  /// **'لازم توافق على الشروط للمتابعة.'**
  String get authTermsRequired;

  /// Small line at the bottom of sign-in and sign-up; the two placeholders are the link labels.
  ///
  /// In ar, this message translates to:
  /// **'بتسجيلك في التطبيق أنت توافق على {terms} و{privacy}'**
  String authLegalConsent(String terms, String privacy);

  /// No description provided for @authLegalTerms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get authLegalTerms;

  /// No description provided for @authLegalPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get authLegalPrivacy;

  /// No description provided for @authLegalOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح الصفحة. جرّب تاني.'**
  String get authLegalOpenFailed;

  /// No description provided for @authWaitSeconds.
  ///
  /// In ar, this message translates to:
  /// **'{seconds} ثانية'**
  String authWaitSeconds(int seconds);

  /// No description provided for @authEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريد إلكتروني صحيح.'**
  String get authEmailInvalid;

  /// No description provided for @authFieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'الحقل ده مطلوب.'**
  String get authFieldRequired;

  /// No description provided for @authCodeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود التأكيد.'**
  String get authCodeRequired;

  /// No description provided for @authCodeIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود كاملًا من 6 أرقام.'**
  String get authCodeIncomplete;

  /// No description provided for @authPasswordRule.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل، بينهم حرف ورقم'**
  String get authPasswordRule;

  /// No description provided for @authPasswordWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيفة'**
  String get authPasswordWeak;

  /// No description provided for @authPasswordMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get authPasswordMedium;

  /// No description provided for @authPasswordStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوية'**
  String get authPasswordStrong;

  /// No description provided for @authForgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get authForgotPassword;

  /// No description provided for @authRecoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة المرور'**
  String get authRecoveryTitle;

  /// No description provided for @authRecoveryDescription.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدك وسنبعت لك كود الاستعادة.'**
  String get authRecoveryDescription;

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور جديدة'**
  String get authNewPasswordTitle;

  /// No description provided for @authNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كلمة المرور'**
  String get authNewPassword;

  /// No description provided for @authChangeEmail.
  ///
  /// In ar, this message translates to:
  /// **'تغيير البريد الإلكتروني'**
  String get authChangeEmail;

  /// No description provided for @authEmailNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'غير مؤكد'**
  String get authEmailNotVerified;

  /// No description provided for @authVerifyNow.
  ///
  /// In ar, this message translates to:
  /// **'أكد الآن'**
  String get authVerifyNow;

  /// No description provided for @authEmailStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة البريد الإلكتروني'**
  String get authEmailStatus;

  /// No description provided for @authSignUpWithEmail.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب بالبريد'**
  String get authSignUpWithEmail;

  /// No description provided for @authSignInWithEmail.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول بالبريد'**
  String get authSignInWithEmail;

  /// No description provided for @authClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get authClose;

  /// Title of the blocking update-required screen.
  ///
  /// In ar, this message translates to:
  /// **'تحديث مطلوب'**
  String get updateRequiredTitle;

  /// Button on the update-required screen that opens the store listing.
  ///
  /// In ar, this message translates to:
  /// **'حدّث التطبيق'**
  String get updateRequiredStoreButton;

  /// No description provided for @homeHello.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا'**
  String get homeHello;

  /// No description provided for @homeSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على شقة: المكان، التاريخ، الضيوف'**
  String get homeSearchHint;

  /// No description provided for @homeAreasTitle.
  ///
  /// In ar, this message translates to:
  /// **'مناطق ووجهات'**
  String get homeAreasTitle;

  /// No description provided for @homeSuggestedTitle.
  ///
  /// In ar, this message translates to:
  /// **'متاح من اليوم'**
  String get homeSuggestedTitle;

  /// No description provided for @propertyViewDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get propertyViewDetails;

  /// No description provided for @propertyAvailableBadge.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get propertyAvailableBadge;

  /// No description provided for @propertyAvailableTonight.
  ///
  /// In ar, this message translates to:
  /// **'متاح الليلة'**
  String get propertyAvailableTonight;

  /// No description provided for @propertyBookedTonight.
  ///
  /// In ar, this message translates to:
  /// **'محجوز الليلة'**
  String get propertyBookedTonight;

  /// No description provided for @homeNewestTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحدث الشقق'**
  String get homeNewestTitle;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجزك الجاي'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'حجز مؤكد'**
  String get homeUpcomingConfirmed;

  /// No description provided for @homeEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش شقق ظاهرة دلوقتي. جرّب تبحث في مكان أو تواريخ مختلفة.'**
  String get homeEmpty;

  /// No description provided for @homeSectionError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل {section}. حاول مرة أخرى.'**
  String homeSectionError(String section);

  /// No description provided for @homeEmptyAction.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن شقة'**
  String get homeEmptyAction;

  /// No description provided for @areaListingCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش شقق} =1{شقة واحدة} =2{شقتين} few{{count} شقق} many{{count} شقة} other{{count} شقة}}'**
  String areaListingCount(int count);

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get searchTitle;

  /// No description provided for @searchLocationLabel.
  ///
  /// In ar, this message translates to:
  /// **'المكان'**
  String get searchLocationLabel;

  /// No description provided for @searchLocationHint.
  ///
  /// In ar, this message translates to:
  /// **'محافظة، مدينة أو منطقة'**
  String get searchLocationHint;

  /// No description provided for @searchAnyLocation.
  ///
  /// In ar, this message translates to:
  /// **'كل الأماكن'**
  String get searchAnyLocation;

  /// No description provided for @searchNoLocationMatches.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أماكن بالاسم ده.'**
  String get searchNoLocationMatches;

  /// No description provided for @searchDatesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ'**
  String get searchDatesLabel;

  /// No description provided for @searchDatesHint.
  ///
  /// In ar, this message translates to:
  /// **'الوصول والمغادرة'**
  String get searchDatesHint;

  /// No description provided for @searchGuestsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الضيوف'**
  String get searchGuestsLabel;

  /// No description provided for @searchGuestsAny.
  ///
  /// In ar, this message translates to:
  /// **'أي عدد'**
  String get searchGuestsAny;

  /// No description provided for @searchAction.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get searchAction;

  /// No description provided for @searchFilters.
  ///
  /// In ar, this message translates to:
  /// **'الفلاتر'**
  String get searchFilters;

  /// No description provided for @searchClearAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get searchClearAll;

  /// No description provided for @searchShowResults.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش نتايج} =1{عرض نتيجة واحدة} =2{عرض نتيجتين} other{عرض {count} نتيجة}}'**
  String searchShowResults(int count);

  /// No description provided for @searchShowResultsUnknown.
  ///
  /// In ar, this message translates to:
  /// **'عرض النتايج'**
  String get searchShowResultsUnknown;

  /// No description provided for @searchPriceRange.
  ///
  /// In ar, this message translates to:
  /// **'سعر الليلة'**
  String get searchPriceRange;

  /// No description provided for @searchMinBedrooms.
  ///
  /// In ar, this message translates to:
  /// **'أقل عدد غرف'**
  String get searchMinBedrooms;

  /// No description provided for @searchMinBathrooms.
  ///
  /// In ar, this message translates to:
  /// **'أقل عدد حمامات'**
  String get searchMinBathrooms;

  /// No description provided for @searchAnyCount.
  ///
  /// In ar, this message translates to:
  /// **'أي عدد'**
  String get searchAnyCount;

  /// No description provided for @searchAmenities.
  ///
  /// In ar, this message translates to:
  /// **'المرافق والمميزات'**
  String get searchAmenities;

  /// No description provided for @searchPropertyType.
  ///
  /// In ar, this message translates to:
  /// **'نوع العقار'**
  String get searchPropertyType;

  /// No description provided for @searchSort.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get searchSort;

  /// No description provided for @sortPriceAsc.
  ///
  /// In ar, this message translates to:
  /// **'السعر: من الأقل'**
  String get sortPriceAsc;

  /// No description provided for @sortPriceDesc.
  ///
  /// In ar, this message translates to:
  /// **'السعر: من الأعلى'**
  String get sortPriceDesc;

  /// No description provided for @sortNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get sortNewest;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش شقق متاحة بالمعايير دي.'**
  String get searchNoResults;

  /// No description provided for @searchNoResultsHint.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تغيّر التواريخ أو الفلاتر.'**
  String get searchNoResultsHint;

  /// No description provided for @searchDatesNeededHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار التواريخ عشان تقدر تحجز.'**
  String get searchDatesNeededHint;

  /// No description provided for @searchDatesDropped.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ اللي في الرابط فاتت. اختار تواريخ جديدة.'**
  String get searchDatesDropped;

  /// No description provided for @searchChooseDates.
  ///
  /// In ar, this message translates to:
  /// **'اختار التواريخ'**
  String get searchChooseDates;

  /// No description provided for @searchShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة البحث'**
  String get searchShare;

  /// No description provided for @shareSearchText.
  ///
  /// In ar, this message translates to:
  /// **'بحث على OnAir'**
  String get shareSearchText;

  /// No description provided for @nightlyPrice.
  ///
  /// In ar, this message translates to:
  /// **'{price} / الليلة'**
  String nightlyPrice(String price);

  /// No description provided for @stayTotal.
  ///
  /// In ar, this message translates to:
  /// **'{nights, plural, =1{إجمالي ليلة واحدة: {total}} =2{إجمالي ليلتين: {total}} few{إجمالي {nights} ليالي: {total}} other{إجمالي {nights} ليلة: {total}}}'**
  String stayTotal(int nights, String total);

  /// No description provided for @filterChipRemove.
  ///
  /// In ar, this message translates to:
  /// **'شيل فلتر {label}'**
  String filterChipRemove(String label);

  /// No description provided for @bedroomsAtLeast.
  ///
  /// In ar, this message translates to:
  /// **'{count}+ غرف'**
  String bedroomsAtLeast(int count);

  /// No description provided for @bathroomsAtLeast.
  ///
  /// In ar, this message translates to:
  /// **'{count}+ حمامات'**
  String bathroomsAtLeast(int count);

  /// No description provided for @priceRangeChip.
  ///
  /// In ar, this message translates to:
  /// **'{min} – {max}'**
  String priceRangeChip(String min, String max);

  /// No description provided for @guestsDecrease.
  ///
  /// In ar, this message translates to:
  /// **'قلّل عدد الضيوف'**
  String get guestsDecrease;

  /// No description provided for @guestsIncrease.
  ///
  /// In ar, this message translates to:
  /// **'زوّد عدد الضيوف'**
  String get guestsIncrease;

  /// No description provided for @countDecrease.
  ///
  /// In ar, this message translates to:
  /// **'قلّل'**
  String get countDecrease;

  /// No description provided for @countIncrease.
  ///
  /// In ar, this message translates to:
  /// **'زوّد'**
  String get countIncrease;

  /// No description provided for @calendarConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get calendarConfirm;

  /// No description provided for @calendarClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get calendarClear;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الجاي'**
  String get calendarNextMonth;

  /// No description provided for @calendarRangeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الفترة دي فيها ليالي مش متاحة.'**
  String get calendarRangeInvalid;

  /// No description provided for @calendarRangeNotLoaded.
  ///
  /// In ar, this message translates to:
  /// **'التوافر لسه بيتحمّل لشهر من الفترة دي. حاول تاني بعد لحظات.'**
  String get calendarRangeNotLoaded;

  /// No description provided for @calendarRangeLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التوافر لشهر من الفترة دي. افتح الشهر ده واضغط إعادة المحاولة.'**
  String get calendarRangeLoadFailed;

  /// No description provided for @calendarNightsSelected.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ليلة واحدة} =2{ليلتين} few{{count} ليالي} other{{count} ليلة}}'**
  String calendarNightsSelected(int count);

  /// No description provided for @calendarUnavailableDay.
  ///
  /// In ar, this message translates to:
  /// **'{date}، مش متاح'**
  String calendarUnavailableDay(String date);

  /// No description provided for @propertyBedrooms.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{غرفة واحدة} =2{غرفتين} few{{count} غرف} other{{count} غرفة}}'**
  String propertyBedrooms(int count);

  /// No description provided for @propertyBathrooms.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حمام واحد} =2{حمامين} few{{count} حمامات} other{{count} حمام}}'**
  String propertyBathrooms(int count);

  /// No description provided for @propertyMaxGuests.
  ///
  /// In ar, this message translates to:
  /// **'لحد {count} ضيوف'**
  String propertyMaxGuests(int count);

  /// No description provided for @propertyArea.
  ///
  /// In ar, this message translates to:
  /// **'{sqm} م²'**
  String propertyArea(int sqm);

  /// No description provided for @propertyDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get propertyDescription;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get showLess;

  /// No description provided for @propertyAmenities.
  ///
  /// In ar, this message translates to:
  /// **'المرافق'**
  String get propertyAmenities;

  /// No description provided for @propertySeeAllAmenities.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل المرافق'**
  String get propertySeeAllAmenities;

  /// No description provided for @propertyLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get propertyLocation;

  /// No description provided for @propertyRules.
  ///
  /// In ar, this message translates to:
  /// **'قواعد الإقامة'**
  String get propertyRules;

  /// No description provided for @rulesCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام من {time}'**
  String rulesCheckIn(String time);

  /// No description provided for @rulesCheckOut.
  ///
  /// In ar, this message translates to:
  /// **'المغادرة لحد {time}'**
  String rulesCheckOut(String time);

  /// No description provided for @rulesVisitorsAllowed.
  ///
  /// In ar, this message translates to:
  /// **'الزوار مسموحين (لحد {count})'**
  String rulesVisitorsAllowed(int count);

  /// No description provided for @rulesVisitorsAllowedNoLimit.
  ///
  /// In ar, this message translates to:
  /// **'الزوار مسموحين'**
  String get rulesVisitorsAllowedNoLimit;

  /// No description provided for @rulesVisitorsNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'الزوار مش مسموحين'**
  String get rulesVisitorsNotAllowed;

  /// No description provided for @propertyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'العربون والإلغاء'**
  String get propertyPolicy;

  /// No description provided for @policyDepositPercent.
  ///
  /// In ar, this message translates to:
  /// **'العربون {percent}% من إجمالي الحجز.'**
  String policyDepositPercent(String percent);

  /// No description provided for @policyDepositFixed.
  ///
  /// In ar, this message translates to:
  /// **'العربون {amount}.'**
  String policyDepositFixed(String amount);

  /// No description provided for @policyDepositFull.
  ///
  /// In ar, this message translates to:
  /// **'الحجز ده بيتدفع بالكامل مقدمًا.'**
  String get policyDepositFull;

  /// No description provided for @policyFreeCancellation.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء مجاني لحد {hours} ساعة قبل ميعاد الاستلام، وبيرجعلك المبلغ كامل.'**
  String policyFreeCancellation(int hours);

  /// No description provided for @policyAfterDeadline.
  ///
  /// In ar, this message translates to:
  /// **'لو لغيت بعد الميعاد ده وقبل الإقامة، بتخسر العربون بس ويرجعلك الباقي.'**
  String get policyAfterDeadline;

  /// No description provided for @policyFullyPaidLate.
  ///
  /// In ar, this message translates to:
  /// **'لو الحجز مدفوع بالكامل وألغيته بعد 24 ساعة من ميعاد الاستلام، المبلغ مش بيرجع.'**
  String get policyFullyPaidLate;

  /// No description provided for @propertyAvailability.
  ///
  /// In ar, this message translates to:
  /// **'التوافر'**
  String get propertyAvailability;

  /// No description provided for @propertyReviews.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get propertyReviews;

  /// No description provided for @reviewsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تقييم واحد} =2{تقييمين} few{{count} تقييمات} other{{count} تقييم}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewsNone.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش تقييمات.'**
  String get reviewsNone;

  /// No description provided for @reviewsSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل التقييمات'**
  String get reviewsSeeAll;

  /// No description provided for @ratingSemantics.
  ///
  /// In ar, this message translates to:
  /// **'التقييم {rating} من 5، {count, plural, =1{تقييم واحد} =2{تقييمين} few{{count} تقييمات} other{{count} تقييم}}'**
  String ratingSemantics(String rating, int count);

  /// No description provided for @propertyContactOnAir.
  ///
  /// In ar, this message translates to:
  /// **'عندك سؤال؟ تواصل مع OnAir'**
  String get propertyContactOnAir;

  /// No description provided for @bookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز الآن'**
  String get bookNow;

  /// No description provided for @propertyTermsUpdated.
  ///
  /// In ar, this message translates to:
  /// **'الشروط اتحدّثت. راجعها قبل ما تحجز.'**
  String get propertyTermsUpdated;

  /// No description provided for @propertyShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get propertyShare;

  /// No description provided for @galleryOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح الصور'**
  String get galleryOpen;

  /// No description provided for @galleryClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get galleryClose;

  /// No description provided for @galleryPhotoPosition.
  ///
  /// In ar, this message translates to:
  /// **'صورة {current} من {total}'**
  String galleryPhotoPosition(int current, int total);

  /// No description provided for @galleryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش صور للشقة دي.'**
  String get galleryEmpty;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In ar, this message translates to:
  /// **'الحساب موقوف. تواصل مع خدمة العملاء.'**
  String get errorAccountSuspended;

  /// No description provided for @authStaffAccountNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'حساب الإدارة لا يمكنه استخدام تطبيق المستأجر. استخدم حساب مستأجر.'**
  String get authStaffAccountNotAllowed;

  /// No description provided for @errorCannotBookOwnProperty.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حجز العقار الخاص بك'**
  String get errorCannotBookOwnProperty;

  /// No description provided for @authPhoneAlreadyUsed.
  ///
  /// In ar, this message translates to:
  /// **'الرقم ده مستخدم في حساب تاني.'**
  String get authPhoneAlreadyUsed;

  /// No description provided for @bookingPolicyOutOfBounds.
  ///
  /// In ar, this message translates to:
  /// **'السعر مش ثابت على التواريخ دي. جرّب تواريخ تانية أو تواصل مع الدعم.'**
  String get bookingPolicyOutOfBounds;

  /// No description provided for @errorConflict.
  ///
  /// In ar, this message translates to:
  /// **'البيانات اتغيرت. حدّث الصفحة وجرّب تاني.'**
  String get errorConflict;

  /// No description provided for @bookingStateChanged.
  ///
  /// In ar, this message translates to:
  /// **'حالة الحجز اتغيرت. حدّث الصفحة.'**
  String get bookingStateChanged;

  /// No description provided for @errorDuplicateOperation.
  ///
  /// In ar, this message translates to:
  /// **'العملية دي اتعملت قبل كده.'**
  String get errorDuplicateOperation;

  /// No description provided for @paymentVerificationIssue.
  ///
  /// In ar, this message translates to:
  /// **'فيه مشكلة في التحقق من الدفع. فريقنا هيتواصل معاك.'**
  String get paymentVerificationIssue;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @bookingDatesTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار التواريخ'**
  String get bookingDatesTitle;

  /// No description provided for @bookingPickCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم الدخول'**
  String get bookingPickCheckIn;

  /// No description provided for @bookingPickCheckOut.
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم المغادرة'**
  String get bookingPickCheckOut;

  /// No description provided for @bookingRangeHasUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الفترة دي فيها يوم مش متاح. اختار تواريخ تانية.'**
  String get bookingRangeHasUnavailable;

  /// No description provided for @bookingNightsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الليالي: {count}'**
  String bookingNightsCount(String count);

  /// No description provided for @bookingContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get bookingContinue;

  /// No description provided for @bookingBackToProperty.
  ///
  /// In ar, this message translates to:
  /// **'رجوع لصفحة الشقة'**
  String get bookingBackToProperty;

  /// No description provided for @bookingStepCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'يوم الدخول'**
  String get bookingStepCheckIn;

  /// No description provided for @bookingStepCheckOut.
  ///
  /// In ar, this message translates to:
  /// **'يوم المغادرة'**
  String get bookingStepCheckOut;

  /// No description provided for @calendarToday.
  ///
  /// In ar, this message translates to:
  /// **'النهاردة'**
  String get calendarToday;

  /// No description provided for @bookingDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحجز'**
  String get bookingDetailsTitle;

  /// No description provided for @amountWas.
  ///
  /// In ar, this message translates to:
  /// **'كان {amount}'**
  String amountWas(String amount);

  /// No description provided for @bookingStartFromProperty.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الحجز من صفحة الشقة.'**
  String get bookingStartFromProperty;

  /// No description provided for @bookingSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الحجز'**
  String get bookingSummaryTitle;

  /// No description provided for @bookingNights.
  ///
  /// In ar, this message translates to:
  /// **'الليالي'**
  String get bookingNights;

  /// No description provided for @bookingNightlyPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الليلة'**
  String get bookingNightlyPrice;

  /// No description provided for @bookingTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get bookingTotal;

  /// No description provided for @bookingPayNow.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب دفعه دلوقتي'**
  String get bookingPayNow;

  /// No description provided for @bookingRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get bookingRemaining;

  /// No description provided for @bookingRemainingDue.
  ///
  /// In ar, this message translates to:
  /// **'يتسدد قبل {date}'**
  String bookingRemainingDue(String date);

  /// No description provided for @bookingPolicyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشروط وسياسة الإلغاء'**
  String get bookingPolicyTitle;

  /// No description provided for @bookingSummaryOwnerNotice.
  ///
  /// In ar, this message translates to:
  /// **'هيتبعت طلبك للمالك بعد الدفع. لو رفض أو مردّش خلال 24 ساعة هيترد لك المبلغ بالكامل.'**
  String get bookingSummaryOwnerNotice;

  /// No description provided for @bookingGoToPayment.
  ///
  /// In ar, this message translates to:
  /// **'اذهب للدفع'**
  String get bookingGoToPayment;

  /// No description provided for @paymentReturnHint.
  ///
  /// In ar, this message translates to:
  /// **'لو خلّصت الدفع، اضغط هنا عشان نتحقق منه.'**
  String get paymentReturnHint;

  /// No description provided for @paymentCheckStatus.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الدفع'**
  String get paymentCheckStatus;

  /// No description provided for @paymentVerifying.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الدفع…'**
  String get paymentVerifying;

  /// No description provided for @paymentVerifyingBody.
  ///
  /// In ar, this message translates to:
  /// **'ده ممكن ياخد دقايق. هنبلغك أول ما يتأكد.'**
  String get paymentVerifyingBody;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع وأُرسل طلبك للمالك'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ محجوزة لك لحد ما المالك يرد.'**
  String get paymentSuccessBody;

  /// No description provided for @ownerDeadlineCountdown.
  ///
  /// In ar, this message translates to:
  /// **'المالك قدامه {time} للرد'**
  String ownerDeadlineCountdown(String time);

  /// No description provided for @ownerDeadlineSpoken.
  ///
  /// In ar, this message translates to:
  /// **'المالك لديه حتى {deadline} للرد.'**
  String ownerDeadlineSpoken(String deadline);

  /// No description provided for @paymentViewBooking.
  ///
  /// In ar, this message translates to:
  /// **'عرض الحجز'**
  String get paymentViewBooking;

  /// No description provided for @paymentFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تكتمل عملية الدفع'**
  String get paymentFailedTitle;

  /// No description provided for @paymentFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'ولم يُخصم أي مبلغ.'**
  String get paymentFailedBody;

  /// No description provided for @paymentTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get paymentTryAgain;

  /// No description provided for @paymentConflictTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ اتحجزت قبل اكتمال دفعتك'**
  String get paymentConflictTitle;

  /// No description provided for @paymentConflictBody.
  ///
  /// In ar, this message translates to:
  /// **'هيترد لك المبلغ بالكامل ({amount}).'**
  String paymentConflictBody(String amount);

  /// No description provided for @paymentFindOtherDates.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن تواريخ تانية'**
  String get paymentFindOtherDates;

  /// No description provided for @paymentTimeoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه موصلناش تأكيد الدفع'**
  String get paymentTimeoutTitle;

  /// No description provided for @paymentTimeoutBody.
  ///
  /// In ar, this message translates to:
  /// **'متقلقش ومتدفعش تاني. هنبلغك أول ما يتأكد.'**
  String get paymentTimeoutBody;

  /// No description provided for @paymentResumeCheckout.
  ///
  /// In ar, this message translates to:
  /// **'ارجع لصفحة الدفع'**
  String get paymentResumeCheckout;

  /// No description provided for @paymentGoToBookings.
  ///
  /// In ar, this message translates to:
  /// **'اذهب لحجوزاتي'**
  String get paymentGoToBookings;

  /// No description provided for @mockPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'صفحة دفع تجريبية'**
  String get mockPaymentTitle;

  /// No description provided for @mockPaySuccess.
  ///
  /// In ar, this message translates to:
  /// **'دفع ناجح'**
  String get mockPaySuccess;

  /// No description provided for @mockPayFailure.
  ///
  /// In ar, this message translates to:
  /// **'فشل الدفع'**
  String get mockPayFailure;

  /// No description provided for @mockPayConflict.
  ///
  /// In ar, this message translates to:
  /// **'دفع ناجح بتواريخ محجوزة'**
  String get mockPayConflict;

  /// No description provided for @mockPaySilent.
  ///
  /// In ar, this message translates to:
  /// **'الخادم ما يردش'**
  String get mockPaySilent;

  /// No description provided for @mockPayClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الصفحة'**
  String get mockPayClose;

  /// No description provided for @verifyTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد بياناتك'**
  String get verifyTitle;

  /// No description provided for @verifyIntro.
  ///
  /// In ar, this message translates to:
  /// **'قبل أول حجز لازم نأكد بريدك ورقم موبايلك بكود يوصلك على البريد.'**
  String get verifyIntro;

  /// No description provided for @verifyEmailCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود اللي وصلك على البريد'**
  String get verifyEmailCodeHint;

  /// No description provided for @bookingsTabCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get bookingsTabCurrent;

  /// No description provided for @bookingsTabPast.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get bookingsTabPast;

  /// No description provided for @bookingsTabCancelled.
  ///
  /// In ar, this message translates to:
  /// **'الملغاة'**
  String get bookingsTabCancelled;

  /// No description provided for @bookingsEmptyCurrent.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حجوزات حالية.'**
  String get bookingsEmptyCurrent;

  /// No description provided for @bookingsEmptyPast.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إقامات سابقة.'**
  String get bookingsEmptyPast;

  /// No description provided for @bookingsEmptyCancelled.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حجوزات ملغاة.'**
  String get bookingsEmptyCancelled;

  /// No description provided for @bookingsFindApartment.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن شقة'**
  String get bookingsFindApartment;

  /// No description provided for @lastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {time}'**
  String lastUpdated(String time);

  /// No description provided for @bookingsOfflineHint.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من الاتصال وحاول تاني.'**
  String get bookingsOfflineHint;

  /// No description provided for @bookingsStatusUpdating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديث الحالة…'**
  String get bookingsStatusUpdating;

  /// No description provided for @bookingNeedsActionLead.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب منك:'**
  String get bookingNeedsActionLead;

  /// No description provided for @ownerDeadlineDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم} =2{يومين} few{{count} أيام} many{{count} يوم} other{{count} يوم}}'**
  String ownerDeadlineDays(int count);

  /// No description provided for @bookingStatusPaymentPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار إتمام الدفع'**
  String get bookingStatusPaymentPending;

  /// No description provided for @bookingStatusPaymentVerifying.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الدفع'**
  String get bookingStatusPaymentVerifying;

  /// No description provided for @bookingStatusAwaitingOwner.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تأكيد المالك'**
  String get bookingStatusAwaitingOwner;

  /// No description provided for @bookingStatusPaymentConflict.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ اتحجزت قبلك'**
  String get bookingStatusPaymentConflict;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'حجز مؤكد'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusCheckedIn.
  ///
  /// In ar, this message translates to:
  /// **'إقامة جارية'**
  String get bookingStatusCheckedIn;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'إقامة مكتملة'**
  String get bookingStatusCompleted;

  /// No description provided for @bookingStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'رفض المالك'**
  String get bookingStatusRejected;

  /// No description provided for @bookingStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة التأكيد'**
  String get bookingStatusExpired;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يحضر'**
  String get bookingStatusNoShow;

  /// No description provided for @bookingStatusAbandoned.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل'**
  String get bookingStatusAbandoned;

  /// No description provided for @bookingStatusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'تحديث على الحجز'**
  String get bookingStatusUnknown;

  /// No description provided for @bookingMsgPaymentPending.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الدفع بعد. تقدر تكمّل الدفع عشان طلبك يتبعت للمالك.'**
  String get bookingMsgPaymentPending;

  /// No description provided for @bookingMsgPaymentVerifying.
  ///
  /// In ar, this message translates to:
  /// **'نتحقق من عملية الدفع. قد يستغرق ذلك دقائق، وسنبلغك فور التأكيد.'**
  String get bookingMsgPaymentVerifying;

  /// No description provided for @bookingMsgAwaitingOwner.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع وأُرسل طلبك للمالك. المالك لديه حتى {deadline} للرد. التواريخ محجوزة لك حتى ذلك الحين.'**
  String bookingMsgAwaitingOwner(String deadline);

  /// No description provided for @bookingMsgAwaitingOwnerNoDeadline.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع وأُرسل طلبك للمالك. التواريخ محجوزة لك لحد ما يرد.'**
  String get bookingMsgAwaitingOwnerNoDeadline;

  /// No description provided for @bookingMsgConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حجزك!'**
  String get bookingMsgConfirmed;

  /// No description provided for @bookingMsgConfirmedWithRemaining.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حجزك! يجب سداد {amount} قبل الاستلام.'**
  String bookingMsgConfirmedWithRemaining(String amount);

  /// No description provided for @bookingMsgCheckedIn.
  ///
  /// In ar, this message translates to:
  /// **'نتمنى لك إقامة سعيدة.'**
  String get bookingMsgCheckedIn;

  /// No description provided for @bookingMsgCompleted.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت إقامتك. شاركنا رأيك!'**
  String get bookingMsgCompleted;

  /// No description provided for @bookingMsgCompletedNoReview.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت إقامتك.'**
  String get bookingMsgCompletedNoReview;

  /// No description provided for @bookingMsgRejected.
  ///
  /// In ar, this message translates to:
  /// **'اعتذر المالك عن قبول الطلب. سيتم رد كامل المبلغ ({amount}). سيتواصل معك فريق OnAir وقد يقترح بديلًا إن رغبت.'**
  String bookingMsgRejected(String amount);

  /// No description provided for @bookingMsgExpired.
  ///
  /// In ar, this message translates to:
  /// **'لم يرد المالك خلال 24 ساعة. سيتم رد كامل المبلغ ({amount}).'**
  String bookingMsgExpired(String amount);

  /// No description provided for @bookingMsgCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الحجز.'**
  String get bookingMsgCancelled;

  /// No description provided for @bookingMsgNoShow.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل عدم الحضور. للاستفسار تواصل مع الدعم.'**
  String get bookingMsgNoShow;

  /// No description provided for @bookingMsgConflict.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز هذه التواريخ قبل اكتمال دفعتك. سيتم رد المبلغ بالكامل ({amount}).'**
  String bookingMsgConflict(String amount);

  /// No description provided for @bookingMsgAbandoned.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الدفع ولم يُخصم أي مبلغ.'**
  String get bookingMsgAbandoned;

  /// No description provided for @bookingMsgUnknown.
  ///
  /// In ar, this message translates to:
  /// **'فيه تحديث على حجزك. للاستفسار تواصل مع الدعم.'**
  String get bookingMsgUnknown;

  /// No description provided for @bookingCode.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحجز'**
  String get bookingCode;

  /// No description provided for @bookingCopyCode.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رقم الحجز'**
  String get bookingCopyCode;

  /// No description provided for @bookingCodeCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رقم الحجز'**
  String get bookingCodeCopied;

  /// No description provided for @bookingStayTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإقامة'**
  String get bookingStayTitle;

  /// No description provided for @bookingArrival.
  ///
  /// In ar, this message translates to:
  /// **'الوصول'**
  String get bookingArrival;

  /// No description provided for @bookingDeparture.
  ///
  /// In ar, this message translates to:
  /// **'المغادرة'**
  String get bookingDeparture;

  /// No description provided for @bookingCheckInTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الاستلام'**
  String get bookingCheckInTime;

  /// No description provided for @bookingCheckOutTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت المغادرة'**
  String get bookingCheckOutTime;

  /// No description provided for @bookingPaymentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get bookingPaymentsTitle;

  /// No description provided for @bookingPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get bookingPaid;

  /// No description provided for @paymentMethodCard.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة / محفظة'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقدًا'**
  String get paymentMethodCash;

  /// No description provided for @paymentLineSucceeded.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get paymentLineSucceeded;

  /// No description provided for @paymentLinePending.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get paymentLinePending;

  /// No description provided for @paymentLineFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل'**
  String get paymentLineFailed;

  /// No description provided for @bookingAddressTitle.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get bookingAddressTitle;

  /// No description provided for @bookingArrivalInstructions.
  ///
  /// In ar, this message translates to:
  /// **'تعليمات الوصول'**
  String get bookingArrivalInstructions;

  /// No description provided for @bookingSavedTermsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشروط وقت الحجز'**
  String get bookingSavedTermsTitle;

  /// No description provided for @bookingTimelineTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الحجز'**
  String get bookingTimelineTitle;

  /// No description provided for @bookingEventGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تحديث على الحجز'**
  String get bookingEventGeneric;

  /// No description provided for @bookingContactSupport.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مساعدة؟ تواصل مع OnAir'**
  String get bookingContactSupport;

  /// No description provided for @refundChipRequested.
  ///
  /// In ar, this message translates to:
  /// **'تم طلب الاسترداد'**
  String get refundChipRequested;

  /// No description provided for @refundChipInProgress.
  ///
  /// In ar, this message translates to:
  /// **'الاسترداد قيد التنفيذ'**
  String get refundChipInProgress;

  /// No description provided for @refundChipDone.
  ///
  /// In ar, this message translates to:
  /// **'تم رد المبلغ'**
  String get refundChipDone;

  /// No description provided for @refundChipProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في الاسترداد'**
  String get refundChipProblem;

  /// No description provided for @refundTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاسترداد'**
  String get refundTitle;

  /// No description provided for @refundAmount.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ الاسترداد'**
  String get refundAmount;

  /// No description provided for @refundStageRequested.
  ///
  /// In ar, this message translates to:
  /// **'طُلب'**
  String get refundStageRequested;

  /// No description provided for @refundStageApproved.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمد'**
  String get refundStageApproved;

  /// No description provided for @refundStageExecuting.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get refundStageExecuting;

  /// No description provided for @refundStageVerified.
  ///
  /// In ar, this message translates to:
  /// **'تم التحقق من وصوله'**
  String get refundStageVerified;

  /// No description provided for @refundProblemHint.
  ///
  /// In ar, this message translates to:
  /// **'فيه مشكلة في الاسترداد. فريق OnAir بيتابعها، وتقدر تتواصل مع الدعم.'**
  String get refundProblemHint;

  /// No description provided for @unfinishedPaymentBanner.
  ///
  /// In ar, this message translates to:
  /// **'عندك دفع لم يكتمل.'**
  String get unfinishedPaymentBanner;

  /// No description provided for @unfinishedPaymentOpen.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get unfinishedPaymentOpen;

  /// No description provided for @quoteChangedNotice.
  ///
  /// In ar, this message translates to:
  /// **'السعر اتحدّث. راجع المبالغ الجديدة قبل الدفع.'**
  String get quoteChangedNotice;

  /// No description provided for @quoteConfirmNew.
  ///
  /// In ar, this message translates to:
  /// **'أكّد المبالغ الجديدة'**
  String get quoteConfirmNew;

  /// No description provided for @termsChangedNotice.
  ///
  /// In ar, this message translates to:
  /// **'الشروط اتحدّثت. راجعها ووافق عليها للمتابعة.'**
  String get termsChangedNotice;

  /// No description provided for @termsAcceptNew.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط الجديدة'**
  String get termsAcceptNew;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterBooking.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات'**
  String get notificationsFilterBooking;

  /// No description provided for @notificationsFilterPayment.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get notificationsFilterPayment;

  /// No description provided for @notificationsFilterOffers.
  ///
  /// In ar, this message translates to:
  /// **'العروض'**
  String get notificationsFilterOffers;

  /// No description provided for @notificationsFilterReplies.
  ///
  /// In ar, this message translates to:
  /// **'الردود'**
  String get notificationsFilterReplies;

  /// No description provided for @notificationsFilterHint.
  ///
  /// In ar, this message translates to:
  /// **'تصفية الإشعارات'**
  String get notificationsFilterHint;

  /// No description provided for @notificationsFilterEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إشعارات في القسم ده.'**
  String get notificationsFilterEmpty;

  /// No description provided for @notificationsJustNow.
  ///
  /// In ar, this message translates to:
  /// **'دلوقتي'**
  String get notificationsJustNow;

  /// No description provided for @notificationsMinutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} د'**
  String notificationsMinutesAgo(int count);

  /// No description provided for @notificationsHoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} س'**
  String notificationsHoursAgo(int count);

  /// No description provided for @notificationsMinutesAgoSpoken.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من دقيقة} =2{من دقيقتين} few{من {count} دقايق} other{من {count} دقيقة}}'**
  String notificationsMinutesAgoSpoken(int count);

  /// No description provided for @notificationsHoursAgoSpoken.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من ساعة} =2{من ساعتين} few{من {count} ساعات} other{من {count} ساعة}}'**
  String notificationsHoursAgoSpoken(int count);

  /// No description provided for @notificationsDaysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من يوم} =2{من يومين} few{من {count} أيام} other{من {count} يوم}}'**
  String notificationsDaysAgo(int count);

  /// No description provided for @notificationsWeeksAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من أسبوع} =2{من أسبوعين} few{من {count} أسابيع} other{من {count} أسبوع}}'**
  String notificationsWeeksAgo(int count);

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إشعارات لسه.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsOffNotice.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مقفولة. فعّلها عشان تعرف فورًا لما المالك يرد.'**
  String get notificationsOffNotice;

  /// No description provided for @notificationsOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get notificationsOpenSettings;

  /// No description provided for @pushPermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات'**
  String get pushPermissionTitle;

  /// No description provided for @pushPermissionBody.
  ///
  /// In ar, this message translates to:
  /// **'عشان تعرف فورًا لما المالك يرد على طلبك.'**
  String get pushPermissionBody;

  /// No description provided for @pushPermissionEnable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل'**
  String get pushPermissionEnable;

  /// No description provided for @pushPermissionLater.
  ///
  /// In ar, this message translates to:
  /// **'مش دلوقتي'**
  String get pushPermissionLater;

  /// No description provided for @unreadBadge.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{إشعار واحد غير مقروء} =2{إشعاران غير مقروءين} few{{count} إشعارات غير مقروءة} many{{count} إشعارًا غير مقروء} other{{count} إشعار غير مقروء}}'**
  String unreadBadge(int count);

  /// No description provided for @notificationUnread.
  ///
  /// In ar, this message translates to:
  /// **'غير مقروء'**
  String get notificationUnread;

  /// No description provided for @supportNewReply.
  ///
  /// In ar, this message translates to:
  /// **'رد جديد'**
  String get supportNewReply;

  /// No description provided for @notifBookingRequestReceivedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع وأُرسل طلبك'**
  String get notifBookingRequestReceivedTitle;

  /// No description provided for @notifBookingRequestReceivedBody.
  ///
  /// In ar, this message translates to:
  /// **'المالك هيرد خلال 24 ساعة. اضغط للتفاصيل.'**
  String get notifBookingRequestReceivedBody;

  /// No description provided for @notifBookingConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حجزك'**
  String get notifBookingConfirmedTitle;

  /// No description provided for @notifBookingConfirmedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifBookingConfirmedBody;

  /// No description provided for @notifBookingRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'المالك اعتذر عن الطلب'**
  String get notifBookingRejectedTitle;

  /// No description provided for @notifBookingRejectedBody.
  ///
  /// In ar, this message translates to:
  /// **'هيترد لك المبلغ بالكامل. اضغط للتفاصيل.'**
  String get notifBookingRejectedBody;

  /// No description provided for @notifBookingExpiredTitle.
  ///
  /// In ar, this message translates to:
  /// **'المالك مردّش في المهلة'**
  String get notifBookingExpiredTitle;

  /// No description provided for @notifBookingExpiredBody.
  ///
  /// In ar, this message translates to:
  /// **'هيترد لك المبلغ بالكامل. اضغط للتفاصيل.'**
  String get notifBookingExpiredBody;

  /// No description provided for @notifBookingPaymentConflictTitle.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ اتحجزت قبل دفعتك'**
  String get notifBookingPaymentConflictTitle;

  /// No description provided for @notifBookingPaymentConflictBody.
  ///
  /// In ar, this message translates to:
  /// **'هيترد لك المبلغ بالكامل. اضغط للتفاصيل.'**
  String get notifBookingPaymentConflictBody;

  /// No description provided for @notifBookingCancelledByGuestTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء حجزك'**
  String get notifBookingCancelledByGuestTitle;

  /// No description provided for @notifBookingCancelledByGuestBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifBookingCancelledByGuestBody;

  /// No description provided for @notifBookingCancelledByPlatformTitle.
  ///
  /// In ar, this message translates to:
  /// **'OnAir ألغت الحجز'**
  String get notifBookingCancelledByPlatformTitle;

  /// No description provided for @notifBookingCancelledByPlatformBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifBookingCancelledByPlatformBody;

  /// No description provided for @notifBookingReplacementOfferedTitle.
  ///
  /// In ar, this message translates to:
  /// **'عندك عرض بديل'**
  String get notifBookingReplacementOfferedTitle;

  /// No description provided for @notifBookingReplacementOfferedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لمراجعة العرض.'**
  String get notifBookingReplacementOfferedBody;

  /// No description provided for @notifBookingNoShowRecordedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل عدم الحضور'**
  String get notifBookingNoShowRecordedTitle;

  /// No description provided for @notifBookingNoShowRecordedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifBookingNoShowRecordedBody;

  /// No description provided for @notifBookingReopenedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إعادة فتح الحجز'**
  String get notifBookingReopenedTitle;

  /// No description provided for @notifBookingReopenedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifBookingReopenedBody;

  /// No description provided for @notifPaymentFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الدفع'**
  String get notifPaymentFailedTitle;

  /// No description provided for @notifPaymentFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'ولم يُخصم أي مبلغ.'**
  String get notifPaymentFailedBody;

  /// No description provided for @notifPaymentRemainingDueTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بسداد المتبقي'**
  String get notifPaymentRemainingDueTitle;

  /// No description provided for @notifPaymentRemainingDueBody.
  ///
  /// In ar, this message translates to:
  /// **'لازم يتسدد قبل الاستلام.'**
  String get notifPaymentRemainingDueBody;

  /// No description provided for @notifPaymentRemainingPaidTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم سداد المتبقي'**
  String get notifPaymentRemainingPaidTitle;

  /// No description provided for @notifPaymentRemainingPaidBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifPaymentRemainingPaidBody;

  /// No description provided for @notifCashConfirmationRequestedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكّد الدفع النقدي'**
  String get notifCashConfirmationRequestedTitle;

  /// No description provided for @notifCashConfirmationRequestedBody.
  ///
  /// In ar, this message translates to:
  /// **'الكود على بريدك.'**
  String get notifCashConfirmationRequestedBody;

  /// No description provided for @notifCashPaymentConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الدفع النقدي'**
  String get notifCashPaymentConfirmedTitle;

  /// No description provided for @notifCashPaymentConfirmedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للإيصال.'**
  String get notifCashPaymentConfirmedBody;

  /// No description provided for @notifStayCheckinReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد وصولك قرّب'**
  String get notifStayCheckinReminderTitle;

  /// No description provided for @notifStayCheckinReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifStayCheckinReminderBody;

  /// No description provided for @notifStayCheckoutReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد المغادرة قرّب'**
  String get notifStayCheckoutReminderTitle;

  /// No description provided for @notifStayCheckoutReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifStayCheckoutReminderBody;

  /// No description provided for @notifStayHostHandoverConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'المالك أكّد تسليم الشقة'**
  String get notifStayHostHandoverConfirmedTitle;

  /// No description provided for @notifStayHostHandoverConfirmedBody.
  ///
  /// In ar, this message translates to:
  /// **'أكّد استلامك من التطبيق.'**
  String get notifStayHostHandoverConfirmedBody;

  /// No description provided for @notifStayCheckedInTitle.
  ///
  /// In ar, this message translates to:
  /// **'بدأت إقامتك'**
  String get notifStayCheckedInTitle;

  /// No description provided for @notifStayCheckedInBody.
  ///
  /// In ar, this message translates to:
  /// **'نتمنى لك إقامة سعيدة.'**
  String get notifStayCheckedInBody;

  /// No description provided for @notifStayCompletedTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت إقامتك'**
  String get notifStayCompletedTitle;

  /// No description provided for @notifStayCompletedBody.
  ///
  /// In ar, this message translates to:
  /// **'شاركنا رأيك!'**
  String get notifStayCompletedBody;

  /// No description provided for @notifDamageClaimOpenedTitle.
  ///
  /// In ar, this message translates to:
  /// **'فيه مطالبة على حجزك'**
  String get notifDamageClaimOpenedTitle;

  /// No description provided for @notifDamageClaimOpenedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للمراجعة.'**
  String get notifDamageClaimOpenedBody;

  /// No description provided for @notifDamageResolvedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم البت في المطالبة'**
  String get notifDamageResolvedTitle;

  /// No description provided for @notifDamageResolvedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifDamageResolvedBody;

  /// No description provided for @notifRefundRequestedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم طلب الاسترداد'**
  String get notifRefundRequestedTitle;

  /// No description provided for @notifRefundRequestedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifRefundRequestedBody;

  /// No description provided for @notifRefundExecutedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاسترداد قيد التنفيذ'**
  String get notifRefundExecutedTitle;

  /// No description provided for @notifRefundExecutedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifRefundExecutedBody;

  /// No description provided for @notifRefundVerifiedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم رد المبلغ'**
  String get notifRefundVerifiedTitle;

  /// No description provided for @notifRefundVerifiedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifRefundVerifiedBody;

  /// No description provided for @notifSupportStaffRepliedTitle.
  ///
  /// In ar, this message translates to:
  /// **'رد جديد من خدمة العملاء'**
  String get notifSupportStaffRepliedTitle;

  /// No description provided for @notifSupportStaffRepliedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للقراءة.'**
  String get notifSupportStaffRepliedBody;

  /// No description provided for @notifSupportCaseResolvedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم حل حالتك'**
  String get notifSupportCaseResolvedTitle;

  /// No description provided for @notifSupportCaseResolvedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifSupportCaseResolvedBody;

  /// No description provided for @notifReviewApprovedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم نشر تقييمك'**
  String get notifReviewApprovedTitle;

  /// No description provided for @notifReviewApprovedBody.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا لمشاركتك.'**
  String get notifReviewApprovedBody;

  /// No description provided for @notifReviewRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييمك مش هيتنشر'**
  String get notifReviewRejectedTitle;

  /// No description provided for @notifReviewRejectedBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifReviewRejectedBody;

  /// No description provided for @notifAccountPhoneChangedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير رقم الموبايل'**
  String get notifAccountPhoneChangedTitle;

  /// No description provided for @notifAccountPhoneChangedBody.
  ///
  /// In ar, this message translates to:
  /// **'لو مش انت، تواصل مع الدعم.'**
  String get notifAccountPhoneChangedBody;

  /// No description provided for @notifAccountPasswordChangedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور'**
  String get notifAccountPasswordChangedTitle;

  /// No description provided for @notifAccountPasswordChangedBody.
  ///
  /// In ar, this message translates to:
  /// **'لو مش انت، تواصل مع الدعم.'**
  String get notifAccountPasswordChangedBody;

  /// No description provided for @notifGenericTitle.
  ///
  /// In ar, this message translates to:
  /// **'عندك تحديث جديد'**
  String get notifGenericTitle;

  /// No description provided for @notifGenericBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتفاصيل.'**
  String get notifGenericBody;

  /// No description provided for @stayCashNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'الدفع الكاش مش متاح للشقة دي.'**
  String get stayCashNotAllowed;

  /// No description provided for @stayCashAmountChanged.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المتبقي اتغير. راجع المبلغ الجديد.'**
  String get stayCashAmountChanged;

  /// No description provided for @stayRemainingNotPaid.
  ///
  /// In ar, this message translates to:
  /// **'لازم تسدد المبلغ المتبقي قبل استلام الشقة.'**
  String get stayRemainingNotPaid;

  /// No description provided for @cancellationTermsChanged.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ الاسترداد اتغير. راجع التفاصيل الجديدة.'**
  String get cancellationTermsChanged;

  /// No description provided for @claimAlreadyAnswered.
  ///
  /// In ar, this message translates to:
  /// **'المطالبة دي اتردّ عليها قبل كده.'**
  String get claimAlreadyAnswered;

  /// No description provided for @offerNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'العرض ده مبقاش متاح.'**
  String get offerNotAvailable;

  /// No description provided for @stayNeedsConnection.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة دي محتاجة اتصال بالإنترنت.'**
  String get stayNeedsConnection;

  /// No description provided for @stayStepNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة دي مش متاحة دلوقتي.'**
  String get stayStepNotAvailable;

  /// No description provided for @stayActionDone.
  ///
  /// In ar, this message translates to:
  /// **'تمام، اتسجّل.'**
  String get stayActionDone;

  /// No description provided for @dialogConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get dialogConfirm;

  /// No description provided for @dialogBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get dialogBack;

  /// No description provided for @actionPayRemaining.
  ///
  /// In ar, this message translates to:
  /// **'ادفع المبلغ المتبقي'**
  String get actionPayRemaining;

  /// No description provided for @actionConfirmCash.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد دفع كاش'**
  String get actionConfirmCash;

  /// No description provided for @actionCancelBooking.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحجز'**
  String get actionCancelBooking;

  /// No description provided for @actionConfirmCheckin.
  ///
  /// In ar, this message translates to:
  /// **'استلمت الشقة'**
  String get actionConfirmCheckin;

  /// No description provided for @actionConfirmCheckout.
  ///
  /// In ar, this message translates to:
  /// **'غادرت الشقة'**
  String get actionConfirmCheckout;

  /// No description provided for @actionRespondClaim.
  ///
  /// In ar, this message translates to:
  /// **'الرد على المطالبة'**
  String get actionRespondClaim;

  /// No description provided for @bookingNeedsAction.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب منك: {action}'**
  String bookingNeedsAction(String action);

  /// No description provided for @bookingMsgWaitingHandover.
  ///
  /// In ar, this message translates to:
  /// **'أكّدت استلامك. مستنيين المالك يأكّد تسليم الشقة.'**
  String get bookingMsgWaitingHandover;

  /// No description provided for @bookingMsgHostHandedOver.
  ///
  /// In ar, this message translates to:
  /// **'المالك أكّد تسليم الشقة. أكّد إنك استلمتها.'**
  String get bookingMsgHostHandedOver;

  /// No description provided for @bookingMsgWaitingCheckout.
  ///
  /// In ar, this message translates to:
  /// **'أكّدت مغادرتك. مستنيين المالك يأكّد استلام الشقة.'**
  String get bookingMsgWaitingCheckout;

  /// No description provided for @bookingMsgCancelledByGuest.
  ///
  /// In ar, this message translates to:
  /// **'لغيت الحجز. تفاصيل الاسترداد تحت.'**
  String get bookingMsgCancelledByGuest;

  /// No description provided for @bookingMsgCancelledByPlatform.
  ///
  /// In ar, this message translates to:
  /// **'OnAir لغت الحجز. تفاصيل الاسترداد تحت.'**
  String get bookingMsgCancelledByPlatform;

  /// No description provided for @bookingMsgReopened.
  ///
  /// In ar, this message translates to:
  /// **'حجزك اتفتح تاني. كمّل سداد المتبقي قبل الاستلام.'**
  String get bookingMsgReopened;

  /// No description provided for @ackTitleCheckin.
  ///
  /// In ar, this message translates to:
  /// **'تسليم الشقة'**
  String get ackTitleCheckin;

  /// No description provided for @ackTitleCheckout.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة الشقة'**
  String get ackTitleCheckout;

  /// No description provided for @ackYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get ackYou;

  /// No description provided for @ackOwner.
  ///
  /// In ar, this message translates to:
  /// **'المالك'**
  String get ackOwner;

  /// No description provided for @ackConfirmedAt.
  ///
  /// In ar, this message translates to:
  /// **'أكّد {time}'**
  String ackConfirmedAt(String time);

  /// No description provided for @ackWaiting.
  ///
  /// In ar, this message translates to:
  /// **'مستني التأكيد'**
  String get ackWaiting;

  /// No description provided for @ackKeyLeftSafe.
  ///
  /// In ar, this message translates to:
  /// **'المفتاح اتساب في المكان المتفق عليه'**
  String get ackKeyLeftSafe;

  /// No description provided for @checkinSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'استلمت الشقة فعلًا؟'**
  String get checkinSheetTitle;

  /// No description provided for @checkinSheetBody.
  ///
  /// In ar, this message translates to:
  /// **'أكّد بس لو استلمت الشقة والمفاتيح.'**
  String get checkinSheetBody;

  /// No description provided for @checkinSheetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، استلمتها'**
  String get checkinSheetConfirm;

  /// No description provided for @checkoutSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'غادرت الشقة؟'**
  String get checkoutSheetTitle;

  /// No description provided for @checkoutSheetBody.
  ///
  /// In ar, this message translates to:
  /// **'أكّد بعد ما تسيب الشقة وتسلّم المفاتيح.'**
  String get checkoutSheetBody;

  /// No description provided for @checkoutSheetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، غادرت'**
  String get checkoutSheetConfirm;

  /// No description provided for @sheetNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه'**
  String get sheetNotYet;

  /// No description provided for @checkinProblem.
  ///
  /// In ar, this message translates to:
  /// **'عندي مشكلة في الاستلام'**
  String get checkinProblem;

  /// No description provided for @remainingTitle.
  ///
  /// In ar, this message translates to:
  /// **'سداد المتبقي'**
  String get remainingTitle;

  /// No description provided for @remainingNote.
  ///
  /// In ar, this message translates to:
  /// **'لازم تسدد المتبقي قبل ما تستلم الشقة.'**
  String get remainingNote;

  /// No description provided for @remainingDueLabel.
  ///
  /// In ar, this message translates to:
  /// **'آخر ميعاد للسداد'**
  String get remainingDueLabel;

  /// No description provided for @remainingChooseMethod.
  ///
  /// In ar, this message translates to:
  /// **'هتدفع إزاي؟'**
  String get remainingChooseMethod;

  /// No description provided for @remainingOptionOnline.
  ///
  /// In ar, this message translates to:
  /// **'ادفع أونلاين'**
  String get remainingOptionOnline;

  /// No description provided for @remainingOptionCash.
  ///
  /// In ar, this message translates to:
  /// **'دفعت أو هدفع كاش'**
  String get remainingOptionCash;

  /// No description provided for @remainingPayButton.
  ///
  /// In ar, this message translates to:
  /// **'ادفع {amount}'**
  String remainingPayButton(String amount);

  /// No description provided for @remainingCashButton.
  ///
  /// In ar, this message translates to:
  /// **'كمّل تأكيد الكاش'**
  String get remainingCashButton;

  /// No description provided for @remainingPaidTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم سداد المتبقي'**
  String get remainingPaidTitle;

  /// No description provided for @remainingPaidBody.
  ///
  /// In ar, this message translates to:
  /// **'حجزك مدفوع بالكامل دلوقتي.'**
  String get remainingPaidBody;

  /// No description provided for @remainingFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'الدفع ما كملش ومفيش أي مبلغ اتخصم. تقدر تحاول تاني.'**
  String get remainingFailedBody;

  /// No description provided for @cashTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد دفع كاش'**
  String get cashTitle;

  /// No description provided for @cashAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get cashAmountLabel;

  /// No description provided for @cashAmountLocked.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ثابت ومش ممكن يتغير'**
  String get cashAmountLocked;

  /// No description provided for @cashPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم موبايل اللي استلم الفلوس'**
  String get cashPhoneLabel;

  /// No description provided for @cashPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'01xxxxxxxxx'**
  String get cashPhoneHint;

  /// No description provided for @cashPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم موبايل مصري صحيح.'**
  String get cashPhoneInvalid;

  /// No description provided for @cashWarning.
  ///
  /// In ar, this message translates to:
  /// **'متسلّمش فلوس غير لشخص مفوّض من OnAir.'**
  String get cashWarning;

  /// No description provided for @cashSendCode.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الكود على بريدي'**
  String get cashSendCode;

  /// No description provided for @cashCodeSent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا كود على {email}'**
  String cashCodeSent(String email);

  /// No description provided for @cashCollectorLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستلم'**
  String get cashCollectorLabel;

  /// No description provided for @cashStatement.
  ///
  /// In ar, this message translates to:
  /// **'أؤكد إني سلّمت {amount} كاش لـ {name}'**
  String cashStatement(String amount, String name);

  /// No description provided for @cashResend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الكود تاني'**
  String get cashResend;

  /// No description provided for @cashResendIn.
  ///
  /// In ar, this message translates to:
  /// **'ابعت تاني بعد {time}'**
  String cashResendIn(String time);

  /// No description provided for @cashConfirmButton.
  ///
  /// In ar, this message translates to:
  /// **'أكّد الدفع'**
  String get cashConfirmButton;

  /// No description provided for @cashContactSupport.
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم'**
  String get cashContactSupport;

  /// No description provided for @receiptTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الدفع الكاش'**
  String get receiptTitle;

  /// No description provided for @receiptNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الإيصال'**
  String get receiptNumber;

  /// No description provided for @receiptDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get receiptDate;

  /// No description provided for @receiptBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للحجز'**
  String get receiptBack;

  /// No description provided for @receiptShow.
  ///
  /// In ar, this message translates to:
  /// **'عرض الإيصال'**
  String get receiptShow;

  /// No description provided for @receiptCopied.
  ///
  /// In ar, this message translates to:
  /// **'اتنسخ رقم الإيصال'**
  String get receiptCopied;

  /// No description provided for @cancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحجز'**
  String get cancelTitle;

  /// No description provided for @cancelRefund.
  ///
  /// In ar, this message translates to:
  /// **'هيترجعلك'**
  String get cancelRefund;

  /// No description provided for @cancelNonRefundable.
  ///
  /// In ar, this message translates to:
  /// **'مش هيترجع'**
  String get cancelNonRefundable;

  /// No description provided for @cancelReasonFree.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء مجاني. هيترجعلك المبلغ كله ({amount}).'**
  String cancelReasonFree(String amount);

  /// No description provided for @cancelReasonDepositLost.
  ///
  /// In ar, this message translates to:
  /// **'هيترجعلك {refund}. العربون {deposit} مش هيترجع لأن ميعاد الإلغاء المجاني خلص يوم {date}.'**
  String cancelReasonDepositLost(String refund, String deposit, String date);

  /// No description provided for @cancelReasonDepositLostNoDate.
  ///
  /// In ar, this message translates to:
  /// **'هيترجعلك {refund}. العربون {deposit} مش هيترجع لأن ميعاد الإلغاء المجاني خلص.'**
  String cancelReasonDepositLostNoDate(String refund, String deposit);

  /// No description provided for @cancelReasonNoRefund.
  ///
  /// In ar, this message translates to:
  /// **'مفيش استرداد، لأن الحجز مدفوع بالكامل وعدّى أكتر من 24 ساعة على ميعاد الاستلام.'**
  String get cancelReasonNoRefund;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء (اختياري)'**
  String get cancelReasonTitle;

  /// No description provided for @cancelReasonChangeOfPlans.
  ///
  /// In ar, this message translates to:
  /// **'خططي اتغيرت'**
  String get cancelReasonChangeOfPlans;

  /// No description provided for @cancelReasonFoundOther.
  ///
  /// In ar, this message translates to:
  /// **'لقيت مكان تاني'**
  String get cancelReasonFoundOther;

  /// No description provided for @cancelReasonTravelProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في السفر'**
  String get cancelReasonTravelProblem;

  /// No description provided for @cancelReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب تاني'**
  String get cancelReasonOther;

  /// No description provided for @cancelReasonOtherHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السبب'**
  String get cancelReasonOtherHint;

  /// No description provided for @cancelKeep.
  ///
  /// In ar, this message translates to:
  /// **'خليني محتفظ بالحجز'**
  String get cancelKeep;

  /// No description provided for @cancelDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'متأكد إنك عايز تلغي؟'**
  String get cancelDialogTitle;

  /// No description provided for @cancelDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'هيترجعلك {amount}.'**
  String cancelDialogBody(String amount);

  /// No description provided for @cancelDialogConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، ألغي'**
  String get cancelDialogConfirm;

  /// No description provided for @claimTitle.
  ///
  /// In ar, this message translates to:
  /// **'مطالبة ضرر'**
  String get claimTitle;

  /// No description provided for @claimsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مطالبات الضرر'**
  String get claimsSectionTitle;

  /// No description provided for @claimProtection.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أي مبلغ هيتخصم من غير موافقتك أو قرار من OnAir.'**
  String get claimProtection;

  /// No description provided for @claimAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المطلوب'**
  String get claimAmount;

  /// No description provided for @claimEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get claimEvidence;

  /// No description provided for @claimEvidencePhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة {index} من {count}'**
  String claimEvidencePhoto(String index, String count);

  /// No description provided for @claimPhotoFailed.
  ///
  /// In ar, this message translates to:
  /// **'الصورة ما اتحملتش. اضغط للمحاولة تاني.'**
  String get claimPhotoFailed;

  /// No description provided for @claimAgree.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get claimAgree;

  /// No description provided for @claimDispute.
  ///
  /// In ar, this message translates to:
  /// **'معترض'**
  String get claimDispute;

  /// No description provided for @claimAgreeDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'توافق على المطالبة؟'**
  String get claimAgreeDialogTitle;

  /// No description provided for @claimAgreeDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'انت موافق على مبلغ {amount}.'**
  String claimAgreeDialogBody(String amount);

  /// No description provided for @claimDisputeReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الاعتراض'**
  String get claimDisputeReason;

  /// No description provided for @claimDisputeReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اللي حصل بالتفصيل'**
  String get claimDisputeReasonHint;

  /// No description provided for @claimDisputeTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب 10 حروف على الأقل.'**
  String get claimDisputeTooShort;

  /// No description provided for @claimDisputeSend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الاعتراض'**
  String get claimDisputeSend;

  /// No description provided for @claimCaseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحالة: {number}'**
  String claimCaseNumber(String number);

  /// No description provided for @claimYourAnswer.
  ///
  /// In ar, this message translates to:
  /// **'ردك'**
  String get claimYourAnswer;

  /// No description provided for @claimStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مستنية ردك'**
  String get claimStatusOpen;

  /// No description provided for @claimStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'وافقت'**
  String get claimStatusAccepted;

  /// No description provided for @claimStatusDisputed.
  ///
  /// In ar, this message translates to:
  /// **'اعترضت'**
  String get claimStatusDisputed;

  /// No description provided for @claimStatusMediation.
  ///
  /// In ar, this message translates to:
  /// **'عند OnAir للمراجعة'**
  String get claimStatusMediation;

  /// No description provided for @claimStatusResolved.
  ///
  /// In ar, this message translates to:
  /// **'اتقفلت'**
  String get claimStatusResolved;

  /// No description provided for @claimStatusWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'اتسحبت'**
  String get claimStatusWithdrawn;

  /// No description provided for @claimStatusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'فيه تحديث'**
  String get claimStatusUnknown;

  /// No description provided for @claimOutcomeGuestPays.
  ///
  /// In ar, this message translates to:
  /// **'القرار: تدفع {amount}.'**
  String claimOutcomeGuestPays(String amount);

  /// No description provided for @claimOutcomePartial.
  ///
  /// In ar, this message translates to:
  /// **'القرار: تدفع جزء من المبلغ ({amount}).'**
  String claimOutcomePartial(String amount);

  /// No description provided for @claimOutcomeNoCharge.
  ///
  /// In ar, this message translates to:
  /// **'القرار: مفيش أي مبلغ عليك.'**
  String get claimOutcomeNoCharge;

  /// No description provided for @claimOutcomeWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'المالك سحب المطالبة.'**
  String get claimOutcomeWithdrawn;

  /// No description provided for @offerTitle.
  ///
  /// In ar, this message translates to:
  /// **'عرض بديل من OnAir'**
  String get offerTitle;

  /// No description provided for @offerPayMore.
  ///
  /// In ar, this message translates to:
  /// **'هتدفع {amount} زيادة.'**
  String offerPayMore(String amount);

  /// No description provided for @offerRefundDiff.
  ///
  /// In ar, this message translates to:
  /// **'هيترجعلك {amount}.'**
  String offerRefundDiff(String amount);

  /// No description provided for @offerNoDiff.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فرق في السعر.'**
  String get offerNoDiff;

  /// No description provided for @offerExpires.
  ///
  /// In ar, this message translates to:
  /// **'رد قبل {time}'**
  String offerExpires(String time);

  /// No description provided for @offerAccept.
  ///
  /// In ar, this message translates to:
  /// **'موافق على العرض'**
  String get offerAccept;

  /// No description provided for @offerDecline.
  ///
  /// In ar, this message translates to:
  /// **'لا، عايز استرداد فلوسي'**
  String get offerDecline;

  /// No description provided for @offerAcceptDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'توافق على العرض البديل؟'**
  String get offerAcceptDialogTitle;

  /// No description provided for @offerDeclineDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'ترفض العرض البديل؟'**
  String get offerDeclineDialogTitle;

  /// No description provided for @offerDeclineDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'الاسترداد هيكمل زي ما هو.'**
  String get offerDeclineDialogBody;

  /// No description provided for @offerStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'وافقت على العرض'**
  String get offerStatusAccepted;

  /// No description provided for @offerStatusDeclined.
  ///
  /// In ar, this message translates to:
  /// **'رفضت العرض'**
  String get offerStatusDeclined;

  /// No description provided for @offerStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'العرض انتهى'**
  String get offerStatusExpired;

  /// No description provided for @mockToolsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوات المحاكاة'**
  String get mockToolsTitle;

  /// No description provided for @mockOwnerHandover.
  ///
  /// In ar, this message translates to:
  /// **'المالك أكّد التسليم'**
  String get mockOwnerHandover;

  /// No description provided for @mockOwnerCheckout.
  ///
  /// In ar, this message translates to:
  /// **'المالك أكّد الاستلام'**
  String get mockOwnerCheckout;

  /// No description provided for @mockOwnerCheckoutKey.
  ///
  /// In ar, this message translates to:
  /// **'المالك أكّد الاستلام (المفتاح في مكان آمن)'**
  String get mockOwnerCheckoutKey;

  /// No description provided for @mockCollectorCash.
  ///
  /// In ar, this message translates to:
  /// **'المحصّل سجّل كاش'**
  String get mockCollectorCash;

  /// No description provided for @mockOpenClaim.
  ///
  /// In ar, this message translates to:
  /// **'فتح مطالبة'**
  String get mockOpenClaim;

  /// No description provided for @mockAdvanceRefund.
  ///
  /// In ar, this message translates to:
  /// **'تقديم مرحلة الاسترداد'**
  String get mockAdvanceRefund;

  /// No description provided for @mockChangeTerms.
  ///
  /// In ar, this message translates to:
  /// **'تغيير شروط الإلغاء مرة'**
  String get mockChangeTerms;

  /// No description provided for @offerDates.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ'**
  String get offerDates;

  /// No description provided for @placeAreaCity.
  ///
  /// In ar, this message translates to:
  /// **'{area}، {city}'**
  String placeAreaCity(String area, String city);

  /// No description provided for @authOr.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get authOr;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بـ Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithApple.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بـ Apple'**
  String get authContinueWithApple;

  /// No description provided for @authSocialFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول، حاول مرة أخرى'**
  String get authSocialFailed;

  /// No description provided for @confirmPhoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكّد رقمك'**
  String get confirmPhoneTitle;

  /// No description provided for @confirmPhoneNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير رقم الهاتف'**
  String get confirmPhoneNewTitle;

  /// No description provided for @confirmPhoneSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'هنبعتلك كود على واتساب الرقم ده عشان نتأكد إنه بتاعك'**
  String get confirmPhoneSubtitle;

  /// No description provided for @confirmPhoneEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'حسابك'**
  String get confirmPhoneEmailLabel;

  /// No description provided for @confirmPhoneContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get confirmPhoneContinue;

  /// No description provided for @confirmPhoneCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get confirmPhoneCancel;

  /// No description provided for @confirmPhoneLeaveTitle.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من التسجيل؟'**
  String get confirmPhoneLeaveTitle;

  /// No description provided for @confirmPhoneLeaveBody.
  ///
  /// In ar, this message translates to:
  /// **'لو خرجت، التسجيل مش هيكمل'**
  String get confirmPhoneLeaveBody;

  /// No description provided for @confirmPhoneLeaveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get confirmPhoneLeaveConfirm;

  /// No description provided for @confirmPhoneLeaveStay.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get confirmPhoneLeaveStay;

  /// No description provided for @whatsappCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود'**
  String get whatsappCodeTitle;

  /// No description provided for @whatsappCodeSentTo.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا كود على واتساب {phone}'**
  String whatsappCodeSentTo(String phone);

  /// No description provided for @whatsappOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح واتساب'**
  String get whatsappOpen;

  /// No description provided for @whatsappConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get whatsappConfirm;

  /// No description provided for @whatsappResend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت كود جديد'**
  String get whatsappResend;

  /// No description provided for @whatsappResendIn.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تطلب كود جديد بعد {time}'**
  String whatsappResendIn(String time);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{hours} ساعة و{minutes} دقيقة'**
  String durationHoursMinutes(String hours, String minutes);

  /// No description provided for @whatsappEditNumber.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الرقم'**
  String get whatsappEditNumber;

  /// No description provided for @whatsappNotOnWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'الرقم ده مش عليه واتساب. استخدم رقم عليه واتساب'**
  String get whatsappNotOnWhatsApp;

  /// No description provided for @whatsappContactSupport.
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم'**
  String get whatsappContactSupport;

  /// No description provided for @whatsappUseLatestCode.
  ///
  /// In ar, this message translates to:
  /// **'استخدم آخر كود وصلك'**
  String get whatsappUseLatestCode;

  /// No description provided for @otpBlockedUntil.
  ///
  /// In ar, this message translates to:
  /// **'اتوقف إرسال الأكواد مؤقتًا لحد {date}. لو محتاج مساعدة كلّم الدعم'**
  String otpBlockedUntil(String date);

  /// No description provided for @otpBlockedNoDate.
  ///
  /// In ar, this message translates to:
  /// **'اتوقف إرسال الأكواد مؤقتًا. لو محتاج مساعدة كلّم الدعم'**
  String get otpBlockedNoDate;

  /// No description provided for @authRateLimitedNoTime.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير. جرّب تاني بعد شوية.'**
  String get authRateLimitedNoTime;

  /// No description provided for @whatsappNotSentYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما بعتناش كود على {phone}. تقدر تطلب كود بعد ما العداد يخلص'**
  String whatsappNotSentYet(String phone);

  /// No description provided for @otpAttestationFailed.
  ///
  /// In ar, this message translates to:
  /// **'مش قادرين نتأكد إن التطبيق أصلي. حدّث التطبيق من المتجر وجرّب تاني'**
  String get otpAttestationFailed;

  /// No description provided for @otpTemporarilyUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة مشغولة دلوقتي، جرّب بعد شوية'**
  String get otpTemporarilyUnavailable;

  /// No description provided for @otpAttemptsExceeded.
  ///
  /// In ar, this message translates to:
  /// **'جربت كتير، اطلب كود جديد'**
  String get otpAttemptsExceeded;

  /// No description provided for @confirmPhoneWelcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بيك في OnAir'**
  String get confirmPhoneWelcome;

  /// No description provided for @phoneChanged.
  ///
  /// In ar, this message translates to:
  /// **'رقمك اتغيّر'**
  String get phoneChanged;

  /// No description provided for @accountSignInMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدخول'**
  String get accountSignInMethod;

  /// No description provided for @accountMethodGoogle.
  ///
  /// In ar, this message translates to:
  /// **'Google'**
  String get accountMethodGoogle;

  /// No description provided for @accountMethodApple.
  ///
  /// In ar, this message translates to:
  /// **'Apple'**
  String get accountMethodApple;

  /// No description provided for @accountMethodEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد'**
  String get accountMethodEmail;

  /// No description provided for @accountPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get accountPhone;

  /// No description provided for @accountPhoneConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'متأكد'**
  String get accountPhoneConfirmed;

  /// No description provided for @accountChangePhone.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get accountChangePhone;

  /// No description provided for @verifyPhoneOnWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'أكّد رقمك على واتساب'**
  String get verifyPhoneOnWhatsApp;

  /// No description provided for @supportTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get supportTitle;

  /// No description provided for @supportSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إحنا هنا عشان نساعدك'**
  String get supportSubtitle;

  /// Support screen hero supporting line under the headline
  ///
  /// In ar, this message translates to:
  /// **'افتح حالة جديدة أو تابع حالاتك، وفريق OnAir هيرد عليك بأسرع وقت.'**
  String get supportHeroBody;

  /// Case number line on the case details summary card
  ///
  /// In ar, this message translates to:
  /// **'رقم الحالة {code}'**
  String supportCaseNumber(Object code);

  /// No description provided for @supportMyCases.
  ///
  /// In ar, this message translates to:
  /// **'حالاتي'**
  String get supportMyCases;

  /// No description provided for @supportFinishedCases.
  ///
  /// In ar, this message translates to:
  /// **'حالات منتهية'**
  String get supportFinishedCases;

  /// No description provided for @supportNewCase.
  ///
  /// In ar, this message translates to:
  /// **'حالة جديدة'**
  String get supportNewCase;

  /// No description provided for @supportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفتحتش أي حالة'**
  String get supportEmpty;

  /// No description provided for @supportLastUpdate.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {time}'**
  String supportLastUpdate(String time);

  /// No description provided for @supportStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get supportStatusOpen;

  /// No description provided for @supportStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد المتابعة'**
  String get supportStatusInProgress;

  /// No description provided for @supportStatusWaitingUser.
  ///
  /// In ar, this message translates to:
  /// **'مستني ردك'**
  String get supportStatusWaitingUser;

  /// No description provided for @supportStatusResolved.
  ///
  /// In ar, this message translates to:
  /// **'اتحلّت'**
  String get supportStatusResolved;

  /// No description provided for @supportStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مقفولة'**
  String get supportStatusClosed;

  /// No description provided for @supportStatusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حالة غير معروفة'**
  String get supportStatusUnknown;

  /// No description provided for @supportTypeBooking.
  ///
  /// In ar, this message translates to:
  /// **'حجز'**
  String get supportTypeBooking;

  /// No description provided for @supportTypePayment.
  ///
  /// In ar, this message translates to:
  /// **'دفع'**
  String get supportTypePayment;

  /// No description provided for @supportTypeRefund.
  ///
  /// In ar, this message translates to:
  /// **'استرداد'**
  String get supportTypeRefund;

  /// No description provided for @supportTypePropertyIssue.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في الشقة'**
  String get supportTypePropertyIssue;

  /// No description provided for @supportTypeOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get supportTypeOther;

  /// No description provided for @supportTypeDamageDispute.
  ///
  /// In ar, this message translates to:
  /// **'اعتراض على مطالبة'**
  String get supportTypeDamageDispute;

  /// No description provided for @supportTypeComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get supportTypeComplaint;

  /// No description provided for @supportTypeStayException.
  ///
  /// In ar, this message translates to:
  /// **'استثناء في الإقامة'**
  String get supportTypeStayException;

  /// No description provided for @supportTypeUnknown.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get supportTypeUnknown;

  /// No description provided for @supportType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المشكلة'**
  String get supportType;

  /// No description provided for @supportLinkBooking.
  ///
  /// In ar, this message translates to:
  /// **'اربط بحجز'**
  String get supportLinkBooking;

  /// No description provided for @supportLinkedBooking.
  ///
  /// In ar, this message translates to:
  /// **'الحجز {code}'**
  String supportLinkedBooking(String code);

  /// No description provided for @supportLinkedProperty.
  ///
  /// In ar, this message translates to:
  /// **'الشقة: {title}'**
  String supportLinkedProperty(String title);

  /// No description provided for @supportDescription.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اللي حصل'**
  String get supportDescription;

  /// No description provided for @supportDescriptionTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب 10 حروف على الأقل'**
  String get supportDescriptionTooShort;

  /// No description provided for @supportSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get supportSend;

  /// No description provided for @supportCreated.
  ///
  /// In ar, this message translates to:
  /// **'وصلتنا حالتك رقم {code}'**
  String supportCreated(String code);

  /// No description provided for @supportDiscardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسيب الحالة من غير ما تبعتها؟'**
  String get supportDiscardTitle;

  /// No description provided for @supportDiscard.
  ///
  /// In ar, this message translates to:
  /// **'سيبها'**
  String get supportDiscard;

  /// No description provided for @supportKeepEditing.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get supportKeepEditing;

  /// No description provided for @supportReplyHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ردك'**
  String get supportReplyHint;

  /// No description provided for @supportOnAir.
  ///
  /// In ar, this message translates to:
  /// **'OnAir'**
  String get supportOnAir;

  /// No description provided for @supportCaseClosed.
  ///
  /// In ar, this message translates to:
  /// **'الحالة دي اتقفلت'**
  String get supportCaseClosed;

  /// No description provided for @supportOpenNewCase.
  ///
  /// In ar, this message translates to:
  /// **'افتح حالة جديدة'**
  String get supportOpenNewCase;

  /// No description provided for @supportResolvedNotice.
  ///
  /// In ar, this message translates to:
  /// **'الحالة اتحلّت. لو لسه محتاج مساعدة ردّ هنا وهنفتحها تاني'**
  String get supportResolvedNotice;

  /// No description provided for @supportCaseNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الحالة دي مش موجودة'**
  String get supportCaseNotFound;

  /// No description provided for @supportBackToSupport.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع للدعم'**
  String get supportBackToSupport;

  /// No description provided for @supportAttach.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get supportAttach;

  /// No description provided for @supportAttachCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get supportAttachCamera;

  /// No description provided for @supportAttachGallery.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get supportAttachGallery;

  /// No description provided for @supportAttachPdf.
  ///
  /// In ar, this message translates to:
  /// **'ملف PDF'**
  String get supportAttachPdf;

  /// No description provided for @supportAttachHint.
  ///
  /// In ar, this message translates to:
  /// **'لحد {count} ملفات، صور أو PDF'**
  String supportAttachHint(int count);

  /// No description provided for @supportAttachRemove.
  ///
  /// In ar, this message translates to:
  /// **'شيل الملف'**
  String get supportAttachRemove;

  /// No description provided for @supportAttachRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get supportAttachRetry;

  /// No description provided for @supportAttachFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل الرفع'**
  String get supportAttachFailed;

  /// No description provided for @supportAttachmentRejectedTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'الملف أكبر من {size} ميجا'**
  String supportAttachmentRejectedTooLarge(int size);

  /// No description provided for @supportAttachmentRejectedType.
  ///
  /// In ar, this message translates to:
  /// **'النوع ده مش مسموح. صور أو PDF بس'**
  String get supportAttachmentRejectedType;

  /// No description provided for @supportAttachmentRejectedTooMany.
  ///
  /// In ar, this message translates to:
  /// **'وصلت للحد: {count} ملفات'**
  String supportAttachmentRejectedTooMany(int count);

  /// No description provided for @supportFaq.
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة الشائعة'**
  String get supportFaq;

  /// No description provided for @supportFaqSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الأسئلة'**
  String get supportFaqSearch;

  /// No description provided for @supportFaqNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نتايج'**
  String get supportFaqNoResults;

  /// No description provided for @supportFaqStale.
  ///
  /// In ar, this message translates to:
  /// **'ممكن تكون المعلومات دي قديمة'**
  String get supportFaqStale;

  /// No description provided for @supportCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بخدمة العملاء'**
  String get supportCall;

  /// No description provided for @supportCallHours.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد العمل: {hours}'**
  String supportCallHours(String hours);

  /// No description provided for @supportCallCopied.
  ///
  /// In ar, this message translates to:
  /// **'اتنسخ الرقم'**
  String get supportCallCopied;

  /// No description provided for @accountEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get accountEdit;

  /// No description provided for @accountEditName.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get accountEditName;

  /// No description provided for @accountNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get accountNameLabel;

  /// No description provided for @accountNameInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الاسم لازم يكون من 2 لـ 80 حرف'**
  String get accountNameInvalid;

  /// No description provided for @accountSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get accountSave;

  /// No description provided for @accountSectionGeneral.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get accountSectionGeneral;

  /// No description provided for @accountSectionSecurity.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get accountSectionSecurity;

  /// No description provided for @accountSectionSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get accountSectionSupport;

  /// No description provided for @accountSectionLegal.
  ///
  /// In ar, this message translates to:
  /// **'قانوني'**
  String get accountSectionLegal;

  /// No description provided for @accountNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get accountNotifications;

  /// No description provided for @accountAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get accountAppearance;

  /// No description provided for @accountLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get accountLanguage;

  /// No description provided for @accountCrashReports.
  ///
  /// In ar, this message translates to:
  /// **'إرسال تقارير الأعطال'**
  String get accountCrashReports;

  /// No description provided for @accountCrashReportsHint.
  ///
  /// In ar, this message translates to:
  /// **'بتساعدنا نصلّح المشاكل، وممكن تتربط بحجزك'**
  String get accountCrashReportsHint;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجهاز'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @accountSecurityRow.
  ///
  /// In ar, this message translates to:
  /// **'الأمان والأجهزة'**
  String get accountSecurityRow;

  /// No description provided for @accountTerms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get accountTerms;

  /// No description provided for @accountPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get accountPrivacy;

  /// No description provided for @accountSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get accountSignOut;

  /// No description provided for @accountSignOutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من حسابك؟'**
  String get accountSignOutConfirm;

  /// No description provided for @accountSignOutCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get accountSignOutCancel;

  /// No description provided for @accountDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get accountDelete;

  /// No description provided for @accountVisitorTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك عشان تتابع حجوزاتك'**
  String get accountVisitorTitle;

  /// No description provided for @accountChangePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get accountChangePassword;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get accountCurrentPassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get accountNewPassword;

  /// No description provided for @accountConfirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get accountConfirmPassword;

  /// No description provided for @accountPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتين المرور مش زي بعض'**
  String get accountPasswordMismatch;

  /// No description provided for @accountPasswordSameAsOld.
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة مرور مختلفة عن الحالية'**
  String get accountPasswordSameAsOld;

  /// No description provided for @accountPasswordIncorrect.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية غلط'**
  String get accountPasswordIncorrect;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور، وخرّجنا باقي الأجهزة'**
  String get accountPasswordChanged;

  /// No description provided for @accountDevices.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة المسجّل دخولها'**
  String get accountDevices;

  /// No description provided for @accountThisDevice.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز ده'**
  String get accountThisDevice;

  /// No description provided for @accountLastActive.
  ///
  /// In ar, this message translates to:
  /// **'آخر نشاط {time}'**
  String accountLastActive(String time);

  /// No description provided for @accountUnknownDevice.
  ///
  /// In ar, this message translates to:
  /// **'جهاز'**
  String get accountUnknownDevice;

  /// No description provided for @accountEndSession.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get accountEndSession;

  /// No description provided for @accountEndSessionOn.
  ///
  /// In ar, this message translates to:
  /// **'خروج من {device}'**
  String accountEndSessionOn(String device);

  /// No description provided for @accountEndOthers.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج من كل الأجهزة التانية'**
  String get accountEndOthers;

  /// No description provided for @accountEndOthersConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هتخرج من كل الأجهزة ما عدا الجهاز ده'**
  String get accountEndOthersConfirm;

  /// No description provided for @accountSessionIsCurrent.
  ///
  /// In ar, this message translates to:
  /// **'ده الجهاز اللي معاك. استخدم «تسجيل الخروج»'**
  String get accountSessionIsCurrent;

  /// No description provided for @prefsDeviceBlocked.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات الجهاز مقفولة للتطبيق'**
  String get prefsDeviceBlocked;

  /// No description provided for @prefsOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'افتح الإعدادات'**
  String get prefsOpenSettings;

  /// No description provided for @prefsPush.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات الجهاز'**
  String get prefsPush;

  /// No description provided for @prefsEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد'**
  String get prefsEmail;

  /// No description provided for @prefsMandatory.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات ضرورية ومش بتتقفل'**
  String get prefsMandatory;

  /// No description provided for @prefsMandatoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلزامي'**
  String get prefsMandatoryLabel;

  /// No description provided for @prefsSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحفظ التغيير'**
  String get prefsSaveFailed;

  /// No description provided for @prefsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات مش متاحة دلوقتي. جرّب تاني بعد شوية'**
  String get prefsUnavailable;

  /// No description provided for @notifCategoryBooking.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات'**
  String get notifCategoryBooking;

  /// No description provided for @notifCategoryPayment.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get notifCategoryPayment;

  /// No description provided for @notifCategorySupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get notifCategorySupport;

  /// No description provided for @notifCategoryReminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get notifCategoryReminders;

  /// No description provided for @notifCategoryReview.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get notifCategoryReview;

  /// No description provided for @notifCategoryRefund.
  ///
  /// In ar, this message translates to:
  /// **'المبالغ المستردة'**
  String get notifCategoryRefund;

  /// No description provided for @notifCategoryAccount.
  ///
  /// In ar, this message translates to:
  /// **'أمان الحساب'**
  String get notifCategoryAccount;

  /// No description provided for @notifCategoryUnknown.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get notifCategoryUnknown;

  /// No description provided for @deleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteTitle;

  /// No description provided for @deleteWhatGoes.
  ///
  /// In ar, this message translates to:
  /// **'هنمسح بيانات حساب المستأجر: المفضلة والأجهزة المسجّلة. ولو مفيش حساب شريك بنفس البريد هنمسح كمان الاسم والبريد والرقم والتفضيلات'**
  String get deleteWhatGoes;

  /// No description provided for @deleteScopeNote.
  ///
  /// In ar, this message translates to:
  /// **'الحذف هنا لحساب المستأجر بس. لو عندك حساب شريك (مالك عقار أو مكتب) بنفس البريد، هيفضل زي ما هو وتقدر تدخل بيه في تطبيق الشركاء'**
  String get deleteScopeNote;

  /// No description provided for @accountGuestDeleted.
  ///
  /// In ar, this message translates to:
  /// **'اتحذف حساب المستأجر ده. تواصل مع خدمة العملاء لو عايز ترجّعه.'**
  String get accountGuestDeleted;

  /// No description provided for @deleteWhatStays.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتك ومدفوعاتك القديمة هتفضل محفوظة من غير بياناتك، زي ما القانون بيطلب'**
  String get deleteWhatStays;

  /// No description provided for @deleteFinal.
  ///
  /// In ar, this message translates to:
  /// **'الحذف نهائي ومالوش رجوع'**
  String get deleteFinal;

  /// No description provided for @deleteUnderstand.
  ///
  /// In ar, this message translates to:
  /// **'فاهم إن الحذف نهائي'**
  String get deleteUnderstand;

  /// No description provided for @deleteCta.
  ///
  /// In ar, this message translates to:
  /// **'احذف حسابي'**
  String get deleteCta;

  /// No description provided for @deleteBlockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تحذف الحساب دلوقتي'**
  String get deleteBlockedTitle;

  /// No description provided for @deleteBlockerBooking.
  ///
  /// In ar, this message translates to:
  /// **'عندك حجز لسه شغال {code}'**
  String deleteBlockerBooking(String code);

  /// No description provided for @deleteBlockerRefund.
  ///
  /// In ar, this message translates to:
  /// **'عندك استرداد لسه بيتنفذ {code}'**
  String deleteBlockerRefund(String code);

  /// No description provided for @deleteBlockerClaim.
  ///
  /// In ar, this message translates to:
  /// **'عندك مطالبة لسه مفتوحة {code}'**
  String deleteBlockerClaim(String code);

  /// No description provided for @deleteCodeSent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا كود على {email}'**
  String deleteCodeSent(String email);

  /// No description provided for @deleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحذف'**
  String get deleteConfirm;

  /// No description provided for @deleteDone.
  ///
  /// In ar, this message translates to:
  /// **'حسابك اتحذف'**
  String get deleteDone;

  /// No description provided for @accountHasActiveBookings.
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تحذف الحساب وعندك حجز أو استرداد لسه شغال'**
  String get accountHasActiveBookings;

  /// No description provided for @exitConfirmHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مرة أخرى للخروج'**
  String get exitConfirmHint;

  /// No description provided for @otpFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود التأكيد، 6 أرقام'**
  String get otpFieldLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
