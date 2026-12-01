# G6 Performance Results

Specs/008 US4 (T048–T055), measured **2026-12-01** against Guest Plan §12.1.

| | |
|---|---|
| Device | Infinix Note 50s (`X6870`), Android 16, physical, USB; screen in its 60 Hz mode when checked (it also supports 120 and 144 Hz) |
| App | 1.0.0+1, branch `feature/008-guest-pilot-readiness`, the phase 6 working tree on top of `4ea08b1` |
| Build | Staging flavor, **profile** mode, arm64, built on the owner's Windows machine (Flutter 3.44.3), signed with the staging upload key |
| Phone settings | Left as the owner uses them (animations on, font scale 0.85, a translation app's accessibility service on) |

## Summary

| Metric | Target | Measured | Baseline | Status |
|---|---|---|---|---|
| Cold start to Home, later starts (real backend, signed in) | < 2.5 s | **1.10 s** median of 5 | first measurement | met |
| Cold start to Home, first launch after install | recorded, no target | 3.53 s (1 run) | first measurement | noted |
| Scrolling, five lists: average frame build | < 16 ms | **1.4–2.4 ms** | first measurement | met |
| Scrolling, five lists: p99 frame build | < 32 ms | **5.4–9.4 ms** | first measurement | met |
| First details photo | no blank frame | none seen | first measurement | met after a fix |
| Download size per ABI | < ~30 MB | **11.1–11.7 MiB** | first measurement; APK file +5.1 MiB since G1 ([Release size](#release-size)) | met |

## Cold start

Two measures, five starts each, `am force-stop` before every start:

- **Start to Home** (the §12.1 figure): from the system's `ActivityTaskManager: START` log line to
  the first Home frame the app builds, both on the device clock. The app logged that frame through a
  temporary line that is **not committed**. The first Home frame is the skeleton or cached content.
- **Engine to first frame** (`flutter run --profile --trace-startup`,
  `timeToFirstFrameRasterizedMicros`): starts at the Flutter engine, so it leaves out process start,
  and its first frame is the splash mark, not Home.

| Build | Run 1 | 2 | 3 | 4 | 5 | Median |
|---|---|---|---|---|---|---|
| Real backend, start to Home (ms) | 1638 | 1095 | 1159 | 987 | 1040 | **1095** |
| Real backend, system `am start` TotalTime (ms) | 1063 | 703 | 677 | 660 | 672 | 677 |
| Real backend, engine to first frame (ms) | 542 | 484 | 467 | 467 | 464 | 467 |
| Mock backend, start to first Home frame built (ms) | 440 | 490 | 445 | 520 | 521 | 490 |
| Mock backend, system `am start` TotalTime (ms) | 646 | 657 | 622 | 616 | 627 | 627 |
| Mock backend, engine to first frame (ms) | 395 | 399 | 401 | 397 | 421 | 399 |

- **First launch after install** (`adb install -r` of the new build over the existing app data, so
  the guest stayed signed in): real backend **3525 ms** to Home, mock 792 ms. The spec records it
  separately and applies the target to later starts. A first launch on a phone with no app data was
  not measured: it would have meant wiping the test guest's session.
- With the mock backend the app builds Home before the system reports the window drawn, so the
  guest sees it at about the `am start` figure.
- The engine-to-first-frame series ran six times; the first run, right after the tool reinstalled the
  build, is left out (real backend 580 ms).
- No miss, so nothing in the bootstrap was deferred.

## List scrolling

`integration_test/*_scroll_perf_test.dart`, mock data, ten flings down and ten back up per run, two
runs per list. Every frame is timed (`watchPerformance`) with the semantics tree off.

| List (items) | Run | Frames | Build avg / p99 / worst (ms) | Raster avg / p99 / worst (ms) | Frames over 16 ms, build / raster |
|---|---|---|---|---|---|
| Results (124) | 1 | 1989 | 1.59 / 9.41 / 16.74 | 5.71 / 14.90 / 24.57 | 1 / 14 |
| | 2 | 1968 | 1.66 / 9.01 / 18.42 | 5.26 / 12.68 / 18.53 | 1 / 2 |
| My bookings (60) | 1 | 1366 | 1.75 / 7.16 / 28.93 | 6.60 / 13.57 / 17.46 | 6 / 6 |
| | 2 | 1374 | 1.62 / 6.56 / 25.73 | 6.95 / 12.98 / 16.85 | 5 / 2 |
| Notifications (200) | 1 | 2009 | 2.36 / 6.94 / 17.92 | 6.10 / 9.98 / 12.26 | 1 / 0 |
| | 2 | 2006 | 2.43 / 6.92 / 17.86 | 6.21 / 10.45 / 14.22 | 3 / 0 |
| Reviews (150) | 1 | 1476 | 1.54 / 5.43 / 12.22 | 6.20 / 8.93 / 13.25 | 0 / 0 |
| | 2 | 1475 | 1.53 / 5.74 / 11.96 | 6.10 / 8.77 / 14.99 | 0 / 0 |
| Favorites (40) | 1 | 1699 | 1.44 / 8.82 / 15.35 | 4.86 / 10.96 / 19.65 | 0 / 2 |
| | 2 | 1697 | 1.44 / 8.76 / 14.12 | 4.95 / 11.19 / 19.40 | 0 / 4 |

My bookings was measured after the booking-card fix below. Every other measurement on this page was
taken just before it; the fix changes only that card.

Limits of these numbers:

- Mock photo addresses never resolve, so cards draw their placeholder and **photo decoding while
  scrolling is not in these figures**.
- Mock data answers at once: waiting for the network is not measured.

Run one list:

```powershell
flutter drive --profile --keep-app-running --driver=test_driver/perf_driver.dart --target=integration_test/results_scroll_perf_test.dart --flavor staging --dart-define-from-file=env/example.json
```

Keeping the phone's app data takes two things. Without `--keep-app-running`, `flutter drive`
uninstalls the app. A profile build is signed with the debug key, so over a build signed with the
upload key the tool uninstalls first: re-sign the APK with that key (`apksigner`) and pass it with
`--use-application-binary`, as these runs did. A local build can also package the previous build's
`libapp.so`; delete the variant's folders under `build/app/intermediates/` (`flutter`,
`merged_jni_libs`, `merged_native_libs`, `stripped_native_libs`) between targets.

The summary lands in `build/perf/<list>_scroll_timeline_summary.json`. The CI emulator job runs the
results list the same way and uploads it as `perf-trend-<sha>` ([ci.md](../ci.md)); emulator numbers
have no threshold.

## First details photo

**Met after a fix.** The card decoded its photo at the card's width and the details header at the
screen's width, so they were two cache entries and the header (and the Hero flight, which
re-measures every frame) started on the placeholder. A photo with a Hero tag now decodes at the
screen's width everywhere (`OnAirNetworkImage`).

- Guard: `test/features/property/presentation/details_first_photo_test.dart` (failed before the fix
  with two decode widths, 656 and 720).
- Device, real backend and real photos: screen recordings of opening an apartment from Home, one on
  the first open and one on a reopen, show the photo in every sampled still of the details screen
  (stills 25–33 ms apart). The stills did not separate out the flight frames; those rest on the test.

## Release size

**Met.** Download size of the Production bundle per ABI
(`bundletool get-size total --dimensions=ABI`, bundletool 1.18.3; the bundle built as the pipeline
builds it, with `--obfuscate --split-debug-info`, no mock fixtures inside). It was built locally with
the Staging env values, for size only, and the Crashlytics mapping upload was switched off for the
run.

| ABI | Download size (min–max, bytes) | MiB | Target |
|---|---|---|---|
| arm64-v8a | 12,040,884 – 12,069,381 | 11.5 | < ~30 ✓ |
| armeabi-v7a | 11,628,751 – 11,657,246 | 11.1 | < ~30 ✓ |
| x86_64 | 12,212,166 – 12,240,675 | 11.7 | < ~30 ✓ |

Growth since G1, with G1's own command ([g1-size.md](g1-size.md): split release APKs, Staging,
`env/example.json`; MiB as in that file):

