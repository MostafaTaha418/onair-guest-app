# G6 Security Review — Guest Plan §11

**Sign-off: not signed off** (2026-12-01). It cannot be signed off yet:

- Five `high` rows are `blocked`: §11.1-10 (P2), §11.4-2 (P5, P7), §11.5-4 (004 S3, S5–S7),
  §11.8-4 (P8) and §11.8-5 (P7). Server finding S4 (account deletion) is fixed since 2026-12-04, and
  §11.2-5 passes since 2026-12-05.
- The `accepted` rows still need the project owner's confirmation, who also signs off.

Statuses: `passing`, `fixed`, `blocked`, `accepted`. A `blocked` row names what it waits on: a
P-item from [pilot-external-deltas.md](../../specs/008-guest-pilot-readiness/contracts/pilot-external-deltas.md),
a 004–007 server delta, or a task in this feature. "Manual 2026-11-29" means the file was read or the
command run on that date. Accepted rows still need the project owner's confirmation.

## §11.1 Session and authentication

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.1-1 | Session kept only in Keychain / Keystore (`first_unlock_this_device`) | passing | `test/core/auth/secure_session_storage_test.dart`; manual 2026-11-29 `lib/core/auth/secure_session_storage.dart` | | high |
| §11.1-2 | Token refresh, one retry on 401 | passing | `test/core/network/interceptors_test.dart::adds UUID v4 and bearer token; refreshes and retries one 401`, `::second 401 surfaces UNAUTHENTICATED without another refresh` | | medium |
| §11.1-3 | Sign-out removes the session, device token, caches and personal state | fixed (F2) | `test/features/account_gate/application/sign_out_purge_test.dart`, `sign_out_service_test.dart`, `presentation/session_ended_test.dart::personal data resets only after sign-out cleanup` . Staging capture 2026-12-01: sign-out called `common_unregister_device` then `logout` | | high |
| §11.1-4 | The same on a real device (keystore and cache file) | passing | `integration_test/sign_out_test.dart::sign-out leaves nothing personal on the device`, passed on the Infinix Note 50s (Android 16, staging debug build) on 2026-11-29. The device row and the notification signal are asserted against fakes in the same run. On Staging the same day, sign-out from the app called `common_unregister_device` then `logout` (both 204) and left no device row; session expiry is §11.1-6/7 | | medium |
| §11.1-5 | Refresh failure signs out, says so, and returns to the same screen | passing | `test/features/account_gate/presentation/session_ended_test.dart` | | medium |
| §11.1-6 | 30-day idle expiry and server-side session termination | blocked | Server behaviour; not verified from the app | P1 | medium |
| §11.1-7 | Active sessions can be listed and ended | blocked | App side: `test/features/account/presentation/security_cubit_test.dart`. Server side (006 U6) not verified on Staging . Staging 2026-12-01: the sessions list answered; ending a session not verified | P1 | medium |
| §11.1-8 | Rate limits are enforced by the server; the app shows the wait and disables | blocked | App side: `test/features/auth/presentation/otp_screen_test.dart::resend ignores a rapid second tap`. Server limits not verified here | P1, P2 | medium |
| §11.1-9 | WhatsApp codes and Meta secrets live only on the server | passing | `tool/scan_build_for_secrets.py` on the production bundle, manual 2026-11-29; `ci.yml` gitleaks job | | high |
| §11.1-10 | App Check is required on code sending | blocked | App side: `test/core/network/otp_send_interceptor_test.dart`, `attestation_401_test.dart`. Enforcement is a Worker setting | P2 | high |
| §11.1-11 | Google / Apple are native, with a fresh nonce; no `idToken` stored or logged | passing | `test/features/auth/data/apple_nonce_test.dart`; manual 2026-11-29 search of `lib/features/auth` for logged tokens | | high |

