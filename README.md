# Smart Wheelchair App — تطبيق الكرسي المتحرك الذكي

> **الحالة: مرحلة التصور — في انتظار تأكيد صاحب المشروع بندًا بندًا. لا يبدأ بناء البرنامج قبل التأكيد والتعديل.**
> Status: concept stage, awaiting owner confirmation. No app build before confirmation.

## الفكرة / Overview
تطبيق أندرويد (Flutter مقترح) للتحكم في كرسي متحرك ذكي ومراقبته: حركة، حساسات عوائق، بطارية وتنبيهات — والاتصال بالمتحكم عبر **USB Serial (OTG)** فقط، بدون Wi-Fi أو Bluetooth. قرارات الأمان (إيقاف العوائق والطوارئ) تعيش داخل المتحكم نفسه، لا في التطبيق وحده.

An Android app (Flutter proposed) to control and monitor a smart wheelchair: movement, obstacle sensors, battery and alerts — connected to the microcontroller over **USB Serial (OTG)** only, no Wi-Fi/Bluetooth. Safety decisions (obstacle stop, emergency stop) live in the microcontroller, never app-only.

## الشاشات / Screens
1. **Dashboard** — حالة الاتصال والنظام والبطارية والحساسات واتجاه الحركة.
2. **Control** — Joystick افتراضي + أزرار اتجاهات، Stop أحمر ضخم، حركة «امسك للتحرك».
3. **Sensors** — رسم علوي للكرسي ومسافات الاتجاهات الأربعة بألوان أمان.
4. **System & Battery** — بطارية وحالة USB/المتحكم/المحركات وسجل تنبيهات.

الهوية البصرية قريبة من موقع صاحب المشروع: كحلي داكن `#0B1F3A` + أزرق `#1E88E5` + نيون سماوي `#00C2FF`.

## المستندات / Docs
- [docs/REVIEW-AND-CONCEPT.md](docs/REVIEW-AND-CONCEPT.md) — المراجعة الشاملة والتصور وبنود التأكيد الـ13.
- [docs/PROTOCOL-DRAFT.md](docs/PROTOCOL-DRAFT.md) — مسودة بروتوكول الاتصال (DRAFT — تنتظر تأكيد فريق الهاردوير).

## طريقة شغل الفريق / Team workflow
- صاحب المشروع: صاحب قرار التأكيد والتعديل، وهو اللي هيبني البرنامج.
- Muse: تنسيق ومراجعة وجودة. Instinct: مراجعة UX ونصوص. Gemini: توليد بصري عند الحاجة. Antigravity: تنفيذ على جهاز صاحب المشروع.
- أي شغل يعدي على مراجعة الفريق (Muse + Instinct + Gemini) قبل الاعتماد.
- التسلسل: تأكيد البنود ← تعديل التصور ← نموذج بصري تفاعلي (شبه الموقع) للمراجعة ← بناء التطبيق بـ Mock Data ← ربط USB واختبار أمان بدون شخص على الكرسي أولًا.
