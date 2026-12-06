# G3 manual validation

## Run of 2026-12-01 (T095)

**Device**: Infinix Note 50s (Android 16), 2026-12-01, `staging` flavor in mock mode, run by Claude
over USB on the project owner's go-ahead. **Journeys**: the `*_mock_test.dart` device journeys, 33
tests, all passed (they run in Arabic, with the phone's dark theme). **Screen walk**: a temporary
test opened 36 screens in six variants (AR light, AR dark, EN light, EN dark at 1.3×, AR light at
1.3× on 320 dp, AR dark on a tablet size): no layout or framework error; every picture reviewed.
**Host**: covered only by tests run on the PC.

| Scenario | AR light | AR dark | EN | 1.3× | Notes |
|---|---|---|---|---|---|
| 1. Deposit-only confirmed booking details | Pass | Pass | Pass | Pass | Walk |
| 2. Pay remaining online succeeds | Pass | Pass | Pass | Pass | Journey and walk; the English title was cut at 1.3× and is fixed |
| 3. Failed remaining payment and fast double tap | Screen | Screen | Screen | Screen | Screens seen; failure and double tap: Host only |
| 4. Cash phone validation and authorization | Pass | Pass | **Fail** | **Fail** | Journey: wrong, unauthorized and valid phone. The field label was cut in English, and in Arabic at 1.3× on 320 dp; fixed afterwards, to be seen again on a device |
| 5. Cash OTP, resend, receipt, offline receipt | Not seen | Pass | Not seen | Not seen | Journey: wrong code, right code, receipt reopened. Resend and offline receipt: Host only |
| 6. Collector-recorded cash notification | Not seen | Partial | Not seen | Not seen | Journey opens the collector entry from the booking; the notification tap is Host only |
| 7. Check-in acknowledgement | Pass | Pass | Pass | Pass | Journey and walk |
| 8. Checkout acknowledgement | Pass | Pass | Pass | Pass | Journey and walk |
| 9. Free, deposit-lost and no-refund cancellation | Pass | Pass | Pass | Pass | Journey and walk |
| 10. Terms change and reconfirmation | Not seen | Pass | Not seen | Not seen | Journey |
| 11. Refund stage progression | Pass | Pass | Pass | Pass | Journey; the tracker in the walk |
| 12. Damage claim and dispute validation | Pass | Pass | Pass | Pass | Journey and walk (mock photos are plain squares) |
| 13. Accept, decline and expire replacement offer | Pass | Pass | Pass | Pass | Journey accepts; the walk shows the expired offer. Decline: Host only |
| 14. Offline cached details | Pass | Pass | Pass | Pass | Walk with the connection cut inside the app. The offline strip covered the header; fixed |
| 15. Cross-guest cancellation and claim links | Pass | Pass | Pass | Pass | Walk: a neutral «غير متاح حاليًا» (English read "Not available yet"; "Not available" since this run) |
| 16. Visual pass, 320 dp and tablet | Pass | Pass | Pass | **Fail** | Walk; the cash label (4) failed, fixed afterwards. The receipt and code steps were not in the walk |

Open before T095 is done: scenarios 3, 5 (resend, offline receipt), 6 (notification tap) and 13
(decline) on a device, and the cash label (4, 16): it now sits above the field, checked on the PC at
320 dp and 1.3× (`cash_phone_*_320_1_3x` goldens), not yet on a device.

## Device pass of 2026-12-06 (T095, partial)

**Device**: Infinix Note 50s (Android 16), `staging` flavor debug build in mock mode
(`env/staging-mock.json`, signed with the upload key), driven over adb by Claude. Mock account
`legacy@onair.test`. Arabic, dark theme. The 1.3× check set the phone's font scale to 1.3 (its normal
value is 0.85) and restored it afterwards.

| Scenario | Result on the device | Notes |
|---|---|---|
| 5. Cash code: wrong code, resend, right code, receipt | Pass (AR dark; receipt also at 1.3×) | `000000` gave «الكود غير صحيح»; resend cleared the error; `123456` with the statement ticked opened the receipt. The mock has no resend countdown (`retry_after_seconds` is 0), so the countdown itself was not seen. Offline receipt: not run. |
| 6. Collector records cash, tap the notification | Pass (AR dark) | Debug «المحصّل سجّل كاش» added the notification «أكّد الدفع النقدي»; tapping it opened the code step directly with the collector name and amount. The amount shows EGP 0.00 because the fixture booking OA-G3024 has no remaining balance, not because of a bug in the screen. |
| 13. Decline the replacement offer | Pass (AR dark, 1.3×) | Dialog «ترفض العرض البديل؟» then confirm; the offer card shows «رفضت العرض». |
| 3. Failed remaining payment and fast double tap | Not run | The mock has no failure switch outside tests (`failNextWithNetwork` is a test hook), and the real payment page opens in a browser. Still covered only by the PC tests. |
| 10. Terms change and reconfirmation | Not run | The debug item «تغيير شروط الإلغاء مرة» was not reached at 1.3× (the sheet scrolls). |
| 4/16. Cash phone label in English and at 1.3× | Not run | |
| Light theme and English for 5, 6 and 13 | Not run | |

