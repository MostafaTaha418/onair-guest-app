# G0 Validation Record — Quickstart V1–V20

Tracks the validation scenarios from
[quickstart.md](../quickstart.md) against the Guest App Foundation (G0).
Recorded 2026-10-28, after Phases 1–10 (all eight user stories) were implemented on
`feature/001-guest-app-foundation`.

## Status legend

- **PASS (automated)** — proven by the committed unit/widget/golden test suite
  (`flutter test`, 108 tests green on 2026-10-28) and CI.
- **PARTIAL** — the app-side behaviour is proven automatically; the device/real-service
  part of the scenario is not.
- **PENDING** — blocked on the Staging backend, a physical device, or repository settings;
  nothing recorded yet.

## Matrix

| # | Scenario (short) | Automated coverage | Status | Notes |
|---|---|---|---|---|
| V1 | Fresh install → splash → Home, no white flash | `test/app/goldens/splash_and_shell_golden_test.dart`, `test/app/splash/splash_transition_test.dart` | PASS (automated + device) | Device 2026-12: cold start to Home 1.10 s median of 5 on the Infinix Note 50s (`docs/perf/g6-results.md`, target 2.5 s); splash goldens cover the no-white-flash part |
| V2 | Per-tab scroll position preserved | `test/app/shell/app_shell_test.dart` | PASS (automated) | — |
| V3 | Live dark-mode switch | `OnAirTheme.light/dark` wired to `ThemeMode.system`; light/dark goldens | PASS (device) | Infinix Note 50s 2026-12-08: night mode toggled on the phone, the app followed it |
| V4 | English device stays Arabic RTL | `test/app/app_locale_test.dart` | PASS (device) | Infinix Note 50s 2026-12-08: checked on the phone as well as in tests |
| V5 | Text scale capped at 1.3×, nothing clipped | Clamp in `app.dart`; goldens at 1.3× | PASS (device) | Infinix Note 50s 2026-12-08: font scale changed on the phone, nothing clipped; setting restored |
| V6 | Phone sign-up → code → profile → verified | `integration_test/phone_sign_in_test.dart` (written) | PARTIAL | Device 2026-12-04 (GA-02): sign-up, emailed code and the WhatsApp code (shown by `OTP_ECHO`) worked on Staging. Real WhatsApp delivery waits on the Meta template (WA-05) |
| V7 | Non-Egyptian number message | `test/features/auth/presentation/login_phone_test.dart` | PASS (automated) | — |
| V8 | Wrong code error, then rate-limit wait | `test/features/auth/presentation/otp_screen_test.dart` | PASS (automated) | Error announced via live region |
| V9 | Registered vs unregistered → identical copy | `test/features/auth/presentation/login_phone_test.dart` | PASS (automated) | Server-side rate limits need the live Staging run |
| V10 | Force-close and reopen stays signed in | `test/core/auth/secure_session_storage_test.dart` | PASS (device) | Staging account A, force-stop and relaunch on the phone 2026-12-08: still signed in |
| V11 | Server-ended session → login → same screen | `test/features/account_gate/presentation/session_ended_test.dart` | PARTIAL | Staging 2026-12-08: sessions deleted on the server, the members-only tab sent the app to sign-in. Return to the same tab after sign-in was not confirmed (it landed on Home) |
| V12 | Sign-out clears everything | `test/features/account_gate/application/sign_out_service_test.dart`; `integration_test/sign_out_test.dart` (written) | PARTIAL | Device 2026-12-04 (GA-01): sign-out returns to Home as visitor. The empty-storage and token-removal checks stay at unit level |
| V13 | Email registration + emailed code | `test/features/auth/data/supabase_auth_repository_email_test.dart`, `test/features/auth/presentation/email_flows_test.dart` | PASS (device) | Device 2026-12-04 (GA-02): the emailed code arrived in about a minute from `no-reply@on-air.website` (Resend), no link in it |
| V14 | Recovery: forgot → code → new password | `email_flows_test.dart`, `test/features/auth/presentation/email_flows_test.dart` | PASS (device) | Device 2026-12-04: recovery flow confirmed on the phone (GA-17) and the password change worked (GA-03). Same message for an unknown email is covered by tests |
| V15 | Visitor → members-only → login → lands there | `test/app/router/redirect_test.dart` | PASS (automated) | — |
| V16 | Malformed link → `/not-available` | `test/app/router/link_parser_test.dart` | PASS (device) | Device 2026-12-08: `adb` VIEW of `https://on-air.website/bookings/not-a-uuid` opened the staging app on «Not available», nothing else changed. Verified App Links for the real domain still wait on P5 |
| V17 | Staging and Production side by side | Flavors, icons, ids configured (T098–T101) | PENDING | Needs installing both builds on a device |
| V18 | Bad PR blocked by CI | `.github/workflows/ci.yml` + `.gitleaks.toml` (T106–T107) | PENDING | Requires branch protection + repo secrets per `docs/ci.md`; first real PR will confirm |
| V19 | Below-minimum build blocked | `test/core/config/version_gate_test.dart`, `redirect_test.dart`, `test/app/app_foundation_test.dart` | PASS (Staging) | Staging 2026-12-08: `app_config.min_build_guest_android` raised to 999999, the phone showed "Update required"; restored to 1 and the app opened normally |
| V20 | Isolation: A cannot read B | `integration_test/isolation_test.dart` (written) | PASS (Staging) | Staging 2026-12-05 (GA-08): the six isolation suites passed 20 of 20, A cannot read or write B (`docs/security/g6-review.md` §11.2-3) |

