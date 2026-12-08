# Store Listing

Copy for Google Play and the App Store (specs/008 FR-027, FR-030). Written 2026-12-01; not entered in
either console yet. **The project owner does not approve it in full** (2026-12-01) and will revise it
when the app is uploaded to the stores.

It names only features whose server part runs today. It carries no price, offer, rating or count.
**Account deletion is in the copy since 2026-12-08**: it passed end to end on Staging (GA-04, S4).
**Left out until their server part ships**: cancellation (refunds are off: `REFUNDS_ENABLED=0`, BE-07),
cash payment and its receipts, damage claims and replacement offers (`docs/security/g6-review.md` §11.5-4).
Review the copy again when they land.

## Arabic

| Field | Store | Limit | Text |
|---|---|---|---|
| App name | both | 30 | OnAir: حجز شقق |
| Short description | Play | 80 | دوّر على شقة بالتاريخ وعدد الضيوف، احجز وادفع، وتابع حجزك من مكان واحد. |
| Subtitle | App Store | 30 | احجز شقتك وتابع حجزك |
| Keywords | App Store | 100 | شقق,إيجار,حجز,إقامة,سكن,شقة مفروشة,مصيف,إجازة |

Full description (Play and App Store, limit 4000):

```text
OnAir تطبيق لحجز الشقق للإقامة بالأيام.

دوّر على اللي يناسبك
• ابحث بالمكان وتاريخ الوصول والمغادرة وعدد الضيوف.
• فلتر النتايج بالسعر وعدد الغرف والحمامات ونوع العقار والمميزات.
• شوف صور الشقة ومميزاتها وقواعدها والأيام المتاحة وتقييمات الضيوف.

احجز وإنت فاهم
• ملخص كامل قبل الدفع: الليالي، السعر بالجنيه المصري، المطلوب دلوقتي والباقي لو فيه.
• الدفع الإلكتروني بيتم في صفحة بوابة الدفع، والتطبيق مبيشوفش بيانات كارتك.
• المالك بيراجع طلبك، وإنت بتتابع حالته من «حجوزاتي».

كل حاجة في مكان واحد
• حجوزاتك الحالية والسابقة وكل تفاصيلها.
• المفضلة عشان ترجع للشقق اللي عجبتك.
• إشعارات بكل جديد على حجزك.
• قيّم إقامتك بعد ما تخلص.

محتاج مساعدة؟
• افتح طلب دعم وارفق صور أو ملفات، وتابع الرد من التطبيق.
• الأسئلة الشائعة متاحة من الحساب.
• تقدر تحذف حسابك من التطبيق في أي وقت.

على مزاجك
• عربي وإنجليزي.
• وضع فاتح وداكن.

تقدر تتصفح وتبحث من غير حساب. الحجز محتاج حساب ورقم موبايل متأكّد بكود على واتساب.
```

## English

Kept because `app_config.english_enabled` is `true` on Staging (read 2026-12-01). Drop it if the
Production value is `false` at launch.

| Field | Store | Limit | Text |
|---|---|---|---|
| App name | both | 30 | OnAir: Apartment Stays |
| Short description | Play | 80 | Search by dates and guests, book and pay, and follow your stay in one place. |
| Subtitle | App Store | 30 | Book and follow your stay |
| Keywords | App Store | 100 | apartment,rental,booking,stay,furnished,holiday,vacation,Egypt |

Full description (Play and App Store, limit 4000):

```text
OnAir lets you book apartments for short stays.

Find the right place
• Search by place, check-in and check-out dates, and number of guests.
• Filter by price, bedrooms, bathrooms, property type and amenities.
• See photos, amenities, house rules, available dates and guest reviews.

Book knowing the details
• A full summary before you pay: nights, the price in Egyptian pounds, what is due now and what is left.
• Online payment happens on the payment provider's page. The app never sees your card.
• The owner reviews your request, and you follow its status in My Bookings.

Everything in one place
• Current and past bookings with all their details.
• Favorites, to come back to places you liked.
• Notifications about your booking.
• Rate your stay when it ends.

Need help?
• Open a support case, attach photos or files, and read the reply in the app.
• Common questions are in your account.
• You can delete your account from the app at any time.

Your way
• Arabic and English.
• Light and dark mode.

You can browse and search without an account. Booking needs an account and a mobile number confirmed with a WhatsApp code.
```

## Category, contact and privacy policy

| Field | Value |
|---|---|
| Google Play category | Travel & Local |
| App Store primary category | Travel |
| Contact email | **Not created yet** (owner, 2026-12-01). The only published address is the `no-reply` sender. When the owner gives it, add it here, in both consoles, in the privacy policy (P8) and on the deletion web page ([data-safety.md](data-safety.md#open-items) D1) |
| Privacy policy URL, Arabic | `app_config.legal.privacy_url_ar` on Production. **Not set**: empty on Staging on 2026-12-01 (P8) |
| Privacy policy URL, English | `app_config.legal.privacy_url_en` on Production. **Not set** (P8) |

Both listings use the same URLs the app opens from Account → privacy policy
([store-checklist.md](store-checklist.md#privacy-policy-url)). Never publish a listing with a
different address.