| ABI | G1 APK | G6 APK | Growth |
|---|---|---|---|
| arm64-v8a | 19.67 | 24.75 (25,949,283 B) | +5.08 |
| armeabi-v7a | 17.31 | 22.72 (23,820,531 B) | +5.41 |
| x86_64 | 21.06 | 26.20 (27,472,171 B) | +5.14 |

An APK file is larger than its download. The growth covers everything from G2 to G6; it was not
split by dependency.

`flutter build appbundle --analyze-size`, one architecture per run (the bundle's compressed total
includes about 12 MB of symbols and mapping that Play keeps and a phone never downloads):

| | arm64 | arm |
|---|---|---|
| Bundle, compressed total | 25 MB | 24 MB |
| `lib` (engine and app code) | 9 MB | 9 MB |
| `assets` | 2 MB | 2 MB |
| `dex` | 1 MB | 1 MB |
| Largest Dart packages | `flutter` 3 MB, `on_air` 2 MB | `flutter` 3 MB, `on_air` 2 MB |

The AAB file itself is 62,296,080 bytes with all three ABIs.

## Defects found while measuring

| Defect | Effect for a guest | Fix | Guard |
|---|---|---|---|
| First details photo decoded twice (above) | Blank box while the details open | One decode width for Hero photos | `details_first_photo_test.dart` |
| A booking card leaving the screen counted as the owner's deadline passing | With an «awaiting owner» booking, scrolling My Bookings asked the server again and threw the list back to its first page | The card drops its subscription before closing its countdown | `booking_card_test.dart`, «leaving or replacing the card is not a passed deadline» |
| The performance driver saved the raw timeline as the "summary", and the timeline kept only the last ~2.4 s of a run | None; the G1 run could not give the numbers it was for | Frame timings of the whole run (`watchPerformance`) | the five perf runs |

The bookings defect is what the first bookings run caught: the list would not scroll past the first
page.

## Cancellation and subscription audit

