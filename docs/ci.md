# CI/CD — Quality Gates and Distribution

This repository has three GitHub Actions workflows:

| Workflow | File | Trigger | Purpose |
|---|---|---|---|
| `ci` | [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) | pull requests into `develop` or `main` (and manual dispatch) | Blocks merges on formatting, analysis, stale generated code, failing tests, leaked secrets, or an app that does not launch on Android/iOS |
| `staging-build` | [`.github/workflows/staging-build.yml`](../.github/workflows/staging-build.yml) | push to `develop` (and manual dispatch) | Builds the obfuscated Staging APK and distributes it via Firebase App Distribution |
| `production-release` | [`.github/workflows/production-release.yml`](../.github/workflows/production-release.yml) | manual dispatch on `main` only | Builds the signed Production AAB and IPA and uploads them to the store testing tracks ([Production release](#production-release)) |

All workflows pin **Flutter 3.44.3 (stable)**. The secret-scan job pins **gitleaks 8.30.1** with the repository config [`.gitleaks.toml`](../.gitleaks.toml).

Actions are pinned to full commit SHAs, the gitleaks archive is checked against its
pinned SHA256 before execution, and every workflow explicitly uses `contents: read`.
Checkout credentials are not persisted. Re-verify upstream references and checksums
when updating these pins; do not replace them with mutable tags.

## ci.yml — pull-request gate

Branch flow: `feature/NNN-name` → PR into `develop` → release PR into `main`.

Six jobs (the device jobs start after `format & analyze`); every one of them must pass:

| Check name | What it runs |
|---|---|
| `format & analyze` | `flutter pub get`, `dart format --set-exit-if-changed .`, `flutter analyze` (very_good_analysis, zero warnings), `tool/check_hardcoded_styles.sh` (no hard-coded colors/font sizes outside the design system, no Material `Icons.*` in `lib/`) |
| `generated code up to date` | Re-runs all codegen (`build_runner`, `flutter gen-l10n`, `swagger_parser`) and fails if any tracked file changes — generated code must be committed, never edited by hand (Constitution VII) |
| `unit, widget & golden tests` | `flutter test` (unit + widget + goldens), Python CI security-helper tests, and `tool/check_privacy_disclosures.py` (the data inventory, Data safety answers and iOS privacy manifest declare the same data types). Uses `windows-2025`, matching the existing reference images, which preserve real Cairo text (`obscureText: false`). The Alchemist `ci` folder name does not make these text-rendering baselines cross-platform. Failed image comparisons are uploaded as artifacts. |
| `secret scan (gitleaks)` | gitleaks over the full git history with `.gitleaks.toml` |
| `android device (API 24)` / `android device (API 34)` | Emulator on the minimum (24) and a recent (34) Android: builds a debug APK, installs, launches, and fails if the app is not running 20 s later or crashed (`tool/ci/android_device_check.sh`) |
| `ios device (build + simulator)` | macOS 26 with Xcode 26.2: unsigned release build for devices, then install and launch on the newest available iPhone simulator (`tool/ci/ios_device_check.sh`) |

The device jobs build the Staging flavor (`tool/ci/build_args.sh`). Without the `STAGING_ENV_JSON` secret they use `env/example.json`, which runs in `BACKEND_MODE=mock`, so the launch check needs no backend. With the secret, they run `integration_test/device_suite_test.dart`, which registers every non-performance journey in one device process so Gradle/Xcode builds only one test application. `tool/tests/test_device_suite.py` fails if a new integration file is not added to that suite. The API 34 job then runs `results_scroll_perf_test.dart` in **profile mode** through its dedicated `flutter drive --no-dds` driver, with the public `env/example.json` values (the run measures mock data), and uploads `build/perf/results_scroll_timeline_summary.json` as `perf-trend-<sha>`. The numbers have **no threshold**: an emulator only compares one run with the next, and the §12.1 budgets are measured on the reference phone ([docs/perf/g6-results.md](perf/g6-results.md)). The other `*_perf_test.dart` lists are run by hand on that phone. The iOS job only runs the results target as a debug smoke check after its suite. Hosted macOS runners only ship recent iOS runtimes, so the minimum iOS (15) must still be checked on a real device before release; macOS minutes cost about 10× Linux minutes on private repositories.

The iOS job sets `DEVELOPER_DIR` to the installed Xcode 26.2 toolchain and prints
Xcode/Swift versions before building. Keep the explicit pin compatible with
[Firebase's supported toolchain](https://firebase.google.com/support/release-notes/ios)
and the [macOS runner image](https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md).
Both flavor Debug configurations retain Flutter's `ONLY_ACTIVE_ARCH = YES` at
project level so Runner, RunnerTests, and Swift package headers agree on the
selected simulator architecture when integration tests build. Release builds
retain their standard architecture settings.

Android device jobs and the Staging APK build run `tool/ci/free_runner_disk.sh`
before installing Flutter and building. It removes unrelated preinstalled .NET,
Haskell, PowerShell and CodeQL SDKs to leave room for Gradle/NDK/emulator files,
and refuses to run outside GitHub-hosted Linux runners. Disk usage is logged
before and after cleanup.

## staging-build.yml — merge to develop

1. Writes `env/staging.json` from the `STAGING_ENV_JSON` secret (never committed), then validates the five required keys (plus optional `BACKEND_MODE`, which must be `remote`) before building. `FLAVOR` must be `staging`, endpoints must use HTTPS, `LINK_DOMAIN` must be a bare hostname, and the client key must be publishable (or a legacy `anon` JWT). Backend credentials and extra keys are rejected. Firebase secrets must also be present; the Android App ID must match the Staging package in the committed `google-services.json`.
2. Builds: `flutter build apk --flavor staging -t lib/main_staging.dart --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/staging.json`.
3. Uploads `build/symbols` as the `staging-symbols-<sha>` artifact — keep it so obfuscated stack traces can be symbolicated.
4. Scans the built APK with `tool/scan_build_for_secrets.sh`, which calls the Python standard-library scanner. It reads ZIP entries without extracting paths, decodes JWT claims regardless of Base64 alignment/JSON spacing, checks ASCII/UTF-16 strings and chunk boundaries, and rejects backend Supabase keys, Kashier, Resend, and SMS credentials. No matched credential values are logged.
5. Distributes the APK with [Firebase App Distribution](https://firebase.google.com/docs/app-distribution) to the Staging testers group.

Staging has no iOS distribution. iOS goes to TestFlight from
[`production-release`](#production-release) only.

## Production release

`production-release.yml` builds the Production flavor and sends it to testing tracks:
the Play closed-testing track `pilot` and TestFlight
([contract](../specs/008-guest-pilot-readiness/contracts/release-pipeline.md)).
It never promotes a build to a public release, edits a store listing or fills the Data
safety form.

### Run it

**Actions → production-release → Run workflow**, branch `main`. Any other ref is
refused. One run at a time (concurrency group `production-release`, no cancel).

| Job | Gates, in order (a failure stops the job before the store upload) |
|---|---|
| `preflight` | ref is `main`; `BUILD_OFFSET` is a number |
| `android` | secrets present → `tool/validate_production_env.py` → obfuscated AAB and its obfuscation map (the Gradle plugin uploads the R8 mapping) → app ID check and Dart symbol upload → `tool/scan_build_for_secrets.sh` → `tool/audit_permissions.py` (merged manifest and assets) → symbols artifact → Play `pilot` |
| `ios` | secrets present → env validation → certificate and profile → obfuscated IPA and its obfuscation map → app ID check, dSYM and Dart symbol upload → IPA scan → `Info.plist` and asset audit → symbols artifact → TestFlight |

The version name comes from `pubspec.yaml`. Both jobs use the same build number,
`run number + BUILD_OFFSET`. Re-running a failed job keeps the number; after a store
already accepted it, start a new run instead. Each job writes its release build record
to the run summary; link that run from
[`release/store-checklist.md`](release/store-checklist.md). The symbols stay as the
artifacts `production-symbols-<version>-<build>-android` and `…-ios` for 90 days.

### Reading an obfuscated error type

Crashlytics shows readable files, lines and messages, but an app error type arrives
obfuscated (`HMa` instead of `UnexpectedApiError`). Each symbols artifact holds that
build's `map.json`, a flat list of `original, obfuscated` pairs. Download the artifact
for the report's version, build and platform, then:

```powershell
python -c "import json,sys; m=json.load(open(sys.argv[1],encoding='utf-8')); print(*[a for a,b in zip(m[::2],m[1::2]) if b==sys.argv[2]])" map.json HMa
```

The map reverses the obfuscation: keep it with the artifact and never ship or publish it.

### The `production` environment

Settings → Environments → **New environment** `production`:

- **Required reviewers** — on, with at least one person. Each platform job waits for
  approval before it can read a secret.
- **Deployment branches** — `main` only.

Environment secrets (not repository secrets). Where a name is also a repository secret
for Staging, the environment value replaces it in this workflow:

| Secret | Content |
|---|---|
| `PRODUCTION_ENV_JSON` | Full `env/production.json`: `FLAVOR=production`, `SUPABASE_URL`, `SUPABASE_ANON_KEY` (publishable or legacy `anon`), `NODE_API_BASE_URL`, `LINK_DOMAIN=on-air.website`, and the public `GOOGLE_SERVER_CLIENT_ID` and `GOOGLE_IOS_CLIENT_ID` (the iOS ID is required for the IPA). No other key is accepted; `BACKEND_MODE` is absent or `remote` |
| `ONAIR_UPLOAD_KEYSTORE_BASE64`, `ONAIR_UPLOAD_KEYSTORE_PASSWORD`, `ONAIR_UPLOAD_KEY_ALIAS`, `ONAIR_UPLOAD_KEY_PASSWORD` | Android upload key |
| `PLAY_SERVICE_ACCOUNT_JSON` | Service-account key allowed to release to testing tracks in Play Console |
| `FIREBASE_SERVICE_CREDENTIALS` | Service-account key of `onair-production-3team` for the symbol upload |
| `FIREBASE_APP_ID_PRODUCTION_ANDROID` | `1:1060101512327:android:…`, the `com.onair.guest` app in `android/app/src/production/google-services.json` |
| `FIREBASE_APP_ID_PRODUCTION_IOS` | `GOOGLE_APP_ID` in `ios/config/production/GoogleService-Info.plist` |
| `APPLE_DIST_CERT_P12_BASE64`, `APPLE_DIST_CERT_PASSWORD` | Apple Distribution certificate with its private key |
| `APPLE_PROVISIONING_PROFILE_BASE64` | App Store profile for `com.onair.guest`, **named exactly `OnAir App Store`**, with Push Notifications, Sign in with Apple, App Attest and Associated Domains |
| `APPLE_TEAM_ID` | Ten-character team ID |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | App Store Connect API key (role App Manager) |

Repository **variable** (Settings → Secrets and variables → Actions → Variables):

| Variable | Content |
|---|---|
| `BUILD_OFFSET` | A whole number above the highest build already uploaded to either store (`0` if none) |

`env/production.json`, signing files and API keys are written inside the runner only
and are never uploaded as artifacts or printed.

### Store steps done by hand

- Play Console accepts API uploads only after the app exists and its **first** bundle
  was uploaded by hand. Create the closed-testing track `pilot`.
- App Store Connect: after the first upload finishes processing, add the build to the
  external TestFlight group `pilot` (the first build needs Apple's beta review).

### Dry run (FR-011)

Before the first real release, set `FIREBASE_APP_ID_PRODUCTION_ANDROID` to a wrong
value and run the workflow. The `android` job must fail at **Upload Dart symbols to
Crashlytics**, with no Play upload. Do not approve the `ios` job for this run. Restore
the secret, and record the run URL in
[`release/store-checklist.md`](release/store-checklist.md).

## Required repository settings

### Branch protection on `develop` and `main`

Private repositories require a GitHub plan that supports branch protection. On
2026-10-27 this repository returned `403: Upgrade to GitHub Pro or make this repository
public to enable this feature.` CI can still run, but it cannot enforce blocked merges
until the account plan supports protection. Keep the repository private; upgrading
the plan is an owner/billing decision. Do not treat the existence of workflow files
or completed T106–T109 implementation tasks as proof that merge protection is active.

Settings → Branches → Add a branch protection rule for `develop` and another for `main`:

- **Require a pull request before merging** — on.
- **Require status checks to pass before merging** — require these checks (they appear
  under the `ci` workflow):
  - `format & analyze`
  - `generated code up to date`
  - `unit, widget & golden tests`
  - `secret scan (gitleaks)`
  - `android device (API 24)`
  - `android device (API 34)`
  - `ios device (build + simulator)`
- **Require branches to be up to date before merging** — on, so a PR is re-tested when
  the target branch moves.
- Recommended: **Do not allow bypassing the above settings**, **Do not allow force
  pushes**, **Do not allow deletions**.

### Required action secrets

Settings → Secrets and variables → Actions → Repository secrets:

| Secret | Purpose | How to obtain |
|---|---|---|
| `STAGING_ENV_JSON` | Full contents of `env/staging.json`: `FLAVOR`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `NODE_API_BASE_URL`, `LINK_DOMAIN` | Use the Staging Supabase URL and **publishable** key (legacy `anon` is accepted). `NODE_API_BASE_URL` must be exactly `https://api.on-air.website`; the validator rejects tunnels and stale endpoints. Never use `service_role` or `sb_secret_` (Constitution IV). |
| `FIREBASE_APP_ID_STAGING` | Android app ID of the Staging Firebase project | Firebase console → Project settings → General → Apps → Android (`1:…:android:…`) |
| `FIREBASE_SERVICE_CREDENTIALS` | Service-account key used to upload releases | Google Cloud console → IAM → Service accounts → the App Distribution service account → Keys → JSON; grant it the **Firebase App Distribution Admin** role |
| `FIREBASE_STAGING_TESTERS` | Tester group alias that receives the build | Firebase console → App Distribution → Testers & Groups → create a group and use its alias |
| `ONAIR_UPLOAD_KEYSTORE_BASE64` | Base64 of the stable Android upload keystore used for every distributed Staging APK | Generate/store once; never commit the keystore. The workflow now fails closed when it is absent. |
| `ONAIR_UPLOAD_KEYSTORE_PASSWORD` | Keystore password | Store only in GitHub Actions secrets. |
| `ONAIR_UPLOAD_KEY_ALIAS` | Alias inside the upload keystore | Must match the keystore entry used to derive `assetlinks.json` SHA-256. |
| `ONAIR_UPLOAD_KEY_PASSWORD` | Key-entry password | Store only in GitHub Actions secrets. |
| `RESEND_API_KEY_STAGING` | Server-only backup for the dedicated sending key; **not consumed by these Flutter workflows** | Already saved in GitHub Secrets and Supabase SMTP; never add it to `STAGING_ENV_JSON`, Dart defines, or an APK |

### Verified setup status (2026-11-11)

The service owner is now **onair3team@gmail.com**. The public service references are
recorded in [`config/service-targets.json`](../config/service-targets.json); see
[`service-connections.md`](service-connections.md) for the account migration and
remaining backend prerequisites.

- GitHub Actions is enabled. Default workflow token permissions were set to read;
  workflows cannot approve pull-request reviews.
- `FIREBASE_APP_ID_STAGING` is configured for
  `1:33057694373:android:a05e2847732b4eb5df634c` in `onair-staging-5579e`.
- `FIREBASE_STAGING_TESTERS` is configured as `onair-staging`; the group
  **OnAir Staging** was created successfully. A human must choose/add tester emails.
- `FIREBASE_SERVICE_CREDENTIALS` is configured using the dedicated account
  `github-staging-distribution@onair-staging-5579e.iam.gserviceaccount.com`, with
  `roles/firebaseappdistro.admin`. Its private key was transferred directly to
  GitHub's encrypted secret without writing it to disk or printing it.
- `STAGING_ENV_JSON` must be configured from the ignored local `env/staging.json` with
  Supabase project `popadthwlumlkizmauak`, its publishable client key, and the existing
  production Worker command API at `https://api.on-air.website`. The legacy key name
  `NODE_API_BASE_URL` is retained for application compatibility.
- The local Staging environment and stable upload key are ready, but their GitHub
  Actions secret values still need to be copied from the local private files into
  repository secrets before the distribution workflow can run.
- Supabase custom SMTP uses Resend (`smtp.resend.com:465`) with
  `no-reply@on-air.website`. The sending-only, domain-restricted key is stored in
  Supabase SMTP and `RESEND_API_KEY_STAGING`; no provider key is in application code.

Generate the Staging upload key once on a trusted Windows workstation with
`powershell -File tool/create_staging_keystore.ps1`. The command refuses to
replace an existing key, stores the keystore and GitHub secret values under the
current user's local application-data directory with a private ACL, and writes
the ignored `android/key.properties` for local release verification. Back up the
keystore and its four secret values in the team's approved secret store before
deleting the local copy. Debug builds remain signed by Android's debug key;
every release build fails closed unless the stable upload key is available.
  Signup/recovery templates display OTP tokens; email OTP is six digits with a
  ten-minute expiry (approved by the owner).
- Branch protection is blocked by the current GitHub plan, not by admin permissions.
- Source CI and build configuration do not prove backend readiness or successful
  delivery. The new Supabase database has no application migrations, and the
  command API is undeployed. Live profile completion/device registration require
  the shared Backend implementation first. No schema changes were made here.

### Owner steps for pending setup

1. Open GitHub account **Settings → Billing and licensing** (or **Billing & plans**)
   and select a plan supporting protected private repositories. Review the price
   and confirm payment yourself. Then open this repository's **Settings → Branches**
   and configure `develop` and `main` with the seven required checks listed above, requiring a PR,
   an up-to-date branch, and no force pushes/deletions. The check names appear after
   the first PR run. Until then, merge only after manually confirming all checks.
2. The replacement Supabase project and environment secret are already configured;
   no need to retrieve their keys again. Agree on the shared Backend repository,
   then implement the schema/RLS/seed through migration files, test locally with
   Docker, and review a PR before Staging deployment. Deploy `guest-api` from that
   repository with the contract in `contracts/node-api.openapi.yaml`. A configured
   URL alone does not deploy an API. Production needs a separate Supabase project.
3. If the Staging public environment changes later, update the ignored local
   `env/staging.json`, validate with
   `python3 tool/validate_staging_env.py env/staging.json` (`python` on Windows),
   then replace `STAGING_ENV_JSON` in **Repository Settings → Secrets and variables
   → Actions** with that exact JSON. Keep server/provider keys out of it.
4. Open Firebase project **onair-staging-5579e → App Distribution → Testers & Groups**.
   Open group **OnAir Staging** (`onair-staging`), add the intended tester emails, and
   save. Check the selected Google account: the project was created using
   `onair3team@gmail.com`; another account may show “project does not exist”.
   Testers must accept the email invitation to access distributed builds.
5. Open a PR into `develop` and wait for all seven `ci` checks. After review and merge to
   `develop`, `staging-build` runs automatically. Alternatively, after the workflow exists on
   the default branch (`main`), use **Actions → staging-build → Run workflow**, selecting the intended ref.
   Verify `staging-symbols-<sha>`, the release under Firebase App Distribution, and
   installation by a tester. Retain symbols for each distributed build.

Official references: [GitHub protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches),
[Firebase service-account authentication](https://firebase.google.com/docs/app-distribution/authenticate-service-account?platform=android),
[Firebase CLI distribution](https://firebase.google.com/docs/app-distribution/android/distribute-cli),
and [Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys).

### Golden-image baseline environment

Generate and review baseline changes on Windows using the pinned Flutter version:
`flutter test --update-goldens --tags golden`, then run `flutter test` without the
update flag. Commit reviewed PNG changes with the UI change. Keep `obscureText: false`
to retain readable Arabic/Cairo typography checks; do not hide text or add pixel
tolerances just to make a cross-platform renderer pass. Other quality jobs still run
on Ubuntu. The workflow never updates baselines automatically.

## Local parity

Run the same checks a PR runs:

```sh
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
bash tool/check_hardcoded_styles.sh
dart run swagger_parser
dart format lib/core/api/generated
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart format lib/core/api/generated lib/l10n/generated
git status --porcelain   # must be empty
flutter test
python3 -m unittest discover -s tool/tests -v
python3 tool/check_privacy_disclosures.py
```

## Secret scan policy (.gitleaks.toml)

- Extends the gitleaks defaults with rules for the key classes forbidden by
  Constitution IV: Supabase `service_role` JWTs (all three Base64 alignments, plus the
  plaintext word), Kashier keys, Resend keys (`re_…`), and SMS provider keys
  (Twilio / MessageBird / generic), and backend-only `sb_secret_` keys. The artifact
  scanner also decodes JWT claims directly, including JSON escape sequences.
- Allowlists are narrow and documented in the config: contract and governance docs that
  only *mention* the word `service_role`, the key-checker code and its test, the build
  shared checker itself (literal-word rule only), and FlutterFire public config files (`google-services.json`,
  `GoogleService-Info.plist`, `firebase_options_*.dart`) — Firebase API keys are public
  client configuration restricted per service in the Firebase console.
- Two exact historical commits of the former Bash scanner are allowed only for its
  encoded search-pattern text. Current files and future commits remain scanned.
- **If a scan fails:** treat it as a leak until proven otherwise. Rotate the exposed key
  first (Supabase dashboard → rotate JWT secret / provider dashboard), then remove it
  from the source. Because gitleaks scans full history, a key that was ever committed is
  considered exposed even if a later commit removed it.
- Placeholder and example values (`env/example.json`, docs, test fixtures) are ignored
  by a global allowlist; if a new false positive appears, narrow it with a path or
  pattern allowlist in `.gitleaks.toml` — never disable a rule.

## Notes

- Release signing (`android/app/build.gradle.kts`) uses the upload key from the
  git-ignored `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`,
  `keyPassword`) or the CI variables `ONAIR_UPLOAD_KEYSTORE`,
  `ONAIR_UPLOAD_KEYSTORE_PASSWORD`, `ONAIR_UPLOAD_KEY_ALIAS`, `ONAIR_UPLOAD_KEY_PASSWORD`.
  Without it, only Staging falls back to the debug key (internal Firebase distribution);
  a Production `assemble`/`bundle` release fails the build instead of shipping a debug
  signature. Production keys live only in CI secrets (constitution: signed production
  builds are built from CI only).
- `env/staging.json` and `env/production.json` are git-ignored; only `env/example.json`
  is committed.
