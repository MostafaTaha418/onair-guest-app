# OnAir — سجل المتابعة الرئيسي (Master Tracker)

> **ده المرجع الدايم للشغل.** أي حاجة لسه ناقصة أو معلّقة أو اتعملت نصها بتتسجّل هنا. لو خلصت خالص بتتمسح (التاريخ بيفضل في Git).
> آخر تحديث: **2026-12-06**

## قواعد الاستخدام (الزم تتبّع دي)

1. **كل بند له رقم ثابت** (مثل `NOW-03`، `WA-02`) عشان نشير له من غير ما نعيد الشرح. الرقم ما بيتعدّلش ولا بيتعاد استخدامه بعد المسح.
2. **بند خلص بالكامل → يتمسح من الملف** في نفس الـ commit اللي خلّصه. مفيش قسم "المنجز" هنا، لأن `git log` هو السجل.
3. **بند اتعمل نصه → يفضل مكانه** وأكتب تحته سطر `الحالة:` يشرح اللي اتعمل واللي فاضل بالظبط.
4. **بند ظهر منه بند جديد (مشتق)** → أضيف الجديد برقم جديد، وأكتب في القديم `مشتق منه: XX-NN`، وأكتب في الجديد `ناتج عن: YY-NN`. لما القديم يخلص يتمسح والجديد يفضل.
5. **ملحوظة مهمة** (سبب، فخ، قرار) تتكتب تحت البند بسطر `ملحوظة:` مع الشرح، مش في الدردشة بس.
6. **المسؤول:** `[أنا]` = Claude ينفّذ، `[إنت]` = مصطفى (حساب أو قرار أو دفع أو كود تحقق)، `[طارق]` = فريق الشركاء، `[خارجي]` = جهة تالتة (Meta، Google، Kashier، المتاجر…).
7. **الأولوية:** 🔴 دلوقتي · 🟡 قريب (قبل الإطلاق التجريبي) · ⚪ بعدين.
8. **ممنوع تسجيل أسرار هنا** (كلمات سر، tokens، client secrets، debug tokens). نكتب فين مكانها بس.
9. أي جلسة شغل جديدة تبدأ بقراءة الملف ده، وتنتهي بتحديثه.

---

## 1) 🔴 دلوقتي — تنظيف وإقفال تجارب 2026-12-02

- [ ] **NOW-01 — مسح debug token من Firebase** `[إنت]` 🔴
  - المكان: Firebase Console (حساب الفريق `support.orderly@gmail.com`، تبويب `u/5` ويتغيّر حسب ترتيب الحسابات في المتصفح) → مشروع `onair-staging-5579e` → App Check → تطبيق `on_air (android)` (`com.onair.guest.staging`) → ⋮ → Manage debug tokens.
  - المسح: `Infinix X6870 - Google login test 2026-12-02`. وكمان القديم `Mostafa - Infinix X6870` (من 2026-11-24، بقى ملوش لازمة لأن بيانات التطبيق اتمسحت) لو ما بقاش محتاجه.
  - **متى:** بعد ما تخلّص اختبارات النسخة debug على الموبايل.
  - ملحوظة: الـ token بيسمح بتخطي App Check على Staging لأي جهاز معاه، فميفضلش مسجّل من غير لزوم.

- [ ] **NOW-02 — رجوع نسخة staging release على الموبايل** `[أنا]` 🔴 (محتاج الموبايل متوصّل)
  - الموبايل Infinix X6870 عليه دلوقتي نسخة **debug** فيها سطر مؤقت لطلب الـ App Check token (الكود نفسه اتنضّف).
  - الأمر: `adb install -r build/app/outputs/flutter-apk/app-staging-release.apk` (نفس مفتاح التوقيع، فبيانات التطبيق بتفضل).
  - ملحوظة: النسخة release بتستخدم Play Integrity، فإرسال كود تأكيد رقم جديد منها على Staging هيرجع "مش قادرين نتأكد إن التطبيق أصلي". ده متوقع، وحلّه الـ debug token (NOW-01 بيشيله).
  - ملحوظة فنية: قبل أي بناء release محلي امسح `merged_jni_libs` و`merged_native_libs` و`stripped_native_libs` من `build/app/intermediates` وتأكد إن `libapp.so` جديد (فيه مشكلة معروفة بتغلّف نسخة قديمة).

- [ ] **NOW-03 — رقم حساب الأدمن على Staging** `[أنا + إنت]` 🔴
  - الوضع: حساب الأدمن (`mostafatahadawod@gmail.com`، platform staff، principal لـ OnAir) رقمه دلوقتي **`+201000009999`** (مؤقت). الرقم الأصلي `+201014867684` بقى على حساب جوجل التجريبي `elhawysasa697@gmail.com` (متفعّل).
  - القرار: يا إما نسيبه كده لحد ما نخلّص الاختبارات، يا إما نمسح الحساب التجريبي (NOW-04) ونرجّع الرقم للأدمن. `profiles.phone_e164` عليه unique index، فالرقم لازم يكون على حساب واحد.
  - ملحوظة: حد غيّر الرقم يدويًا من لوحة Supabase أكتر من مرة أثناء التجربة. لو غيّرته بإيدك، قولي.

- [ ] **NOW-04 — مسح حساب جوجل التجريبي** `[أنا]` 🔴 (بعد ما تخلّص)
  - الحساب: `elhawysasa697@gmail.com` على Staging (اتعمل 2026-12-02، حالته active، 0 حجوزات).
  - المسح بيحتاج: حذف `private.otp_challenges` الخاصة بيه، ثم `public.profiles`، ثم `auth.users` عبر Auth admin API (الـ FK على `profiles.id` من نوع restrict).
  - مشتق منه: NOW-03 (رجوع الرقم)، NOW-05.

- [ ] **NOW-05 — إيميل `elhawysasa697@gmail.com` كـ test user في شاشة موافقة جوجل** `[إنت/أنا]` 🔴
  - المكان: Google Cloud (مشروع `onair-staging-5579e`) → Google Auth Platform → Audience → Test users.
  - يتمسح لما نخلّص الاختبارات، أو يتغيّر لما ننشر الشاشة (PROD-05).

- [ ] **NOW-06 — Google OAuth client secret ظهر في سجل الجلسة** `[إنت]` 🟡
  - الـ secret بتاع الـ Web client (`OnAir Staging Web (Supabase)`) ظهر في نتيجة أداة المتصفح وقت إنشاءه. لو بتعتبر سجل الجلسة مش خاص، اعمل secret جديد من Google Cloud → Clients → الـ client → Add secret، وحطّه في Supabase، وامسح القديم.
  - ملحوظة: مش بيأثر على الـ Client ID العام.

- [ ] **NOW-07 — ملف حسابات الاختبار على جهازك** `[إنت]` ⚪
  - `env/staging-test-accounts.json` (git-ignored) فيه إيميلات وكلمة سر حسابات A/B/C. متتحطش في Git ولا تتبعت. لو الجهاز اتغيّر، بيتعمل تاني.

---

## 2) 🔴 واتساب (Meta) — إرسال كود التأكيد الحقيقي

**الوضع:** Staging شغّال بـ `OTP_ECHO=1`. الكود بيرجع للتطبيق ويظهر على الشاشة ومفيش رسالة واتساب بتتبعت. تفعيل الإرسال الفعلي محتاج الخطوات دي بالترتيب.

