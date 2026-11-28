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

## أدلة من التشخيص (Evidence)

### لقطات شاشة حقيقية من جهاز الاختبار

**بعد الإصلاح — السماعة متصلة فعلاً:** إعدادات Windows → Bluetooth & devices فيه `Taha's AirPods` بحالة **Connected (mic, audio)**.

![AirPods connected in Windows Settings](screenshots/airpods-connected-after.png)

**جلسة التشخيص على OpenCode:** كانت بتقرأ الحدث `BTHUSB Event 16` وتقارن `LocalSystem` بـ `LocalService` لخدمات `bthserv` / `BTAGService` / `BthAvctpSvc`.

![OpenCode diagnosis session](screenshots/opencode-diagnosis.png)

### صور معروضة من اللوجات الحقيقية

![BTHUSB Event 16 before fix](screenshots/event16-before.png)

![Service logon accounts after fix](screenshots/services-after.png)

> ملفات المصدر والتفاصيل داخل [`screenshots/`](screenshots/README.md).

## الحل — شغّل بالترتيب (كلهم Run as administrator)

1. **`enable-bluetooth-adapter.cmd`** — لو المحول معطّل (Code 22). بيفعّل أي Bluetooth adapter معطّل تلقائيا.
2. **`reset-bluetooth-pairings.cmd`** — اختياري، لو فيه مفاتيح قديمة.
   ⚠️ **خطر:** السكربت ده بيمسح **كل** بيانات اقتران البلوتوث على الكمبيوتر — مش الجهاز اللي عندك بس. هتحتاج تعمل Pair لكل الأجهزة من جديد. بيطلب كتابة `YES` قبل ما يكمل، **ويصدّر مفاتيح `Keys` و`Devices` كملفات `.reg` في `backups/` قبل الحذف**. الأخطاء كلها ظاهرة — مفيش `>nul 2>&1` يخبيها، ومفيش استخدام لـ `takeown`/`icacls` على الريجستري (أدوات ملفات مش مفاتيح ريجستري).
3. **`fix-bluetooth-service-logon.cmd`** — الحل الأساسي: بياخد **Backup** لقيم `ObjectName` القديمة في مجلد `backups/`، وبعدين بيضبط الحسابين على `NT AUTHORITY\LocalService` ويعمل restart للخدمات. الـ `.cmd` بيتأكد إن ملف الـ `.ps1` موجود قبل ما يشغّله.
4. **Restart كامل للكمبيوتر**، وبعدين اقترن السماعة. اطفئ البلوتوث من الموبايل وقت الاقتران، وخلّي السماعة في وضع Pairing.

## تحقق سريع

```powershell
Get-CimInstance Win32_Service -Filter "Name='bthserv'" |
  Select-Object Name, StartName, State

Get-CimInstance Win32_Service -Filter "Name='BTAGService'" |
  Select-Object Name, StartName, State
```

المفروض يطلع:

```text
Name        StartName                 State
----        ---------                 -----
bthserv     NT AUTHORITY\LocalService Running

Name        StartName                 State
----        ---------                 -----
BTAGService NT AUTHORITY\LocalService Running
```

## التراجع (Rollback)

فيه نوعين من التراجع، وكلهم بيشتغلوا من `backups/`:

| اللي تحب ترجّعه | الأمر | بيرجّع إيه |
|---|---|---|
| حسابات الخدمات | `rollback-bluetooth-service-logon.cmd` | أحدث `ObjectName-backup-*.txt` → `bthserv` و`BTAGService` |
| مفاتيح الاقتران | `restore-bluetooth-pairings.cmd` | أحدث مجموعة `pairings-*.reg` (المفاتيح + الأجهزة مع بعض) |

السكربتات بيعرضوا كل الأخطاء، ولو مفيش Backup بيقولوا لك بدل ما يفشلوا في صمت.

## معلومات الاختبار (Testing Information)

| العنصر | القيمة |
|---|---|
| Windows version (as reported) | `Windows 10 Home Single Language` |
| OS build | `26300` |
| Bluetooth/Wi‑Fi adapter | `MediaTek MT7921 Wi‑Fi 6 802.11ax PCIe Adapter` |
| Bluetooth USB ID | `USB\VID_13D3&PID_3567&MI_00` |
| Bluetooth driver | `mtkbtfilter.inf` (oem75.inf), `1.1037.0.433` |
| Wi‑Fi driver | `3.0.1.1325` |
| قبل الإصلاح | المحول معطّل (Code 22)، وبعد تفعيله فشل الاقتران بـ `BTHUSB Event 16` لكل من AirPods وiPhone؛ خدمتا `bthserv`/`BTAGService` بـ `LocalSystem` |
| بعد الإصلاح | الحسابان بقوا `NT AUTHORITY\LocalService`، بعد Restart اتصلت AirPods وشغلت بشكل طبيعي |
| اختبار على أجهزة أخرى | ❌ لسه — اتاختبر على جهاز واحد بس. لو جربته على جهاز تاني، اعمل Issue بالنتائج. |

## ملفات إضافية

داخل `extras/` في سكربتات لتحسين سرعة الواي فاي وتأخير الـ DNS (مش جزء من مشكلة البلوتوث).

---

## English quick version

If Windows finds a Bluetooth device but pairing always fails with **BTHUSB Event 16**, check the logon account of `bthserv` and `BTAGService`. They must run as **LocalService**, not LocalSystem.

1. Run `enable-bluetooth-adapter.cmd` as admin (fixes Code 22).
2. Optionally run `reset-bluetooth-pairings.cmd` as admin. ⚠️ This clears **all** pairings, not just the broken device. It exports both registry keys to `backups/*.reg` first, shows every error, and does **not** use `takeown`/`icacls` on the registry.
3. Run `fix-bluetooth-service-logon.cmd` as admin. It backs up the old `ObjectName` values first, then applies the fix.
4. Full reboot, then pair with the phone's Bluetooth off.

Verify with:

```powershell
Get-CimInstance Win32_Service -Filter "Name='bthserv'" | Select-Object Name,StartName,State
Get-CimInstance Win32_Service -Filter "Name='BTAGService'" | Select-Object Name,StartName,State
```

Rollback service accounts with `rollback-bluetooth-service-logon.cmd`, or restore pairing keys with `restore-bluetooth-pairings.cmd` (both use the latest files in `backups/`).

Tested on one machine only — see the table above for versions.

## License

MIT — use it, change it, share it.
