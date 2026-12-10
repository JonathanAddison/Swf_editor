# اصلاحات FlashForge 1.5.0 — موتور مستقیم FFDec

- رابط کاربری Compose، مدیریت پروژه، درخت AS3، جست‌وجو، ویرایشگر، Draft و Replace All از FlashForge حفظ شدند.
- اجرای FFDec CLI از طریق Debian + PRoot + OpenJDK حذف شد.
- موتور جدید از کلاس‌های Java خود FFDec استفاده می‌کند و شیء SWF را از فایل منبع اصلی می‌سازد.
- Workflow به دانلود و pin کردن FFDec 26.6.0، کامپایل Stubهای محدود AWT و تولید `ffdec-all.jar` تغییر کرد.
- اعتبارسنجی APK اصلاح شد: نسخهٔ قبلی هر فایل `lib/<abi>/*.so` را خطا می‌دانست و در نتیجه کتابخانهٔ AndroidX به نام `libandroidx.graphics.path.so` را اشتباهاً رد می‌کرد. بررسی جدید فقط مسیرهای rootfs و نام کتابخانه‌های مشخص PRoot را رد می‌کند و کتابخانه‌های JNI معتبر اندروید را گزارش می‌دهد. Debug و Release هر دو بررسی می‌شوند؛ Artifactها پیش از بررسی بارگذاری می‌شوند تا در صورت شکست بررسی نیز برای عیب‌یابی در دسترس باشند.
- Workflow مسیرهای تو در توی JAR را حفظ می‌کند تا فایل‌های هم‌نام روی هم نوشته نشوند؛ License/Noticeهای بالادستی را نیز در assets می‌گذارد. کنترل کلاس‌های لازم با API واقعی FFDec 26.6.0 هماهنگ شد؛ `ScriptExporter` شرط لازم نیست و خروج AS3 از `ScriptPack.export()` استفاده می‌کند.
- MultiDex برای مجموعهٔ کلاس‌های FFDec فعال شد؛ `minSdk 26` نیاز به کتابخانهٔ MultiDex جداگانه ندارد.
- ادغام JAR اکنون `META-INF/services` را ادغام می‌کند، به ترتیب اولویت duplicate classها را گزارش می‌دهد و امضاها، multi-release classها و `module-info.class` را حذف می‌کند.
- Build از `source.swf` اصلی انجام می‌شود؛ هش SHA-256 خروجی AS3 اولیه نگه داشته می‌شود تا Build بدون تغییر، بی‌جهت Import اجرا نکند.
- بعد از Import، تگ‌های والد ABC و خود شیء SWF صریحاً modified علامت‌گذاری می‌شوند؛ سپس SWF خروجی مجدداً توسط FFDec باز می‌شود تا خروجی ناقص یا غیرقابل‌خواندن رد شود.
- تراکنش Replace All در rollback خطاها را پنهان نمی‌کند و مسیر Backupهای بازیابی‌نشده را گزارش می‌دهد.
- Gradle به AGP 9.3.3 و API 37.1 تنظیم شد؛ یک APK واحد بدون ABI flavor ساخته می‌شود و Debian/PRoot/Linux native runtime در آن قرار نمی‌گیرد. کتابخانه‌های JNI مخصوص Android که وابستگی‌های Android لازم دارند، مجازند.

## اعتبارسنجی انجام‌شده در محیط نویسندگی

- سورس `LocalFfdecEngine.kt` همراه `Models.kt` و `As3TextOps.kt` با Kotlin CLI نسخهٔ 1.9.0 و Stubهای حداقلی Android کامپایل شد. این فقط بررسی نحوی/قراردادی در این محیط است و جایگزین کامپایل Gradle با Kotlin 2.5.0 نیست.
- یک API ساختگی FFDec برای آزمون قرارداد اتصال استفاده شد؛ بازکردن پروژه، Export، Draft، Save، Search، Search Within Results، Replace All، ردکردن مسیر traversal و symlink، مهاجرت snapshot قدیمی، Import، علامت‌گذاری ABC/SWF، بازخوانی خروجی، Build قطعی و Build بدون تغییر بررسی شدند. این آزمون، FFDec واقعی را اجرا نمی‌کند.
- تست‌های Python ادغام JAR و اعتبارسنجی APK اجرا شدند؛ همچنین `py_compile`، parse کردن YAML، `bash -n` برای بلوک‌های shell در Workflow، کامپایل Stubهای AWT با `javac --release 8` و parse کردن AndroidManifest اجرا شدند.
- ساخت APK با Gradle/Android SDK و اجرای FFDec واقعی در این محیط انجام نشده است؛ نتیجهٔ GitHub Actions و تست دستگاه برای تأیید نهایی لازم است.
- Kotlin Compose Compiler 2.5.0 رسماً تا Gradle 9.8.1 به‌طور کامل پشتیبانی شده؛ Workflow از Gradle 9.9.3 برای دریافت اصلاحیه‌های امنیتی 9.9.1/9.9.2 استفاده می‌کند. مستندات Kotlin استفاده از Gradle جدیدتر را ممکن می‌دانند، اما تضمین نمی‌کنند همهٔ قابلیت‌ها بدون هشدار کار کنند؛ بنابراین تأیید این ترکیب در CI ضروری است.
