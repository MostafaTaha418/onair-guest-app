# Research: Guest Pilot Readiness (G6)

Each decision follows the same shape: Decision, Rationale, Alternatives considered. The spec has no
open NEEDS CLARIFICATION items. The clarifications (2026-11-29) fixed the crash tool, the distribution
channel, the pilot backend, the reviewer account, the link domain, crash consent and the reference
device.

## R1 — Crash tool integration shape

**Decision**: Add `firebase_crashlytics`, pinned to the FlutterFire BOM 4.20.1 line that the pinned
`firebase_core`/`firebase_messaging`/`firebase_app_check` belong to. Wrap it in a new
`CrashlyticsCrashReporter` that implements the existing `core/logging/CrashReporter` interface, which
grows a `fatal` flag on `record`, `recordDiagnostic(DiagnosticEvent, {bookingId, requestId})` and `setEnabled(bool)` (contracts/crash-reporting.md); keys and breadcrumbs are set only inside the implementation. `bootstrap` routes
`FlutterError.onError` (fatal) and `PlatformDispatcher.instance.onError` (fatal) to it, in remote mode
only. Mock mode and tests keep `NoopCrashReporter`.

**Rationale**: The interface already exists, so features never import Firebase (Principle VII). Staying
on the same BOM avoids the GTMSessionFetcher / Google Sign-In 10.x conflict noted in `pubspec.yaml`.
Crashlytics uses the Firebase projects that each flavor already has (`google-services.json` /
`GoogleService-Info.plist` for staging and production).

**Alternatives considered**: Sentry, which was rejected in clarification Q1. Calling
`FirebaseCrashlytics.instance` directly from features was rejected because it breaks layering and makes
redaction bypassable.

## R2 — Keeping personal data out of crash reports

**Decision**: Defence in depth, enforced inside `CrashlyticsCrashReporter`:
1. Every error is sent as a `RedactedError` wrapper. Its `toString()` is the original `runtimeType` plus
   the message run through `AppLogger.redact` (phone, email, JWT), with quoted substrings
   (`"…"`/`'…'`) replaced by `[text]` and the result cut to 300 characters. Stack traces are sent
   unchanged, because they hold code locations only.
2. There is **no** `setUserIdentifier`: reports are not linked to a guest.
3. Custom keys go through an allow-list: `flavor`, `request_id`, `booking_id` (UUID-validated),
   `route` (the route **template**, for example `/bookings/:id`, never the concrete path). Any other
   key is dropped.
4. Breadcrumbs (`log`) accept only `DiagnosticEvent` enum names plus allow-listed ids. There is no
   free-form `log(String)` from features, so search text, review comments and support messages cannot
   enter a report.
5. `AppLogger` lines are **not** forwarded to Crashlytics.

**Rationale**: Redaction by regex alone misses names and free text (FR-007, FR-013). Banning free text
structurally is the only testable guarantee. Unit tests feed known PII strings and assert that the fake
Crashlytics receives none of them.

**Alternatives considered**: Forwarding all logs as breadcrumbs with redaction was rejected because
names and free text cannot be detected reliably. Setting the user id as a UUID was rejected because it
makes Data safety "linked to user" and adds nothing the request reference does not.

**Amended 2026-12-01 (owner)**: there is still no user identifier, but the stores are told crash data
is linked to the guest, because `booking_id` and `request_id` can be matched to one in the backend
(`docs/release/data-inventory.md`).

## R3 — The §15 diagnostic events without analytics

**Decision**: A `DiagnosticEvent` enum (`paymentStarted`, `paymentReturnReceived`, `paymentVerified`,
`paymentVerificationTimeout`, `bookingCancelRequested`) is recorded as Crashlytics breadcrumbs with
`booking_id`/`request_id` only. `paymentVerificationTimeout` is also recorded as a **non-fatal**, so a
payment-confirmation delay shows up as an issue cluster even with no crash.

