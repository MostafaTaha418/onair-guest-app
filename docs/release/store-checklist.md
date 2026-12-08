# Store Checklist

Everything a testing-track review needs (specs/008 FR-027–FR-033a). Status on 2026-12-01. `Done` needs
evidence; `Open` is work left in this repository or by the team; `Deferred` is open work the owner has
scheduled for later; `Blocked` names what it waits on from
[pilot-external-deltas.md](../../specs/008-guest-pilot-readiness/contracts/pilot-external-deltas.md).

## Checklist

| # | Item | Owner | Status | Evidence or what is missing |
|---|---|---|---|---|
| 1 | Android launcher icon: adaptive, round, themed, legacy | app | Done | `res/mipmap-anydpi-v26`, `drawable/ic_launcher_*.xml`, `mipmap-mdpi`–`xxxhdpi` (48–192 px); the production flavor uses the main resources. Checked 2026-12-01 |
| 2 | Google Play store icon, 512×512 32-bit PNG | app | Done | `assets/brand/store/play_store_icon_512.png`. Was 24-bit; converted with identical pixels on 2026-12-01 and the generator now keeps the alpha channel |
| 3 | iOS app icon, 1024×1024, no alpha | app | Done | `AppIcon.appiconset` (default, dark, tinted), 24-bit PNG; `assets/brand/store/app_store_icon_1024.png`. Checked 2026-12-01 |
| 4 | Play feature graphic, 1024×500 | design | Deferred | Not in the specs. Play asks for it in the store listing; none exists. With the screenshots, at upload time |
| 5 | Screenshots, phone (Android) | app + owner | Deferred | To be agreed at upload time (owner, 2026-12-01); [screenshots.md](screenshots.md) |
| 6 | Screenshots, iPhone 6.9" | app | Deferred | After the owner sets up the MacBook ([screenshots.md](screenshots.md#iphone)) |
| 7 | Listing copy, Arabic and English | app, owner approves | Deferred | Draft in [store-listing.md](store-listing.md), not approved in full; revised at upload time |
| 8 | Contact email in both listings | owner | Deferred | Not created yet; the owner gives it later ([where it goes](store-listing.md#category-contact-and-privacy-policy)) |
| 9 | Privacy policy published and set in `app_config` | owner / legal | Blocked (P8) | `privacy_url_ar` and `privacy_url_en` are empty on Staging (2026-12-01) |
| 10 | In-app privacy link opens the listing's URL | app | Blocked (P8) | App side done, see [below](#privacy-policy-url) |
| 11 | Account deletion works | backend | Blocked (006 U5) | S4 in `docs/security/g6-review.md`: the server functions are missing |
| 12 | Account deletion web link for Play | owner / web | Open | Not covered by P1–P8 ([data-safety.md](data-safety.md#open-items) D1) |
| 13 | Data inventory | app | Done | [data-inventory.md](data-inventory.md), from the code and the [signed-in network capture](data-inventory.md#network-capture-2026-12-01) of 2026-12-01 |
| 14 | Data safety answers match the inventory | app | Done | `tool/check_privacy_disclosures.py`, also in `ci.yml`. Owner decided I2, I3 and D3 on 2026-12-01 |
| 15 | Data safety entered in Play Console | store accounts | Blocked (P7) | |
| 16 | App Privacy entered in App Store Connect | store accounts | Blocked (P7) | Enter the types and linked flags of `PrivacyInfo.xcprivacy` |
| 17 | Privacy manifest in the build | app | Open | `ios/Runner/PrivacyInfo.xcprivacy` is a Runner resource (tool test). Not yet seen inside a built `.app` or IPA |
| 18 | Reviewer account and review notes | backend, store accounts | Blocked (P3, P7) | [reviewer-account.md](reviewer-account.md) |
| 19 | Permission audit passes on the release build (T021) | app | Blocked (P7) | Passed locally on the production bundle and `Info.plist` 2026-11-29 and 2026-12-01; the release workflow has not run |
| 20 | Secret scan passes on the release build (T020) | app | Blocked (P7) | Passed locally on the production bundle 2026-11-29 and 2026-12-01; the release workflow has not run |
| 21 | Links verify on `on-air.website` | web, app | Blocked (P5) | [Link verification](#link-verification) |
| 22 | Play closed-testing track `pilot` | store accounts | Blocked (P7) | |
| 23 | TestFlight external group `pilot` | store accounts | Blocked (P7) | |
| 24 | Production release run summary linked | app | Blocked (T039, P1, P7) | [Release build records](#release-build-records) |
| 25 | Production points only at production services, no mock or test switch (FR-033a) | app | Blocked (P1, P2) | App guards: `env_config_production_guard_test.dart`, `tool/validate_production_env.py` |

## Privacy policy URL

The app reads `app_config.privacy_url_ar` / `privacy_url_en` and opens the one for the current language
in the system browser tab, for visitors and signed-in guests
(`test/features/account/presentation/account_screen_test.dart`, four `… opens that privacy policy`
cases, 2026-12-01; re-run 2026-12-08 with `app_config_test.dart`: 15 of 15 pass). With an empty value the row does nothing, so it must be set before any submission.

Check on the Production testing-track build once P8 lands:

| # | Step | Expected | Result |
|---|---|---|---|
| 1 | Arabic → Account → privacy policy | The Arabic policy | Not run |
| 2 | English → Account → privacy policy | The English policy | Not run |
| 3 | Compare both addresses with the Play and App Store listings | Identical | Not run |
| 4 | Read the policy against [data-safety.md](data-safety.md#statements-that-must-also-be-true-in-the-listing-and-the-privacy-policy) | Every statement is in it | Not run |

## Link verification

Waits on **P5** (the two `.well-known` files) and the first Production testing-track build (FR-008a).
On 2026-12-01 neither exists. Run it on the Infinix Note 50s and an iPhone, with a real booking id of the
signed-in account:

```powershell
adb shell pm get-app-links com.onair.guest
```

| # | Step | Expected | Android | iOS |
|---|---|---|---|---|
| 1 | The command above (Android) | `on-air.website: verified` | Not run | — |
| 2 | Tap `https://on-air.website/payment/return?booking=<uuid>` in a note | The app opens on the verification screen | Not run | Not run |
| 3 | Tap `https://on-air.website/` in a note | The browser opens | Not run | Not run |

Record the results here and in `docs/security/g6-review.md` §11.4-2.

## Release build records

No Production release has run yet. Each job of `production-release.yml` writes its
record to the run summary; link the run here ([how to run it](../ci.md#production-release)).

### Symbol-step dry run (FR-011, T039)

Pending. On 2026-11-30 it could not run: the workflow is not on `main` yet, and the
repository has no `production` environment, no Production secrets and no
`BUILD_OFFSET` variable.

| Date | Run URL | Failed at the symbol step | Reached a store |
|---|---|---|---|
