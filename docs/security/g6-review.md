# G6 Security Review — Guest Plan §11

**Sign-off: not signed off** (2026-11-29). Open `high` rows are `blocked`: the Staging isolation run
(P4), the stay part of the release log capture (004) and the Production items (P1, P2, P5) have not happened.

Statuses: `passing`, `fixed`, `blocked`, `accepted`. A `blocked` row names what it waits on: a
P-item from [pilot-external-deltas.md](../../specs/008-guest-pilot-readiness/contracts/pilot-external-deltas.md),
a 005–007 server delta, or a task in this feature. "Manual 2026-11-29" means the file was read or the
command run on that date. Accepted rows still need the project owner's confirmation.

## §11.1 Session and authentication

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.1-1 | Session kept only in Keychain / Keystore (`first_unlock_this_device`) | passing | `test/core/auth/secure_session_storage_test.dart`; manual 2026-11-29 `lib/core/auth/secure_session_storage.dart` | | high |
| §11.1-2 | Token refresh, one retry on 401 | passing | `test/core/network/interceptors_test.dart::adds UUID v4 and bearer token; refreshes and retries one 401`, `::second 401 surfaces UNAUTHENTICATED without another refresh` | | medium |
| §11.1-3 | Sign-out removes the session, device token, caches and personal state | fixed (F2) | `test/features/account_gate/application/sign_out_purge_test.dart`, `sign_out_service_test.dart`, `presentation/session_ended_test.dart::personal data resets only after sign-out cleanup` | | high |
| §11.1-4 | The same on a real device (keystore and cache file) | passing | `integration_test/sign_out_test.dart::sign-out leaves nothing personal on the device`, passed on the Infinix Note 50s (Android 16, staging debug build) on 2026-11-29. The device row and the notification signal are asserted against fakes in the same run. On Staging the same day, sign-out from the app called `common_unregister_device` then `logout` (both 204) and left no device row; session expiry is §11.1-6/7 | | medium |
| §11.1-5 | Refresh failure signs out, says so, and returns to the same screen | passing | `test/features/account_gate/presentation/session_ended_test.dart` | | medium |
| §11.1-6 | 30-day idle expiry and server-side session termination | blocked | Server behaviour; not verified from the app | P1 | medium |
| §11.1-7 | Active sessions can be listed and ended | blocked | App side: `test/features/account/presentation/security_cubit_test.dart`. Server side (006 U6) not verified on Staging | P1 | medium |
| §11.1-8 | Rate limits are enforced by the server; the app shows the wait and disables | blocked | App side: `test/features/auth/presentation/otp_screen_test.dart::resend ignores a rapid second tap`. Server limits not verified here | P1, P2 | medium |
| §11.1-9 | WhatsApp codes and Meta secrets live only on the server | passing | `tool/scan_build_for_secrets.py` on the production bundle, manual 2026-11-29; `ci.yml` gitleaks job | | high |
| §11.1-10 | App Check is required on code sending | blocked | App side: `test/core/network/otp_send_interceptor_test.dart`, `attestation_401_test.dart`. Enforcement is a Worker setting | P2 | high |
| §11.1-11 | Google / Apple are native, with a fresh nonce; no `idToken` stored or logged | passing | `test/features/auth/data/apple_nonce_test.dart`; manual 2026-11-29 search of `lib/features/auth` for logged tokens | | high |

## §11.2 Trust boundaries

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.2-1 | No price, amount, status or permission sent by the app is trusted | blocked | App sends only the quote id, terms hash and attempt key (`SupabaseBookingFlowRepository.startPayment`, manual 2026-11-29). Server refusal: payment isolation suite | P4 | high |
| §11.2-2 | A hidden button is not security: unlisted actions are refused (AC-007) | blocked | `integration_test/payment_isolation_staging_test.dart::an action the server did not list is refused` not run | P4 | high |
| §11.2-3 | RLS keeps every guest's records private | blocked | Isolation suites below, none run on Staging | P4 | high |
| §11.2-4 | Repeated payment taps open one session (AC-023) | blocked | App side: `test/features/booking/presentation/payment_attempt_cubit_test.dart` (double tap). Server: `payment_isolation_staging_test.dart::five taps with one attempt key open one payment session` not run | P4 | high |
| §11.2-5 | An incomplete account is refused every account action (FR-005) | blocked | `integration_test/incomplete_account_staging_test.dart` not run; see S1 | P4, 005 A7 | high |
| §11.2-6 | Only the publishable / anon key ships | passing | `test/core/env/env_config_production_guard_test.dart`; `tool/scan_build_for_secrets.py` on the production bundle, manual 2026-11-29 | | high |
| §11.2-7 | The built app is scanned for forbidden keys | blocked | APK: `staging-build.yml` runs the scan. AAB / IPA support added (`tool/tests/test_scan_store_artifacts.py`); the production workflow that runs it does not exist yet | T036 | medium |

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
| §11.4-2 | App Links and Universal Links verify on `on-air.website` | blocked | The two `.well-known` files are not published | P5 | high |
| §11.4-3 | A link never changes state; payment return reads the server only | passing | `test/features/booking/presentation/payment_return_screen_test.dart::the link cannot turn a failed payment into a success`; `link_parser_test.dart` forged status case | | high |
| §11.4-4 | Foreign hosts, other paths and non-UUID ids are rejected before use | passing | `test/app/router/link_parser_test.dart` group `forged links (008 FR-003)` | | high |

