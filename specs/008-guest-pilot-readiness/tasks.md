---

description: "Task list for Guest Pilot Readiness (G6)"
---

# Tasks: Guest Pilot Readiness (G6)

**Input**: Design documents from `specs/008-guest-pilot-readiness/`
**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: Included. Constitution IX requires security tests, redaction tests written first, and
widget/golden tests for new UI. The spec's stories are verified by tests and by recorded reviews. Write
the listed tests first and watch them fail.

**Context**: G6 adds no guest journey. Most of the work is review, measurement and release plumbing,
plus fixes. Server, website and store-account work is **not** done here. It is P1–P8 in
[contracts/pilot-external-deltas.md](contracts/pilot-external-deltas.md) (AGENTS.md). Tasks that can
only finish once a P-item lands say so, and the review records them as `blocked` until then.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an incomplete task)
- **[Story]**: US1–US6 from spec.md

---

## Phase 1: Setup

- [X] T001 Create the evidence folders and empty documents with headings only: `docs/security/g6-review.md` (one table per Guest Plan §11.1–§11.8 with columns `id | requirement | status | evidence | blockedBy | severity`), `docs/qa/g6-accessibility.md`, `docs/perf/g6-results.md`, and `docs/release/` holding `data-inventory.md`, `data-safety.md`, `store-listing.md`, `screenshots.md`, `reviewer-account.md` and `store-checklist.md`.
- [X] T002 Add `firebase_crashlytics` to `pubspec.yaml`, pinned to the version that belongs to FlutterFire BOM 4.20.1 (the same line as `firebase_core 4.15.1` / `firebase_messaging 16.7.1` / `firebase_app_check 0.4.9`). Keep the existing comment about the BOM pin, then run `flutter pub get` and commit `pubspec.lock`.
- [X] T003 Apply the Crashlytics Gradle plugin `com.google.firebase.crashlytics` in `android/settings.gradle.kts` (plugin version) and `android/app/build.gradle.kts`, with `mappingFileUploadEnabled` on for `release`. Add the iOS Crashlytics `upload-symbols` run-script build phase to `ios/Runner.xcodeproj/project.pbxproj` (input files: dSYM + `GoogleService-Info.plist`).
- [X] T004 [P] Turn off native auto-collection so nothing is sent before the preference is read (contracts/crash-reporting.md, "Native default"): `<meta-data android:name="firebase_crashlytics_collection_enabled" android:value="false"/>` in `android/app/src/main/AndroidManifest.xml`, and `FirebaseCrashlyticsCollectionEnabled` = `NO` in `ios/Runner/Info.plist`.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: the crash-reporting core that US1 (log/report scrubbing evidence) and US2 depend on.

**⚠️** US2 cannot start until this phase is done. US3, US4 and US5 can start in parallel with it.

- [X] T005 [P] Create `DiagnosticEvent { paymentStarted, paymentReturnReceived, paymentVerified, paymentVerificationTimeout, bookingCancelRequested }` in `lib/core/logging/diagnostic_events.dart`, each with a stable snake_case `wireName` (for example `payment_started`).
- [X] T006 Extend the interface in `lib/core/logging/crash_reporter.dart` to `record(Object error, StackTrace stackTrace, {bool fatal = false})`, `recordDiagnostic(DiagnosticEvent event, {String? bookingId, String? requestId})` and `Future<void> setEnabled(bool enabled)`. Update `NoopCrashReporter` to match, and fix every existing caller and test fake (`rg "CrashReporter" lib test`).
- [X] T007 Write the failing unit tests `test/core/logging/crashlytics_crash_reporter_test.dart` against a `CrashlyticsClient` seam fake. Cover: messages containing `+201001234567`, `guest@example.com`, a JWT and a quoted name arrive redacted with quoted substrings as `[text]`; the message is cut to **≤ 300 chars**; `setUserIdentifier` is never called; keys outside `{flavor, request_id, booking_id, route}` are dropped; a non-UUID-v4 `booking_id` is dropped; `route` keeps only a template such as `/bookings/:id`; breadcrumbs only take `DiagnosticEvent.wireName` plus allowed IDs; `paymentVerificationTimeout` also records a non-fatal; after `setEnabled(false)` there are zero client calls and `deleteUnsentReports` was called exactly once.
- [X] T008 Implement `lib/core/logging/crashlytics_crash_reporter.dart`: a thin `CrashlyticsClient` interface (a `FirebaseCrashlyticsClient` wraps `FirebaseCrashlytics.instance`), a `RedactedError` wrapper whose `toString()` is `runtimeType` plus `AppLogger.redact` with quotes → `[text]` and ≤ 300 chars, the key allow-list and UUID check, and `setEnabled` calling `setCrashlyticsCollectionEnabled` + `deleteUnsentReports` on off. Make T007 pass. (depends on T005, T006, T007)
- [X] T009 Add `crashReportsEnabled` to `StoredAppSettings` and `writeCrashReportsEnabled(bool)` to `lib/app/settings/app_settings_store.dart`. The key is `crash_reports_enabled` and the **default is `true`**. Make sure `SharedPreferencesCleaner` (sign-out) does **not** remove it: it is a device preference, not personal data (data-model.md). Add the round-trip and survives-sign-out cases to `test/app/settings/app_settings_store_test.dart`.
- [X] T010 Wire it into `lib/bootstrap.dart`. In remote mode, read `AppSettingsStore` **before** creating the reporter, build `CrashlyticsCrashReporter`, call `setEnabled(stored.crashReportsEnabled)`, and set the `flavor` key. Route `FlutterError.onError` → `record(..., fatal: true)` and `PlatformDispatcher.instance.onError` → `record(..., fatal: true)`, keeping the logger lines. Mock mode keeps `NoopCrashReporter`. Provide `CrashReporter` through `RepositoryProvider`. Add `test/bootstrap_crash_wiring_test.dart` asserting that with the preference `false` no client call happens before or after a thrown error. (depends on T008, T009)