## §11.2 Trust boundaries

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.2-1 | No price, amount, status or permission sent by the app is trusted | passing | App sends only the quote id, terms hash and attempt key (`SupabaseBookingFlowRepository.startPayment`, manual 2026-11-29). Staging 2026-11-29: `payment_isolation_staging_test.dart::A cannot start a payment from B’s quote` | | high |
| §11.2-2 | A hidden button is not security: unlisted actions are refused (AC-007) | passing | Staging 2026-11-29: `payment_isolation_staging_test.dart::an action the server did not list is refused` | | high |
| §11.2-3 | RLS keeps every guest’s records private | passing | Staging 2026-11-29: the profile, booking, payment, review, favorite, notification and support case reads and writes in the isolation cases below showed and changed nothing of another guest | | high |
| §11.2-4 | Repeated payment taps open one session (AC-023) | passing | `test/features/booking/presentation/payment_attempt_cubit_test.dart` (double tap). Staging 2026-11-29, after the S6 fix: `payment_isolation_staging_test.dart::five taps with one attempt key open one payment session` | | high |
| §11.2-5 | An incomplete account is refused every account action (FR-005) | passing | Staging 2026-12-05, guest C (`incomplete`, seeded by `onair-backend` `scripts/seed-pilot-isolation.mjs`): `incomplete_account_staging_test.dart` passed 8 of 8: quote, booking, favorite, review, support case and profile update are refused, while account deletion can be requested and sign-out works. The refusal code is still `ACCOUNT_SUSPENDED` on some calls (S1, low) | | high |
| §11.2-6 | Only the publishable / anon key ships | passing | `test/core/env/env_config_production_guard_test.dart`; `tool/scan_build_for_secrets.py` on the production bundle, manual 2026-11-29 | | high |
| §11.2-7 | The built app is scanned for forbidden keys | blocked | APK: `staging-build.yml` runs the scan. AAB / IPA support added (`tool/tests/test_scan_store_artifacts.py`). `production-release.yml` scans both before the store upload (gate order pinned by `tool/tests/test_production_release_workflow.py`, 2026-11-30); it has not run yet. Local builds 2026-12-01 (staging release APK, production-flavor AAB with Staging values) pass the scan | T039, P7 | medium |

## §11.3 Network

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.3-1 | HTTPS only; Android forbids cleartext; iOS has no ATS exception | passing | `network_security_config.xml`, `usesCleartextTraffic="false"`, no `NSAppTransportSecurity` in `Info.plist` (manual 2026-11-29); `env_config_production_guard_test.dart::production refuses a cleartext endpoint` | | high |
| §11.3-2 | Certificate pinning | accepted | Off for the pilot (Guest Plan §11.3; spec 008 Assumptions): certificate rotation on managed hosts could cut off every install. Approver: plan decision, owner confirmation pending | | low |
| §11.3-3 | Every request carries a `request_id` | fixed (F8) | Node routes: `test/core/network/interceptors_test.dart::adds UUID v4 and bearer token; refreshes and retries one 401`. Supabase: `test/core/network/request_id_client_test.dart` | | low |

## §11.4 Deep links and payment return

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.4-1 | The app claims only its own linkable paths | fixed (F3) | `AndroidManifest.xml` intent filter; merged production manifest, manual 2026-11-29 | | medium |
| §11.4-2 | App Links and Universal Links verify on `on-air.website` | blocked | The two `.well-known` files are not published. Steps and result table: `docs/release/store-checklist.md` "Link verification" (T066, not run) | P5, P7 | high |
| §11.4-3 | A link never changes state; payment return reads the server only | passing | `test/features/booking/presentation/payment_return_screen_test.dart::the link cannot turn a failed payment into a success`; `link_parser_test.dart` forged status case | | high |
| §11.4-4 | Foreign hosts, other paths and non-UUID ids are rejected before use | passing | `test/app/router/link_parser_test.dart` group `forged links (008 FR-003)` | | high |

