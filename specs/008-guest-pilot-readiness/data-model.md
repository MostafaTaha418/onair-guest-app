# Data Model: Guest Pilot Readiness (G6)

G6 adds no server data. There is **one** piece of app state (the crash-report preference) and **one**
in-app value type (diagnostic events). Everything else here is a structured review or release record
kept as Markdown under `docs/`, so evidence is versioned with the code.

## App state

### CrashReportPreference

| Field | Type | Rules |
|---|---|---|
| `crashReportsEnabled` | `bool` | Default `true` (FR-012a). Stored as `crash_reports_enabled` in `AppSettingsStore` (`shared_preferences`). Non-sensitive, so it is allowed there (Constitution IV). Device-scoped: survives sign-out and is **not** cleared by `SharedPreferencesCleaner` (sign-out clears personal data, and this is not personal). |

**Transitions**

```text
enabled ──(guest turns off)──▶ writing ──▶ disabled
   ▲                                          │
   └──────────(guest turns on)── writing ◀────┘
```

- `writing`: the row is disabled (no double toggle). On write failure the switch reverts and shows the
  generic error snackbar.
- Entering `disabled` means collection off plus `deleteUnsentReports()`. Entering `enabled` means
  collection on.
- At launch the value is read **before** the reporter is enabled, so `disabled` holds from the first
  frame.

### DiagnosticEvent (value type, no persistence)

| Value | When | Allowed attachments |
|---|---|---|
| `paymentStarted` | Kashier opened for a quote | `booking_id?`, `request_id` |
| `paymentReturnReceived` | `/payment/return` reached | `booking_id?` (UUID-validated) |
| `paymentVerified` | Server confirms payment | `booking_id` |
| `paymentVerificationTimeout` | Verification gives up (also a non-fatal) | `booking_id`, `request_id` |
| `bookingCancelRequested` | Cancel confirmed by the guest | `booking_id`, `request_id` |

Rules: no other payload. IDs must match UUID v4, or they are dropped. Nothing is recorded when
`crashReportsEnabled == false`. Full payload contract: [contracts/crash-reporting.md](contracts/crash-reporting.md).

## Review and release records (`docs/`)

### SecurityReviewItem — `docs/security/g6-review.md`

| Field | Rules |
|---|---|
| `id` | `§11.<n>-<k>`, one per bullet or row of Guest Plan §11.1–§11.8 |
| `requirement` | Short restatement |
| `status` | `passing` \| `fixed` \| `blocked` \| `accepted` |
| `evidence` | A test path + name, a CI job, or a dated manual check. **Required** for `passing`/`fixed` (SC-001) |
| `blockedBy` | A P-item from [contracts/pilot-external-deltas.md](contracts/pilot-external-deltas.md) or a 003–007 server delta. Required for `blocked` |
| `acceptedReason`, `approver` | Required for `accepted` |
| `severity` | `high` \| `medium` \| `low`. No open `high` at sign-off |

### IsolationCase — listed in the same review doc, implemented in `integration_test/`

| Field | Rules |
|---|---|
| `recordType` | `booking` \| `payment` \| `review` \| `favorite` \| `support_case` \| `notification` \| `profile` |
| `input` | `foreign_id` \| `forged_status_link` \| `malformed_id` \| `repeated_tap` \| `incomplete_account_action` \| `unlisted_action` |
| `expected` | `refused_no_data` \| `no_state_change` \| `rejected_before_request` \| `single_session` |
| `ranOn` | `mock` \| `staging`. Server-dependent cases count only on `staging` (spec edge case) |
| `test` | File + test name |

### AccessibilityFinding — `docs/qa/g6-accessibility.md`

`screen`, `platform` (`talkback`/`voiceover`), `locale` (`ar`/`en`), `textScale` (`1.0`/`max`),
`problem`, `fix` or `reason`, `guardTest` (the widget test that now protects it), `status`
(`open`/`fixed`/`accepted`).

### PerformanceMeasurement — `docs/perf/g6-results.md`

`metric` (`cold_start`, `scroll_<list>`, `first_details_photo`, `size_<abi>`), `device` (always
Infinix Note 50s for budgeted metrics), `build` (flavor, mode, version+build), `date`, `value`,
`target`, `baseline` (G0/G1 value or "first measurement"), `status` (`met`/`missed`), and `fixOrReason`
plus `owner` when missed.

### DataInventoryEntry — `docs/release/data-inventory.md`

| Field | Rules |
|---|---|
| `dataType` | Store taxonomy name (for example "Phone number", "Crash logs", "Device or other IDs") |
| `purpose` | App functionality \| Fraud prevention / security \| Diagnostics \| Account management |
| `source` | The code path (repository / plugin) that collects it |
| `storedWhere` | Device secure storage \| device prefs \| backend \| Crashlytics \| none |
| `sentTo` | OnAir backend \| Meta (WhatsApp, via backend) \| Google Firebase \| Kashier (in browser) \| none |
| `linkedToGuest` | yes/no |
| `optional` | yes/no (crash data: yes, via the switch) |
| `dataSafetyRef`, `privacyManifestRef` | Both required. A missing one fails SC-008 |

### ReleaseBuildRecord — workflow run summary + `docs/release/store-checklist.md`

`version`, `buildNumber`, `flavor` (`production`), `platform`, `symbolsUploaded` (bool, must be true),
`secretScan` (pass/fail), `permissionAudit` (pass/fail), `signingSource` (`ci-secrets`), `track`
(`play-closed`/`testflight-external`), `runUrl`.

### ReviewerAccount — `docs/release/reviewer-account.md` (no credentials in the repo)

`environment` (`production`), `signInMethod` (`email+password`), `phoneConfirmed` (server, yes),
`reachableScreens` (home, details, bookings, account), `paymentStartRefused` (verified yes/no),
`lastRotated`, `suspended`.
