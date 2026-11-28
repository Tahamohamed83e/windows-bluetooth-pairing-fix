# Bluetooth Pairing Fix for Windows

سماعتك/جهاز البلوتوث بيظهر في القائمة بس مش بيتصل؟ الخطأ ده مش دايما في الهاردوير.

## الأعراض اللي بيحصلو
- `BTHUSB Event 16: The mutual authentication between the local Bluetooth adapter and a device ... failed`
- الجهاز بيظهر في **Add a device** وبعدين بيقول `Couldn't connect. Try connecting again.`
- أكتر من جهاز بيفشل (AirPods / iPhone / سماعة تانية) → المشكلة من الكمبيوتر، مش من الجهاز.

## السبب اللي اتلاقي
خدمتا Windows دول كانوا شغّالين بحساب **LocalSystem** بدل **LocalService**:

- `bthserv` — Bluetooth Support Service
- `BTAGService` — Bluetooth Audio Gateway Service

ده بيخلي المصادقة (pairing handshake) تفشل مع أي جهاز. قبل كده كان المحول نفسه معطّل (Code 22) وكان فيه مفاتيح اقتران قديمة كمان.

## الحل — شغّل بالترتيب (كلهم Run as administrator)

1. **`enable-bluetooth-adapter.cmd`** — لو المحول معطّل (Code 22). بيفعّل أي Bluetooth adapter معطّل تلقائيا.
2. **`reset-bluetooth-pairings.cmd`** — اختياري، لو فيه مفاتيح قديمة. ⚠️ بيمسح **كل** الأجهزة المقترنة.
3. **`fix-bluetooth-service-logon.cmd`** — الحل الأساسي: بيضبط الحسابين على `NT AUTHORITY\LocalService` في الريجستري ويعمل restart للخدمات.
4. **Restart كامل للكمبيوتر**، وبعدين اقترن السماعة. اطفئ البلوتوث من الموبايل وقت الاقتران، وخلّي السماعة في وضع Pairing.

## تحقق سريع

```powershell
Get-WmiObject Win32_Service bthserv | Select-Object Name,StartName,State
```

المفروض يطلع:

```text
bthserv  NT AUTHORITY\LocalService  Running
```

## ملفات إضافية

داخل `extras/` في سكربتات لتحسين سرعة الواي فاي وتأخير الـ DNS (مش جزء من مشكلة البلوتوث).

---

## English quick version

If Windows finds a Bluetooth device but pairing always fails with **BTHUSB Event 16**, check the logon account of `bthserv` and `BTAGService`. They must run as **LocalService**, not LocalSystem.

1. Run `enable-bluetooth-adapter.cmd` as admin (fixes Code 22).
2. Optionally run `reset-bluetooth-pairings.cmd` as admin (clears all pairings).
3. Run `fix-bluetooth-service-logon.cmd` as admin (the actual fix).
4. Full reboot, then pair with the phone's Bluetooth off.

Verify with `Get-WmiObject Win32_Service bthserv`.

## License

MIT — use it, change it, share it.