**Rationale**: §15 wants these events to spot webhook delays. Crashlytics breadcrumbs plus a non-fatal
give that without adding Firebase Analytics. Analytics would need consent (Principle IV) and extra
Data-safety lines, and it is out of scope (spec Assumptions).

**Alternatives considered**: Firebase Analytics was rejected for the consent and scope reasons above. A
backend event table was rejected because it is server work, and the server already logs payment state.

## R4 — The crash-report switch (FR-012a)

**Decision**: The «إرسال تقارير الأعطال» / "Send crash reports" `Switch` row sits in Account → General
(it is shown to visitors too, because it is a device preference). The value is stored as
`crash_reports_enabled` in `AppSettingsStore` (default `true`) and read in `bootstrap` **before** the
reporter is enabled. Turning it off calls `setCrashlyticsCollectionEnabled(false)` and
`deleteUnsentReports()`. Turning it on calls `setCrashlyticsCollectionEnabled(true)`. The row disables
while the write is in flight, so a rapid double toggle is impossible.

**Rationale**: The native Crashlytics flag persists across restarts too, but the app-owned preference
is the source of truth and is testable. Reading it before enabling means a guest who opted out sends
nothing, even on a crash during startup. `deleteUnsentReports` honours "nothing queued is sent".

**Alternatives considered**: A consent prompt at first launch was rejected in clarification Q4. Relying
only on the native flag was rejected because it cannot be unit-tested and is invisible to the app.

## R5 — Symbols and the fail-closed upload

**Decision**: Android: `flutter build appbundle --flavor production --obfuscate
--split-debug-info=build/symbols`, then `firebase crashlytics:symbols:upload --app=<prod android app
id> build/symbols`, with the Crashlytics Gradle plugin uploading the native mapping
(`mappingFileUploadEnabled`). iOS: `flutter build ipa --flavor production --obfuscate
--split-debug-info=build/symbols`, the Crashlytics `upload-symbols` run script for dSYMs, and the same
`firebase crashlytics:symbols:upload` for Dart symbols. Every upload step runs with `set -e`. A failure
fails the job **before** the store upload step, which satisfies FR-011. The `build/symbols` directory
is also kept as a 90-day artifact per version.

**Rationale**: Obfuscated Dart traces need the Dart symbols. Native frames need the R8 mapping and the
dSYMs. Ordering the steps fail-closed is the simplest way to guarantee that no unreadable build ships.

**Alternatives considered**: Uploading symbols after distribution was rejected because it can silently
fail after the build is live. Keeping only the artifact was rejected because Crashlytics would not
de-obfuscate on its own.

## R6 — Production release workflow and build numbers

**Decision**: A new `production-release.yml`, triggered by `workflow_dispatch` on `main` only. It
writes `env/production.json` from `PRODUCTION_ENV_JSON` and validates it (a production variant of
`tool/validate_staging_env.py`: `FLAVOR=production`, no `BACKEND_MODE` other than `remote`, production
hosts). The build number comes from `github.run_number` (offset above any build already uploaded), and
the version name comes from `pubspec.yaml`. The job builds, uploads symbols, scans, audits permissions,
then uploads the AAB to the **Play closed-testing** track and the IPA to **TestFlight** (external group
"pilot"). The iOS job runs on `macos-latest` with signing from App Store Connect API key + distribution
certificate secrets.

**Rationale**: FR-016 asks for signed builds from CI only, auto-incrementing build numbers, and keys
held only in secrets. `main` only keeps the branch flow (`feature → develop → main`). Testing tracks
come from clarification Q2.

**Alternatives considered**: Fastlane was rejected as an extra toolchain to maintain. Building on every
push to `main` was rejected because store uploads should be deliberate.

## R7 — Narrowing link claims (FR-008a)

**Decision**: Keep the domain `on-air.website` (clarification Q3) and keep the **existing** app paths
rather than moving them under `/app/*`. The Android intent filter gets one `<data>` per linkable
prefix: `/property/`, `/bookings/`, `/damage-claims/`, `/support/`, `/search/results`, `/payment/return`. AASA
`components` list the same paths. `LinkParser`/`AppRoutes.isLinkablePath` stays the in-app gate.