## §11.5 On-device data protection

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.5-1 | `shared_preferences` holds no personal data | passing | Manual 2026-11-29: the app writes only language, theme, last search, the push-asked flag and the crash report switch; `supabase_flutter` keeps its short-lived PKCE verifier there | | medium |
| §11.5-2 | The bookings cache holds display data only and is deleted on sign-out | passing | `BookingsCache.saveDetails` writes `toCacheJson` (no arrival instructions), manual 2026-11-29; `sign_out_purge_test.dart` | | medium |
| §11.5-3 | No personal data or token in release logs | fixed (F1) | `test/bootstrap_crash_wiring_test.dart::a release log never carries the raw error message`, `test/core/logging/app_logger_test.dart` | | high |
| §11.5-4 | A release log capture over the real journeys is clean | blocked | T023, 2026-11-29: staging release builds on the Infinix Note 50s, app-process capture 15:10–18:42 over sign-in, booking, payment, support (image upload and view), account and sign-out (Staging auth log: password grant and logout). The test account email, phone, password and both account names: 0 hits; no other email or Egyptian phone, JWT, token field, file URL, signed query or Flutter error. Stay actions not walked: 7 of their 9 functions are not on Staging (cancellation, cash, damage claim, replacement offer) and check-in/out was not exercised | 004 S3, S5–S7 | high |
| §11.5-5 | Crash reports carry no personal data | passing | `test/core/logging/crashlytics_crash_reporter_test.dart`. Arrival check in the console is T038 | | high |
| §11.5-6 | Code-entry screens are hidden from recent apps | accepted | Limited to the screens already protected (spec 008 Assumptions). Approver: spec decision, owner confirmation pending | | low |
| §11.5-7 | No code is copied to the clipboard automatically | passing | Manual 2026-11-29: the clipboard writers are the booking code, receipt number and support phone | | low |

## §11.6 Files and media

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.6-1 | Listing images are public CDN links to published media only | blocked | Server and CDN behaviour | P1 | medium |
| §11.6-2 | Private attachments use short-lived signed URLs, never persisted; stored files stay private and leave with the session | passing | `test/core/files/no_disk_persistence_test.dart::FileUrlCache is memory-only and clear() drops every URL`; `private_file_store_test.dart`; `sign_out_purge_test.dart`; backup exclusion in §11.7-3. Constitution 2.2.0 second-developer review pending | | medium |
| §11.6-3 | Type and size are checked in the app before upload | passing | `test/core/files/upload_limits_test.dart` | | low |
| §11.6-4 | The server repeats the type and size checks | blocked | Staging, 2026-11-29: support attachment checks deployed (S5); refusals covered by `onair-backend` `110_support_draft_uploads.test.sql` and the Worker tests. Production not deployed | P1, P2 | medium |
| §11.6-5 | EXIF (including location) is stripped from photos | passing | `test/core/files/image_sanitizer_test.dart::re-encodes as JPEG at quality 80 within 2048 and strips EXIF` | | medium |

## §11.7 Build hardening

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.7-1 | Release builds are obfuscated and symbols are kept | blocked | Staging: `staging-build.yml`. Production workflow not built yet | T036, T039 | medium |
| §11.7-2 | R8 shrinking is on | passing | `android/app/build.gradle.kts` release `isMinifyEnabled`, production bundle built 2026-11-29 | | medium |
| §11.7-3 | No backup or device transfer of app data | fixed (F4) | `allowBackup="false"`, `res/xml/data_extraction_rules.xml`; merged production manifest, manual 2026-11-29 | | high |
| §11.7-4 | Not debuggable; debug tools and mock mode absent from release | passing | `isDebuggable = false`; debug tools behind `kDebugMode`; `env_config_production_guard_test.dart::production refuses the mock backend` | | high |
| §11.7-5 | Mock fixtures are not in the production build | fixed (F6) | `tool/audit_permissions.py --assets` on the production bundle, manual 2026-11-29: 30 Flutter assets, 0 fixtures (the staging debug APK keeps all 12). The unit-test asset bundle leaves flavored assets out, so test helpers read fixtures from disk; the full suite passed | | low |
| §11.7-6 | No root / jailbreak blocking | accepted | Guest Plan §11.7: it rejects real users; security is on the server. Approver: plan decision, owner confirmation pending | | low |

