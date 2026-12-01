# Implementation Plan: Guest Pilot Readiness (G6)

**Branch**: `feature/008-guest-pilot-readiness` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/008-guest-pilot-readiness/spec.md`

## Summary

G6 adds no guest journey. It hardens, measures and ships what G0–G5 and S005 built, and fixes what that
work turns up. The codebase is further along than the spec reads. This plan builds on what exists and
closes the gaps.

What already exists:

- **Hardening:** `allowBackup="false"`, `usesCleartextTraffic="false"` plus `network_security_config`,
  release `isDebuggable=false`, R8 + resource shrinking, a stable upload key enforced for every release
  task, and `EnvConfig` rejecting privileged keys, non-HTTPS endpoints and `BACKEND_MODE=mock` in
  production. Debug-only tools (the mock social scenario picker and the OTP echo code) are gated by
  `kDebugMode`.
- **Release pipeline (Staging only):** `staging-build.yml` builds an obfuscated APK, keeps
  `build/symbols` as an artifact, scans the APK for secrets (`tool/scan_build_for_secrets.py`) and
  distributes it through Firebase App Distribution. There is no Production or iOS release workflow.
- **Logging:** `AppLogger` redacts phone, email and JWT values and drops debug/info logs in release.
  `CrashReporter` exists only as an interface with a `NoopCrashReporter`. `bootstrap` sends
  `FlutterError` and `PlatformDispatcher` errors to the logger only.
- **Isolation tests:** staging integration tests cover profiles (`isolation_test.dart`), bookings
  (`booking_isolation_test.dart`) and support cases (`support_isolation_staging_test.dart`). The
  `LinkParser` already rejects foreign hosts, non-linkable paths, user-info, non-UUID IDs and the
  `status` query on payment return.
- **Performance:** `results_scroll_perf_test.dart` + `test_driver/perf_driver.dart`. The rows in
  `docs/perf/` are still "Pending device".
- **Accessibility:** about ten `meetsGuideline` widget tests, and G0–G2 notes in `docs/qa/`. No manual
  TalkBack/VoiceOver pass has been recorded.
- **Links:** the Android intent filter claims `https://${linkDomain}` for **every path**, and the iOS
  entitlement is `applinks:$(ONAIR_LINK_DOMAIN)`. `linkDomain` defaults to `on-air.website`.

G6 work, by story:

- **US1 — security review and isolation (P1):** a §11 review checklist (`docs/security/g6-review.md`)
  with evidence per row. New staging isolation tests for payments, reviews, favorites and notifications,
  and for crafted actions on an `incomplete` account (FR-005). Link-forgery tests extend the
  `LinkParser`/router suite. Android link claims are narrowed to the linkable paths (FR-008a).
  `data_extraction_rules.xml` is added so Android 12+ device-to-device transfer also excludes app data.
  Mock fixtures are bundled only in the Staging flavor, and the secret scan also runs on the Production
  AAB/IPA.
- **US2 — crash monitoring (P1):** `firebase_crashlytics` behind the existing `CrashReporter` interface
  (`CrashlyticsCrashReporter`). Messages are redacted, guest free text is never sent, there is no user
  identifier, and custom keys are allow-listed (`request_id`, `booking_id`, `flavor`). Wiring goes
  through `FlutterError.onError`/`PlatformDispatcher.onError`, and the §15 diagnostic events are sent as
  breadcrumb logs. The «إرسال تقارير الأعطال» switch lives in Account → General, is stored in
  `AppSettingsStore`, toggles collection and deletes unsent reports when turned off. A new
  `production-release.yml` builds the AAB/IPA, uploads Dart symbols and dSYMs to Crashlytics (the build
  fails if the upload fails), scans, and uploads to Play closed testing and TestFlight. Build numbers
  come from the CI run number.
- **US3 — accessibility (P1):** the manual TalkBack + VoiceOver pass on the Infinix Note 50s and an
  iPhone, following `docs/qa/g6-accessibility.md`. Findings are fixed in screens and design-system
  components and protected by `meetsGuideline`/semantics tests. Live-region announcements are added for
  payment verification, countdowns and snackbars.
- **US4 — performance (P2):** profile-mode measurement on the Infinix Note 50s: cold start
  (`--trace-startup`), scroll timelines for results, bookings, notifications, reviews and favorites
  (new perf tests reuse the driver), first details photo, and `--analyze-size` per ABI. Results go into
  `docs/perf/g6-*.md`, and the G0/G1 "Pending" rows get filled. Misses are fixed. The results-scroll
  perf test runs in the CI emulator job as a trend artifact.
- **US5 — store readiness (P2):** `docs/release/` gets the data inventory, Data safety answers, the iOS
  `PrivacyInfo.xcprivacy`, store listing copy in Arabic (English if enabled), the screenshot procedure
  (staging mock build, no real data), the reviewer-account runbook and the store checklist. A permission
  audit of the merged manifest and Info.plist is added.
- **US6 — final design (P3):** no final Figma has been delivered (clarification). The story closes with
  `docs/decisions/D-004-pilot-design-reference.md`.

