# Contract: Crash Reporting (Crashlytics)

This contract states what the guest app may send to Firebase Crashlytics. Anything not listed is
forbidden. It implements FR-010–FR-014 and FR-012a, and research R1–R5.

## Interface (`lib/core/logging/crash_reporter.dart`)

```text
CrashReporter
  record(error, stackTrace, {fatal})      // fatal: uncaught; non-fatal: handled-but-reported
  recordDiagnostic(DiagnosticEvent, {bookingId?, requestId?})
  setEnabled(bool)                        // mirrors the «إرسال تقارير الأعطال» preference
```

Implementations: `NoopCrashReporter` (mock mode, tests) and `CrashlyticsCrashReporter` (remote mode).
Features depend only on the interface.

## What may leave the device

| Item | Allowed content | Forbidden |
|---|---|---|
| Exception | `runtimeType` + message after `AppLogger.redact`, quoted substrings → `[text]`, ≤ 300 chars | raw `toString()` of the original error |
| Stack trace | Obfuscated frames (de-obfuscated server-side with uploaded symbols) | — |
| Custom keys | `flavor`, `request_id` (string), `booking_id` (UUID v4), `route` (route **template**) | any other key, concrete paths containing IDs or queries |
| Breadcrumbs | `DiagnosticEvent` names + allowed IDs only | free-form strings, `AppLogger` lines, search text, review comments, support messages, names |
| User identifier | **none** | `setUserIdentifier` with anything |
| Non-fatals | `paymentVerificationTimeout`, caught repository errors with `request_id` | errors carrying server `message` text |

## Switch behaviour

| State | Effect |
|---|---|
| Launch, preference `true` (default) | `setCrashlyticsCollectionEnabled(true)` after the preference is read |
| Launch, preference `false` | collection stays off. No report, breadcrumb or non-fatal is sent |
| Toggle to `false` | `setCrashlyticsCollectionEnabled(false)` + `deleteUnsentReports()` |
| Toggle to `true` | `setCrashlyticsCollectionEnabled(true)`. Earlier deleted reports are not recovered |

Native default: `firebase_crashlytics_collection_enabled=false` in the Android manifest and
`FirebaseCrashlyticsCollectionEnabled=NO` in `Info.plist`. Nothing is collected before the app reads
the preference. Crashes during the gap before `bootstrap` reads it are therefore not reported. This is
an accepted trade-off that keeps an opted-out guest at zero sends.

## Tests that pin this contract

- The unit suite feeds errors containing `+201001234567`, `guest@example.com`, a JWT, a quoted name and
  a 2 KB message. The fake Crashlytics receives none of those values and nothing over 300 chars.
- Setting a key outside the allow-list results in no call. A non-UUID `booking_id` is dropped.
- `setEnabled(false)` followed by `record`/`recordDiagnostic` results in zero calls, and
  `deleteUnsentReports` is called once.
- Bootstrap with the preference `false` keeps collection off before the first `record`.