**Checkpoint**: crash reporting core is ready and inert when opted out.

---

## Phase 3: User Story 1 — Prove a guest only ever sees and changes their own data (Priority: P1) 🎯 MVP

**Goal**: a signed-off §11 review with evidence. Isolation is proven on Staging for every record type.
Links and build artifacts are hardened.

**Independent Test**: quickstart §1. Every isolation suite refuses on Staging with guests A/B/C, the
scans are clean, and `docs/security/g6-review.md` has no `passing` row without evidence and no open
`high`.

### Tests for User Story 1

- [X] T011 [P] [US1] Create `integration_test/payment_isolation_staging_test.dart` using the `STAGING_TEST_PHONE_A/B` + `STAGING_TEST_OTP_A/B` dart-defines (same sign-in helper pattern as `integration_test/isolation_test.dart`). It covers: A cannot read B's payment intents or receipt by ID; A's crafted `guest_start_booking`/payment call with B's `quote_id` is refused; firing the same payment request 5× with one `idempotency_key` yields exactly one payment session (AC-023); an action missing from `available_actions` sent by hand is refused (AC-007). Skip with a printed reason when the defines are empty. Blocked on **P4** for seeded data.
- [X] T012 [P] [US1] Create `integration_test/review_favorite_notification_isolation_staging_test.dart`. It covers: A sees none of B's reviews (beyond the public approved list), favorites or notifications by ID or list; A's delete/insert on B's favorite row is refused; A's `guest_submit_review` for B's booking is refused. Blocked on **P4**.
- [X] T013 [P] [US1] Create `integration_test/incomplete_account_staging_test.dart`. Guest C (`incomplete`, from the `STAGING_TEST_PHONE_C/OTP_C`-style define or an email sign-in define) sends crafted requests to `guest_quote_booking`, `guest_start_booking`, favorites insert, `guest_submit_review`, support case create and profile update. Each one must be refused with `PROFILE_INCOMPLETE`, while sign-out and account deletion still succeed (FR-005). Blocked on **P4**.
- [X] T014 [P] [US1] Extend `test/app/router/link_parser_test.dart` with forgery cases: a foreign host, a look-alike host (`on-air.website.evil.com`), `http`, user-info, a non-linkable path (`/account`, `/`), `/payment/return?status=paid&booking=<uuid>` → the query keeps `booking` only, a non-UUID booking → no query, an upper-case host is accepted, and `/bookings/not-a-uuid` → `/not-available` (FR-003).
- [X] T015 [P] [US1] Add `test/core/env/env_config_production_guard_test.dart`: `FLAVOR=production` + `BACKEND_MODE=mock` throws; production + an `sb_secret_` / service-role JWT throws; production + an `http://` endpoint throws (pins FR-033a and R9).
- [X] T016 [P] [US1] Add `tool/tests/test_scan_store_artifacts.py`. It plants a fake `sb_secret_…` value inside a `.aab` (ZIP with `base/dex/…`) and inside a `.ipa` (`Payload/Runner.app/Runner` + `Info.plist`) and expects a failure, and confirms that a clean archive passes. It also adds manifest-audit cases for T021: `ACCESS_FINE_LOCATION` fails, `NSLocationWhenInUseUsageDescription` fails, and the allow-list passes.

### Implementation for User Story 1