## §11.5 On-device data protection

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.5-1 | `shared_preferences` holds no personal data | passing | Manual 2026-11-29: the app writes only language, theme, last search, the push-asked flag and the crash report switch; `supabase_flutter` keeps its short-lived PKCE verifier there | | medium |
| §11.5-2 | The bookings cache holds display data only and is deleted on sign-out | passing | `BookingsCache.saveDetails` writes `toCacheJson` (no arrival instructions), manual 2026-11-29; `sign_out_purge_test.dart` | | medium |
| §11.5-3 | No personal data or token in release logs | fixed (F1) | `test/bootstrap_crash_wiring_test.dart::a release log never carries the raw error message`, `test/core/logging/app_logger_test.dart` | | high |
| §11.5-4 | A release log capture over the real journeys is clean | blocked | T023, 2026-11-29: staging release builds on the Infinix Note 50s, app-process capture 15:10–18:42 over sign-in, booking, payment, support (image upload and view), account and sign-out (Staging auth log: password grant and logout). The test account email, phone, password and both account names: 0 hits; no other email or Egyptian phone, JWT, token field, file URL, signed query or Flutter error. Stay actions not walked: the functions reached Staging on 2026-12-02 and their response shapes were checked against the app models on 2026-12-05 (GA-16), but cancellation, cash, damage claim, replacement offer and check-in/out were not driven through the app with the log capture | 004 S3, S5–S7 | high |
| §11.5-5 | Crash reports carry no personal data | passing | `test/core/logging/crashlytics_crash_reporter_test.dart`; `test/core/errors/error_mapper_reporting_test.dart` (unexpected errors carry a code and a reference only); opt-out: `crash_reports_row_test.dart`, `bootstrap_crash_wiring_test.dart`; device and console run T038 below (redaction and opt-out) | | high |
| §11.5-6 | Code-entry screens are hidden from recent apps | accepted | Limited to the screens already protected (spec 008 Assumptions). Approver: spec decision, owner confirmation pending | | low |
| §11.5-7 | No code is copied to the clipboard automatically | passing | Manual 2026-11-29: the clipboard writers are the booking code, receipt number and support phone | | low |

### Crash monitoring run (T038)

2026-11-30, Infinix Note 50s, obfuscated staging release `1.0.0-t038 (1)`, Dart symbols uploaded to the
staging Crashlytics app (build id `b71885093c12d3231ab806427a47c9fb`, the same as the installed library).
A temporary staging-only trigger (fake phone, email and quoted name inside the thrown message) was
removed afterwards and never committed. Evidence is the device's Crashlytics debug log and the Firebase
console (`onair-staging-5579e`, viewed the same day).

Re-run 2026-12-08 (non-obfuscated staging release, temporary trigger again removed and never committed): a fatal and a non-fatal report arrived in the console within minutes, with a readable stack (`bootstrap.dart:131`), keys `flavor=staging` and empty `booking_id`/`request_id`, and the message shown as `Bad state: T038 fatal test report` with no personal data. With collection switched off (driven by the trigger through `setEnabled(false)`, not by the Account switch, which a visitor cannot reach and a sign-in was not used for) three launches sent no report and logged no upload request, and the event count stayed flat. The Account switch itself is covered by `crash_reports_row_test.dart`. Note: a first off-run used a stale `libapp.so` (see the local release build caveat) and was discarded.

| Step (Cairo time) | Observed |
|---|---|
| Switch on, non-fatal then uncaught error (14:34) | Non-fatal persisted; the fatal reads `StateError: Bad state: T038 crash switch=on phone [phone] mail [email] name [text]`; report sent, `Status Code: 200`; no user id set |
| Switch off, both triggers (14:35) | `collection DISABLED by API`; nothing recorded, nothing sent |
| Restart with the switch off, both triggers, second restart (14:35–14:36) | The row stays off; collection stays disabled at launch; nothing recorded, nothing sent |
| Switch on again, restart (14:37) | Collection enabled; nothing from the off period sent |
| Console, issue list, last 24 hours | One crash and one non-fatal, one event each, version `1.0.0-t038 (1)`: nothing from the off period arrived |
| Console, crash event (14:34:41) | Frame `T038CrashTrigger.build.<anonymous closure>`, `t038_crash_trigger.dart:30`; the message shows `[phone]`, `[email]`, `[text]`; keys `flavor=staging`, `booking_id` empty, `request_id=t038-on` (finding 1); data tab holds device and OS facts only |
| Console, non-fatal event (14:34:39) | `t038_crash_trigger.dart:46`; `unexpected server error T038_NONFATAL_ON`; keys `flavor=staging`, `request_id=t038-on`, `booking_id` empty |

Not checked: the 15-minute arrival time was not measured, and no diagnostic breadcrumb was triggered.

Findings:

1. **Fixed.** The crash carried the `request_id` of the non-fatal sent two seconds earlier, so it could be
   matched to the wrong server log. Every report now sets both IDs, empty when it has none
   (`crashlytics_crash_reporter_test.dart::a later report never keeps an earlier report’s IDs`; not re-run on
   the device). A native crash, which does not pass through the app's reporter, still carries the last IDs.
