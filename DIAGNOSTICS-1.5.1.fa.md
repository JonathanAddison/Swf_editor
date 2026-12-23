# گزارش‌گیری تشخیصی FlashForge 1.5.2

## مسیر ذخیره

- Android 10+: `Downloads/FlashForge/FlashForge-YYYYMMDD-HHMMSS.log`
- Android 8/9: همان مسیر پس از تأیید مجوز ذخیره‌سازی عمومی؛ در غیر این صورت نسخهٔ خصوصی برنامه نگه‌داری می‌شود.
- نسخهٔ داخلی: `files/flashforge/diagnostics/`

## رویدادهای بازکردن SWF

1. `SWF_OPEN_REQUEST` و `SWF_OPEN_DOCUMENT`: انتخاب سند و نام فایل.
2. `SWF_OPEN_STAGE`: نام هر مرحله.
3. `SWF_COPY_COMPLETE`: حجم کپی‌شده.
4. `SWF_VALIDATED`: امضای فایل و اندازه.
5. `SWF_PARSE_COMPLETE`: زمان Parser FFDec.
6. `SWF_AS3_INDEX_COMPLETE`: تعداد ScriptPackها.
7. `SWF_CLASS_INDEX_PROGRESS` و `SWF_EXPORT_PROGRESS`: پیشرفت ایندکس و Export.
8. `SWF_EXPORT_COMPLETE`: تعداد فایل‌های AS3 و خلاصهٔ گزارش Export.
9. `SWF_OPEN_SUCCESS` یا `SWF_OPEN_FAILED`: نتیجه و زمان کل.
10. `SWF_OPEN_STILL_RUNNING`: مرحله‌ای که بیش از ۲۰ ثانیه ادامه یافته است.

## Crash و توقف ناگهانی

- `FATAL` خطای Uncaught جاوا را با Stack Trace ثبت می‌کند.
- در Android 11+ رویدادهای تاریخی `ApplicationExitInfo` شامل `ANR`، `JAVA_CRASH`، `NATIVE_CRASH`، `LOW_MEMORY` و Signal در اجرای بعدی جمع‌آوری می‌شوند؛ Trace سیستمی در صورت ارائهٔ Android ذخیره خواهد شد.
- `RECOVERY` نشان می‌دهد پردازش قبلی هنگام عملیات SWF پایان عادی نداشته است. این نشانگر به‌تنهایی اثبات Crash نیست؛ Force Stop یا خاتمه از طرف سیستم نیز همین اثر را دارد.

گزارش‌ها شامل بایت‌های SWF یا متن اسکریپت‌ها نیستند. فایل گزارش را می‌توان از Downloads/FlashForge برای تحلیل ارسال کرد.


## رویدادهای حافظه در نسخهٔ 1.5.2

- `SWF_EXPORT_PLAN`: تعداد کلاس‌ها، اندازهٔ دسته و سقف Heap.
- `SWF_EXPORT_BATCH_BEGIN` و `SWF_EXPORT_BATCH_MODEL_READY`: محدودهٔ Batch، زمان Parse و مصرف Heap.
- `SWF_EXPORT_BATCH_COMPLETE`: تعداد خروجی موفق، fallback و کلاس ناموفق.
- `SWF_EXPORT_BATCH_OOM`: Batch شکست‌خورده و اقدام split یا skip برای کلاس منفرد.