**Rationale**: The clarification's `/app/*` and `/pay/return` were examples of "app-only paths". The
real requirement is not claiming the whole website. Renaming would break share links already produced
by `ShareLinks` and the Kashier return URL the backend is configured with (`/payment/return`). Restricting
by prefix gets the same isolation from the marketing site without a migration. The spec (FR-008a) is
updated to say "the app's linkable paths".

**Alternatives considered**: Moving everything under `/app/*` was rejected because of the breaking
change and the backend return URL change it forces. Keeping the whole-domain claim was rejected because
it would hijack every website page into the app.

## R8 — Android backup and device-to-device transfer

**Decision**: Add `android:dataExtractionRules="@xml/data_extraction_rules"` with `<cloud-backup>` and
`<device-transfer>` excluding every domain (`root`, `file`, `database`, `sharedpref`, `external`), and
keep `allowBackup="false"` and `fullBackupContent="false"` for older APIs.

**Rationale**: For apps targeting Android 12+, `allowBackup="false"` no longer stops device-to-device
migration. Secure storage and caches must not move to another phone (FR-015, §11.7).

**Alternatives considered**: Relying on `allowBackup` alone was rejected because it leaves a gap on
Android 12+.

## R9 — Mock code and fixtures in production builds

**Decision**: Mark the mock fixture asset folders `flavors: [staging]` in `pubspec.yaml`, using
Flutter's per-flavor assets. Mock Dart classes stay compiled in (imports in `bootstrap`), but they are
unreachable because `EnvConfig` throws on `BACKEND_MODE=mock` with `FLAVOR=production`. A release
checklist item and a unit test pin that guard. The permission and asset audit confirms that the
fixtures are absent from the production AAB.

**Rationale**: FR-033a says no test or mock switches. Fixtures are not secrets, but they add size and
ship fake data in the guest's build. Removing mock classes per flavor would mean conditional imports
across the whole bootstrap, which is high churn for no security gain, since the guard already exists.

**Alternatives considered**: Separate entrypoints that avoid importing mocks were rejected as a large
refactor for small savings. Doing nothing was rejected because it wastes size and fails the "no mock in
production" review row.

## R10 — Secret scan and permission audit on store artifacts

