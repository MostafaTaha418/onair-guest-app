# D-009 — تعديل الدستور (PATCH 2.2.0 → 2.2.1): تسجيل قراري الأعطال والدومين

- **التاريخ:** 1 ديسمبر 2026
- **الحالة:** **مسودة — مستني موافقة صاحب المشروع.** `.specify/memory/constitution.md` لسه متغيرش.
- **المصدر:** Spec Kit 008، T070
- **السبب:** القرارين اتحسموا ([D-005](D-005-crash-tool-crashlytics.md) و[D-006](D-006-deep-link-domain.md)) والدستور لسه بيقول إنهم مفتوحين.
- **نوع التعديل:** PATCH — توضيح بيسجل قرارين معتمدين، من غير تغيير في أي مبدأ.

## النص المقترح (قسم Technology Stack & Repository Constraints)

```diff
-- **Crash monitoring:** exactly one tool for this app, aligned with the team where possible.
-  TODO(CRASH_TOOL): Crashlytics or Sentry, to be decided with the team.
+- **Crash monitoring:** exactly one tool for this app, aligned with the team where possible:
+  Firebase Crashlytics, in each environment's Firebase project (decision D-005).
+- **Deep links:** `on-air.website`, claimed for the app's linkable paths only (decision D-006).
 - **Open decisions that MUST NOT be invented:** backend ownership (TODO(BACKEND_OWNERSHIP)),
-  deep-link domain (TODO(DEEP_LINK_DOMAIN)), numeral style (TODO(DIGITS)), Kashier return-URL
-  format and capabilities, support contact details, and the remaining items in Guest Plan §19.
+  numeral style (TODO(DIGITS)), Kashier return-URL format and capabilities, support contact
+  details, and the remaining items in Guest Plan §19.
```

## النص المقترح (Sync Impact Report وسطر الإصدار)

```text
Sync Impact Report (2.2.0 → 2.2.1, <تاريخ الموافقة>)
- Changed: Technology Stack. TODO(CRASH_TOOL) and TODO(DEEP_LINK_DOMAIN) replaced by the recorded
  decisions D-005 and D-006. No principle changed.
- Approved by: project owner (<تاريخ الموافقة>). Second-developer review: pending.
- Migration: none; the code already follows both decisions.
```

`**Version**: 2.2.1 | **Ratified**: 2026-10-26 | **Last Amended**: <تاريخ الموافقة>`

## المطلوب حسب Governance

- موافقة صاحب المشروع (القرارين بيمسّوا المنتج).
- مراجعة مطوّر تاني في الفريق. **لسه معلّقة كمان على تعديل 2.2.0.**

## حاجة منفصلة لسه معلّقة

[D-003](D-003-realtime-open-support-case.md) (السماح بـ Realtime على حالة دعم مفتوحة) لسه مسودة من 17 نوفمبر ومتطبقتش على الدستور. التعديل ده **مبيشملهاش**.