- [X] T017 [US1] Narrow Android link claims in `android/app/src/main/AndroidManifest.xml`. Replace the whole-host `<data>` with one entry per linkable path from [contracts/app-links.md](contracts/app-links.md): `pathPrefix` `/property/`, `/bookings/`, `/damage-claims/`, `/support/`, and `path` `/search/results`, `/payment/return`, all `scheme="https" host="${linkDomain}"` under the same `autoVerify="true"` filter (FR-008a, R7).
- [X] T018 [P] [US1] Add `android/app/src/main/res/xml/data_extraction_rules.xml`, with `<cloud-backup>` and `<device-transfer>` each excluding the `root`, `file`, `database`, `sharedpref` and `external` domains. Reference it with `android:dataExtractionRules` in `AndroidManifest.xml`, keeping `allowBackup="false"` and `fullBackupContent="false"` (R8).
- [X] T019 [P] [US1] Make the mock fixtures staging-only in `pubspec.yaml`: change `lib/features/listings/data/fixtures/`, `lib/features/bookings/data/fixtures/` and `lib/features/stay/data/fixtures/` to the `- path: … / flavors: [staging]` asset form (R9). Check that widget tests that load fixtures still pass (`flutter test`). If the test asset bundle ignores flavors, keep loading through the existing fixture loader and note it in the review.
- [X] T020 [US1] Extend `tool/scan_build_for_secrets.py` to accept `.aab` and `.ipa` (ZIP walk, scanning dex/so/Mach-O/plist entries with the existing string and JWT checks, without extracting paths). Make T016 pass and update the usage text in `tool/scan_build_for_secrets.sh` (FR-006, R10). (depends on T016)
- [X] T021 [US1] Create `tool/audit_permissions.py` with `--android <merged AndroidManifest.xml>` and `--ios <Info.plist>` options. It fails on any `uses-permission` outside the allow-list (`INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `CAMERA`, `READ_MEDIA_IMAGES`, `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED`, the `c2dm`/`firebase` permissions, and `com.google.android.gms.permission.AD_ID` **must be absent**), on any `*LOCATION*` permission, and on any `NSLocation*` key. With `--assets <aab>` it also fails if a `fixtures/` asset is present. Make T016's audit cases pass (FR-032, R10). (depends on T016)
- [X] T022 [US1] Remove `AD_ID` if any plugin merges it: add `<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove"/>` with `xmlns:tools` in `android/app/src/main/AndroidManifest.xml`, then run T021 against `build/app/intermediates/merged_manifest/productionRelease/**/AndroidManifest.xml` and fix any other unexpected permission at its source.
- [X] T023 [US1] Run the release log capture from quickstart §1 on the Infinix Note 50s (staging release build, journeys sign-in → booking → payment → stay → support → account). Search the capture for the test phone, email and full name, record the result in `docs/security/g6-review.md` §11.5, and fix any leaking log call (it must go through `AppLogger`, and must not log free text) (FR-007).
- [X] T024 [US1] Verify sign-out (FR-008) on device. After sign-out: `bookings_cache.json` is removed or emptied, `PaymentAttemptStore`/`ArrivalInstructionsStore`/`ActionAttemptStore` keys are gone from secure storage, the device row is unregistered (mock-server assertion or staging check), and the notification signal is stopped. Add `integration_test/sign_out_test.dart` assertions for any item not already covered, and record the evidence in §11.1.
- [X] T025 [US1] Fill `docs/security/g6-review.md` row by row for every bullet of Guest Plan §11.1–§11.8. Record status (`passing`/`fixed`/`blocked`/`accepted`) and evidence (test path::name, CI job, or dated manual check), with `blockedBy` = P-item or 003–007 delta, plus `severity`. Add the IsolationCase table (data-model.md) that maps T011–T014 and the existing `isolation_test.dart`, `booking_isolation_test.dart` and `support_isolation_staging_test.dart`. Record certificate pinning as `accepted` (§11.3 decision) and root/jailbreak detection as `accepted` (§11.7). (depends on T011–T024)
- [X] T026 [US1] Run the T011–T013 suites plus the existing isolation suites on Staging per quickstart §1 once **P4** lands. Record pass/fail with the date in the review doc, and keep the rows `blocked` until they pass on Staging (spec edge case). Result 2026-12-05: all six suites passed on Staging (23 tests), including the incomplete-account suite; see `docs/security/g6-review.md`.

**Checkpoint**: US1 is reviewable. The review doc stays open only for P-blocked rows.

---

## Phase 4: User Story 2 — Read and act on production crashes without exposing guests (Priority: P1)

**Goal**: obfuscated Production builds whose crashes arrive readable and scrubbed, with an opt-out
switch and the §15 diagnostics.

**Independent Test**: quickstart §2. A test crash and a non-fatal arrive de-obfuscated within 15
minutes with no PII. With the switch off, nothing arrives. A wrong Crashlytics app ID fails the
workflow at the symbol step.

### Tests for User Story 2

- [X] T027 [P] [US2] Widget test `test/features/account/presentation/crash_reports_row_test.dart`. Cover: the row shows «إرسال تقارير الأعطال» / "Send crash reports" in General for **both** the signed-in and the visitor account views; it is on by default; tapping writes `false` and calls `CrashReporter.setEnabled(false)`; the row is disabled while the write is pending (a second tap is ignored, using `fake_async`); a write failure reverts the switch and shows the generic error snackbar; semantics expose the label plus the `toggled` state.
- [X] T028 [P] [US2] Golden test `test/features/account/presentation/crash_reports_row_golden_test.dart` using the repo's alchemist matrix: Light/Dark × RTL ar/LTR en × 1.0/1.3 text × 320/800 dp, on and off.
- [X] T029 [P] [US2] Unit tests for the diagnostic emitters: `test/features/booking/presentation/payment_verification_cubit_diagnostics_test.dart` (`paymentReturnReceived` on entering verification, `paymentVerified` on server confirm, `paymentVerificationTimeout` on the timeout path, each with `booking_id`), a `paymentStarted` case in the `payment_attempt_cubit` tests, and `bookingCancelRequested` in `test/features/stay/presentation/cancellation/cancellation_cubit_test.dart`, all against a recording fake `CrashReporter`.

### Implementation for User Story 2

- [X] T030 [US2] Add the strings `accountCrashReports` («إرسال تقارير الأعطال» / "Send crash reports") and `accountCrashReportsHint` («بتساعدنا نصلّح المشاكل، ومن غير أي بيانات شخصية» / "Helps us fix problems — no personal data") to `lib/l10n/app_ar.arb` and `lib/l10n/app_en.arb`, then run `flutter gen-l10n`.
- [X] T031 [US2] Create `lib/features/account/presentation/widgets/crash_reports_row.dart`, a `StatefulWidget` around the design-system `SettingsRow` with `trailing: Switch.adaptive`. It reads and writes through `AppSettingsStore`, calls `CrashReporter.setEnabled`, is disabled while writing, reverts and shows a snackbar on error, and wraps the switch in `Semantics(toggled:)`. Insert it as the last row of the General `SettingsGroup` in `_SignedInAccount` and in `_VisitorAccount` in `lib/features/account/presentation/account_screen.dart`. Make T027 and T028 pass. (depends on T009, T010, T030)
- [X] T032 [US2] Emit diagnostics with IDs only, through `context.read<CrashReporter>()` injected into the cubits: `paymentStarted` in `lib/features/booking/presentation/payment_attempt_cubit.dart` when Kashier opens, `paymentReturnReceived`/`paymentVerified`/`paymentVerificationTimeout` in `lib/features/booking/presentation/payment_verification_cubit.dart`, the same events in `lib/features/stay/presentation/remaining_payment/` for remaining payment, and `bookingCancelRequested` in `lib/features/stay/presentation/cancellation/cancellation_cubit.dart` when the guest confirms. Make T029 pass. (depends on T008)
  *Done 2026-11-30*: the remaining payment goes through the same two cubits (`payRemaining` and the verification
  screen), so nothing under `remaining_payment/` changed. No success answer carries a request id, so only the
  verification timeout attaches one (from the last failed fetch).
- [X] T033 [US2] Record handled repository errors that are **unexpected** (the error-mapping branch that shows the `request_id`) as non-fatals with `request_id`, in the shared error-mapping location under `lib/core/errors/` (one call site, not per screen). Expected domain codes (validation, `PHONE_NOT_VERIFIED`, and so on) are never reported.
- [X] T034 [P] [US2] Create `tool/validate_production_env.py` (same shape as `tool/validate_staging_env.py`). It requires `FLAVOR=production`, HTTPS endpoints, a publishable/anon key (no `sb_secret_`/service role), `LINK_DOMAIN=on-air.website`, and `BACKEND_MODE` absent or `remote`, and it rejects unknown keys. Add cases in `tool/tests/test_validate_production_env.py`.
- [X] T035 [P] [US2] Add `ios/ExportOptions-production.plist` (`method` `app-store`, the team ID as a placeholder variable filled from secrets, `uploadSymbols` true, manual signing with the production profile name).
- [X] T036 [US2] Create `.github/workflows/production-release.yml` per [contracts/release-pipeline.md](contracts/release-pipeline.md). It runs on `workflow_dispatch` and refuses refs other than `main`, uses environment `production`, and has concurrency `production-release`. The Android job on `ubuntu-latest` writes and validates env (T034), provisions the upload key (copy the `staging-build.yml` step), builds the AAB with `--obfuscate --split-debug-info=build/symbols --build-number=$((github.run_number + vars.BUILD_OFFSET))`, runs `firebase crashlytics:symbols:upload` (`set -euo pipefail`, which **fails the job**), scans the AAB (T020), audits the merged manifest and assets (T021), uploads the `production-symbols-<version>-<build>` artifact (90 days), then uploads to Play **closed testing** track `pilot`. The iOS job on `macos-latest` does the cert/profile/ASC key setup, `flutter build ipa` with the export options (T035), dSYM + Dart symbol upload (fail-closed), IPA scan, Info.plist audit, then the TestFlight upload. Pin every action by SHA as the existing workflows do, and write the run summary (ReleaseBuildRecord fields from data-model.md). (depends on T003, T020, T021, T034, T035)
  *Done 2026-11-30*: not run yet (see T039). The iOS job uses `macos-26` + Xcode 26.2 as `ci.yml` does, and needs one
  more secret, `APPLE_TEAM_ID`. `Release-production` now sets `dwarf-with-dsym`; without it the archive had no dSYM.
- [X] T037 [US2] Document the new secrets, variables, the `production` environment with required reviewers, and the dry-run check in `docs/ci.md` (a new "Production release" section), replacing the "TestFlight deferred" note.
- [ ] T038 [US2] Run quickstart §2 on the **staging** flavor now: a temporary test-crash trigger behind `kDebugMode == false && flavor == 'staging'` that is removed in the same task, a non-fatal, and the switch-off check across a restart. Record the results with the Crashlytics console screenshots described (no PII visible) in `docs/security/g6-review.md` §11.5. Repeat on the Production testing-track build once **P1/P2/P7** land.
  *Staging done 2026-11-30*: device and console checks passed (`g6-review.md` §11.5); one defect found and fixed
  (a report kept the earlier `request_id`). Re-run 2026-12-08: same result (`g6-review.md` §11.5). Stays open for the Production testing-track repeat (**P1/P2/P7**).
- [ ] T039 [US2] Do the dry run of `production-release.yml` with a deliberately wrong `FIREBASE_APP_ID_PRODUCTION_ANDROID` and confirm the job fails at the symbol step before any store upload (FR-011). Record the run URL in `docs/release/store-checklist.md`. Blocked on **P7** for the store steps only.
  *Pending 2026-11-30*: the workflow is not on `main`, and the repository has no `production` environment, Production
  secrets or `BUILD_OFFSET`.

**Checkpoint**: crash reporting is live in Staging. The Production pipeline is ready and waits on P-items for distribution.

---

## Phase 5: User Story 3 — A screen-reader guest completes the core journey (Priority: P1)

**Goal**: the TalkBack + VoiceOver pass is recorded, every finding is fixed or accepted, and each fix is
guarded by a test.

**Independent Test**: quickstart §3. Search → payment works on both readers in ar and en at the largest
text with zero unlabeled controls, and `docs/qa/g6-accessibility.md` is complete.

### Tests for User Story 3

- [X] T040 [P] [US3] Add `test/a11y/core_journey_guidelines_test.dart`. It pumps search, results, property details, dates, summary, payment return/verify, booking details, sign-in, the WhatsApp code step, support case, favorites and review, each in ar RTL and en LTR at text scale 1.3, and asserts `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` (mock data, reusing the existing screen test harness in `test/helpers/`).
  *Done 2026-11-30*: 12 tests pass. They load the shipped Cairo font; gradient screens are read at a phone's
  height; three contrast cases are named and explained in `g6-accessibility.md` (A11Y-07, M1, M2). Dark added.
- [X] T041 [P] [US3] Add `test/a11y/live_announcements_test.dart`. It asserts that the payment verifying → confirmed transition, countdown completion (`Countdown` design-system component) and the shared snackbar helper each produce an announcement (`tester.binding` semantics announcement capture, or `Semantics(liveRegion: true)` present in the tree).

### Implementation for User Story 3

- [X] T042 [US3] Write the checklist in `docs/qa/g6-accessibility.md`: one section per screen in T040, with a matrix of {TalkBack on Infinix Note 50s, VoiceOver on iPhone} × {ar, en} × {default, largest text}, and checks for label/role, focus order following the reading direction, field error announced, status change announced, nothing clipped, and targets ≥ 48×48. Add the AccessibilityFinding table (data-model.md).
- [X] T043 [US3] Run the manual TalkBack pass on the Infinix Note 50s (staging mock build) and record every finding in `docs/qa/g6-accessibility.md`.
  *Closed 2026-11-30 with gaps*: on the owner's instruction it was run by script (real swipes, TalkBack's
  spoken-text overlay). **Nobody listened to the audio**; Arabic at the largest text and English at the
  default size only, dark. The full list of gaps is at the top of `g6-accessibility.md`.
