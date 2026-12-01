# G4 Validation (T101, T102, T106)

**Device**: Infinix Note 50s (Android 16), 2026-12-01, `staging` flavor in mock mode, run by Claude
over USB on the project owner's go-ahead. **Journeys**: the `*_mock_test.dart` device journeys, 33
tests, all passed (they run in Arabic, with the phone's dark theme). **Screen walk**: a temporary
test opened 36 screens in six variants (AR light, AR dark, EN light, EN dark at 1.3×, AR light at
1.3× on 320 dp, AR dark on a tablet size): no layout or framework error; every picture reviewed.
**Host**: covered only by tests run on the PC. Analyze and the Flutter tests of quickstart §3 passed on the PC, and its three
integration suites passed on the device.

## Scenarios (T106)

| # | Result on the device |
|---|---|
| V1 | Pass: journey (two photos, double tap, one case). The PDF was not part of it |
| V2 | Host only (large pictures were compressed in the T102 run) |
| V3 | Host only |
| V4, V5, V6 | Pass (support journey) |
| V7 | Pass (walk: another guest's id and a bad id show a neutral screen) |
| V8 | Not possible in mock mode (no real push); Host only |
| V9 | Partial: the visitor FAQ opened in Arabic and English (walk); search not typed |
| V10 | Partial: the list stays in airplane mode. The «may be out of date» strip needs a failing server: Host only |
| V11 | Pass for the dialer (the phone's app chooser opened; no call placed). Tablet and no-number cases: Host only |
| V12 | Pass (account journey) |
| V13 | Pass: a Google guest has no password row |
| V14, V15, V16, V17 | Pass (account and deletion journeys) |
| V18 | Partial: deletion passed (journey); the wrong code step is Host only |
| V19 | Host only, beyond the double taps the journeys make |
| V20 | TalkBack pass below; VoiceOver open |

Open before T106 is done: V2, V3, V8, V19 and the partial rows on a device.

## TalkBack (T101, Android)

TalkBack 17.1 on the phone, Arabic, driven by real swipes with its speech shown on screen (nobody
listened to the audio): account, security, notification preferences, delete account, support home,
new case and a case. Controls were reached and said, in an order that follows the screen top to
bottom and right to left. Locked notification groups say «إلزامي», and their switches are disabled
to the accessibility tree. «خروج» on a signed-in device did not say which device; fixed afterwards
(finding 8), checked by a widget test, not walked again.
**VoiceOver on iPhone is open**, so T101 stays open.

## Case list and photo preparation (T102)

See [docs/perf/g6-results.md](../../../docs/perf/g6-results.md#support-case-list-and-photo-preparation-006-t102).

## Findings of the 2026-12-01 device run (004, 005, 006)

| # | Finding | State |
|---|---|---|
| 1 | The offline strip covered every screen's title and back button | Fixed (`OfflineBannerFrame`, `test/app/offline_banner_test.dart`) |
| 2 | The case code was cut to «SC-1…» at 1.3× on 320 dp | Fixed |
| 3 | «Pay the remaining amount» was cut in the header at 1.3× | Fixed |
| 4 | The cash collector's phone label is cut in English, and in Arabic at 1.3× on 320 dp | Fixed: the label sits above the field, same words (owner) |
| 5 | Under «أمان الحساب» the locked note speaks of booking and payment notifications | Fixed: «إشعارات ضرورية ومش بتتقفل» (owner) |
| 6 | Support opened offline with nothing loaded says no case was ever opened | Fixed: «مفيش اتصال بالإنترنت» with a retry |
| 7 | Support home and new case show the offline strip twice | Fixed (`ScreenOfflineBanner`; also on property, reviews and results) |
| 8 | A device's «خروج» button does not name the device to a screen reader | Fixed: it says «خروج من» and the device |

Findings 4–8 were fixed on 2026-12-01 after this run, and the English «Not available yet» now reads
«Not available». They are checked by widget tests and golden images on the PC; the phone still holds
the build from before them.