2. **Fixed for Production builds.** An app error type arrives with its obfuscated name (`HMa` for
   `UnexpectedApiError`). Frames and messages are readable. `production-release.yml` now keeps the build's
   obfuscation map in the symbols artifact (`docs/ci.md`). Local staging builds on 2026-11-30 wrote the same
   map for all Android architectures and for arm64 alone, with that pair in it. The iOS build and the
   workflow itself have not run.
3. **Open, owner.** The FlutterFire plugin adds its own key, `flutter_error_exception`, outside the
   contract's allow-list. It holds the same redacted message.

Local builds only: an incremental `flutter build apk --release` packaged the previous build's
`libapp.so`. Removing the staging release `merged_jni_libs`, `merged_native_libs` and
`stripped_native_libs` folders under `build/app/intermediates` fixed it; check the APK before a device
run. CI builds from a clean checkout.

## §11.6 Files and media

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.6-1 | Listing images are public CDN links to published media only | blocked | Server and CDN behaviour | P1 | medium |
| §11.6-2 | Private attachments use short-lived signed URLs, never persisted; stored files stay private and leave with the session | passing | `test/core/files/no_disk_persistence_test.dart::FileUrlCache is memory-only and clear() drops every URL`; `private_file_store_test.dart`; `sign_out_purge_test.dart`; backup exclusion in §11.7-3. Constitution 2.2.0 second-developer review pending | | medium |
| §11.6-3 | Type and size are checked in the app before upload | passing | `test/core/files/upload_limits_test.dart` | | low |
| §11.6-4 | The server repeats the type and size checks | blocked | Staging, 2026-11-29: support attachment checks deployed (S5); refusals covered by `onair-backend` `110_support_draft_uploads.test.sql` and the Worker tests. Production not deployed | P1, P2 | medium |
| §11.6-5 | EXIF (including location) is stripped from photos | passing | `test/core/files/image_sanitizer_test.dart::re-encodes as JPEG at quality 80 within 2048 and strips EXIF` . On the wire 2026-12-01: the uploaded camera photo carried no EXIF | | medium |

## §11.7 Build hardening

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.7-1 | Release builds are obfuscated and symbols are kept | blocked | Staging: `staging-build.yml`. Production: `production-release.yml` builds obfuscated, uploads symbols before distribution and keeps them 90 days (pinned by `tool/tests/test_production_release_workflow.py`, 2026-11-30); it has not run yet | T039, P1, P7 | medium |
| §11.7-2 | R8 shrinking is on | passing | `android/app/build.gradle.kts` release `isMinifyEnabled`, production bundle built 2026-11-29 | | medium |
| §11.7-3 | No backup or device transfer of app data | fixed (F4) | `allowBackup="false"`, `res/xml/data_extraction_rules.xml`; merged production manifest, manual 2026-11-29 | | high |
| §11.7-4 | Not debuggable; debug tools and mock mode absent from release | passing | `isDebuggable = false`; debug tools behind `kDebugMode`; `env_config_production_guard_test.dart::production refuses the mock backend` | | high |
| §11.7-5 | Mock fixtures are not in the production build | fixed (F6) | `tool/audit_permissions.py --assets` on the production bundle, manual 2026-11-29: 30 Flutter assets, 0 fixtures (the staging debug APK keeps all 12). The unit-test asset bundle leaves flavored assets out, so test helpers read fixtures from disk; the full suite passed; re-run 2026-12-01 on a local production-flavor bundle: passed | | low |
| §11.7-6 | No root / jailbreak blocking | accepted | Guest Plan §11.7: it rejects real users; security is on the server. Approver: plan decision, owner confirmation pending | | low |

## §11.8 Privacy

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.8-1 | No location permission | passing | `tool/audit_permissions.py` on the merged production manifest and `ios/Runner/Info.plist`, manual 2026-11-29. The release workflow checks the built iOS plist; it has not run yet (T039). Re-run 2026-12-01 on a local production-flavor bundle and `Info.plist`: passed | | high |
| §11.8-2 | No permission the app does not use | fixed (F5) | Same audit. Secure storage writes, reads and deletes without the removed biometric permissions: `sign_out_test.dart` on the Infinix Note 50s, 2026-11-29 | | medium |
| §11.8-3 | No ad tracking | passing | `AD_ID` removed and audited; no analytics package in `pubspec.yaml`, manual 2026-11-29 | | high |
| §11.8-4 | The privacy policy names the Meta/WhatsApp phone use and the hashed device id | blocked | Policy text not published | P8 | high |
| §11.8-5 | Privacy manifest and Data safety match what the app does | blocked | `tool/check_privacy_disclosures.py` (in `ci.yml`) holds the inventory, Data safety and `PrivacyInfo.xcprivacy` together; signed-in Staging network capture and the owner’s answers recorded 2026-12-01 ([data-inventory.md](../release/data-inventory.md), D-008). Open: console entry, and the manifest not seen inside a built iOS app | P7 | high |

