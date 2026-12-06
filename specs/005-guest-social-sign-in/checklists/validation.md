# S005 Validation (T082)

## Device pass of 2026-12-06 (V1–V17, Android, mock mode)

**Device**: Infinix Note 50s, debug build, `staging` flavor in mock mode, driven by Claude over adb
(English light, plus 0.85× and 1.3× font scale, plus the Arabic journeys of 2026-12-01).
The email-code screen is `FLAG_SECURE` (screenshots are black; read with `uiautomator dump`), which is intended.

| Scenario | Result |
|---|---|
| V1 Google new user → «Confirm your number», gated routes | Pass |
| V2 number + code → complete, same spot | Pass (partial: the same-spot return was checked from booking, not from every gated route) |
| V3 wrong code → restart → still phoneless | Host/test only (needs an app relaunch, which resets mock state) |
| V4 ladder countdowns | Host/test only (9 waits in `mock_otp_server_test`) |
| V5 request before `next_send_at` | Host/test only |
| V6 attestation / 7-day block | Host/test only (`attestationFails` hook has no device entry) |
| V7 attestation failure counts nothing | Pass |
| V8 number not on WhatsApp notice | Deferred (iOS part in tracker section 10; Android covered by cubit tests) |
| V9 email registration asks only for the number | Pass |
| V10 registration finishes after the number step | Pass (Sara, «Welcome to OnAir», back to the booking flow) |
| V11 legacy account untouched | Pass |
| V12 one account for the same confirmed email | Pass |
| V13 Google joins a confirmed-email account | Pass |
| V14 provider wins over an unconfirmed signup | Pass |
| V15 account rows (method / phone / change) | Partial (light mode only; dark not re-walked) |
| V16 sign out everywhere → visitor | Pass |
| V17 booking verify hands the phone to the WhatsApp step | Partial (Google button double tap checked; other buttons host only) |

### Findings
1. After a successful change-number from the account screen, a fresh empty «Change phone number» form stays on screen; a second Back returns to the account. Likely `ParentBack` / `pop(true)` stack interaction. **Fixed 2026-12-06 (GA-29)**: the cause was a double tap on «تغيير» stacking two forms (the button had no guard), not `ParentBack`. The button now opens one form at a time; `test/app/router/account_phone_change_stack_test.dart` pins it (real router, double tap, full change flow).
2. English sign-out sheet: the cancel button reads "Keep editing" (wrong or reused string). **Fixed 2026-12-06 (GA-30)**: new string `accountSignOutCancel` (Cancel / إلغاء), pinned in `account_screen_test.dart`.
3. Mock only: new Google users see the shared fixture bookings.

## Device run of 2026-12-01