**Outside this repository** (AGENTS.md: no SQL/server here): Production Supabase project and backend
deploy, the reviewer account, the `.well-known` files on `on-air.website`, staging seed for the new
isolation cases, and the Play/App Store accounts. These are listed as **P1–P8** in
[contracts/pilot-external-deltas.md](contracts/pilot-external-deltas.md). Their absence blocks the
pilot build going to guests (FR-033a), but not the in-repo work.

Details: [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/),
[quickstart.md](quickstart.md).

## Technical Context

**Language/Version**: Dart (SDK `^3.12.2`), Flutter 3.44.3 stable (as pinned in CI). There is small
native config: an Android XML resource, an iOS privacy manifest, and the Crashlytics Gradle plugin and
iOS build phase.

**Primary Dependencies**: existing stack, plus **one new package**, `firebase_crashlytics`, pinned to
the release that belongs to the same FlutterFire BOM (4.20.1) as the pinned `firebase_core 4.15.1` /
`firebase_messaging 16.7.1` / `firebase_app_check 0.4.9`. It is reviewed under Constitution VII: it is
the decided crash tool (TODO(CRASH_TOOL) resolved), uses no new Firebase project, and adds an estimated
~1 MB per ABI. The Android Gradle plugin is `com.google.firebase.crashlytics`. CI-only tooling is
`firebase-tools` (Dart symbol upload), a Google Play publishing step for the closed-testing track, and
an App Store Connect API-key upload of the exported IPA to TestFlight. The exact actions are chosen in
tasks and pinned by SHA, as the existing workflows are.

**Storage**: one new non-sensitive preference, `crash_reports_enabled` (bool, default `true`), in
`AppSettingsStore` (`shared_preferences`), which is allowed because it is not personal (Constitution
IV). The native Crashlytics collection flag mirrors it. Nothing personal is added.

**Testing**:
- Unit: `CrashlyticsCrashReporter` redaction (phone, email, token, free-text stripping, key allow-list,
  disabled = nothing sent) against a fake `FirebaseCrashlytics` seam. `AppSettingsStore` round-trips
  the switch. `LinkParser` forgery cases.
- Widget and golden: the Account crash-report switch row (Light/Dark, RTL/LTR, 1.3× text, 320/800 dp,
  semantics `toggled` state), plus `meetsGuideline` (tap target, labeled, text contrast) on every
  core-journey screen touched by US3 fixes.
- Integration (Staging): new isolation suites (`payment_isolation_staging_test.dart`,
  `review_favorite_notification_isolation_staging_test.dart`, `incomplete_account_staging_test.dart`)
  using the existing `STAGING_TEST_PHONE_A/B` pattern, plus a crafted-request incomplete account.
- Perf: new perf tests for bookings, notifications, reviews and favorites lists, reusing
  `test_driver/perf_driver.dart`.
- Python: `tool/tests` adds cases for AAB/IPA scanning and the manifest permission audit.
- Manual: TalkBack/VoiceOver checklist, store checklist, crash arrival check (quickstart).

**Target Platform**: Android (minSdk per Flutter default) and iOS, Production flavor for the pilot and
Staging flavor for testing.

**Project Type**: mobile app (single Flutter project, feature-first).

**Performance Goals** (internal, §12.1, on the Infinix Note 50s in profile mode): cold start to home
skeleton < ~2.5 s, average frame build < 16 ms with p99 < 32 ms on every long list, the first details
photo with no blank frame (Hero from cache), and per-ABI release size < ~30 MB.

**Constraints**: no business-rule changes (FR-036). Crash reports carry no PII or free text. Release
builds stay obfuscated, with symbols mandatory. No analytics SDK. No location permission. Certificate
pinning stays off. No Production build without the P1–P8 external items for distribution to guests.

**Scale/Scope**: 30+ screens across 15 features are reviewed; there is 1 new settings row, 1 new
package, and 1 new release workflow. The pilot audience is invited guests on testing tracks.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Check | Result |
|---|---|---|
| I. Master Plan fidelity | No journeys, fees, statuses or rules added. The crash switch is a privacy control, not a business rule. The Figma story does not change behaviour. | ✅ |
| II. Server is the authority | Isolation tests prove server-side refusal. Link handling stays navigation-only. The reviewer account's restriction is server-side (P3), with no app bypass. | ✅ |
| III. Payment integrity | No payment logic changes. AC-023 is re-proven on Staging. Payment return keeps `/payment/return` under verified links. | ✅ |
| IV. Security & privacy | This is the core of G6. Symbols are kept, obfuscation is mandatory, the scan covers the AAB/IPA, backup and D2D are excluded, link claims are narrowed, PII is scrubbed before send, there is no user identifier, the disclosures match the inventory, and there is no location permission. The new preference is non-sensitive. | ✅ |
| V. Design system | The new row uses existing `AccountSettingsTile`-style components and tokens. Accessibility fixes go into design-system components, not per screen. | ✅ |
| VI. Arabic-first, RTL & a11y | New strings live in `.arb` (ar + en). The TalkBack/VoiceOver pass on the core journey is required before the pilot, and this phase fulfils it. | ✅ |
| VII. Architecture | Crashlytics stays behind `core/logging/CrashReporter`, and features never import Firebase. The new dependency is reviewed (Technical Context). Generated code is untouched. | ✅ |
| VIII. UX states & performance | Measured on a real mid-range device in profile mode. Fixes follow §12.4. The new row has a disabled state while the preference is writing. | ✅ |
| IX. Test discipline | Redaction logic is test-first. Security tests cover the constitution's required list (foreign booking, forged link, repeated payment taps, incomplete account, phone-before-code and send limits already exist from S005). Goldens cover the new row. | ✅ |
| Repository constraints | No SQL, migrations or server code here. External needs are written as P1–P8. | ✅ |
| Release gate | Signed production builds come from CI only, symbols are uploaded, testing tracks come first, and keys stay in CI secrets. | ✅ |