- [ ] T044 [US3] Run the manual VoiceOver pass on an iPhone (staging mock build) and record the findings in the same document.
  *Deferred 2026-11-30*: needs an iPhone and a person listening. Required before the pilot (Principle VI).
- [X] T045 [US3] Add live announcements: `Semantics(liveRegion: true)` or `SemanticsService.announce` for the payment verification state text in `lib/features/booking/presentation/payment_return_screen.dart`, countdown completion in the design-system countdown component under `lib/design_system/components/`, and the shared snackbar helper under `lib/design_system/`. Make T041 pass.
  *Done 2026-11-30*: live regions on every payment result and on a countdown at zero; the snack bar already
  has one. A resend button that replaces its countdown is a point to hear in T043/T044.
- [X] T046 [US3] Fix every finding from T043/T044 at its source. Shared problems go into `lib/design_system/components/` (buttons, fields, OTP field, chips, cards, state views, rating input), and screen-specific ones go into that screen. Money must be read as an EGP amount and dates as dates (the `intl` formatting helpers). Make T040 pass. Each finding row records the guard test that now protects it (FR-021). (depends on T043, T044)
  *Done 2026-11-30 for the TalkBack findings*: A11Y-01 to 06, 08, 09, 11 and 13 to 51 are fixed; 07, 10 and
  12 are accepted. The design and copy options were applied as recommended; the owner approved them. Rows
  without a guard test say `none` (FR-021). VoiceOver findings, if T044 raises any, are fixed under T047.
