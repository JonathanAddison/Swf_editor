# اصلاحیه FlashForge 1.4.3.5

- افزودن import صریح `android.content.Context` به `MainActivity.kt`؛ خطای `Unresolved reference: Context` و خطاهای آبشاری `contentResolver` و `Cursor` را برطرف می‌کند.
- حذف ویژگی منسوخ `android:extractNativeLibs` از Manifest. بسته‌بندی legacy همچنان از طریق `packaging.jniLibs.useLegacyPackaging = true` در Gradle تنظیم می‌شود.
- افزایش `versionName` به `1.4.3.5` و `versionCode` به `11`.
- سایر اصلاحات 1.4.3.4 حفظ شده‌اند.

## اعتبارسنجی
- اسکریپت‌های Python با unittest و py_compile بررسی شده‌اند.
- فایل Manifest به‌عنوان XML معتبر بررسی شده است.
- ZIP نهایی از نظر CRC و نبود فایل‌های bytecode پایتون بررسی شده است.
- ساخت کامل Android/Gradle در این محیط اجرا نشده؛ تأیید نهایی کامپایل باید در GitHub Actions انجام شود.