- [ ] **WA-01 — تأكيد حساب المطوّر عند Meta** `[إنت]` ✅ اتعمل (النهارده). يفضل هنا للتذكير: **متفتحش Meta من المتصفح الآلي تاني.** فتح `developers.facebook.com` منه فعّل رسالة "unusual activity" وحاجز تحقق هوية.
- [ ] **WA-02 — Business info كاملة** `[إنت]`
  - اتملت النهارده (الاسم القانوني والعنوان والهاتف والموقع). تأكد إنها صح، لأن Meta ممكن تقارنها بمستندات التوثيق.
- [ ] **WA-04 — توثيق الـ Business (Business verification)** `[إنت]` ⚪ (**معطّل حاليًا**)
  - الحالة: مش ممكن دلوقتي، لأن مفيش سجل تجاري. المطلوب عادةً مستندات النشاط (سجل تجاري/بطاقة ضريبية).
  - ملحوظة: غير مؤكد إن التوثيق هو سبب WA-05. لو دعم Meta قال إنه شرط، نحتاج قرار: نستخرج سجل تجاري، أو نمشي على بديل (WA-13). Meta في بعض الدول بتقبل مستندات بديلة، لكن ده مش متأكد منه لمصر.
  - مرتبط بـ: PROD-08، PROD-09.
- [ ] **WA-05 — إنشاء Authentication template `otp_verification`** `[إنت]` 🔴
  - الحالة: حاولنا ننشئه (Copy code، English، 10 دقايق، مع توصية الأمان) فرجّع Meta: **"This WhatsApp business account does not have permission to create message template"**. نفس الخطأ ظهر عندك، فمش من جلسة الأتمتة.
  - الحالة (2026-12-02): **اتجرّب مرتين، والثانية بعد ما اتضاف payment method** (WA-03 اتعمل وتشال). نفس الخطأ.
  - الاحتمالات الباقية: عدم التوثيق (WA-04)، أو حساب جديد جدًا فبيتفعّل لاحقًا، أو قيد من Meta على الحساب. مش مؤكد أيهم.
  - الخطوة الجاية: Contact support من WhatsApp Manager (Overview → Resources) بنص الخطأ والـ ID `1894019278702202` (وPhone Number ID `1528570003665233`)، وبعد ساعات نعيد المحاولة.
  - ملحوظة: Business Settings بتبيّن Account status = Approved وPhone = Connected ومن غير أي قيود ظاهرة.
  - اتفحص واتستبعد (2026-12-02): الرقم اتضاف من WhatsApp Manager على الموقع بكود SMS، يعني على منصة WhatsApp Business Platform، مش حساب تطبيق بس. مساعد Meta الآلي رد بخطوات عامة من غير ما يفسّر الخطأ (مش شايف حالة الحساب).
  - المطلوب: طلب دعم **بشري** من Business Support Home، بنص الخطأ والـ IDs، مع السؤال: هل توثيق الـ Business شرط لإنشاء templates؟
  - المواصفات المطلوبة: الاسم `otp_verification`، لغتين **Arabic** و**English** بنفس الاسم، Category Authentication، Code delivery **Copy code**، Validity 10 دقايق. الـ Worker بيبعت `ar` أو `en` حسب لغة المستخدم، وبيبعت الكود في الجسم وفي زر `url`.
  - مشتق منه: WA-06، WA-12.
- [ ] **WA-06 — تحديث إعدادات الـ Worker بالقيم الجديدة** `[أنا]` 🟡 (بعد WA-05)
  - القيم: `WHATSAPP_PHONE_NUMBER_ID=1528570003665233`، `WHATSAPP_WABA_ID=1894019278702202` في `wrangler.onair-api.jsonc` (PR على الباك اند)، و`WHATSAPP_OTP_TEMPLATE=otp_verification`.
  - الرقم المتّصل: `+20 11 09201789` (اسم العرض OnAir). اتأكد إنه **Connected** على OnAir.
  - ناتج عن: WA-05. مشتق منه: WA-07.
- [ ] **WA-07 — Access token دائم + secrets الـ Worker** `[إنت]` 🟡
  - System User من Business Settings → System users → Generate token (صلاحيات `whatsapp_business_messaging` و`whatsapp_business_management`).
  - الأوامر (من `services/integrations`، التوكن تدخله إنت): `npx wrangler secret put WHATSAPP_ACCESS_TOKEN` و`WHATSAPP_APP_SECRET` و`WHATSAPP_WEBHOOK_VERIFY_TOKEN`. `OTP_HASH_KEY` موجود أصلًا.
  - ملحوظة: التوكن المؤقت (24 ساعة) للتجربة بس.
- [ ] **WA-08 — Webhook** `[إنت + أنا]` 🟡
  - Callback `https://api.on-air.website/v1/webhooks/whatsapp`، verify token، اشتراك في `messages`. الكود موجود في `whatsapp-otp.mjs`.
  - ملحوظة: غير مؤكد إن في Meta developer app مربوط بالـ WABA الجديد أصلًا. محتاج نتأكد، لأن الـ webhook والـ app secret بيتبعوا تطبيق Meta.
- [ ] **WA-09 — إيقاف `OTP_ECHO` على Staging** `[أنا + طارق]` 🟡 (بعد WA-06 و WA-07)
  - ملحوظة: `OTP_ECHO` secret على الـ Worker **المشترك**، وطارق بيعتمد على `echo_code` في اختبار T112 لتطبيق الشركاء. إيقافه بيوقف اختباراتهم. ننسّق وقت قصير، نجرّب، ونرجّعه لو فشل.
- [ ] **WA-10 — اختبار الإرسال الحقيقي** `[أنا + إنت]` 🟡
  - نبعت كود لـ `01014867684` من نسخة debug (App Check)، ونتأكد من وصول الرسالة بالعربي والإنجليزي، والـ webhook بيحدّث `delivery_status`.
- [ ] **WA-11 — Cloudflare WAF rate-limit على `/v1/otp/send`** `[إنت]` 🟡
  - 20 طلب / 10 دقايق لكل IP ← block 10 دقايق (M9 في spec 005).
- [ ] **WA-12 — Autofill لكود واتساب في التطبيق** `[أنا]` ⚪ (ميزة اختيارية)
  - الوضع: حقل الكود فيه `AutofillHints.oneTimeCode` (بيشتغل مع SMS بس). الـ template بزر Copy code، فالمستخدم بينسخ الكود بإيده.
  - المطلوب لو عايزينه: template بـ One-tap/Zero-tap autofill (package name + signature hash للتطبيق) + كود في التطبيق يستقبل الـ broadcast من واتساب.
  - ناتج عن: WA-05. قرار منتج: نعمله ولا لأ.
- [ ] **WA-13 — بديل لو Meta اتأخّرت** `[إنت]` 🟡 (قرار)
  - بقى أقرب، لأن التوثيق مش ممكن حاليًا (WA-04) والـ template متعطّل (WA-05).
  - لو الموافقة أو التوثيق طوّلوا: إرسال الكود بقناة تانية (SMS أو إيميل) بدل واتساب. تغيير أكبر ومش هيتبدأ من غير قرارك.

---

## 3) تطبيق المستأجر (Guest App) — `D:\flutter\on_air`

### اختبارات تسجيل الدخول والحسابات (على الموبايل)