## Findings

### Fixed in this repository

| id | severity | finding | fix |
|---|---|---|---|
| F1 | high | A release build printed uncaught errors with their raw message: the framework's `presentError` dump and the two bootstrap log lines | `presentError` only outside release, log lines go through `RedactedError`, `debugPrint` silenced in release |
| F2 | low | One failing store stopped the sign-out purge, leaving the later stores | Every resetter runs; the first failure is thrown afterwards |
| F3 | medium | Android claimed every path of `on-air.website` | One entry per linkable path |
| F4 | medium | `allowBackup="false"` does not stop Android 12+ device transfer | `data_extraction_rules.xml` |
| F5 | low | Libraries merged `USE_BIOMETRIC`, `USE_FINGERPRINT` and `READ_GSERVICES`, none used by the app | Removed in the manifest |
| F6 | low | Mock fixtures shipped in production builds | Staging-only assets |
| F7 | medium | Three old device tests could not prove anything: support isolation signed nobody in, profile isolation called an RPC the backend does not have, sign-out drove removed widgets | Rewritten |
| F8 | low | Supabase requests carried no `x-request-id` | `RequestIdClient` on the Supabase HTTP client |
| F9 | low | The app asked for the unread count and the pending payments while signed out (401 on Staging, 2026-12-01 capture) | Both reads need a signed-in guest (`d47802f`, `test/app/signed_out_reads_test.dart`) |
| F10 | medium | An answer landing after sign-out could show the previous guest’s pending payment or unread count, and clear the next guest’s stored payment attempt. Found by reading the code | `reset()` ends the session those answers belong to (`7385538`, the two cubit tests) |

### Server findings (outside this repository)

Read on 2026-11-29 from the local `onair-backend` checkout (`request/35-staff-admin-contract` at
`95b63f4`). Staging may differ; the isolation run decides. The review itself changed nothing there;
S5 was fixed afterwards.

| id | severity | finding | waits on |
|---|---|---|---|
| S1 | low | An incomplete account is refused by `guest_quote_booking`, `guest_start_booking`, `common_create_support_case` and `common_update_profile` with `ACCOUNT_SUSPENDED`, not `PROFILE_INCOMPLETE`. Confirmed on Staging 2026-11-29; `guest_submit_review` answers `PROFILE_INCOMPLETE` since #47 | 005 A7 |
| S2 | medium | `guest_submit_review` did not check that the profile is active. Fixed in `onair-backend` PR #48 (`4416ee5`), on Staging 2026-11-29 | P1 (Production) |
| S3 | high | The app’s review call did not match the server (signature, answer, action name, refusal codes), so a guest could not submit a review. Fixed in `onair-backend` PR #48 (`4416ee5`) and app commit `cfa0e4a`; on Staging 2026-11-29 | P1 (Production) |
| S4 | high | `common_request_account_deletion` and `common_confirm_account_deletion` are not in the migrations, so in-app account deletion (a store requirement) cannot work. Confirmed absent on the Staging database on 2026-11-29. Fixed: migration `20261202190000_account_deletion.sql`; account deletion passed end to end on Staging 2026-12-04 (GA-04, after BE-20 fixed the email code answer) | 006 U5 (done) |
| S5 | high | Support attachments could not be uploaded or viewed: only verification documents were implemented (found during the T023 device run). Fixed in `onair-backend` PR #42 (`ae94ee9`); migration and Worker (`6de66ca1`) on Staging 2026-11-29, image upload confirmed on the Infinix Note 50s | P1, P2 (Production) |
| S6 | high | Retrying a payment while its link was still valid answered without `amount_minor` and `currency`, which the app and the contract require. Found by the isolation run; fixed in `onair-backend` PR #45 (`d358c44`), Worker `3fab0ba3` on Staging 2026-11-29, suite rerun passed | P2 (Production) |
| S7 | low | Staging’s `common_update_profile` needs the name and the language together; the app sends one (006 U7), so changing the name and syncing the language fail. Found 2026-12-01 on the capture walk | 006 U7 |
| S8 | medium | `POST /v1/account/password` answers 404 and is not in `server.mjs` (`4416ee5`), so a signed-in guest cannot change the password; recovery by email code is a separate path. Found 2026-12-01 by calling the route | 006 U8 |

