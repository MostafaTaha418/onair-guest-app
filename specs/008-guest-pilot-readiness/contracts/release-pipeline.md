# Contract: `production-release.yml`

This contract implements FR-006, FR-010, FR-011, FR-015, FR-016, FR-032, FR-033 and FR-033a, and
research R5, R6, R9 and R10.

## Trigger

`workflow_dispatch` on `main` only. The job refuses to run from any other ref. Concurrency group
`production-release`, no cancel.

## Secrets (repository → environment `production`, required reviewers on)

| Secret | Use |
|---|---|
| `PRODUCTION_ENV_JSON` | `env/production.json` (`FLAVOR=production`, production Supabase URL + publishable key, `NODE_API_BASE_URL`, `LINK_DOMAIN=on-air.website`, public Google client IDs) |
| `ONAIR_UPLOAD_KEYSTORE_BASE64`, `…_PASSWORD`, `…_KEY_ALIAS`, `…_KEY_PASSWORD` | Android upload key (the same names `staging-build.yml` uses) |
| `PLAY_SERVICE_ACCOUNT_JSON` | Google Play upload to the closed-testing track |
| `FIREBASE_SERVICE_CREDENTIALS`, `FIREBASE_APP_ID_PRODUCTION_ANDROID`, `FIREBASE_APP_ID_PRODUCTION_IOS` | Crashlytics symbol upload |
| `APPLE_DIST_CERT_P12_BASE64`, `APPLE_DIST_CERT_PASSWORD`, `APPLE_PROVISIONING_PROFILE_BASE64` | iOS signing |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | App Store Connect API (TestFlight upload) |
| `APPLE_TEAM_ID` | Team ID written into the export options and the Release signing settings |

None of these may appear in logs. `env/production.json` is written into the runner only and is never
uploaded as an artifact.

## Steps and gates (in order; any failure stops the job before distribution)

| # | Android job (`ubuntu-latest`) | iOS job (`macos-26`, Xcode 26.2 as in `ci.yml`) | Gate |
|---|---|---|---|
| 1 | Write + validate `env/production.json` | same | `FLAVOR=production`, HTTPS, publishable key, no `BACKEND_MODE` other than remote, `LINK_DOMAIN=on-air.website` |
| 2 | `flutter build appbundle --flavor production -t lib/main_production.dart --obfuscate --split-debug-info=build/symbols --build-number=$BUILD --dart-define-from-file=env/production.json` | `flutter build ipa --flavor production … --export-options-plist=ios/ExportOptions-production.plist` | build succeeds |
| 3 | `firebase crashlytics:symbols:upload --app=$ANDROID_APP build/symbols` + Gradle mapping upload | Crashlytics `upload-symbols` (dSYMs) + `firebase crashlytics:symbols:upload --app=$IOS_APP build/symbols` | **FR-011: upload fails → job fails** |
| 4 | `tool/scan_build_for_secrets.sh build/app/outputs/bundle/productionRelease/app-production-release.aab` | same on the `.ipa` | zero findings |
| 5 | `python3 tool/audit_permissions.py --android <merged manifest>` | `--ios <built Info.plist>` | allow-list only, no location, no mock fixtures in assets |
| 6 | Upload `build/symbols`, the obfuscation map `build/obfuscation/map.json` and the R8 mapping as artifact `production-symbols-<version>-<build>-android` (90 days) | `…-ios`, with the map and the dSYMs | step 2 fails when no map was written (`--extra-gen-snapshot-options=--save-obfuscation-map=…`); the map is never sent to Crashlytics |
| 7 | Upload AAB → Play **closed testing** (`pilot` track), status `completed` | Upload IPA → **TestFlight**, then add it to the external group `pilot` (manual approval in ASC for the first build) | — |

`$BUILD` = `github.run_number + BUILD_OFFSET` (repository variable, set above the highest build already
uploaded). The version name comes from `pubspec.yaml`. Both jobs use the same `$BUILD`.

## Run summary (the ReleaseBuildRecord)

The job writes a Markdown summary with: version, build, platform, symbols uploaded (yes), scan (pass),
permission audit (pass), track, and run URL. `docs/release/store-checklist.md` links to it.

## Not in this workflow

Promotion from testing tracks to production release (out of G6 scope), store listing edits (manual,
from `docs/release/store-listing.md`), and the Data safety form (manual, from
`docs/release/data-safety.md`).