Seen at 1.3× without overflow: «حجوزاتي» list (current and cancelled tabs), booking details with a
replacement offer, the cash receipt.

Notes for the next pass: `adb input text` drops characters (type two at a time or tap the keyboard
keys); a relaunch signs the mock account out; hiding the keyboard with the Escape key leaves a black
area until the next frame. Money is shown as «EGP 600.00» everywhere, the existing format of `Money`.

Still open for T095: scenarios 3 and 10, the cash label (4, 16) in English and at 1.3×, the offline
receipt, and the light and English variants of 5, 6, 10 and 13.

### Second device pass, same day

Same phone and build. Light theme and English were set from the account tab; 1.3× again by the
phone's font scale (restored to 0.85 afterwards). The phone was also taken offline with
`svc wifi/data disable` and brought back.

| Scenario | Variant | Result | Notes |
|---|---|---|---|
| 10. Terms change and reconfirmation | AR dark | Pass | Banner «مبلغ الاسترداد اتغير. راجع التفاصيل الجديدة»; the cancel button stays, so the guest must confirm again. |
| 10 | EN light | Pass | "The refund amount changed. Review the new details." |
| 10 | EN light at 1.3× | Pass | No overflow; the reason chips wrap onto three rows. |
| 5. Cash code: wrong code, right code, receipt | AR light | Pass | Real amount EGP 3,375.00; error in red; receipt. |
| 5 | EN light | Pass (right code and receipt) | Wrong code was not tried in English. The receipt reads "Cash payment confirmed", amount, "Received by", date, receipt number. |
| 5. Offline receipt | AR light | Pass | With Wi-Fi and data off: banner «مفيش اتصال بالإنترنت», «عرض الإيصال» opens the saved receipt. |
| 6. Collector-recorded cash, notification | EN light | Partial | The pending-cash booking opened the English code step from the booking list; the notification tap itself was not repeated in English. The notification list in English reads "Cash payment confirmed" / "Confirm cash payment". Completed in the third pass below. |
| 13. Decline the replacement offer | AR light, EN | Not run | The only offer fixture was declined in the first pass and a relaunch resets the mock. Completed in the third pass below. |
| 4/16. Cash phone label (English, 1.3×) | any | Not reachable | Looked unreachable because the two bookings tried (OA-MOCK004, OA-MOCK001) do not allow cash. OA-G3020 does; see the third pass below. |
| 3. Failed remaining payment and double tap | any | Not run | Looked impossible without a failure switch. The mock's own test payment page has «Fail»; see the third pass below. |

Findings from this pass (mock data, not the real server):
- The debug action «تغيير شروط الإلغاء مرة» subtracts 100 EGP from the refund even when the refund is
  already 0, so the screen shows "EGP -100.00 refunded" and a dialog «هيترجعلك EGP -100.00». The
  real server never sends a negative refund, but the mock fixture should clamp at 0
  (`mock_stay_server.dart:128`).
- OA-MOCK004 has a zero balance but the pay-remaining screen still opens with "Pay EGP 0.00".
- In English the collector's Arabic name «أحمد م.» is shown with its final dot on the wrong side
  (normal bidi behaviour inside an LTR line).
- One of my taps landed on the phone's camera app while the app was in the background; I closed it
  without taking anything. After that the launcher search box held stray text, which I cleared.

### Third device pass, same day (closes the remaining cells)

Same phone and debug build, English, light. The remaining cells were reachable after all: booking
OA-G3020 (balance EGP 3,375.00, cash allowed) from the Current tab, and OA-G3026 from the
Cancelled tab. The mock was relaunched, so state was fresh.

| Scenario | Variant | Result | Notes |
|---|---|---|---|
| 3. Failed remaining payment | EN light | Pass | «Pay the remaining amount» → «Pay online» → the mock's test payment page → «Fail» → "The payment was not completed. Nothing was charged." with «Try again», which returned to the pay screen. A «Payment not completed» notification was added. |
| 3. Fast double tap on pay | EN light | Pass | Two taps sent in the same instant by `adb` opened a single test payment page, and after «Fail» and «Try again» there was no second page behind it. |
| 4. Cash phone label | EN light | Pass | "Mobile number of the person who received the cash" fits on one line. |
| 4/16. Cash phone label | EN light at 1.3× | Pass | Wraps onto two lines, nothing cut; the amount row, the warning and the bottom button all fit. This is the cell that failed in the first run. |
| 4. Wrong phone, unauthorized phone | EN light at 1.3× | Pass | `0123` gives "Enter a valid Egyptian mobile number."; `01012345678` gives the "isn't authorized to collect payments" notice and «Contact support». |
| 13. Decline the replacement offer | EN light | Pass | «No, I want my refund» → "Decline the alternative offer?" → «Confirm» → the card shows "You declined the offer". |
| 6. Collector records cash, tap the notification | EN light | Pass | Debug «Collector records cash» on OA-G3020 added "Confirm cash payment"; tapping it opened the English code step with the amount EGP 3,375.00 and the collector name. |

