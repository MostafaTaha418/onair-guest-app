# D-007 — توزيع الـ Pilot وبيئته وحساب المراجِع

- **التاريخ:** 1 ديسمبر 2026 (القرارات من جلسة توضيح 29 نوفمبر 2026)
- **الحالة:** معتمد — إجابات صاحب المشروع في `specs/008-guest-pilot-readiness/spec.md` (Clarifications)
- **المصدر:** Spec Kit 008، FR-016 وFR-031 وFR-033a وFR-038

## القرار

1. **قناة التوزيع:** مسارات الاختبار في المتاجر بس — Google Play Closed testing (المسار `pilot`) وTestFlight (المجموعة الخارجية `pilot`) لضيوف مدعوين. **مفيش نشر عام** في المرحلة دي.
2. **بيئة نسخة الـ Pilot:** **Production** (Supabase حقيقي وKashier حقيقي وFirebase الإنتاج). Staging للتجارب واختبارات العزل والفحص قبل الإصدار بس.
3. **مصدر النسخة:** CI بس، من `main`، بـ `production-release.yml` ([`docs/ci.md`](../ci.md#production-release)). مفيش مفاتيح توقيع أو ملفات بيئة في المستودع.
4. **حساب المراجِع:** حساب واحد على Production بالبريد وكلمة المرور، رقمه متأكد من السيرفر، **والدفع مرفوض له من السيرفر**. التطبيق مفيهوش أي تخطي أو حالة خاصة للمراجِع. التفاصيل في [`reviewer-account.md`](../release/reviewer-account.md).

## مستني

P1 وP2 (الإنتاج)، P3 (الحساب)، P7 (حسابات المتاجر) — `contracts/pilot-external-deltas.md`.