- [ ] T047 [US3] Re-run the T043/T044 passes on the fixed build for the screens that had findings, and mark the rows `fixed`, or `accepted` with a reason.
  *TalkBack half done 2026-11-30*: each row says how it was checked again (spoken, tree, or test only). Open
  for VoiceOver (T044).

**Checkpoint**: Principle VI's "tested with TalkBack and VoiceOver before the pilot" is satisfied.
*Not yet*: VoiceOver is open (T044).

---

## Phase 6: User Story 4 — Fast open and smooth scrolling on a mid-range phone (Priority: P2)

**Goal**: §12.1 numbers measured on the Infinix Note 50s, misses fixed, and a CI trend in place.

**Independent Test**: quickstart §4. `docs/perf/g6-results.md` has every metric with device, build,
date and value, and every miss has a fix or a reason and owner.

### Tests for User Story 4

- [X] T048 [P] [US4] Create `integration_test/bookings_scroll_perf_test.dart`, `integration_test/notifications_scroll_perf_test.dart`, `integration_test/reviews_scroll_perf_test.dart` and `integration_test/favorites_scroll_perf_test.dart`, modelled on `integration_test/results_scroll_perf_test.dart` (`traceAction` fling down/up over mock fixtures sized to a realistic maximum: 60 bookings, 200 notifications, 150 reviews, 40 favorites; write the summary through `test_driver/perf_driver.dart`; skip in remote mode). Add fixture generators to `tool/generate_fixtures.dart` if the sizes need it.
  *Done 2026-12-01*: `watchPerformance` instead of `traceAction`, whose timeline kept only the last ~2.4 s of a
  run. The sizes are grown in memory (`test/helpers/perf_fixtures.dart`), so the committed fixtures did not
  change.
- [X] T049 [P] [US4] Add `test/features/property/presentation/details_first_photo_test.dart`. It asserts that opening details from a card reuses the card's image provider through the Hero (same `ImageProvider` key/cache key), so no placeholder frame appears for the first photo.

### Implementation for User Story 4

- [X] T050 [US4] Measure cold start on the Infinix Note 50s per quickstart §4: 5 runs with `--profile --trace-startup` after force-stop, median of `timeToFirstFrameRasterizedMicros` until the home skeleton, and the first launch after install reported separately. Record it in `docs/perf/g6-results.md` and fill the "Pending device" row in `docs/perf/g0-baseline.md`.
  *Done 2026-12-01*: the trace's first frame is the splash, so the §12.1 figure is the system start to the first
  Home frame (temporary log line, not committed). First launch after install was over the existing app data.
- [X] T051 [US4] Run the results-scroll test and T048 on the Infinix Note 50s in profile mode. Record the average and p99 frame build/raster times per list in `docs/perf/g6-results.md`, and fill the "Pending device" rows in `docs/perf/g1-results-scroll.md`. (depends on T048)
  *Done 2026-12-01*: mock photos never load, so photo decoding while scrolling is not measured.