- [x] **GA-01 — دخول بالبريد وكلمة السر** `[أنا + إنت]` 🔴 · نجح على الموبايل (Staging) يوم 2026-12-04: الدخول بحساب seed A، رسالة الخطأ العربية لكلمة سر غلط، الخروج، وإعادة الدخول بحساب جديد.
- [x] **GA-02 — إنشاء حساب جديد بالبريد + تأكيد الرقم (بالـ echo)** `[أنا + إنت]` 🔴 · نجح 2026-12-04 (حسابين تجريبيين): كود البريد وصل في حوالي دقيقة من `OnAir` عبر `support.orderly@gmail.com`، وكود الواتساب ظهر في كارت الاختبار. الحساب المعلّق `ga-test-mx942bp4@seed.onair.test` لسه موجود على Staging (يتنضف مع NOW-04).
- [x] **GA-03 — تغيير كلمة السر** `[أنا + إنت]` 🔴 · نجح 2026-12-04: الكلمة القديمة اتقفلت (400) والجديدة اشتغلت (200) على Staging، والجهاز فضل مسجّل. لقينا إن السيرفر بيلغي كل الجلسات بما فيها جلسة الجهاز الحالي (Supabase admin update)، فاتصلح بتسجيل دخول صامت في التطبيق بعد النجاح (`SupabaseAccountRepository.signInAgain`).
- [x] **GA-04 — حذف الحساب من التطبيق** `[أنا + إنت]` 🔴 · نجح 2026-12-04 بعد إصلاحين: (1) الباك اند: رد إرسال الكود بالإيميل كان ناقص (BE-20)، (2) التطبيق: كان بيعرض «انتهت الجلسة» بدل شاشة الحذف (`expectingSessionEnd`). بعد الإصلاح: كود الإيميل، تأكيد الحذف، العودة للرئيسية كزائر، والدخول بالحساب بيرجع `invalid_credentials`.

### اختبارات العزل والأمان (Spec 008 / US1)