## Re-check 2026-12-08

Updated from device and Staging evidence recorded since 2026-10-28. Still open, and why:

| # | What it still needs |
|---|---|
| V11 | Confirming that sign-in returns to the same tab, not Home |
| V17 | Staging and Production side by side | Flavors, icons, ids configured (T098–T101) | PENDING | Needs installing both builds on a device |
| V18 | Bad PR blocked by CI | `.github/workflows/ci.yml` + `.gitleaks.toml` (T106–T107) | PENDING | Requires branch protection + repo secrets per `docs/ci.md`; first real PR will confirm |
| V19 | Below-minimum build blocked | `test/core/config/version_gate_test.dart`, `redirect_test.dart`, `test/app/app_foundation_test.dart` | PASS (Staging) | Staging 2026-12-08: `app_config.min_build_guest_android` raised to 999999, the phone showed "Update required"; restored to 1 and the app opened normally |
| V20 | Isolation: A cannot read B | `integration_test/isolation_test.dart` (written) | PASS (Staging) | Staging 2026-12-05 (GA-08): the six isolation suites passed 20 of 20, A cannot read or write B (`docs/security/g6-review.md` §11.2-3) |

## Re-check 2026-12-08

Updated from device and Staging evidence recorded since 2026-10-28. Still open, and why:

| # | What it still needs |
|---|---|
| V3, V4, V5 | Changing the phone's dark mode, language and text size (needs the owner's go-ahead) |
| V10, V11 | Signing in with a test account on the phone; V11 also ends the session from the Supabase dashboard |
| V17 | A Production build (P1, P2) to install beside Staging |
| V18 | A pull request with a deliberate error (deferred, no PR is opened for now) |

## What blocks the PENDING items

1. **Staging Supabase project** per [`contracts/supabase-backend.md`](../../contracts/supabase-backend.md)
   (tables, RLS, RPC, SMS hook, emailed codes, test numbers) — research R22.
2. **Link domain** decision (R15) for verified links (`assetlinks.json` / AASA).
3. **Physical devices** (mid-range Android for V1/V10/V17, plus TalkBack/VoiceOver runs for
   `docs/qa/g0-accessibility.md`).
4. **Repository settings** (branch protection + secrets per [`docs/ci.md`](../../../docs/ci.md))
   for V18 and the `staging-build` distribution.

When each blocker clears, run the scenario per quickstart.md and flip the status with the
date and a one-line result here.
