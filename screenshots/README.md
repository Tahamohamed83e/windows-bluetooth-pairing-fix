# Evidence images

المجلد ده فيه نوعين من الأدلة من جهاز الاختبار:

## لقطات شاشة حقيقية (Real screenshots)

- `airpods-connected-after.png` — **أقوى دليل**: إعدادات Windows → Bluetooth & devices، و`Taha's AirPods` ظاهرة بحالة **Connected mic, audio** بعد الإصلاح. الجهاز ظاهر كمان كـ `Discoverable as "T2"`.
- `opencode-diagnosis.png` — جلسة **OpenCode** اللي عملت التشخيص: مقارنة `LocalSystem` / `LocalService`، أحداث `BTHUSB Event 16`، وخدمات `bthserv` (Bluetooth Support Service)، `BTAGService` (Bluetooth Audio Gateway)، و`BthAvctpSvc`، مع الإشارة لتشغيل `fix-bt-service-logon.cmd` كـ Run as administrator.
  > ملاحظة: الاسم الظاهر في الصورة هو الاسم القديم وقت التشخيص. في الريبو اتوحّد الاسم إلى `fix-bluetooth-service-logon.cmd` / `.ps1`، واتصلّح الـ launcher اللي كان بيشير للاسم القديم.

## صور معروضة من اللوجات (Rendered from logs)

الصور دول **معروضة من اللوجات الحقيقية** اللي اتقرأت من جهاز الاختبار — مش لقطة شاشة لواجهة Event Viewer:

- `event16-before.png` — أحداث `BTHUSB 16` قبل الإصلاح.
- `services-after.png` — حالة حسابات الخدمات بعد الإصلاح.

لو عندك لقطة شاشة حقيقية إضافية من Event Viewer أو Device Manager، ضعها في المجلد ده بصيغة `.png` واربطها من الـ README الرئيسي.
