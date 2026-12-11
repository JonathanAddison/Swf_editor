# وابستگی‌های شخص ثالث FlashForge 1.5.0

| جزء | نسخه/منبع | توضیح |
|---|---|---|
| JPEXS FFDec application | 26.6.0 | بخش برنامهٔ FFDec در upstream تحت GPL-3.0-or-later است. |
| JPEXS FFDec library | 26.6.0 | کتابخانهٔ FFDec در upstream تحت LGPL-3.0-or-later است. این Workflow فایل‌های JAR توزیع رسمی را ادغام می‌کند؛ پیش از انتشار APK، دقیقاً مشخص کن کدام اجزا در خروجی نهایی مانده‌اند و الزامات مجوز متناظر را رعایت کن. |
| AWT compatibility stubs | FlashForge tools | Stubهای محدود `java.awt.Color`، `java.awt.Point` و `java.awt.Dimension`؛ کد منبع آن‌ها در `tools/awt-stubs/src` موجود است. |
| AndroidX Activity / Compose | مقادیر pin‌شده در Gradle | Apache-2.0؛ metadata و مجوزهای dependencyهای Gradle باید در توزیع حفظ شوند. |
| JUnit | 4.13.2 | EPL-1.0؛ فقط dependency تست. |

## ملاحظات توزیع

- FFDec به‌صورت یک JAR ادغام‌شده در APK کامپایل می‌شود. ادغام فنی JARها، تعهدات مجوزی upstream را حذف یا تغییر نمی‌دهد.
- Workflow فایل‌های License/Notice بالادستی را در `assets/third_party/ffdec/` و اعلان‌های داخل JARها را در `META-INF/third-party/` حفظ می‌کند. سورس متناظر FFDec از مخزن رسمی upstream در دسترس است: `https://github.com/jindrapetrik/jpexs-decompiler`.
- اسکریپت ادغام امضاهای JAR و metadataهای غیرضروری را از ورودی نهایی حذف می‌کند؛ این کار امضای ناشر upstream محسوب نمی‌شود. در انتشار عمومی، مجوزها، اعلان‌های کپی‌رایت و سورس متناظر را مطابق شرایط هر وابستگی ارائه کن.
- Stubهای AWT جایگزین‌های محدود برای سازگاری هستند و نباید به‌عنوان پیاده‌سازی کامل Java AWT معرفی شوند.