## Isolation cases

`ranOn` stays empty until a case runs. Server-dependent cases count only on Staging.

| recordType | input | expected | ranOn | test |
|---|---|---|---|---|
| profile | foreign_id | refused_no_data | 2026-11-29 Staging: pass | `integration_test/isolation_test.dart::profiles are isolated by auth.uid()` |
| booking | foreign_id | refused_no_data | 2026-11-29 Staging: pass | `booking_isolation_test.dart::a foreign booking is invisible to another guest` |
| booking | foreign_id (support case about it) | refused_no_data | 2026-11-29 Staging: pass | `support_isolation_staging_test.dart::A cannot open a case about B’s booking` |
| payment | foreign_id | refused_no_data | 2026-11-29 Staging: pass | `payment_isolation_staging_test.dart::A cannot read or pay B’s booking, payment or receipt` |
| payment | foreign_id (quote) | no_state_change | 2026-11-29 Staging: pass | `payment_isolation_staging_test.dart::A cannot start a payment from B’s quote` |
| payment | repeated_tap | single_session | 2026-11-29 Staging: pass (the first run failed on S6) | `payment_isolation_staging_test.dart::five taps with one attempt key open one payment session` |
| booking | unlisted_action | no_state_change | 2026-11-29 Staging: pass | `payment_isolation_staging_test.dart::an action the server did not list is refused` |
| review | foreign_id | refused_no_data | 2026-11-29 Staging: pass (the first run failed on S3) | `review_favorite_notification_isolation_staging_test.dart::A cannot read B’s reviews or review B’s booking` |
| favorite | foreign_id | no_state_change | 2026-11-29 Staging: pass | `review_favorite_notification_isolation_staging_test.dart::A cannot list, add or remove B’s favorites` |
| notification | foreign_id | no_state_change | 2026-11-29 Staging: pass | `review_favorite_notification_isolation_staging_test.dart::A cannot read or mark B’s notifications` |
| support_case | foreign_id | refused_no_data | 2026-11-29 Staging: pass | `support_isolation_staging_test.dart::A cannot read B’s case by id or in a list` |
| support_case | foreign_id (reply) | no_state_change | 2026-11-29 Staging: pass | `support_isolation_staging_test.dart::A cannot reply to B’s case` |
| profile | incomplete_account_action | no_state_change | 2026-12-05 Staging: pass, 8 of 8 (codes differ, S1) | `incomplete_account_staging_test.dart` |
| payment | forged_status_link | no_state_change | mock | `payment_return_screen_test.dart::the link cannot turn a failed payment into a success` |
| booking | malformed_id | rejected_before_request | mock | `link_parser_test.dart::a malformed id opens the not-available screen` |

### Staging run

2026-11-29, on the host against Staging (the installed app on the test phone is not replaced).
Guests A and B are the seeded `test-guest-alternate` and `test-guest-whatsapp` accounts, signed in
by email (`STAGING_TEST_EMAIL_*` / `PASSWORD_*` defines). 10 tests passed and 2 failed on server gaps
(S3, S6). The payment suite was rerun after the S6 fix was deployed: its 4 tests passed, leaving
11 passing and 1 failing (S3). After the S3 fix was deployed, the review, favorite and
notification suite was rerun (3 passed), so all 12 tests have passed. Each payment run left one unpaid booking for guest A, which expires. The first run also left one
support case for guest B; guest A’s name was restored.

Not run: `incomplete_account_staging_test.dart`, since no `incomplete` account is seeded (P4). Its
server rules were probed inside one statement that created a temporary guest and was aborted, so
nothing was kept. Sign-out was not part of the probe.

## Quickstart run (T072, 2026-12-01)