- [X] T052 [US4] Measure size: `flutter build appbundle --flavor production --analyze-size --target-platform android-arm64` (and `android-arm`), with the per-ABI download size from `bundletool get-size total`. Compare with `docs/perf/g1-size.md` and record the growth in `docs/perf/g6-results.md` (after T019 has removed the fixtures from production).
  *Done 2026-12-01*: built locally with the Staging env values (size only), Crashlytics mapping upload off.
- [X] T053 [US4] Fix every miss from T050–T052 at its cause, using §12.4 tools only: `const`, `BlocSelector`/`buildWhen`, widget extraction instead of `_buildX`, `RepaintBoundary` around animated parts, sized `memCacheWidth`, deferring non-critical bootstrap work (for example the `JsonFileCache` opens) until after the first frame, and removing `Opacity`/`saveLayer` from list items. Re-measure and update the rows to `met`, or record a reason and owner (FR-023). No business-rule or token change (FR-036).
  *Done 2026-12-01*: every number met its target. Fixed: the first details photo (a second decode), and the
  booking card that reloaded My Bookings when it scrolled out of view.
- [X] T054 [US4] Audit request cancellation and subscriptions (FR-024). For each cubit in `lib/features/**/presentation/*_cubit.dart` that starts a request or subscription, confirm that `close()` cancels its `CancelToken`/stream subscription and that the realtime channels (`SupabaseNotificationSignalSource`, `SupabaseCaseLiveChannel`) close on exit. Add a `close()` test for any cubit that lacks one, and record the audit in `docs/perf/g6-results.md`.
  *Done 2026-12-01*: fixed emits after close, uploads that outlived their composer, and two live-channel races.
- [X] T055 [US4] Add a step to the Android emulator job in `.github/workflows/ci.yml` that runs `flutter drive --profile --driver=test_driver/perf_driver.dart --target=integration_test/results_scroll_perf_test.dart` (staging flavor, mock) and uploads `build/perf/results_scroll_timeline_summary.json` as the artifact `perf-trend-<sha>`. It has no threshold gate (emulator numbers are a trend only, R12) (FR-026).
  *Done 2026-12-01*: the step is in `tool/ci/android_device_check.sh` (API 34) with the upload in `ci.yml`, using
  the public `env/example.json`, so it needs no secret. It has not run on CI yet.

**Checkpoint**: §12.1 is measured and recorded on the reference device.

---

## Phase 7: User Story 5 — Store review passes and the disclosures are true (Priority: P2)

**Goal**: one data inventory drives Data safety and the privacy manifest, the store material is ready,
and the reviewer path is verified.

**Independent Test**: quickstart §5. The inventory, Data safety and manifest match 1:1, the permission
audit passes, the reviewer account reaches the main screens and is refused at payment, and links verify.

### Implementation for User Story 5

- [X] T056 [US5] Write `docs/release/data-inventory.md` from the code and a staging network capture. Add one DataInventoryEntry per data type (data-model.md fields: `dataType`, `purpose`, `source`, `storedWhere`, `sentTo`, `linkedToGuest`, `optional`, `dataSafetyRef`, `privacyManifestRef`). Cover at least: name, email, phone (sent to Meta/WhatsApp via the backend for the code), the account ID, booking and payment references (Kashier in the browser, no card data in the app), support messages and attachments (photos with EXIF stripped, PDFs), review text, favorites, the push token, the hashed device ID (fraud prevention only), the App Check token, crash data and diagnostics (Crashlytics, not linked to the guest, optional via the switch), language and theme preferences, and **no location and no advertising ID** (FR-028, FR-029).
  *Written 2026-12-01 from the code*. Open: the signed-in Staging network capture, which needs a guest to
  sign in on the test phone (`data-inventory.md` I1).
  *Amended 2026-12-01 (owner)*: crash data and diagnostics are declared **linked** to the guest, because
  `booking_id`/`request_id` can be matched in the backend. The switch's hint («accountCrashReportsHint»,
  T030) now says so: «بتساعدنا نصلّح المشاكل، وممكن تتربط بحجزك» / "Helps us fix problems. May be linked
  to a booking".
  *Capture done 2026-12-01*: two walks on the Infinix Note 50s; no personal field outside the table.
  Its gaps (native Firebase traffic, App Check token, journeys without a server part) are listed in the
  document.
- [X] T057 [US5] Write `docs/release/data-safety.md` as the Google Play Data safety answers, derived line by line from T056, with the "data is encrypted in transit" and "users can request deletion (in-app account deletion)" answers. (depends on T056)
  *Done 2026-12-01*: not entered in Play Console. The deletion answer is true only after 006 U5, and Play
  also asks for a deletion web link that no task or P-item covers (`data-safety.md` D1-D3).
- [X] T058 [US5] Create `ios/Runner/PrivacyInfo.xcprivacy` from T056. Set `NSPrivacyTracking` false and no `NSPrivacyTrackingDomains`. Declare the collected data types matching T056 (linked/not-linked, purposes), and the required-reason APIs: `NSPrivacyAccessedAPICategoryUserDefaults` (CA92.1), `…FileTimestamp` (C617.1), plus `…SystemBootTime`/`…DiskSpace` only if a plugin's own manifest does not already cover their use (check the plugin `PrivacyInfo.xcprivacy` files in `ios/Pods` after `pod install`). Add it to the Runner target in `ios/Runner.xcodeproj/project.pbxproj`. (depends on T056)
  *Done 2026-12-01*: plugins come through Swift Package Manager, so their manifests were read from the pub
  cache; none of them needs `SystemBootTime` or `DiskSpace` from the app. Not seen in an iOS build yet.
