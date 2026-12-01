# Data Inventory

What the release build collects, keeps and sends (specs/008 FR-028, FR-029). This file is the one
source for [data-safety.md](data-safety.md) and `ios/Runner/PrivacyInfo.xcprivacy`.
`python tool/check_privacy_disclosures.py` fails when the three disagree. A change to what the app
sends changes all three in the same commit.

Basis: the app code read on 2026-12-01, the `onair-backend` checkout (`develop`, `4416ee5`) where a
row says what the server keeps, and a [network capture](#network-capture-2026-12-01) of the signed-in
Staging journey.

## How to read the table

- `sentTo`: `none` means the value never leaves the device. Such a row says `not collected` in both
  reference columns.
- `linkedToGuest`: whether OnAir keeps it against the account, or can match it to one (a booking or
  request ID is enough).
- `optional`: `yes` only when the guest chooses whether to give it, and can sign up, pay a booking by
  card and complete the stay without it. A row that is in doubt, or mixes both, says `no`. A visitor can
  browse and search without an account.
- `dataSafetyRef` is the Google Play type (`Category / Type`). `privacyManifestRef` is the Apple
  collected-data key without its `NSPrivacyCollectedDataType` prefix.

## Data types

| dataType | purpose | source | storedWhere | sentTo | linkedToGuest | optional | dataSafetyRef | privacyManifestRef |
|---|---|---|---|---|---|---|---|---|
| Name | Account management; App functionality | Email sign-up, «أكّد رقمك», profile edit (`SupabaseAuthRepository`, `SupabasePhoneVerificationRepository`, `SupabaseAccountRepository`); Google or Apple ID token | backend | OnAir backend | yes | no | Personal info / Name | Name |
| Email address | Account management; App functionality | Sign-up, sign-in, recovery, Google or Apple ID token (an Apple relay address included) | backend | OnAir backend; Resend (email codes, via backend) | yes | no | Personal info / Email address | EmailAddress |
| Guest phone number | Account management; App functionality; Fraud prevention / security | «أكّد رقمك» and phone change (`SupabasePhoneVerificationRepository.start`) | backend | OnAir backend; Meta (WhatsApp, via backend) to deliver the confirmation code | yes | no | Personal info / Phone number | PhoneNumber |
| Cash collector's phone number | App functionality | Typed by the guest to confirm a cash payment (`SupabaseStayRepository`, `guest_start_cash_confirmation`) | backend | OnAir backend | yes | yes | Personal info / Phone number | PhoneNumber |
| Account ID and session | Account management; App functionality | Supabase Auth; the session token goes with every signed-in request | device secure storage; backend | OnAir backend | yes | no | Personal info / User IDs | UserID |
| Password | Account management | Email sign-up, sign-in, recovery and change. Not asked for Google or Apple sign-in. The app never stores it | backend (hashed by the auth service) | OnAir backend | yes | yes | Personal info / Other info | OtherDataTypes |
| Language and accepted terms version | Account management; App functionality | Sign-up, profile, device registration (`locale`, `accepted_terms_version`) | device prefs (language); backend | OnAir backend | yes | no | Personal info / Other info | OtherDataTypes |
| App version, OS version and device model | Account management; Fraud prevention / security | `User-Agent` header (`UserAgentBuilder`), shown to the guest in the active sessions list; the Supabase client's `x-client-info` header, which adds the OS build string | backend (sessions, request logs) | OnAir backend | yes | no | Personal info / Other info | OtherDataTypes |
| Bookings, payment references and receipts | App functionality | Quote, payment start, remaining payment, cash confirmation (`SupabaseBookingFlowRepository`, `SupabaseStayRepository`). Card data is typed on Kashier's page in the system browser and never reaches the app | backend; device cache (offline copy) | OnAir backend; Kashier (in browser) | yes | no | Financial info / Purchase history | PurchaseHistory |
| Search criteria | App functionality | Destination text, dates, guests and filters (`SupabaseListingsRepository`). The search functions are read-only, so they store nothing | device prefs (last search) | OnAir backend | yes | no | App activity / In-app search history | SearchHistory |
| Support messages | App functionality | New case and replies (`SupabaseSupportRepository`) | backend | OnAir backend | yes | yes | Messages / Other in-app messages | CustomerSupport |
| Attached photos | App functionality | Camera or gallery on a support case. Re-encoded as JPEG without EXIF, location included (`ImageSanitizer`) | backend; private copy on device | OnAir backend (storage by signed link) | yes | yes | Photos and videos / Photos | PhotosorVideos |
| Attached PDF files | App functionality | File picker on a support case. Sent as picked, with the file's own metadata | backend | OnAir backend (storage by signed link) | yes | yes | Files and docs / Files and docs | OtherUserContent |
| Reviews and written notes | App functionality | Rating and comment (`guest_submit_review`), cancellation reason and note, damage claim answer | backend; an approved review is public | OnAir backend | yes | yes | App activity / Other user-generated content | OtherUserContent |
| Favorites, notification settings and stay confirmations | App functionality | Favorites, notification read state and preferences, check-in and check-out confirmation, replacement offer answer | backend | OnAir backend | yes | no | App activity / Other actions | OtherUsageData |
| Push token and platform | App functionality | FCM registration, with its Firebase installation ID, and `DeviceRegistrationService` after sign-in. Android registers even when notifications are off; iOS only when they are allowed | backend; Google Firebase | OnAir backend; Google Firebase | yes | no | Device or other IDs / Device or other IDs | DeviceID |
| Device identifier for code sending limits | Fraud prevention / security | Android `ANDROID_ID`, or a random Keychain ID on iOS, sent only with `POST /v1/otp/send` (`OtpSendInterceptor`) | device Keychain (iOS); backend keeps a keyed hash | OnAir backend | yes | no | Device or other IDs / Device or other IDs | DeviceID |
| App attestation token | Fraud prevention / security | Play Integrity or App Attest through Firebase App Check (`AppAttestation`) | none (memory) | Google Firebase; OnAir backend (checked, not kept) | no | no | Device or other IDs / Device or other IDs | DeviceID |
| Crashlytics installation ID | Diagnostics | Firebase Crashlytics, while the switch is on | Crashlytics | Google Firebase | yes | yes | Device or other IDs / Device or other IDs | DeviceID |
| Crash logs | Diagnostics | Crashes, app-not-responding events and handled errors; messages are redacted on the device (`CrashlyticsCrashReporter`) | Crashlytics | Google Firebase | yes | yes | App info and performance / Crash logs | CrashData |
| Diagnostic events | Diagnostics | Payment and cancellation steps with `booking_id` or `request_id`, the `flavor` key, device and OS facts | Crashlytics | Google Firebase | yes | yes | App info and performance / Diagnostics | OtherDiagnosticData |
| Offline copies and device preferences | App functionality | Bookings cache, arrival instructions, open payment attempt, downloaded private files, public home and FAQ caches, theme, crash report switch | device secure storage; device prefs; app files | none | no | no | not collected | not collected |

The crash report switch (Account → «إرسال تقارير الأعطال») is on by default. Off stops the last three
Crashlytics rows at once and deletes unsent reports.

The crash rows are **linked** (owner, 2026-12-01). The app sets no user ID, and a report holds no name,
phone or email, but its `booking_id` or `request_id` can be matched to a guest in the backend. Apple
counts that as linked to the user's identity. Checked the same day: WhatsApp's App Store label lists
Diagnostics, crash data included, as linked to the user. InstaPay's labels declare no data collection at
all, so they were not taken as a model.

## Not collected

| Item | How it is checked |
|---|---|
| Location, precise or approximate | `tool/audit_permissions.py`: no location permission or `NSLocation*` key. Photos lose their EXIF. IP addresses reach the servers as with any request and are not used to locate the guest |
| Advertising ID and ad tracking | `AD_ID` removed in the manifest and audited; no ad or analytics package; `NSPrivacyTracking` false |
| Card number or other payment instrument | Kashier opens in the system browser tab, never in a WebView |
| Contacts, calendar, audio, health, SMS, call log, installed apps, web history | No permission and no API for them |

## Other recipients

- **Property owner or office**: sees the guest's name, the dates and the guest count of a booking
  request. The server shows it; the app sends nothing to them directly.
- **Public**: an approved review is shown with the reviewer's name abbreviated.
- **Supabase and Cloudflare** host the OnAir backend. **Resend** delivers email. **Meta** delivers the
  WhatsApp code. **Google Firebase** delivers pushes, attests the app and receives crash reports.
  **Kashier** takes the payment.
- **Google and Apple sign-in** give the app a name, an email and an ID token after the guest chooses them.

**Sharing** (project owner, 2026-12-01): OnAir shares no personal data with anyone; only the guest's
name, and possibly a profile photo, is shown to others. The companies above handle data only to run the
service for OnAir. **The app has no profile photo today** (deferred in 006); adding one changes this
file, the Data safety answers and the manifest in the same commit.

## After account deletion

The owner's statement (2026-12-01), to be replaced by a full policy later:

- All of the guest's personal data is deleted from the system as soon as the account is deleted.
- Booking data is linked to other users, the owners of the apartments and properties, so it is not
  deleted from their side.
- The name of the person who booked stays recorded on the booking although the account is deleted.
- A dedicated policy for this gets its own full plan and implementation later.

## Network capture (2026-12-01)

Two walks by the project owner on the Infinix Note 50s, with a profile build of `staging` against the
Staging backend, recorded through the Dart VM service. Only hosts, masked paths, header names and body
field names were kept.

**Hosts**: the Staging Supabase project (auth, REST, RPC, Realtime socket) and `api.on-air.website`
(payment start, upload signing and upload, file link and download, code sending). The only other
requests were to `cdn.mock.onair.test`, from a Home cache an earlier mock build had left on the phone.
Listing photos came from the on-device image cache, so no image host was recorded.

**Rows seen on the wire**: email and password (sign-in); account ID and session; guest phone number
(phone change); name (profile update, refused, see below); language; app version, OS version and device
model; search criteria; booking and payment references (quote, payment start, a test payment); support
messages (new case and reply); photos (**JPEG without EXIF**); PDF; favorites and notification
settings; push token and platform; device identifier (`X-Device-Id`, on `POST /v1/otp/send` only). No
personal field outside the table was found.

**Not covered**:

- Sign-up, Google sign-in, reviews, check-in and check-out confirmation, and everything whose server
  part is missing (cash collector's phone, cancellation, damage claim, replacement offer).
- The App Check token: Play Integrity refuses a sideloaded build, so the code send was refused
  (`APP_ATTESTATION_FAILED`) and carried no token.
- Traffic of the native Firebase libraries (push, installations, crash reports, App Check), the Kashier
  page in the browser, and the Realtime socket's messages.

**Found during the walks** (not disclosure issues):

| Finding | Where it is fixed |
|---|---|
| Changing the name fails: Staging's `common_update_profile` needs the name and the language together, and the app sends one of them (006 U7, partial update). The language sync fails the same way | backend |
| `POST /v1/account/password` answers 404 (006 U8), so changing the password cannot work. Found by calling the route, not on the walk | backend |
| The app asks for bookings and the unread count while signed out, and gets 401 | app, fixed the same day (`test/app/signed_out_reads_test.dart`) |

A tool note for the next capture: an app started paused holds **every** isolate. The first walk left the
JSON decoder paused, so replies over 10,000 bytes never arrived and Home, search and notifications
seemed broken. The second walk released all isolates and showed none of that.

## Open items

| # | Item | Owner |
|---|---|---|
| I4 | Write the deletion and retention policy ([above](#after-account-deletion), Guest Plan §19 item 7). The app's text (`deleteWhatStays`), Guest Plan §6.17 and the 006 backend contract still say kept records carry no personal data, so they change with it, and before the server deletion is built | project owner / legal |

## Closed items

| # | Outcome (2026-12-01) |
|---|---|
| I1 | The network capture was taken and compared (above); its gaps are listed there |
| I2 | The Crashlytics rows are declared linked |
| I3 | The password stays under "Other info" / "Other data", the closest type either store offers |