[quickstart.md](../../specs/008-guest-pilot-readiness/quickstart.md) §1–§6, with the branch at `7385538`
plus the Phase 9 documents. Local gate (T071): format, analyze, hardcoded styles, 2521 Flutter tests,
tool tests and the disclosure check all passed.

| § | Done on 2026-12-01 | Not run, and why |
|---|---|---|
| 1 Security | Flutter tests. Obfuscated staging release build: secret scan passed. Sign-out seen on the wire (device unregistered, then logout) | Staging isolation suites: all six suites passed on 2026-12-05 (23 tests: profile 1, payment 4, review/favorite/notification 3, incomplete account 8, booking 1, support 3), run on the Dart VM against Staging with the git-ignored test accounts file (`flutter test` on a temporary copy under `test/`; no phone needed). Release log capture: last run 2026-11-29 |
| 2 Crash monitoring | Nothing new | Staging run stands (2026-11-30). Production run and the workflow dry run: T038, T039 (P1, P2, P7) |
| 3 Accessibility | Automated guideline tests (`test/a11y`: 30 passed, and the rest in the full suite) | TalkBack walk stands (2026-11-30). VoiceOver: T044, T047 (iPhone) |
| 4 Performance | Nothing new | The 2026-12-01 measurements stand ([g6-results.md](../perf/g6-results.md)); later changes are two signed-in guards, a dropped stale reply and one hint text |
| 5 Store and links | Disclosure check. Local production-flavor bundle: permission and asset audit passed, secret scan passed. Network capture of the signed-in journey | Screenshots and listing: deferred (D-008). Privacy URL: P8. Reviewer account: P3. Links: P5 |
| 6 Final design | [D-004](../decisions/D-004-pilot-design-reference.md) exists; no screen changed for US6 | |

### Re-run 2026-12-08

Local gate on `docs/tracker-web-ios-items`: `dart format` (one test file reformatted), `flutter analyze` (no issues),
`flutter test --concurrency=1` (2613 passed), tool tests (72 OK) and `check_privacy_disclosures.py` (match) all passed.
The hardcoded-styles check found a real miss in `auth_legal_footer.dart` (an inline `FontWeight.w600`); it now uses the
new `legalLink` text style. `rg` is not installed on this machine, so the script itself did not run; the same pattern
was searched with the editor's grep, and nothing else outside `lib/design_system` matches.
Also on 2026-12-08: crash monitoring re-run on Staging (T038, see above) and the spec 001 device checks (V3, V4, V5,
V10, V19). Sign-off stays **not signed off**: the five blocked `high` rows and the owner's confirmation of the
`accepted` rows are unchanged. The SC table below is unchanged, with SC-004 now known to arrive readable on Staging.

## Success criteria (008)

| SC | Result | Evidence, or what blocks it |
|---|---|---|
| SC-001 every §11 row recorded and signed off, no open `high` | **Not met** | Every row has a status and evidence. S4 is fixed (2026-12-04); five `high` rows blocked; not signed off |
| SC-002 isolation cases refused on Staging | Met | [Isolation cases](#isolation-cases), rerun in full on 2026-12-05 (23 tests, including the incomplete-account suite); forged and malformed links are refused in the app before any request |
| SC-003 no secret in the artifact, no personal data in logs or crash reports | **Partly** | Local builds clean (2026-12-01); log capture clean for the walked journeys (2026-11-29), stay actions not walked (004 server); crash reports clean (T038). No CI release artifact yet (T039, P7) |
| SC-004 test crashes readable within 15 minutes on the pilot build | **Not met** | Staging: both arrived readable, arrival time not measured. Pilot build: P1, P2, P7 (T038) |
| SC-005 screen reader completes the journey on Android and iOS | **Not met** | TalkBack walked by script, nobody listened ([g6-accessibility.md](../qa/g6-accessibility.md)); VoiceOver not run (T044, T047) |
| SC-006 performance targets | Met | [g6-results.md](../perf/g6-results.md); photo decoding while scrolling was not measured |
| SC-007 accepted into both testing tracks | **Not started** | P3, P7, P8, account deletion (S4) and its web link ([data-safety.md](../release/data-safety.md#open-items) D1), screenshots |
| SC-008 disclosures match what the app does | Met in the repository | `check_privacy_disclosures.py` and the capture. Console entry (P7) and the manifest inside a built iOS app are open |