- [x] **GA-08 — تشغيل اختبارات العزل على Staging** `[أنا]` 🔴 · نجح 2026-12-05: الاختبارات الستة كلها خضراء (1+4+3+8+1+3) على Staging الحقيقي، من غير موبايل: نسخة مؤقتة من الملفات في `test/` بـ`TestWidgetsFlutterBinding` و`HttpOverrides.global = null` (عشان الاتصال الحقيقي)، وتتشغّل بـ`flutter test` على الـ VM بملفي `env/staging.json` و`env/staging-test-accounts.json`، وتتمسح بعد التشغيل. ملحوظة: الاختبار الأخير في `incomplete_account` بيطلب حذف حساب C (متوقع).
  - الاختبارات: `payment_isolation_staging_test`، `review_favorite_notification_isolation_staging_test`، `incomplete_account_staging_test`، `booking_isolation_test`، `isolation_test`، `support_isolation_staging_test` (T011–T013، T026).
  - الجاهز: حسابات A/B/C، و`env/staging-test-accounts.json` فيه `SEED_PROPERTY_DEPOSIT_ID`.
  - العقبة: `flutter test` على الموبايل بيمسح التطبيق (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`)، وWindows مفيهوش Visual Studio 2019. الحل: `flutter drive` بنسخة مبنية ومعاد توقيعها مع نسخة احتياطية لبيانات التطبيق واسترجاعها.
  - ناتج عن: NOW-02.

### بنود الـ specs المتبقية (تحتاج جهاز أو إيميوليتر)

- [ ] **GA-10 — T095** (spec 004) · مشوار الإقامة على الإيميوليتر.
- [ ] **GA-11 — T082 و T084** (spec 005) · دخول جوجل/أبل الاجتماعي.
- [ ] **GA-12 — T101 و T106** (spec 006) · الدعم والحساب.
- [ ] **GA-13 — T118** (spec 001).
- [ ] **GA-14 — بنود spec 008:** T038 · T039 · T044 · T047 · T060 · T061 · T064 · T066 · T072.
- [x] **GA-15 — تحديث `tasks.md` لكل spec و`docs/security/g6-review.md`** `[أنا]` · تم 2026-12-05: §11.2-5 بقى `passing` (8 من 8)، وS4 اتقفل (مسح الحساب نجح في GA-04)، وصف الاختبارات الستة 23 اختبار اتسجّل في جدول الـ isolation وSC-001/SC-002، وT026 في `specs/008` فيه النتيجة، وملحوظة §11.5-4 اتحدّثت (دوال الإقامة على Staging وأشكالها اتراجعت، لكن المشي بالجهاز لسه). الصفوف التانية لسه `blocked` لأسبابها (P2 وP5 وP7 وP8).
- [x] **GA-16 — مراجعة شكل الـ responses للدوال الجديدة** `[أنا]` · تمت كاملة 2026-12-05 (التفاصيل تحت). · تأكدنا من أسماء الدوال والـ parameters (كلها مطابقة)، لكن شكل الـ JSON الراجع (preview الإلغاء، التلف، العرض البديل، `pending_cash`) ما اتراجعش على Staging.
  - يتعمل بعد GA-08 بحسابات A/B.
  - **نتيجة 2026-12-05 (جزئي):** اتراجع على Staging بحسابي A/B (25 حجز، كلها اتحلّلت بالنماذج الحقيقية بدون خطأ): `guest_list_bookings` (التابات الأربعة)، `guest_get_booking`، `guest_preview_cancellation` (`refund_minor`/`non_refundable_minor`/`policy_case`/`preview_token`/`valid_until`/`free_cancellation_until` مطابقة)، وكائنَي `refund` و`cancellation`. الباقي **ما اتراجعش لأن بيانات الـ seed مفيهاش حالة تنفعه**: `pending_cash`، و`damage_claims` وشكل `guest_get_damage_claim`، و`replacement_offer`. اتحلّ في نفس اليوم: `onair-backend/scripts/seed-stay-states.mjs` (تشغّل على Staging مرتين، idempotent) أضاف تحدّي OTP للكاش المعلّق وحجز مطالبة تلف وعرض بديل لمستأجر B، واتراجعت الأشكال التلاتة بنماذج التطبيق الحقيقية من غير أخطاء: `pending_cash` (8 حقول)، و`damage_claims` مع `guest_get_damage_claim`، و`replacement_offer` بالعقار المعروض. ملحوظة: حجز الكاش بقى `abandoned` على Staging فمش بيظهر في القوائم، لكن `guest_get_booking` بالـ id بيرجّعه. سكربت الـ seed لسه مش متعمل له كومت في الباك اند.

---

## 4) الباك اند — `D:\flutter\onair-backend`

- [ ] **BE-12 — باقي #27 (`PHONE_NOT_VERIFIED` وغيره في دوال `common_*`)** `[طارق ← أنا]` 🟡 · طارق هيفتحه كطلب منفصل لأنه بيمس دوال مشتركة (محتاج موافقة).
- [x] **BE-15 — #92: نشر الـ Worker بتعديل `common_get_otp_status`** `[إنت]` ✅
  - اتنفذ 2026-12-04: الـ Worker اتنشر (النسخة `00b1e64d`) واتجرّب على التليفون على Staging: الإرسال الـ 11 رجّع `OTP_SEND_BLOCKED`، و`common_get_otp_status` على challenge ما اتبعتش منه كود رجّع نفس `blocked_until`، والحظر فضل ظاهر بعد الخلفية. الـ issue اتقفل.
  - ناتج عن: GA-05.
- [ ] **BE-02 — #40: أدوار وصلاحيات الموظفين المخصّصة** `[طارق ← إنت]` ⚪ · عليه `needs-approval`، ما اتنفذش، وهو كبير. محتاج قرار: مين يفتح تفاصيل التصميم.
- [ ] **BE-03 — #39: تسجيل تطبيق الشركاء في Firebase + App Check** `[طارق]` 🟡
  - طارق هيعمل الـ debug token بنفسه. الـ Issue يفضل مفتوح لحد ما يتفعّل Play Integrity وApp Attest وربط Play Console قبل الإطلاق.
- [ ] **BE-04 — مسار المحصّل `partner_record_cash_collection`** `[أنا/طارق]` 🟡 · الجزء الناقص من الدفع النقدي (تطبيق الشركاء بيسجّل التحصيل).
- [ ] **BE-07 — `REFUNDS_ENABLED=0` على الـ Worker** `[إنت]` ⚪ · تنفيذ الاسترداد مقفول. قرار: متى نفعّله (مرتبط بـ Kashier PAY-02).
  - مشتق منه: PAY-06 (تجهيز الاسترداد من Kashier كامل على Staging).
- [ ] **BE-08 — Delivery cron (الإشعارات) مقفول** `[أنا + إنت]` 🟡
  - مقفول لحد ما `FCM_SERVICE_ACCOUNT_JSON` يتظبط على الـ Worker. بعدها نضيف `"* * * * *"` للـ crons.
  - مشتق منه: PAY-05.
- [ ] **BE-09 — قرار العرض البديل (replacement offer)** `[إنت]` 🟡
  - المنفّذ: قبول العرض بيسجّل موافقة الضيف ويفتح support case للموظفين، من غير حجز جديد ولا حركة فلوس (`new_booking_id` = null). الاستبدال يدويًا.
  - القرار: نحوّله لاستبدال تلقائي في طلب لاحق؟
- [ ] **BE-11 — بيانات الـ seed على Staging** `[أنا]` ⚪ · كل حاجة معلّمة `[TEST]`. لو عايزين نظّف قبل الإنتاج.
- [ ] **BE-16 — #79: ورق ملكية الشقة وانتهاؤه (PR #95)** `[طارق]` 🟡
  - الحالة: منفّذ والـ CI أخضر، مستني رد طارق. مفيش دمج قبل رده.
  - ملحوظة: `admin_review_document` بياخد `p_expires_at` إجباري لموافقة ورقة الشقة (يلمس لوحة الأدمن). إشعارات `property_document.expiring_30d/7d` و`property.documents_expired` نصها محتاج موافقتك.
- [ ] **BE-17 — #81: تغيير وحذف ورق التحقق (PR #96)** `[طارق]` 🟡
  - الحالة: منفّذ ومبني فوق PR #95 (الـ base فرع #79). مستني رد طارق؛ بعد دمج #95 يتحوّل الـ base لـ `develop`.
- [ ] **BE-18 — #75: رفع صور الشقة وتوليد المقاسات (PR #97)** `[طارق + إنت]` 🟡
  - الحالة: منفّذ بـ Cloudflare Images (قرارك)، و`app_config.upload_limits` مصدر وحيد. مستني رد طارق.
  - قبل النشر `[إنت]`: تفعيل Cloudflare Images على `onair3team`، وإنشاء bucket `onair-media-public` وربطه بدومين عام، وضبط `MEDIA_PUBLIC_BASE_URL` (القيمة الحالية `https://media.on-air.website` افتراض).
  - ملحوظة: `blurhash` بيرجع `null`؛ المقاسات العامة بتتنشر وقت الرفع مش بعد الموافقة على النسخة.
  - الـ PRs الثلاثة بيلمسوا `contracts/rpc.md` والـ Master Plan §19، فهيطلع conflict بسيط بعد أول دمج.
- [ ] **BE-19 — نص إشعارات #80 محتاج موافقتك** `[إنت]` ⚪ · `property.revision_approved` فيه `params.paused` (الموافقة على تعديل لشقة موقوفة بتفضلها موقوفة).
- [x] **BE-20 — `POST /v1/otp/send` لقناة الإيميل بيرد بشكل ناقص** `[أنا في onair-backend]` 🔴 · اتصلح واتنشر على Staging (Worker `a949427b`، 2026-12-04) بأمر منك. التغيير على فرع `fix/otp-send-email-shape` في `D:\flutter\onair-backend` وما اتعملهوش commit لحد ما توافق (يتبع قواعد الباك اند: PR وCI أخضر قبل الدمج).
  - المشكلة: فرع الإيميل في `services/integrations/src/server.mjs` (سطر ~92) بيرد `{challenge_id, expires_at}` بس، والتطبيق (`OtpSent`) محتاج `channel` و`masked_target` و`server_time` (و`next_send_at` للعد التنازلي). بيرمي `_TypeError` عند القراءة في التطبيق.
  - الأثر: «حذف الحساب» (وأي كود بالإيميل عبر `otp/send`) ما بيكملش: الإيميل بيوصل لكن التطبيق مش بيدخل خطوة الكود. اتحصّن في التطبيق إنه يعرض خطأ بدل تحميل لا نهائي.
  - المطلوب: نفس شكل رد واتساب لقناة الإيميل (`channel: 'email'`، `masked_target`، `server_time`، `next_send_at`/نافذة الإرسال)، مع تحديث `contracts/node-api.openapi.yaml` (المعرّف فيه `OtpSent` بشكل قديم: `sent_to_masked`, `retry_after_seconds`) وإعادة توليد عميل التطبيق.
  - اتعدّل: `server.mjs` (فرع الإيميل بيرد `channel` و`masked_target` و`next_send_at` و`server_time` مع الحقول القديمة)، و`maskEmail` مع اختبار، والعقد، وسجل Master Plan §19.5.

---

## 5) الدفع والبريد والإشعارات (خدمات خارجية)

- [ ] **PAY-01 — Kashier: توثيق الحساب والانتقال لـ live** `[إنت + خارجي]` 🟡
  - الوضع: `KASHIER_ENV=test` وMerchant `MID-49610-348`. محتاج حساب live موثّق، وAPI key وsecret الإنتاج.
- [ ] **PAY-02 — Kashier: webhook ورابط العودة** `[إنت]` 🟡
  - الـ webhook: `https://api.on-air.website/v1/webhooks/kashier`. رابط العودة `https://on-air.website/payment/return`. لازم يتسجّلوا في لوحة Kashier **live** (P6).
  - مشتق منه: PROD-04.
- [ ] **PAY-03 — Resend: توثيق الدومين `on-air.website`** `[إنت]` 🟡
  - `RESEND_FROM=no-reply@on-air.website`. غير مؤكد إن الدومين موثّق (SPF/DKIM). لو لأ، الإيميلات ممكن تروح spam أو تتبلوك.
  - الحالة (2026-12-04): فحص DNS لقى DKIM (`resend._domainkey`) وSPF/MX على `send.on-air.website` موجودين. اتضاف سجل DMARC (`_dmarc` TXT، `p=none; rua=mailto:support.orderly@gmail.com`). الباقي: تأكيد حالة Verified في لوحة Resend (ما اتشافتش)، وتغيير عنوان `rua` بعد WEB-01، وتشديد `p=none` بعد مراقبة التقارير.
  - تقرير DMARC من جوجل (2026-12-05، عن 2026-12-04): 12 رسالة كلها من عناوين Amazon SES (Resend)، وDKIM (`resend`) وSPF (`rsend.on-air.website`) بـ pass والتوافق سليم، وما فيش مصدر غريب. يعني التوثيق شغال فعليًا. الباقي: تشديد `p=none` تدريجيًا (`quarantine` ثم `reject`) بعد أسبوع أو اتنين من تقارير نظيفة.
- [ ] **PAY-04 — مراجعة حدود Resend وكوتا الإيميل** `[إنت]` ⚪
- [ ] **PAY-05 — FCM (Firebase Cloud Messaging) للإشعارات** `[إنت + أنا]` 🟡
  - مشتق منه: IOS-05 (إشعارات iOS)، وPUSH-01 (اختبار وإرسال إشعارات لأجهزة محددة).
  - ناتج عن: BE-08. محتاج service account JSON كـ secret على الـ Worker، وإعداد `google-services.json` لكل flavor.
- [ ] **ACC-01 — تجديد توكن Supabase بتاع الـ CI (`onair-backend-ci`)** `[إنت]` 🟡 · **قبل 2027-03-03**
  - الوضع: التوكن اتعمل 2026-12-03 من حساب `support.orderly@gmail.com` (Legacy، صلاحية 90 يوم)، وهو محفوظ في سر `SUPABASE_ACCESS_TOKEN` داخل الـ environment `staging` في ريبو `onair-backend`.
  - لو انتهى: `deploy-staging.yml` و`activate-staging-notifications.yml` هيفشلوا في خطوة `Link staging project`، ونشر الـ migrations على Staging هيقف.
  - التجديد: Supabase → Account → Access Tokens → توكن جديد، ثم تحديث السر في GitHub → Settings → Environments → staging. وبعدها شغّل `deploy-staging.yml` يدويًا للتأكد.
  - ملحوظة: مفيش تنبيه تلقائي قبل الانتهاء، فحط تذكير في تقويمك.
- [ ] **ACC-02 — تجديد R2 على Cloudflare يوم 2026-12-27** `[إنت]` 🟡
  - الوضع: اشتراك **R2 Paid** بيتجدد 2026-12-27 من البطاقة الأساسية المحفوظة في Cloudflare Billing (آخر أرقام `9962`). باقي الاشتراكات مجانية.
  - **متمسحش البطاقة من Cloudflare ولا تخلّيها تنتهي قبل التجديد**، وإلا تخزين الصور والعقود (buckets `onair-avatars` و`onair-contracts-private` و`onair-images` و`onair-verification-private`) هيتأثر.
  - بريد فواتير Cloudflare بقى `support.orderly@gmail.com` (اتغيّر 2026-12-03).
  - ملحوظة: بطاقة Google Payments اتمسحت من الحساب القديم، وهتتضاف للحساب الجديد لما Google Cloud أو Firebase (ترقية Blaze) يطلبها.

---

## 6) الإنتاج (Production)

- [ ] **PROD-01 — P1: مشروع Supabase للإنتاج بكل الـ migrations** `[إنت + أنا]` 🟡
  - غير محسوم: اسم/مرجع مشروع Supabase الإنتاج. مشروع Firebase الإنتاج موجود (`onair-production-3team`، رقم `1060101512327`).
  - الـ deploy الحالي (`deploy-staging.yml`) بيشتغل على Staging بس. محتاج workflow إنتاج بموافقة يدوية.
- [ ] **PROD-02 — P2: مسارات وأسرار الـ Worker للإنتاج** `[إنت + أنا]` 🟡
  - **غير محسوم:** فيه Worker واحد (`onair-api`) بقيم Staging (والملف بيقول "ممنوع تعمل worker تاني"). الإنتاج محتاج قرار: نفس الـ Worker بـ environments، ولا Worker تاني؟
  - قبل أي `npm run deploy:production`: قارن الـ vars بالمنشور (النشر بيستبدل الـ vars من الملف، والـ secrets بتفضل).
- [ ] **PROD-03 — P3: حساب المراجِع (Store review account)** `[أنا + إنت]` 🟡
- [ ] **PROD-04 — P6: رابط العودة في Kashier الحقيقي** `[إنت]` 🟡 · (انظر PAY-02).
- [ ] **PROD-05 — دخول جوجل للإنتاج** `[أنا + إنت]` 🟡
  - نكرر اللي عملناه على Staging في مشروع `onair-production-3team`: شاشة الموافقة، Web client، Android client (بالـ SHA-1 الخاص بـ **Play app signing**)، iOS client. نحط `GOOGLE_SERVER_CLIENT_ID` و`GOOGLE_IOS_CLIENT_ID` في `PRODUCTION_ENV_JSON` (CI secret).
  - **ننشر الشاشة من Testing لـ Published** (وإلا بتشتغل لـ 100 test user بس). النشر ممكن يحتاج مراجعة جوجل لو فيه scopes حساسة (بنستخدم الأساسي بس).
  - ناتج عن: GA-06، GA-07. ومرتبط بـ NOW-05.
- [ ] **PROD-06 — Firebase للإنتاج: App Check** `[إنت]` 🟡
  - مشتق منه: IOS-03 (App Check على iOS، Staging أولًا).
  - Play Integrity لـ Android (محتاج ربط Play Console)، وApp Attest لـ iOS. بدونهم إرسال كود التأكيد على الإنتاج هيفشل.
- [ ] **PROD-07 — P5: ملفي `.well-known` على `on-air.website`** `[خارجي: موقع/Cloudflare]` 🟡
  - مشتق منه: IOS-06 (روابط iOS)، وWEB-04 (الموقع اللي هيستضيف الملفين).
  - `assetlinks.json` و`apple-app-site-association` (الشكل في `docs/.../app-links.md`).
  - مرتبط بـ: `ANDROID_CERT_SHA256` (الإنتاج) و`IOS_APPLE_ID` و`IOS_APPLE_ID_STAGING` **فاضيين** حاليًا في إعدادات الـ Worker.
- [ ] **PROD-08 — P7: حسابات Play وApp Store** `[خارجي: صاحب المتاجر]` 🟡
  - Play Console: التطبيق `com.onair.guest`، مسار closed testing باسم `pilot`، وservice account. App Store Connect: التطبيق، الشهادة، الـ provisioning profile، مفتاح API، ومجموعة TestFlight الخارجية `pilot`.
  - Data safety وApp Privacy من `docs/release/`.
- [ ] **PROD-09 — P8: سياسة الخصوصية (عربي + إنجليزي)** `[خارجي: قانوني]` 🟡
  - مشتق منه: WEB-02 (صفحة الويب نفسها) وWEB-03 (صفحة الشروط).
  - على الروابط `app_config.legal.privacy_url_*`، متطابقة مع `docs/release/data-inventory.md` (واتساب/Meta للرقم، device ID مشفّر، crash data مع opt-out، من غير موقع ولا إعلانات). فاضل بند الاحتفاظ (Guest Plan §19 بند 7).
- [ ] **PROD-10 — مفاتيح التوقيع (keystore)** `[إنت]` 🔴
  - الـ upload key الحالي: `C:\Users\GenOo\AppData\Local\OnAir\signing\onair-staging-upload.jks` (اسمه staging). **خذ نسخة احتياطية خارج الجهاز** مع كلمات السر. ضياعه معناه تعطّل التحديثات.
  - غير محسوم: هل نفس المفتاح للإنتاج ولا مفتاح إنتاج منفصل؟ (Play app signing بيحمي مفتاح التوقيع النهائي).
- [ ] **PROD-11 — CI secrets للإنتاج** `[إنت]` 🟡 · `PRODUCTION_ENV_JSON` (كل الـ keys العامة، من غير أي مفتاح غير مسموح) و`STAGING_ENV_JSON`.
- [ ] **PROD-12 — Crashlytics للإنتاج وسياسة opt-out** `[أنا]` ⚪

---

## 7) تطبيق الشركاء والأدمن (مش هنا في الريبو ده)

- [ ] **PT-01 — T112: تأكيد رقم الشريك بواتساب على Staging** `[طارق]` 🟡 · بيعتمد على `echo_code` (فمتوقف على WA-09). محتاج App Check على فرع لوحده لسه ما اتدمجش.
- [ ] **PT-02 — تطبيق الأدمن** `[إنت + أنا]` ⚪ · دورك دلوقتي هو الموافقة على اللي يخص الأدمن (محمد مشي). نساعد في شغله بعدين. الـ admin web plan في `docs/ADMIN_WEB_PLAN.md`.
- [ ] **PT-03 — موافقة حلمي على #54/#56** `[إنت]` ⚪ · جت شفهيًا من كلامك مش مكتوبة على الـ Issues (طارق وافق كتابة). لو الريبو يطلبها مكتوبة، اطلبها منه على الـ Issues.

---

## 7-ب) الموقع والهوية والتحديث الإجباري

- [ ] **WEB-01 — بريد رسمي باسم الشركة (دعم / تواصل)** `[إنت]` 🟡
  - الغرض: عنوان واحد رسمي (مثلًا `support@on-air.website`) بدل إيميلات شخصية.
  - هنستخدمه في: بيانات الاتصال في Play Console وApp Store Connect (مطلوبة للنشر)، وصفحتي الخصوصية والشروط، وشاشة الدعم في التطبيق، وحقل `reply-to` في إيميلات Resend (PAY-03)، وحسابات Apple Developer وMeta وKashier.
  - ملحوظة: القرار في طريقة التنفيذ (استضافة بريد فعلية أو توجيه لإيميل موجود) عليك. مرتبط بتوثيق الدومين في PAY-03.
- [ ] **WEB-02 — صفحة سياسة الخصوصية على الويب** `[إنت + أنا]` 🟡
  - الحالة: الصفحة اتبنت ونزلت (`/privacy/` و`/en/privacy/`) من `data-inventory.md`، وعليها شريط «قيد المراجعة» و`noindex`. الباقي: اعتماد النص (خانة مدة الاحتفاظ فاضية)، وبعدها `legalApproved: true` في `site.config.json`، وتحديث `app_config` بالرابطين.
  - ناتج عن: PROD-09 (المحتوى القانوني). هنا الصفحة نفسها على الدومين (عربي + إنجليزي).
  - هنستخدمها في: `app_config` (`privacy_url_ar` و`privacy_url_en`)، وسياسة الخصوصية في Play Console وApp Store Connect، وإعدادات تطبيق Meta وGoogle OAuth.
- [ ] **WEB-03 — صفحة الشروط والأحكام على الويب** `[إنت + أنا]` 🟡
  - الحالة: الصفحة اتبنت ونزلت (`/terms/` و`/en/terms/`) كمسودة بنفس الشريط. الباقي: اعتماد النص، وتحديث `app_config` برابط الشروط.
  - هنستخدمها في: `app_config` (`guest_terms_url_ar` و`guest_terms_url_en`) اللي بتتعرض عند التسجيل، وفي بيانات المتاجر.
  - ملحوظة: نص الشروط المعتمد لازم يطابق `accepted_terms_version` المسجّل في الباك اند.
- [ ] **WEB-04 — موقع تعريفي (landing page) على `on-air.website`** `[إنت + أنا]` 🟡
  - النشر التلقائي اتفعّل (أي push على `main` في `onair-website` بيبني وينشر). الباقي: روابط المتجرين وواتساب والبريد والسوشيال في `site.config.json` (فاضية حاليًا)، وتحويل `www` للدومين الرئيسي، وتسجيل الدومين في Google Search Console (سجل TXT) ورفع `sitemap.xml`، وملفات `.well-known` (PROD-07) في `static/.well-known/`.
  - الحالة: **اتنفذ.** `https://on-air.website` و`www` بيفتحوا الموقع الجديد (ريبو `MostafaTaha418/onair-website`، خاص، Worker بـ static assets على حساب `onair3team`). اتمسح سجل Hostinger (`A 2.57.91.91`) وسجل `www` القديم. `api.` وسجلات Resend ما اتلمسوش.
  - الوضع الحالي: الدومين بيفتح صفحة Hostinger الافتراضية. المطلوب صفحة خاصة بنا.
  - هنستخدمه في: الرابط التسويقي في المتاجر، والصفحة اللي بتفتح لو الرابط اتفتح من غير التطبيق، واستضافة صفحتي WEB-02 وWEB-03، وملفات `.well-known` (PROD-07)، وصفحة `payment/return` (PAY-02).
  - قبل التنفيذ: نحدد مكان الاستضافة (Hostinger أم Cloudflare) والـ DNS، عشان `api.on-air.website` على الـ Worker ما يتأثرش.
- [ ] **UPD-01 — تحديث إجباري للمستخدمين** `[أنا + إنت]` 🟡
  - الغرض: لو حصل عطل كبير أو اتغيّر عقد الباك اند (الدفع مثلًا) نجبر المستخدمين على التحديث.
  - الوضع: مذكور كمقترح في `docs/OnAir Guest App Plan.md` («فحص الإصدار الأدنى») وما اتنفذش في التطبيق.
  - المطلوب: `min_supported_version` لكل منصة في الإعدادات العامة (على الباك اند)، شاشة «تحديث مطلوب» بدون رجوع مع رابط المتجر المناسب، وطريقة آمنة تغيّر بيها القيمة من غير نشر، وفحص عند فتح التطبيق وعند الرجوع من الخلفية.
  - ملحوظة: التعديل على الباك اند يتعمل في `onair-backend` كطلب (Issue) لطارق، مش في ريبو التطبيق.

---

## 7-ج) الإشعارات والاسترداد

- [ ] **PUSH-01 — اختبار الإشعارات وإرسال لأجهزة أو مستخدمين محددين** `[أنا + إنت]` 🟡
  - المطلوب: طريقة آمنة على Staging نختار بيها الجهاز أو المستخدم (بالـ user id أو التوكن) ونبعتله إشعار تجريبي، ونراجع إن الإشعار بيوصل في الخلفية وعند الإغلاق وعلى Android وiOS.
  - يتوقف على: BE-08 وPAY-05 وIOS-05.
  - ملحوظة: أداة الإرسال لمستخدمين فعليين تتعمل في الباك اند كطلب لطارق، وتتحصّن بصلاحية أدمن.
- [ ] **PAY-06 — تجهيز الاسترداد (Refund) من Kashier** `[أنا + إنت]` 🟡
  - الغرض: لما حجز يتلغى أو يتسترد، الفلوس ترجع للعميل فعلًا، والباك اند والتطبيق يعرضوا حالة الاسترداد صح.
  - المطلوب: تنفيذ الاسترداد في الـ Worker مقابل Kashier، حالات الاسترداد في الباك اند، عرضها في التطبيق (الجنيه المصري)، واختباره على Staging بحساب Kashier التجريبي قبل أي تفعيل حقيقي.
  - ناتج عن: BE-07. القرار بتفعيل `REFUNDS_ENABLED` بعد نجاح الاختبار.
  - ملحوظة: لازم نتأكد من Kashier إن بيئة الاختبار بتدعم الاسترداد، وإلا هيتأجل لحد حساب live (PAY-01).
- [ ] **NOTIF-01 — نظام إشعارات متكامل (Spec Kit كامل من البداية)** `[أنا + إنت]` 🔴
  - الوضع الحالي (لُقي في تجربة GA-03 يوم 2026-12-04): كل قوالب الإيميل والإشعارات في الباك اند (`services/integrations/src/templates/**`، `scripts/generate-notification-catalog.mjs`) نص عام واحد «لديك تحديث جديد في أون إير. افتح التطبيق للاطلاع على التفاصيل». يعني تغيير كلمة السر بيبعت إيميل + إشعار داخل التطبيق بنفس النص العام من غير تفاصيل.
  - المطلوب: نص وعنوان مخصص لكل حدث، ومسار فتح الشاشة الصح عند الضغط، وتحكم المستخدم في القنوات. الأحداث:
    - الدفع: نجح · فشل · معلّق.
    - الحجز: اتعمل · في انتظار الدفع (تذكير متكرر كل مدة لحد ما صلاحية الحجز تنتهي، وإشعار عند الانتهاء) · اتقبل · اتأكد · اتلغى (من الضيف أو المنصة) · اتسترد.
    - الدعم: رد خدمة العملاء على الحالة · تغيير حالتها.
    - الحساب: تغيير كلمة السر أو الرقم (وبنص واضح يقول إيه اللي حصل).
  - الطريقة: نبدأ بـ `speckit-specify` لأن أغلب القوالب ناقصة. بعد ما يشتغل نختبره ونصلح الأخطاء ونطوّره.
  - مرتبط بـ: PUSH-01 وBE-08 وPAY-05 وIOS-05.
- [ ] **NOTIF-02 — اختبار الإشعارات من تطبيق الشركاء ولوحة التحكم** `[إنت + أنا]` 🟡
  - الغرض: نتأكد إن إجراء من تطبيق الشركاء (قبول/رفض/تأكيد حجز) أو من الداشبورد (رد على حالة دعم أو تغيير حالتها) بيوصل للضيف في التطبيق ده (إشعار + تحديث الشاشة).
  - يتوقف على: NOTIF-01 وتشغيل تطبيق الشركاء والداشبورد (البند 7).
- [ ] **SUP-RT-01 — اختبار الـ Realtime لحالات الدعم وتحسينه** `[أنا + إنت]` 🟡
  - المطلوب: نجرّب إن رد الدعم وتغيير حالة الحالة بيظهروا فورًا في التطبيق من غير تحديث يدوي (اشتراك الـ Realtime)، ونقيس الكفاءة: زمن الوصول، الاستهلاك، إعادة الاتصال بعد انقطاع الشبكة أو الخلفية، وتعدد الأجهزة. بعدها نحسّن ونصلح المشاكل.
  - يتوقف على: داشبورد الدعم عشان نرد من عنده (البند 7).
- [x] **GA-17 — إصلاح استرجاع كلمة السر: الشاشة الجديدة كانت بتتخطى** `[أنا]` 🔴 · اتصلح في `auth_cubit.dart` (`_onExternalAccount` كانت بتكتب حدث الجلسة فوق `RecoveryVerified`)، مع اختبار وحدة، واتأكد على الموبايل 2026-12-04.
- [ ] **GA-18 — إيميلات المصادقة من Supabase بتطلع عبر `support.orderly@gmail.com`** `[إنت + أنا]` 🔴 · لُقي في GA-02. كود التأكيد واسترجاع كلمة السر بيوصلوا باسم `OnAir` لكن عبر Gmail SMTP. قبل الإنتاج لازم يتحول لـ SMTP على دومين `on-air.website` (Resend) من إعدادات Supabase Auth، وبعده نراجع تقرير DMARC عشان نتأكد إن كل المصادر متوافقة (مؤكد في تقرير 2026-12-05 إن الإيميلات دي مش داخلة تحت دومينك دلوقتي).
- [ ] **GA-19 — مفتاح debug يوقف FLAG_SECURE لاختبار الشاشات المحمية** `[أنا]` ⚪ · شاشات كلمة السر وكود التأكيد مش بتتصوّر ولا بتتقري بـ uiautomator، فالكتابة فيها لازم تتعمل يدوي من صاحب الجهاز.
- [x] **GA-21 — مزامنة نسخة العقد في التطبيق مع الباك اند** `[أنا]` · تم 2026-12-05: `tool/sync_contract.py` بينسخ عقد الباك اند ويشيل مسارات الشركاء (`PUT /v1/uploads/{token}` و`/v1/verification-documents/.../url` و`/v1/files/{token}`) اللي المولّد مبيقراهاش، وبعدها `dart run swagger_parser` و`build_runner`. اتولّد العميل من جديد: `/v1/uploads/sign` بقى فيه `storage_key` و`headers` و`attachment_id` اختياري (`private_file_uploader.dart` بيرفض الرد لو الـ id ناقص)، ومعاه ملاحظات الـ docs. لقيت وأنا بعمل ده إن `ErrorCode` في عقد الباك اند كان ناقص 13 كود الـ Worker بيرجّعها فعلًا (`PASSWORD_INCORRECT` و`SESSION_REVOKED` و`OTP_SUPERSEDED`…)، فاتضافت في الباك اند وعليها اختبار.
- [x] **GA-20 — اختبار تعاقد (contract test) بين الـ Worker وعميل التطبيق** `[أنا]` · تم 2026-12-05 (بانتظار الكومت والـ PR في الباك اند). · لُقي في GA-04: اختبار الوحدة كان بيستخدم mock بشكل الرد الكامل لـ `OtpSent` فعدّى، بينما الـ Worker الحقيقي كان بيرد شكل ناقص. المطلوب اختبار يشغّل ردود الـ Worker الحقيقية (أو أمثلة من العقد) على نماذج العميل المتولّدة، عشان أي اختلاف في الشكل يفشل في CI قبل الجهاز.
  - **اللي اتعمل:** اختبار في الباك اند (`services/integrations/tests/contract-shapes.test.mjs`) بيتحقق إن ردود الـ Worker بتطابق schemas العقد، وبيرفض شكل الإيميل القديم اللي كسر GA-04 (اتفصل الباني `emailOtpSentBody` ليتختبر). واختبار في التطبيق (`test/core/api/contract_models_test.dart`) بيولّد أمثلة من العقد (الحد الأدنى والكاملة) ويقرأها بنماذج العميل المتولّدة. الاتنين مع بعض بيغطّوا Worker ← العقد ← العميل.
  - **لقيت أثناءه:** (1) `$ref` مكسور في عقد الباك اند لمسار `/v1/account/password` (مفتاح فاضي) كان بيمنع أي مولّد من قراءة العقد، اتصلّح وعليه حارس في الاختبار. (2) عقد الباك اند ناقص هيدرز `X-Device-Id` و`X-Firebase-AppCheck` لـ `otp/send`، اتضافوا. (3) نسخة العقد في التطبيق (`contracts/node-api.openapi.yaml`) متفرّقة عن نسخة الباك اند: الباك اند ضاف مسارات رفع خام (`PUT /v1/uploads/{token}`) المولّد `swagger_parser` مش بيقرأها، و`/v1/uploads/sign` بقى فيه `storage_key` و`headers` و`attachment_id` اختياري (للـ support_draft بس). التطبيق شغّال سليم لأن الدعم بيرجّع `attachment_id`، لكن النسخة محتاجة مزامنة مقصودة: بند GA-21 تحت.
- [x] **BE-21 — دمج PR #98 (رد الإيميل في `otp/send`) في `develop`** `[أنا]` · تم 2026-12-05 بعد ما الـ CI بقى أخضر (merge commit `7105726`)، والسطر متسجل في سجل Master Plan §19.5.

---

## 8) التحقق اليدوي والـ runbooks

- [ ] **VR-01 — التحقق اليدوي A1–A9** `[إنت + أنا]` 🟡 · مواد من spec 005 (أغلبها إعدادات خارج الكود).
- [ ] **VR-02 — التحقق اليدوي M1–M13** `[إنت]` 🟡 · الإعدادات اليدوية عند Meta وGoogle وApple وSupabase وCloudflare (جدول M في `specs/005-.../quickstart.md`).
- [ ] **VR-03 — Runbooks: P1 و P2 و P3 و P6** `[أنا]` 🟡 · خطوات تنفيذ ومراجعة لكل بند إنتاج (بتتكتب لما ننفّذ البند فعليًا).
- [ ] **VR-04 — اختبار الأداء على Infinix Note 50s** `[أنا + إنت]` ⚪ · بنود perf في spec 008، والأرقام في `docs/perf/g6-results.md` (cold start وتمرير القوائم، في Profile mode).

---

## 9) ملاحظات فنية للتذكّر (مش مهام)

- **الـ migrations:** اسم أي migration جديدة لازم تاريخه أحدث من آخر واحدة على Staging، وإلا `supabase db push` يرفض (حصل في #54 و#56).
- **الاختبارات على الموبايل:** `flutter test` بيمسح التطبيق لو التوقيع مختلف. استخدم `flutter drive` بنسخة موقّعة بمفتاح الرفع مع نسخة احتياطية للبيانات (`run-as … tar`).
- **App Check على الـ release:** Play Integrity، وبيفشل لأي نسخة مش جاية من Google Play. للاختبار المحلي استخدم نسخة debug + debug token (بيتغيّر لو مسحت بيانات التطبيق).
- **Meta:** لا تفتح `developers.facebook.com` ولا تعمل شغل حساس على Meta من متصفح آلي. التحقق الأمني بيتفعّل.
- **الـ Worker:** `npm.cmd` بدل `npm` على PowerShell (سياسة التنفيذ). `npm run deploy:production` بيستبدل الـ vars بالملف.
- **القاعدة:** مفيش أي migration أو SQL أو خدمة سيرفر في ريبو التطبيق، كله في `onair-backend`.
- **الدمج:** PR → الـ action كامل أخضر → ندمج على `develop`. مفيش دمج مباشر. التعديلات المشتركة في `common_*` بتحتاج موافقة (`needs-approval`).
- **حسابات الاختبار (P4):** A=`test-guest-whatsapp`، B=`test-guest-alternate`، C=`test-guest-incomplete` (كلهم `@seed.onair.test`). كلمة السر في `.env` بتاع الباك اند و`env/staging-test-accounts.json` بس.
- **أرقام مرجعية (مش أسرار):** Supabase Staging `popadthwlumlkizmauak` · Firebase Staging `onair-staging-5579e` (رقم `33057694373`) · Firebase Production `onair-production-3team` · Meta Business `1120393297547563` · Messaging account OnAir `1894019278702202` · Phone Number ID `1528570003665233` · Test Messaging Account القديم `1500161248643618`.

---

## 10) 🍎 iOS و Apple — مؤجّل لحد بعد نزول Android

> **القرار (2026-12-06):** ننزّل Android الأول. لو السوق شغّال، نرجع نظبط اللي iOS محتاجه وننزّل بيه بعدين. كل بنود iOS اتجمعت هنا في آخر الملف وأولويتها ⚪. بنود فوق ليها جزء iOS (GA-11 وPAY-05 وPROD-05..08 وPUSH-01) بنكمّل فيها جزء Android بس، وجزء iOS بيتعمل من البنود هنا.
> **اللي ثابت دلوقتي:** الـ CI بيبني iOS ويشغّله على simulator فقط. مفيش جهاز iPhone حقيقي ولا حساب Apple Developer لسه.

- [ ] **GA-06 — دخول جوجل على iOS** `[أنا + إنت]` ⚪ · `GOOGLE_IOS_CLIENT_ID` فاضي. محتاج iOS OAuth client (الـ bundle `com.onair.guest.staging`).
  - ملحوظة: دخول جوجل على Android نجح كامل (اختيار الحساب → Supabase أنشأ المستخدم).
- [ ] **GA-07 — Sign in with Apple** `[إنت]` ⚪ · محتاج M12 (Services ID و.p8 وتفعيل الـ capability).
  - مشتق منه: IOS-01 (حساب Apple Developer والمعرّفات) وIOS-04 (ربط الدخول في التطبيق واختباره).

- [ ] **IOS-01 — حساب Apple Developer وكل المعرّفات** `[إنت]` ⚪
  - المطلوب: حساب مطوّر مدفوع، Team ID، App IDs (staging وإنتاج)، Services ID لـ Sign in with Apple ومفتاح `.p8`، مفتاح APNs، وتفعيل الـ capabilities: Sign in with Apple وPush وAssociated Domains.
  - ملحوظة: قيم `IOS_APPLE_ID` و`IOS_APPLE_ID_STAGING` فاضية في إعدادات الـ Worker لحد ما الحساب يتفتح. مرتبط بـ PROD-08 (App Store Connect).
- [ ] **IOS-02 — اختبار التطبيق على iPhone حقيقي من MacBook** `[إنت + أنا]` ⚪
  - المطلوب: Mac عليه Xcode، iPhone متوصّل، توقيع بالحساب من IOS-01، وتشغيل المسارات الأساسية: الدخول، الحجز، الدفع، الإقامة، الإشعارات، الروابط.
  - ناتج عن: GA-06. بدونه ما نقدرش نقفل أي بند iOS تحت.
- [ ] **IOS-03 — App Check على iOS (App Attest)** `[أنا + إنت]` ⚪
  - المطلوب: تسجيل تطبيق iOS في مشروع Firebase للـ Staging ثم الإنتاج، `GoogleService-Info.plist`، تفعيل App Attest، وdebug provider للاختبار على Staging بنفس أسلوب Android.
  - ناتج عن: PROD-06. بدونه إرسال كود التأكيد من iOS هيفشل لما الإنفاذ يتفعّل.
- [ ] **IOS-04 — ربط Sign in with Apple في التطبيق واختباره** `[أنا + إنت]` ⚪
  - المطلوب: ضبط مزوّد Apple في Supabase (Services ID والمفتاح)، تفعيل الـ capability، تعديل التدفق في التطبيق، اختباره على جهاز حقيقي (IOS-02) بما فيه إخفاء الإيميل.
  - ناتج عن: GA-07. ملحوظة: App Store بيشترط Sign in with Apple طالما فيه دخول بجوجل.
- [ ] **IOS-05 — إشعارات iOS (APNs)** `[أنا + إنت]` ⚪
  - المطلوب: رفع مفتاح APNs لمشروع Firebase، تفعيل Push وBackground Modes، طلب الإذن في التطبيق، وتسجيل توكن الجهاز في الباك اند.
  - ناتج عن: PAY-05.
- [ ] **IOS-06 — روابط iOS (Universal Links)** `[أنا + إنت]` ⚪
  - الوضع: روابط التطبيق اتظبطت على Android بس.
  - المطلوب: ملف `apple-app-site-association` على الدومين (PROD-07)، Associated Domains في التطبيق، وملء `IOS_APPLE_ID(_STAGING)` على الـ Worker، واختبار فتح رابط من الرسائل والبريد.
  - ناتج عن: PROD-07. مرتبط بـ WEB-04 (استضافة الملف).