## §11.8 Privacy

| id | requirement | status | evidence | blockedBy | severity |
|---|---|---|---|---|---|
| §11.8-1 | No location permission | passing | `tool/audit_permissions.py` on the merged production manifest and `ios/Runner/Info.plist`, manual 2026-11-29. The built iOS plist is checked in the release workflow (T036) | | high |
| §11.8-2 | No permission the app does not use | fixed (F5) | Same audit. Secure storage writes, reads and deletes without the removed biometric permissions: `sign_out_test.dart` on the Infinix Note 50s, 2026-11-29 | | medium |
| §11.8-3 | No ad tracking | passing | `AD_ID` removed and audited; no analytics package in `pubspec.yaml`, manual 2026-11-29 | | high |
| §11.8-4 | The privacy policy names the Meta/WhatsApp phone use and the hashed device id | blocked | Policy text not published | P8 | high |
| §11.8-5 | Privacy manifest and Data safety match what the app does | blocked | Not written yet | T056–T059, P7 | high |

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

### Server findings (outside this repository)

Read on 2026-11-29 from the local `onair-backend` checkout (`request/35-staff-admin-contract` at
`95b63f4`). Staging may differ; the isolation run decides. The review itself changed nothing there;
S5 was fixed afterwards.

| id | severity | finding | waits on |
|---|---|---|---|
| S1 | low | An incomplete account is refused by `guest_quote_booking`, `guest_start_booking`, `common_create_support_case` and `common_update_profile` with `ACCOUNT_SUSPENDED`, not `PROFILE_INCOMPLETE` | 005 A7 |
| S2 | medium | `guest_submit_review` checks booking ownership but not that the profile is active, so a suspended guest could still review | 007 V2 |
| S3 | medium | `guest_submit_review` takes three arguments and returns an id; the app sends an idempotency key and reads a review | 007 V2 |
| S4 | high | `common_request_account_deletion` and `common_confirm_account_deletion` are not in the migrations, so in-app account deletion (a store requirement) cannot work. Confirmed absent on the Staging database on 2026-11-29 | 006 U5 |
| S5 | high | Support attachments could not be uploaded or viewed: only verification documents were implemented (found during the T023 device run). Fixed in `onair-backend` PR #42 (`ae94ee9`); migration and Worker (`6de66ca1`) on Staging 2026-11-29, image upload confirmed on the Infinix Note 50s | P1, P2 (Production) |

## Isolation cases

`ranOn` stays empty until a case runs. Server-dependent cases count only on Staging.

| recordType | input | expected | ranOn | test |
|---|---|---|---|---|
| profile | foreign_id | refused_no_data | | `integration_test/isolation_test.dart::profiles are isolated by auth.uid()` |
| booking | foreign_id | refused_no_data | | `booking_isolation_test.dart::a foreign booking is invisible to another guest` |
| booking | foreign_id (support case about it) | refused_no_data | | `support_isolation_staging_test.dart::A cannot open a case about B’s booking` |
| payment | foreign_id | refused_no_data | | `payment_isolation_staging_test.dart::A cannot read or pay B’s booking, payment or receipt` |
| payment | foreign_id (quote) | no_state_change | | `payment_isolation_staging_test.dart::A cannot start a payment from B’s quote` |
| payment | repeated_tap | single_session | | `payment_isolation_staging_test.dart::five taps with one attempt key open one payment session` |
| booking | unlisted_action | no_state_change | | `payment_isolation_staging_test.dart::an action the server did not list is refused` |
| review | foreign_id | refused_no_data | | `review_favorite_notification_isolation_staging_test.dart::A cannot read B’s reviews or review B’s booking` |
| favorite | foreign_id | no_state_change | | `review_favorite_notification_isolation_staging_test.dart::A cannot list, add or remove B’s favorites` |
| notification | foreign_id | no_state_change | | `review_favorite_notification_isolation_staging_test.dart::A cannot read or mark B’s notifications` |
| support_case | foreign_id | refused_no_data | | `support_isolation_staging_test.dart::A cannot read B’s case by id or in a list` |
| support_case | foreign_id (reply) | no_state_change | | `support_isolation_staging_test.dart::A cannot reply to B’s case` |
| profile | incomplete_account_action | no_state_change | | `incomplete_account_staging_test.dart` |
| payment | forged_status_link | no_state_change | mock | `payment_return_screen_test.dart::the link cannot turn a failed payment into a success` |
| booking | malformed_id | rejected_before_request | mock | `link_parser_test.dart::a malformed id opens the not-available screen` |

### Staging run

Not run: `env/staging-test-accounts.json` does not exist. P4 needs guests A and B (a confirmed phone
and email, a booking with a payment, a completed booking with a review, a favorite, a notification
for B), an `incomplete` guest C, and `SEED_PROPERTY_DEPOSIT_ID`.
