# Contract: App Links / Universal Links on `on-air.website`

This contract implements FR-008a and research R7. The domain was fixed in clarification Q3.

## Linkable paths (the app claims these only)

| Prefix / path | Route(s) | Notes |
|---|---|---|
| `/property/` | `/property/:id` | public |
| `/bookings/` | `/bookings/:id`, `…/remaining-payment`, `…/cash-confirm`, `…/receipt/:rid`, `…/damage-claim/:cid`, `…/review` | account required. A foreign ID shows `not-available` |
| `/damage-claims/` | `/damage-claims/:id` | resolver, account required |
| `/support/` | `/support/:caseId` | account required |
| `/search/results` | `/search/results?…` | only the canonical criteria keys are kept |
| `/payment/return` | `/payment/return?booking=<uuid>` | `status` and provider fields are dropped. Navigation hint only |

The in-app gate stays `AppRoutes.isLinkablePath` + `LinkParser`: wrong host, user-info, a non-linkable
path or a non-UUID ID resolves to `/not-available`, and nothing is fetched.

## Android (`AndroidManifest.xml`, intent filter with `autoVerify="true"`)

One `<data android:scheme="https" android:host="${linkDomain}" …/>` per row: `pathPrefix` for the
prefixes, `path` for `/search/results` and `/payment/return`. There is no whole-host claim.

## `https://on-air.website/.well-known/assetlinks.json` (published by web/backend — P5)

```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.onair.guest",
    "sha256_cert_fingerprints": ["<Play app-signing key SHA-256>", "<upload key SHA-256>"]
  }
}]
```

Staging (`com.onair.guest.staging`) is listed only if staging links must verify on the same domain.
Otherwise it is left out, so production links never open the staging app.

## `https://on-air.website/.well-known/apple-app-site-association` (P5)

```json
{
  "applinks": {
    "details": [{
      "appIDs": ["<TEAMID>.com.onair.guest"],
      "components": [
        { "/": "/property/*" },
        { "/": "/bookings/*" },
        { "/": "/damage-claims/*" },
        { "/": "/support/*" },
        { "/": "/search/results" },
        { "/": "/payment/return" }
      ]
    }]
  }
}
```

Served as `application/json`, with no redirect and no `.json` extension.

## Verification (quickstart §5)

- `adb shell pm get-app-links com.onair.guest` shows `on-air.website: verified`.
- On iOS, tapping a `/payment/return?booking=<uuid>` link in Notes opens the app on the verification
  screen.
- `https://on-air.website/` (the site root) and `/about` open the browser, not the app.