**Device**: Infinix Note 50s (Android 16), 2026-12-01, `staging` flavor in mock mode, run by Claude
over USB on the project owner's go-ahead. **Journeys**: the `*_mock_test.dart` device journeys, 33
tests, all passed (they run in Arabic, with the phone's dark theme). **Screen walk**: a temporary
test opened 36 screens in six variants (AR light, AR dark, EN light, EN dark at 1.3×, AR light at
1.3× on 320 dp, AR dark on a tablet size): no layout or framework error; every picture reviewed.
**Host**: covered only by tests run on the PC.

| Scenario | Result on the device |
|---|---|
| Google new user, number, code, complete | Pass (Google journey d) |
| Wrong code, restart, still phoneless | Pass (Google journey e) |
| Resend ladder, block, reinstall, new account, attestation | Pass (OTP journeys a to e) |
| Number not on WhatsApp | Host only |
| Android shows Google only | Pass (walk, sign-in screen) |
| Email registration asks for the number only | Pass (email journey a) |
| Legacy account, no confirm step | Pass (email journey b, Google journey f) |
| Change number from the account | Pass (email journey c) |
| Unconfirmed signup taken over by Google | Host only |
| Double taps | Google button: pass (journey c). Other buttons: Host only |
| Cancel the Google sheet | Pass (journey b) |
| New screens at 1.3×, 320 dp, dark, English | Sign-in, registration, recovery, confirm number and change number: pass (walk). The code and blocked steps were seen only in the Arabic journeys |

Open before T082 is done: the WhatsApp notice, the takeover case, the other double taps, and the code
and blocked steps in the other display variants.

Recorded 2026-11-14, branch `feature/005-guest-social-sign-in` @ the Phase 11 commit.
Automated gates below ran on the host (Windows); the emulator/simulator walks and the mock
integration runs are **pending a device run** — they are listed per scenario with the
automated coverage that stands in for them so far.

## Gates (host)

- `dart format --set-exit-if-changed .` — **pass** (exit 0)
- `flutter analyze` — **pass** (0 issues, very_good_analysis)
- `flutter test` — **pass** (1408 tests, incl. 128 goldens)
- `tool/check_hardcoded_styles.sh` — pass in CI
- Integration in mock mode (`quickstart §3`) — **pending**: the three suites
  (`social_sign_in_mock_test.dart`, `phone_otp_limits_mock_test.dart`,
  `email_register_phone_mock_test.dart`) need a device runner; their journeys are covered on
  the host by the journey/booking/stay suites and the unit tests they exercise.

## Quickstart scenarios (mock mode)

| Scenario | Automated coverage (host) | Device walk |
|---|---|---|
| V1 — Google (new user) → «أكّد رقمك», gated routes | social_sign_in_mock (d) host equivalent: cubit/redirect/router tests; login/confirm goldens | pending |
| V2 — number + code → complete, same spot | phone_verification cubit tests + T056 screen tests + integration (d) pending | pending |
| V3 — wrong code → restart → still phoneless | integration (e) pending; mock_auth_repository_test + restore tests pass | pending |
| V4 — ladder countdowns follow `next_send_at` | mock_otp_server_test (9 waits) + send_window_format_test pass | pending |
| V5 — request before `next_send_at` → RATE_LIMITED | mock_otp_server_test RATE_LIMITED + cubit window-refresh test pending device | pending |
| V6 — 11th request → 7-day block (reinstall/new account/other device) | mock_otp_server_test (3 key scopes, idle/verify resets) + integration (b)(c)(d) pending | pending |
| V7 — attestation failure counts nothing | interceptor test + mock_otp_server_test + integration (e) pending | pending |
| V8 — number not on WhatsApp notice | phone_verification_cubit_code_test (poll) pass | pending |
| V9 — registration without phone → «أكّد رقمك» | email_flows/auth_validation/mock repo tests pass; integration (a) pending | pending |
| V10 — change number from the account | /account/phone route + cubit change tests pass; integration (c) pending | pending |
| V11 — legacy account untouched | mock_auth_repository_test (legacy seed) pass; integration (b) pending | pending |
| V12 — one account: same confirmed email | mock_auth_repository_test (legacyUser same id) pass | pending |
| V13 — Google joins a confirmed-email account | mock_auth_repository_test + integration (f) pending | pending |
| V14 — provider wins over an unconfirmed signup | mock_auth_repository_test (FR-040 takeover) pass | pending |
| V15 — account rows show method/phone/change | account_placeholder_test (4 cases) + goldens pass | pending |
| V16 — sign-out everywhere returns to a visitor | sign_out_test + SignOutService tests pass | pending |
| V17 — booking verify hands the phone to the WhatsApp step | verify_identity cubit/screen tests rewritten pass | pending |

## Staging (T084)

**Blocked until the user confirms backend deltas A1–A9 are deployed and M1–M13 are done** —
not attempted. The checklist row stays empty until then.

## Accessibility (T079)

Code-side fixes landed and pinned by
`test/features/auth/presentation/whatsapp_code_step_semantics_test.dart`: the ticking resend
countdown is excluded from the semantics tree behind one static «ابعت كود جديد» button label,
field errors are live regions (phases 5–6), and the blocked notice announces itself when it
appears. The TalkBack/VoiceOver walkthrough on login / «أكّد رقمك» / the code step / blocked is
**pending a device run** with the emulator walks above.