**Decision**: Extend `tool/scan_build_for_secrets.py` to accept `.aab` (ZIP) and `.ipa` (ZIP, scanning
`Payload/*.app` binaries and plists), with cases in `tool/tests`. Add `tool/audit_permissions.py`. It
reads the merged release manifest (`build/app/intermediates/merged_manifest/productionRelease/…`) and
the built `Info.plist`, then fails on anything outside an allow-list: `INTERNET`,
`ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `CAMERA`/media read as used by support and damage
attachments, and whatever Firebase Messaging requires. It always fails on any `LOCATION` permission or
`NSLocation*` key.

**Rationale**: FR-006 says the built app, not only the source. FR-032 says no unused permissions.
Plugins add manifest entries silently, so only the merged manifest tells the truth.

**Alternatives considered**: A manual review per release was rejected as error-prone, and it is not
enforced.

## R11 — Accessibility pass method

**Decision**: A written checklist (`docs/qa/g6-accessibility.md`) per screen × {TalkBack on Infinix
Note 50s, VoiceOver on an iPhone} × {ar RTL, en LTR} × {default, largest text}. It covers the core
journey (search → results → details → booking entry → summary → payment/verify) and then sign-in,
complete-profile, WhatsApp code, booking details actions, cancel, support case, favorites and review.
Fixes go first into design-system components (`OnAirPrimaryButton`, `OnAirTextField`, chips, countdown,
state views). Live announcements use `SemanticsService.announce` or `Semantics(liveRegion: true)` for
the payment verifying→confirmed change, countdown completion and snackbars. Each fix gets a
`meetsGuideline` or semantics-finder widget test.

**Rationale**: Principle VI requires real screen readers before the pilot. Automated guideline tests
catch labels and targets but not order or announcements. Fixing in components spreads the fix to every
screen at once.

**Alternatives considered**: Automated tests only were rejected because they cannot verify focus order
or announcements. Fixing per screen was rejected because it duplicates and drifts.

## R12 — Performance measurement method

**Decision**:
- Cold start: `flutter run --profile --trace-startup --flavor production`, with a staging-mock variant
  for repeatability. Read `timeToFirstFrameRasterizedMicros` from `build/start_up_info.json`. Run 5 cold
  starts after force-stop and report the median. The first launch after install is reported separately
  (spec edge case).
- Lists: new `*_scroll_perf_test.dart` for bookings, notifications, reviews and favorites, written like
  `results_scroll_perf_test.dart` (`traceAction` + summary to `build/perf/`), run on mock fixtures
  sized to the realistic maximum, in profile mode on the Infinix Note 50s.
- First details photo: a widget/integration check that the Hero image is resolved from the card's
  cached provider (no placeholder frame), plus the manual timeline.
- Size: `flutter build appbundle --analyze-size --target-platform android-arm64` (and arm32), with the
  per-ABI download size from `bundletool get-size total`.
- CI: the existing Android emulator job also runs `results_scroll_perf_test.dart` and uploads the
  summary JSON as an artifact for trend only (emulator numbers are not gated), which satisfies FR-026.

**Rationale**: §12.6 says profile mode on a real mid-range device. The Infinix Note 50s was fixed in
clarification Q5. Reusing the existing driver keeps one method. Emulators are good for trends, not
budgets.

**Alternatives considered**: Firebase Performance Monitoring was rejected as an extra SDK and an extra
disclosure. Gating CI on emulator frame times was rejected as too noisy.

## R13 — Privacy manifest and Data safety

**Decision**: Build `docs/release/data-inventory.md` from the code (repositories, uploads, device
identity, push token, Crashlytics, App Check, WhatsApp via the backend) and from a network capture of
the staging journey. Derive both `docs/release/data-safety.md` (Play answers) and
`ios/Runner/PrivacyInfo.xcprivacy` from it. The manifest declares: `NSPrivacyTracking=false`, no
tracking domains, and collected types (name, email, phone, user ID for app functionality, crash data
and performance data for diagnostics not linked to the guest, other user content for support/reviews,
photos for attachments, device ID hashed for fraud prevention). Required-reason APIs: `UserDefaults`
(CA92.1), file timestamp (C617.1), system boot time (35F9.1, if a plugin needs it), and disk space only
if used, checked against the plugins' own manifests. **Amended 2026-12-01 (owner)**: crash data and
diagnostics are declared linked (R2).

**Rationale**: FR-028/FR-029 say both disclosures match one inventory. Deriving both from one document
keeps them consistent. Apple rejects builds missing required-reason declarations.

**Alternatives considered**: Filling the store forms from memory was rejected because it is the classic
source of mismatches.

## R14 — Store screenshots, listings and the reviewer account

**Decision**: Take screenshots from the **staging flavor in mock mode** on the Infinix Note 50s and an
iPhone simulator at store sizes, in Arabic, using the existing mock fixtures (no real people). The
procedure goes in `docs/release/screenshots.md` with the exact screens. Listing copy goes in
`docs/release/store-listing.md` (Arabic, English only if `english_enabled`). The reviewer account is
created by the backend owner on Production (P3), and its credentials live only in App Store Connect /
Play Console review notes and team secrets. `docs/release/reviewer-account.md` records the runbook:
create, verify sign-in reaches home/details/bookings/account, confirm payment start is refused, rotate
after each review cycle, and suspend.

**Rationale**: Mock fixtures hold no real personal data and show only real features (FR-027). The
credential handling follows FR-031.

**Alternatives considered**: Screenshots from Production were rejected because of the real-data risk.
Building a reviewer bypass in the app was rejected by clarification and by Principle II.