- [X] T059 [US5] Add `tool/check_privacy_disclosures.py` and its tests in `tool/tests/`. The script parses the data-type tables in `docs/release/data-inventory.md` and `docs/release/data-safety.md` and the `NSPrivacyCollectedDataTypes` in `ios/Runner/PrivacyInfo.xcprivacy`, then fails on any type present in one and missing in another (SC-008). Run it in the `ci.yml` test job. (depends on T056–T058)
  *Done 2026-12-01*: also compares the linked and required answers and refuses tracking.
- [ ] T060 [P] [US5] Write `docs/release/store-listing.md`: an Arabic title, short description (≤ 80 chars) and full description (≤ 4000 chars) showing only shipped features, with no prices, offers or invented claims, plus the English copy only if `app_config.english_enabled` stays true at launch, the category, contact email and privacy policy URL (`app_config.legal.privacy_url_*`, **P8**).
  *Drafted 2026-12-01; updated 2026-12-08* (account deletion added, all limits checked). Open: owner approval, a monitored contact email, and the privacy URL (**P8**).
  Features whose server part is missing are left out.
- [ ] T061 [P] [US5] Write `docs/release/screenshots.md` and capture the screenshots: staging flavor, mock mode, Arabic, on the Infinix Note 50s (phone) and an iPhone 6.7"/6.9" simulator. The screens are home, search results, property details, booking summary, my bookings, booking details and support. No real person's data appears (mock fixtures only). Store the PNGs under `docs/release/screenshots/` (or attach them to the release if they are too large for git).
  *Open 2026-12-01*: mock photos never load, so every photo is a broken-image placeholder (seen on the
  Infinix Note 50s). The owner picks a photo source; the iPhone set needs a Mac (`screenshots.md`).
- [X] T062 [P] [US5] Verify the store icons: the Android adaptive icon (`android/app/src/production/res/mipmap-*` or the main res) and the iOS `ios/Runner/Assets.xcassets/AppIcon.appiconset` (1024 px, no alpha) using the brand assets in `tool/brand/`. Fix any missing size, and record it in `docs/release/store-checklist.md`.
  *Done 2026-12-01*: nothing missing; the Play icon became a 32-bit PNG. Play's 1024x500 feature graphic
  is not in this task and does not exist.
- [X] T063 [US5] Write `docs/release/reviewer-account.md` (the ReviewerAccount record and runbook from data-model.md, with **no credentials** in the repo): request **P3** from the backend owner, the steps to verify sign-in reaches home/details/bookings/account on a fresh install of the Production testing-track build, the check that starting a payment is refused with the mapped message, where the credentials are kept (ASC/Play review notes + team secret store), rotation after each review cycle, and how to suspend.
  *Done 2026-12-01*: the document and the P3 request text. The account itself does not exist yet.
- [ ] T064 [US5] *(app side verified 2026-12-08: 15/15 tests pass; live check waits on P8)* Confirm that the in-app privacy link (Account → legal → privacy) opens `app_config.legal.privacy_url_ar/en` for the current language, and that the store listing points to the same URL (FR-030). Add the URL check to `docs/release/store-checklist.md`. Blocked on **P8** for the policy text.
  *App side confirmed 2026-12-01* (`account_screen_test.dart`, ar and en, visitor and signed in) and the
  check is in the checklist. Open until **P8** sets the URLs.
- [X] T065 [US5] Write `docs/release/store-checklist.md`, the full list with owner and status: icons, screenshots, listing copy, privacy URL, Data safety entered (P7), App Privacy entered (P7), privacy manifest in the build, reviewer account (P3) with review notes, permission audit pass (T021), secret scan pass (T020), links verified (P5, quickstart §5), the closed-testing track `pilot` and the TestFlight external group `pilot` (P7), plus the link to the production-release run summary (T036).
  *Done 2026-12-01*.
- [ ] T066 [US5] After **P5** and the first Production testing-track build: run `adb shell pm get-app-links com.onair.guest` on the Infinix Note 50s and expect `verified`; open `https://on-air.website/payment/return?booking=<uuid>` from a note on Android and iOS and expect the verify screen; open the site root and expect the browser. Record the results in `docs/security/g6-review.md` §11.4 and the store checklist (FR-008a).
  *Blocked 2026-12-01* on **P5** and a Production build; the steps and result table are in the checklist.

**Checkpoint**: everything needed for testing-track review is ready. Only the P-items are left.
*Not yet*: besides the P-items, T060 (owner input) and T061 (screenshots) are open, both deferred by
the owner on 2026-12-01.

---

## Phase 8: User Story 6 — Apply the final design where delivered (Priority: P3)

**Goal**: record that no final design was delivered and that `docs/design_reference/` stays the
reference (clarification 2026-11-29).

**Independent Test**: the decision record exists, and no screen changed for this story.

- [X] T067 [US6] Write `docs/decisions/D-004-pilot-design-reference.md`. No final Figma had been delivered as of 2026-11-29, so `DESIGN.md` + `docs/design_reference/` remain the pilot reference, and if a final design arrives before the pilot freeze it is applied per FR-034 in a follow-up limited to the delivered screens. Link it from Guest Plan §19 item 9.
  *Done 2026-12-01*: no screen changed for this story.

---

## Phase 9: Polish & Cross-Cutting