Not repeated in this pass: scenarios 3 and 4 in Arabic (light and dark) and at 1.3× in Arabic. They
stay covered by the earlier walk (screens), the goldens and the unit and widget tests.

Findings from this pass: none new. The test payment page and the pay screen showed no overflow at
0.85× or 1.3×. With the phone's floating overlay ("Starts at 6:00 PM") on screen, some text was
partly covered in screenshots; that is a phone overlay, not the app.

## Run of 2026-11-06

**Run date:** 2026-11-06  
**Build:** `staging` with `BACKEND_MODE=mock`  
**Targets:** Infinix X6870 (`147512558W003037`) and Pixel 3a API 34 (`emulator-5554`)  
**Status:** Partially run on the physical Infinix in Arabic/dark mode. The app built, installed, and launched in `staging/mock`; account creation, OTP `123456`, My Bookings, scrolling through the G3 fixtures, and booking details were exercised. The emulator walkthrough was blocked because Codex computer control required explicit access to the QEMU system window. No unobserved scenario or display variant is marked as passed.

Automated coverage is recorded in Notes only. It does not replace the manual variants required by T095.

| Scenario | AR light | AR dark | EN | 1.3× | Notes |
|---|---|---|---|---|---|
| 1. Deposit-only confirmed booking details | Not run | Partial | Not run | Not run | On Infinix, the G3 card showed `مطلوب منك: ادفع المبلغ المتبقي` and the confirmed state. A full online-payment walkthrough was not completed. Covered by booking details, remaining payment, journey, and golden tests. |
| 2. Pay remaining online succeeds | Not run | Not run | Not run | Not run | Covered by payment return, remaining outcome, and journey tests. |
| 3. Failed remaining payment and fast double tap | Not run | Not run | Not run | Not run | `rapid double pay starts one remaining payment` and payment-attempt retry tests pass. |
| 4. Cash phone validation and authorization | Not run | Not run | Not run | Not run | Covered by cash cubit and screen tests, including unauthorized collector handling. |
| 5. Cash OTP, resend, receipt, and offline receipt | Not run | Not run | Not run | Not run | Covered by cash confirmation, receipt, offline, and semantics tests. |
| 6. Collector-recorded cash notification | Not run | Not run | Not run | Not run | Covered by G3 notification routing and mock journey tests. |
| 7. Guest and owner check-in acknowledgement | Not run | Not run | Not run | Not run | Covered by stay acknowledgement cubit, journey, and golden tests. |
| 8. Guest and owner checkout acknowledgement | Not run | Not run | Not run | Not run | Covered by stay acknowledgement journey and tracker goldens. |
| 9. Free, deposit-lost, and no-refund cancellation | Not run | Not run | Not run | Not run | Covered by cancellation cubit, flow, and all policy-case goldens. |
| 10. Cancellation terms change and reconfirmation | Not run | Not run | Not run | Not run | Covered by cancellation changed-terms tests and golden. |
| 11. Refund stage progression | Not run | Not run | Not run | Not run | Covered by booking status and cancellation journey tests. |
| 12. Damage claim evidence and dispute validation | Not run | Not run | Not run | Not run | Covered by claim screen, cache, journey, and return-refresh tests. |
| 13. Accept, decline, and expire replacement offer | Not run | Not run | Not run | Not run | Covered by offer cubit/widget, journey, and golden tests. |
| 14. Airplane mode with cached details | Not run | Not run | Not run | Not run | Offline behavior is covered by repository, screen, and action-disabled widget tests. |
| 15. Cross-guest cancellation and claim isolation | Not run | Not run | Not run | Not run | Route UUID validation and not-available behavior are covered automatically; manual isolation remains required. |
| 16. Full visual pass, 320dp and tablet | Not run | Partial | Not run | Not run | Home, login, registration, OTP, My Bookings, and booking details were visually inspected on the Infinix in Arabic/dark mode with no observed overflow. G3 goldens pass for light/dark, RTL/LTR, AR/EN, 1.3×, 320dp, and 800dp; the remaining direct variants are still required. |

## Automated verification completed

- `tool/check_hardcoded_styles.sh`: passed.
- `dart format --output=none --set-exit-if-changed .`: 496 files, no changes.
- `flutter analyze`: passed with no issues.
- `flutter test --exclude-tags golden`: 890 tests passed.
- `flutter test --tags golden`: 252 golden tests passed after visual review of the Cairo due-date correction.

## To unblock T095

Grant Codex computer-use access to the Android Emulator/QEMU window (or keep the physical phone session in the foreground), rerun all 16 scenarios without leaving the in-memory mock session, replace each `Not run`/`Partial` cell with `Pass` or `Fail`, add device-specific notes, and only then mark T095 complete in `tasks.md`.
