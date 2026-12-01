# Store Screenshots

How the Arabic store screenshots are taken (specs/008 FR-027, research R14).

**Status (2026-12-01): no store screenshot exists yet. Deferred**: the owner agrees every detail, the
photo source included, when the app is about to be uploaded to the stores.

- The mock fixtures point every photo at `cdn.mock.onair.test`, which does not resolve. A mock build
  installed on the Infinix Note 50s showed the broken-image placeholder on every photo of the Home
  screen. Such pictures cannot go to a store, so the set was not captured.
- The iPhone set needs a Mac with an iPhone simulator. None is available on the development PC.

## Before capturing: where the photos come from (owner)

| Option | What it takes |
|---|---|
| A. Licensed sample photos in the mock | The owner provides apartment photos OnAir may publish. A small change lets the Staging mock load them, and none of them reaches the Production build |
| B. Staging with approved listings | Real photos of published sample apartments on Staging. Departs from research R14, and the booking and support screens need a seeded test guest |

Placeholders are not an option: stores review screenshots, and they must look like the product.

## Procedure

Rules: Arabic, light theme, only mock or seeded test data, no real person's name, phone or email, and
only features whose server part runs ([store-listing.md](store-listing.md)).

1. Delete the variant folders `flutter`, `merged_jni_libs`, `merged_native_libs` and
   `stripped_native_libs` (`…/stagingRelease` under `build/app/intermediates/`), then build:

   ```powershell
   flutter build apk --flavor staging -t lib/main_staging.dart --release --target-platform android-arm64 --dart-define-from-file=env/staging-mock.json
   ```

2. Install over the existing app. It keeps the app's data because both builds use the upload key.
   Reinstall the build you replaced when you finish.

   ```powershell
   adb install -r build/app/outputs/flutter-apk/app-staging-release.apk
   ```

3. In the app: Account → appearance → light, language → العربية. Note the old values and restore them.
4. On the phone, close the floating side panel so its handle is not in the pictures. Changing a phone
   setting needs the owner's go-ahead.
5. Open each screen below and capture it (run from Git Bash; PowerShell 5.1 corrupts the binary output):

   ```sh
   adb exec-out screencap -p > 01-home.png
   ```

6. Crop the status and navigation bars. The phone is 1080×2436 and Play refuses a long side more than
   twice the short side, so the final picture must be at most 1080×2160. If the crop leaves it taller,
   pad the sides with the screen's background colour instead of cutting content.
7. Look at every picture at full size before saving it to `docs/release/screenshots/play/`.

## Screens

| # | File | Screen | How to reach it in the mock | Play phone | iPhone 6.9" |
|---|---|---|---|---|---|
| 1 | `01-home.png` | Home | Launch the app | Not captured | Not captured |
| 2 | `02-results.png` | Search results | Home → search, pick a destination, dates and guests | Not captured | Not captured |
| 3 | `03-details.png` | Property details | Tap a result | Not captured | Not captured |
| 4 | `04-summary.png` | Booking summary | Sign in (mock), pick dates, continue to the summary | Not captured | Not captured |
| 5 | `05-bookings.png` | My Bookings | Bookings tab | Not captured | Not captured |
| 6 | `06-booking.png` | Booking details | Open a confirmed booking | Not captured | Not captured |
| 7 | `07-support.png` | Support | Account → support | Not captured | Not captured |

Screens 6 and 7 must not show cancellation, cash payment or damage claim actions until those server
parts ship.

## iPhone

On a Mac, with the same photo source:

```sh
flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging-mock.json -d "iPhone 17 Pro Max"
```

```sh
xcrun simctl io booted screenshot 01-home.png
```

Use an iPhone 6.9" or 6.7" simulator (1320×2868 or 1290×2796). A simulator runs debug builds only, so
turn the debug banner off in the DevTools Flutter Inspector first. Save to
`docs/release/screenshots/ios/`.