- [X] T068 [P] Write `docs/decisions/D-005-crash-tool-crashlytics.md` (Crashlytics, opt-out switch, no user ID, free-text ban; resolves constitution `TODO(CRASH_TOOL)`) and `docs/decisions/D-006-deep-link-domain.md` (`on-air.website`, linkable paths only, the existing paths are kept; resolves `TODO(DEEP_LINK_DOMAIN)`) (FR-038). D-005 also records that the stores are told crash data is linked to the guest (owner, 2026-12-01).
  *Done 2026-12-01*: FR-038 also names the distribution channel, pilot environment, reviewer account and
  store disclosure decisions, which had no record: added as `D-007` and `D-008`.
- [X] T069 Update `docs/OnAir Guest App Plan.md`: tick the G5 boxes (shipped in 007) and the G6 boxes that are done, add a «حالة G6» status note in the style of the G3/G4 notes (what is done, what is P-blocked), replace "[يُحسم أثناء التنفيذ: Crashlytics أو Sentry]" in §15 with D-005, record the domain in §11.4 with D-006, and add a pilot row to §18 listing P1–P8 with their owners.
  *Done 2026-12-01*: accessibility, store and production-monitoring boxes of G6 stay open; security review
  box too, until it is signed off.
- [X] T070 Propose the constitution amendment as a PATCH (wording only, same meaning) in `.specify/memory/constitution.md`: replace `TODO(CRASH_TOOL)` and `TODO(DEEP_LINK_DOMAIN)` with the D-005/D-006 decisions, bump the version and Last Amended date, and add the Sync Impact Report note (Governance: needs reviewer approval).
  *Done 2026-12-01*: 2.2.1, approved by the project owner (`D-009`). The second-developer review is
  pending, as for 2.2.0.
- [X] T071 Run the full local gate: `dart format --set-exit-if-changed .`, `flutter analyze`, `bash tool/check_hardcoded_styles.sh`, `flutter test --concurrency=1`, `python -m unittest discover -s tool/tests -v`. Fix everything until it is clean.
  *Done 2026-12-01*: all clean (2521 Flutter tests). The styles script ran with `rg` exported to Bash.
- [ ] T072 Run quickstart §1–§6 end to end. Mark `docs/security/g6-review.md` signed off with the remaining rows `blocked` on named P-items, and make sure each spec Success Criterion SC-001–SC-008 has its evidence linked or its blocking P-item named.
  *Run 2026-12-01* and recorded in the review (quickstart table, SC table). Open: **not signed off**,
  since server finding S4 is an open `high` and the sign-off is the project owner's; quickstart §1
  Staging suites were not re-run.
  *Re-run 2026-12-08*: local gate clean (2613 tests), one styles miss fixed, Staging suites passed 2026-12-05; still not signed off (blocked `high` rows and the owner's sign-off), recorded in `g6-review.md`.

---

## Dependencies & Execution Order

- **Setup (T001–T004)**: first. T004 needs T002/T003 in place to matter at runtime.
- **Foundational (T005–T010)**: blocks **US2**. Not needed by US3, US4, US5 or US6.
- **US1 (T011–T026)**: independent of Foundational, except that T023's crash-report part reuses the
  T010 wiring if it already exists. T025 waits on T011–T024. T026 waits on **P4**.
- **US2 (T027–T039)**: after Foundational. T036 needs T020/T021 (US1) and T034/T035. T038/T039 finish
  fully only after P1/P2/P7.
- **US3 (T040–T047)**: independent. T046 needs the manual passes T043/T044.
- **US4 (T048–T055)**: independent. T052 should run after T019 so the size is measured without fixtures.
- **US5 (T056–T066)**: independent. T057–T059 depend on T056. T065 references T020/T021/T036. T066
  waits on P5 and a Production build.
- **US6 (T067)**: independent, and can be done any time.
- **Polish (T068–T072)**: last. T069 references the D-records from T067/T068.

### Parallel opportunities

- Setup: T004 runs alongside T003.
- Foundational: T005 runs alongside T006/T007.
- US1: T011, T012, T013, T014, T015 and T016 are separate files. T018 and T019 run alongside T017.
- US2: T027, T028 and T029 run together. T034 and T035 run alongside T031–T033.
- US3: T040 and T041 run together, and the manual passes T043/T044 run on two devices at once.
- US4: T048 and T049 run together.
- US5: T060, T061 and T062 run alongside T056–T059.
- Across stories: after Setup, US1, US3, US4, US5 and US6 can run alongside Foundational → US2.

### Parallel example (US1 tests)

```text
T011 integration_test/payment_isolation_staging_test.dart
T012 integration_test/review_favorite_notification_isolation_staging_test.dart
T013 integration_test/incomplete_account_staging_test.dart
T014 test/app/router/link_parser_test.dart
T015 test/core/env/env_config_production_guard_test.dart
T016 tool/tests/test_scan_store_artifacts.py
```

## Implementation Strategy

1. **MVP = Setup + US1.** The security review, isolation and link/backup/artifact hardening are the
   pilot gate. They can be reviewed even while P-items are pending.
2. **Then Foundational + US2.** Crash monitoring and the Production pipeline mean the pilot can be
   observed and shipped.
3. **US3 next** (also P1). It needs real devices and time for the manual passes, so start the passes
   early alongside US2.
4. **US4 and US5 together** (P2). They are measurement, docs and store material.
5. **US6** is a one-file close-out. **Polish** updates the plan, decisions and constitution, then runs
   the full gate.
6. Per the repo workflow: commit and push at the end of each phase, with the message naming the phase
   and the work done. Merge to `develop` through a PR with green CI.

## Notes

- No server, SQL, website or store-console work in this repo: those are P1–P8.
- Never commit reviewer credentials, `env/production.json`, signing material or store API keys.
- A task that would change a business rule, fee, status, allowed action, price or design token stops,
  and the finding is recorded for the owner instead (FR-036).