**Gate result: PASS. No violations, so Complexity Tracking is empty.**

**Post-design re-check (after Phase 1): PASS.** The contracts add no client-side decision, and the
crash payload contract ([contracts/crash-reporting.md](contracts/crash-reporting.md)) is stricter than
Principle IV requires: it bans free text outright rather than relying on redaction alone.

## Project Structure

### Documentation (this feature)

```text
specs/008-guest-pilot-readiness/
├── plan.md                         # This file
├── research.md                     # Phase 0 — decisions R1–R14
├── data-model.md                   # Phase 1 — review/report entities + the crash preference
├── quickstart.md                   # Phase 1 — validation runbook
├── contracts/
│   ├── crash-reporting.md          # What may leave the device, keys, events, switch behaviour
│   ├── app-links.md                # Linkable paths, assetlinks.json + AASA content
│   ├── release-pipeline.md         # production-release.yml inputs, secrets, outputs, gates
│   └── pilot-external-deltas.md    # P1–P8 for onair-backend / web / store accounts
├── checklists/requirements.md
└── tasks.md                        # Phase 2 ($speckit-tasks)
```

### Source Code (repository root)

```text
lib/
├── bootstrap.dart                          # wire CrashReporter into FlutterError/PlatformDispatcher
├── core/logging/
│   ├── crash_reporter.dart                 # + fatal flag, recordDiagnostic, setEnabled; Noop keeps working
│   ├── crashlytics_crash_reporter.dart     # NEW — redaction + allow-list over FirebaseCrashlytics
│   └── diagnostic_events.dart              # NEW — the §15 event names (enum), no payload but ids
├── app/settings/app_settings_store.dart    # + crashReportsEnabled read/write
├── features/account/presentation/
│   └── account_screen.dart (+ widget)      # NEW row «إرسال تقارير الأعطال» in General
├── features/booking/…                      # emit payment_* diagnostic events (ids only)
├── features/bookings/…                     # emit booking_cancel_requested
└── l10n/app_ar.arb, app_en.arb             # new strings

android/app/
├── build.gradle.kts                        # + crashlytics plugin; versionCode from CI
├── src/main/AndroidManifest.xml            # pathPrefix-restricted intent filter; dataExtractionRules
└── src/main/res/xml/data_extraction_rules.xml   # NEW
ios/Runner/
├── PrivacyInfo.xcprivacy                   # NEW
└── Runner.xcodeproj                        # + Crashlytics dSYM run script
pubspec.yaml                                # + firebase_crashlytics; fixtures → flavors: [staging]

.github/workflows/
├── production-release.yml                  # NEW — AAB + IPA, symbols, scan, testing tracks
└── ci.yml                                  # + perf trend artifact on the emulator job
tool/
├── scan_build_for_secrets.py               # + .aab / .ipa
├── audit_permissions.py                    # NEW — merged manifest + Info.plist allow-list
└── tests/                                  # cases for both

test/…                                      # unit + widget + golden for reporter, switch, links
integration_test/
├── payment_isolation_staging_test.dart                       # NEW
├── review_favorite_notification_isolation_staging_test.dart  # NEW
├── incomplete_account_staging_test.dart                      # NEW
└── bookings|notifications|reviews|favorites_scroll_perf_test.dart  # NEW

docs/
├── security/g6-review.md                   # NEW — §11 checklist with evidence
├── qa/g6-accessibility.md                  # NEW — TalkBack/VoiceOver checklist + findings
├── perf/g6-results.md                      # NEW — device numbers; G0/G1 rows filled
├── release/                                # NEW — data-inventory, data-safety, store-listing,
│                                           #       screenshots, reviewer-account, store-checklist
└── decisions/D-004-…, D-005-…, D-006-…     # design reference, crash tool, deep-link domain
```

**Structure Decision**: single Flutter project, feature-first, as in G0–G5. Cross-cutting code goes in
`lib/core/logging` and `lib/app/settings`, and the only feature-level UI change is the Account row.
Review, measurement and store material lives under `docs/`, so the evidence is versioned next to the
code it describes.

## Complexity Tracking

No constitution violations. Nothing to justify.
