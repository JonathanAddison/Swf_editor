# اصلاحات Build در FlashForge 1.4.3.3

این نسخه برای خطاهای گزارش‌شده در لاگ Build آماده شده است.

- `compileSdk` روی API `37.1` تنظیم شده است؛ `targetSdk` و `minSdk` تغییر نکرده‌اند.
- Workflow پلتفرم `platforms;android-37.1` و Build Tools `36.0.0` (پیش‌فرض AGP 9.3) را نصب می‌کند.
- وابستگی `org.apache.commons:commons-compress:1.28.0` به‌صورت صریح در Gradle نگه داشته شده است.
- import مستقیم `androidx.compose.foundation.layout.weight` حذف شده است؛ `weight` باید از Scope مربوط به Row/Column درون Composable قابل دسترسی باشد.
- کد استخراج TAR در تبدیل mode به `Int` صریح‌تر شده و `Path.isAbsolute()` را به‌شکل متد فراخوانی می‌کند.
- کد نسخهٔ برنامه به 1.4.3.3 / versionCode 9 ارتقا یافته است.

## تعارض کلاس‌های تکراری در مخزن موجود

لاگ ارسالی نشان می‌دهد `TreeNode`، `CodePreview`، `SearchHit` و `SearchResponse` هم در `ApiClient.kt` و هم در `As3TextOps.kt` تعریف شده‌اند. در برنامهٔ آفلاین FlashForge، این مدل‌ها فقط یک‌بار باید تعریف شوند. این ZIP فایل قدیمی `ApiClient.kt` را ندارد؛ بنابراین اگر به‌جای جایگزینی کامل پروژه، فایل‌ها را با یک مخزن قدیمی ادغام می‌کنید، تعریف‌های تکراری را از یکی از دو فایل حذف کنید. در نسخهٔ آفلاین حاضر، این چهار مدل فقط یک‌بار در `Models.kt` تعریف شده‌اند و `ApiClient.kt` قدیمی وجود ندارد.

## نکتهٔ آزمون

این بسته از نظر تغییرات فایل و ساختار ZIP بررسی شده، اما Build کامل Gradle/Android و اجرای APK روی دستگاه در این محیط انجام نشده است.