FR-024, T054. Supabase RPCs cannot be cancelled, so for a request "stopped" means the late answer is
ignored. File uploads are the one cancellable request.

| Cubit | Holds | On `close()` | Test | Found |
|---|---|---|---|---|
| `ConnectivityCubit` | connectivity stream | cancelled | `cubit_close_test` | |
| `AuthCubit` | auth and profile-gate streams | cancelled | `cubit_close_test` | |
| `AppSettingsCubit` | requests | answer ignored | `cubit_close_test` | **fixed**: emitted after close |
| `DeleteAccountCubit`, `SecurityCubit`, `ChangePasswordCubit` | requests | answer ignored | `cubit_close_test` | |
| `PreferencesCubit` | requests | screen updates stop; a queued save is still sent | `cubit_close_test` | **fixed**: emitted after close |
| `PhoneVerificationCubit` | delivery poll timer | cancelled | `cubit_close_test` | |
| `BookingFlowCubit` | quote expiry timer, requests | cancelled / ignored | `cubit_close_test` | |
| `PaymentAttemptCubit` | requests (app-wide) | answer ignored | `cubit_close_test` | closed one unguarded path |
| `PaymentVerificationCubit` | poll timer, signal stream | cancelled | `cubit_close_test`, «close cancels the pending timer» | |
| `VerifyIdentityCubit` | requests | answer ignored | `cubit_close_test` | |
| `BookingsCubit`, `UnfinishedPaymentCubit` | requests | answer ignored | `cubit_close_test` | |
| `BookingDetailsCubit` | deadline timer, signal stream | cancelled | `cubit_close_test`, its own test | |
| `FavoritesCubit`, `HomeCubit` | auth / connectivity streams, day timer | cancelled | `cubit_close_test` | |
| `NotificationsCubit`, `UnreadCountCubit` | signal stream | cancelled | `cubit_close_test` | |
| `PropertyCubit`, `AvailabilityCubit`, `ReviewsCubit`, `SearchCubit` | requests | answer ignored | `cubit_close_test` | |
| `ReviewCubit` | request | answer ignored | «leaving the screen while sending is safe» | |
| `FiltersCountCubit`, `LocationSuggestCubit` | debounce timer | cancelled | `cubit_close_test`, «close cancels the pending debounce» | |
| `CancellationCubit`, `CashConfirmCubit`, `CashReceiptCubit`, `ReplacementOfferCubit`, `StayAckCubit` | requests | answer ignored | `cubit_close_test` | |
| `RemainingPaymentCubit` | request | answer ignored | `cubit_close_test` | **fixed**: emitted after close |
| `DamageClaimCubit` | requests | answer ignored | `cubit_close_test` | **fixed**: emitted after close on one path |
| `FaqCubit`, `SupportHomeCubit` | requests, signal and connectivity streams | cancelled / ignored | `cubit_close_test` | |
| `CaseDetailsCubit` | poll timer, live channel, uploads | all stopped | `case_details_cubit_test` | **fixed**: uploads kept running |
| `NewCaseCubit` | connectivity stream, uploads | all stopped | `new_case_cubit_test` | **fixed**: uploads kept running |

An emit after close threw an uncaught error, which release builds report as a fatal crash.

Live channels (`test/core/realtime/live_channels_test.dart`):

- `SupabaseNotificationSignalSource`: **fixed** — two starts at once (session restore does this)
  could create a second channel and lose track of the first.
- `SupabaseCaseLiveChannel`: **fixed** — a channel closed while it was opening stayed open, and
  leaving one case could close another case's channel.

## Observed, not a §12.1 metric

`FavoritesCubit` loads the saved apartments one request after another before showing any, so the
wait grows with the number saved. It was not changed here.

## Support case list and photo preparation (006 T102)

2026-12-01, same device, `staging` profile build with mock data, signed with the upload key, three
runs. Temporary test, not committed. The list held 200 extra cases; the photo run picked three noisy
4000×3000 pictures and prepared and uploaded them (mock upload) with the real sanitizer.

| Measure | Run | Frames | Build avg / p99 / worst (ms) | Raster avg / p99 / worst (ms) | Frames over 32 ms |
|---|---|---|---|---|---|
| Case list scroll | 1 | 1831 | 1.83 / 7.07 / 23.03 | 5.74 / 14.06 / 21.38 | 0 |
| | 2 | 1820 | 1.95 / 7.42 / 22.73 | 6.16 / 13.42 / 16.20 | 0 |
| | 3 | 1831 | 2.06 / 7.47 / 23.97 | 6.27 / 13.15 / 15.78 | 0 |
| Photo preparation | 1 | 159 | 1.07 / 8.32 / 16.84 | 4.38 / 7.80 / 9.89 | 0 |
| | 2 | 158 | 1.02 / 8.79 / 19.55 | 4.31 / 7.42 / 11.08 | 0 |
| | 3 | 159 | 1.09 / 10.05 / 16.88 | 4.26 / 7.85 / 9.98 | 0 |

Both targets are met. Leaving a case closes its live channel: the audit above and
`test/core/realtime/live_channels_test.dart`; DevTools was not used.
