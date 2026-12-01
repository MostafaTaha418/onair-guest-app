# Quickstart: Validating Pilot Readiness (G6)

This is a runbook that proves each story is done. Commands are PowerShell from the repo root unless
marked. The reference device is the **Infinix Note 50s** over USB (`flutter devices` must list it).
Contracts: [crash-reporting](contracts/crash-reporting.md), [app-links](contracts/app-links.md),
[release-pipeline](contracts/release-pipeline.md), [external deltas](contracts/pilot-external-deltas.md).

## 0. Prerequisites

- `env/staging.json` locally (git-ignored). Run `env/production.json` only in CI.
- Staging test accounts A/B/C and seed P4 for §1, with their `STAGING_TEST_PHONE_*` / `STAGING_TEST_OTP_*` (or `STAGING_TEST_EMAIL_*` / `STAGING_TEST_PASSWORD_*`) values in a git-ignored `env/staging-test-accounts.json` (passed as a second `--dart-define-from-file`).
- For §2 on Production: P1, P2 and P7. Until then, run §2 on the staging flavor (the staging Firebase
  project has Crashlytics too).

## 1. Security review and isolation (US1)

```powershell
flutter test
```

```powershell
flutter test integration_test/payment_isolation_staging_test.dart --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json --dart-define-from-file=env/staging-test-accounts.json
```

Run the same command for `review_favorite_notification_isolation_staging_test.dart`,
`incomplete_account_staging_test.dart`, `booking_isolation_test.dart`, `isolation_test.dart` and
`support_isolation_staging_test.dart`.

**Expected**: every case refuses, with no foreign data and no state change. Repeated payment taps give
one session. Unit tests for `LinkParser` forgery cases pass. Then fill `docs/security/g6-review.md`:
every §11 row has a status and evidence, and no `high` is open (SC-001, SC-002).

Secret scan and log capture:

```powershell
flutter build apk --flavor staging -t lib/main_staging.dart --release --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/staging.json
```

```powershell
python tool/scan_build_for_secrets.py build/app/outputs/flutter-apk/app-staging-release.apk
```

Install it, run sign-in → booking → payment → support with `adb logcat -s flutter`, and search the
capture for the test phone, email and name. **Expected: zero hits** (SC-003). Sign out, then confirm
that the bookings cache file is gone and that the device row is unregistered (FR-008).

## 2. Crash monitoring (US2)

1. Install the release build (staging until P1/P7, then the Production testing-track build).
2. Trigger the hidden test crash (a temporary, staging-only `CrashReporter.record` hook in the test
   flavor, never in production) and a non-fatal.
3. **Expected within 15 minutes** in the Crashlytics console for that version: a readable stack trace
   (file/function/line), `flavor`/`request_id` keys, and no name, phone, email or free text (SC-004).
4. Turn off Account → «إرسال تقارير الأعطال», trigger again, restart the app and trigger again.
   **Expected**: nothing new arrives.
5. Production workflow dry run: `production-release.yml` with a deliberately wrong
   `FIREBASE_APP_ID_PRODUCTION_ANDROID` must **fail at the symbol step**, before any store upload
   (FR-011).

## 3. Accessibility (US3)

On the Infinix Note 50s (TalkBack) and an iPhone (VoiceOver), Arabic then English, at default and
largest text, walk the core journey: search → results → details → dates → summary → payment/verify.
Then walk sign-in, complete-profile, WhatsApp code, booking details actions, cancel, support case,
favorites and review. Record every finding in `docs/qa/g6-accessibility.md`.

**Expected**: zero unlabeled controls on the core journey. Focus follows RTL/LTR. Field errors and the
payment verifying→confirmed change are announced. Nothing is clipped at the largest text size (SC-005).

```powershell
flutter test test/a11y
```

The `meetsGuideline` checks outside that folder run with the full `flutter test`.

## 4. Performance (US4)

```powershell
flutter run --profile --trace-startup --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json -d <infinix-id>
```

Repeat 5 times after force-stop, and read `build/start_up_info.json`.

```powershell
flutter drive --profile --keep-app-running --driver=test_driver/perf_driver.dart --target=integration_test/results_scroll_perf_test.dart --flavor staging --dart-define-from-file=env/example.json -d <infinix-id>
```

Repeat for the bookings, notifications, reviews and favorites perf tests. The runs measure mock data,
so a remote env file makes them skip. Read the two cautions under "List scrolling" in
`docs/perf/g6-results.md` first: a phone with an upload-key build loses its app data otherwise.

```powershell
flutter build appbundle --flavor production -t lib/main_production.dart --analyze-size --target-platform android-arm64 --dart-define-from-file=env/staging.json
```

The command above uses staging values for size only, because it never ships.

**Expected**: the cold-start median is under ~2.5 s, every list averages < 16 ms per frame with p99
< 32 ms, and arm64 is < ~30 MB. Record the numbers in `docs/perf/g6-results.md` and fill the G0/G1
"Pending device" rows. Every miss gets a fix or a reason and owner (SC-006).

## 5. Store readiness and links (US5)

- Walk `docs/release/store-checklist.md`: icons, Arabic screenshots (from the staging mock build, with
  no real people), listing copy, privacy policy URL (P8), Data safety, privacy manifest and reviewer
  account (P3).
- Compare `docs/release/data-inventory.md` line by line with `docs/release/data-safety.md` and
  `ios/Runner/PrivacyInfo.xcprivacy`. **Expected**: a 1:1 match (SC-008).

```powershell
python tool/audit_permissions.py --android build/app/intermediates/merged_manifest/productionRelease/processProductionReleaseMainManifest/AndroidManifest.xml
```

**Expected**: pass, with no location permission.

- After P5:

```powershell
adb shell pm get-app-links com.onair.guest
```

**Expected**: `on-air.website: verified`. A `https://on-air.website/payment/return?booking=<uuid>`
link opens the verify screen, and the site root opens the browser.

- Fresh install of the release build, signed in with the reviewer account. **Expected**: home, details,
  bookings and account are reachable, and starting a payment is refused with the mapped message.

## 6. Final design (US6)

No final Figma has been delivered. Confirm that `docs/decisions/D-004-pilot-design-reference.md`
exists and that no screen changed for US6.

## Done

All sections pass, `docs/security/g6-review.md` is signed off, and the Guest Plan §17 G5/G6 boxes are
ticked with decision records D-004 (design reference), D-005 (crash tool: Crashlytics) and D-006
(deep-link domain) written (FR-038).
