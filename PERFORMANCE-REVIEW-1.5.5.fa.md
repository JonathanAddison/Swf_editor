# گزارش بازبینی عملکرد FlashForge 1.5.5

## دامنه

بازبینی بر کل سورس موجود در بستهٔ 1.5.4 انجام شد: رابط Compose، ویرایشگر، عملیات متنی AS3، مسیر Search و Replace، موتور FFDec، Reflection bridge و workflow ساخت. هدف کاهش کار اضافی، تخصیص حافظه و فشار Main Thread بود، بدون حذف قابلیت‌های پروژه یا اضافه‌کردن موازی‌سازی ناایمن به FFDec.

## یافته‌های اصلی و اصلاح

| ناحیه | هزینهٔ مشاهده‌شده در سورس قبلی | اصلاح |
|---|---|---|
| Compose / ویرایشگر | متن هر keystroke در state سطح FlashForgeApp بود و باعث invalidation صفحهٔ اصلی می‌شد | انتقال متن به `EditorTextState` و جداسازی `DraftAutosaver`؛ والد فقط dirty flag را می‌خواند |
| ورودی‌های Search / Find | تایپ Query و Filter نیز root composition را invalidate می‌کرد و Find می‌توانست روی Main کل سند را درجا اسکن کند | انتقال Queryها به state holderهای مستقل؛ debounce ۱۲۰ms و محاسبهٔ Offset/Line count روی `Dispatchers.Default` |
| Find و Replace ویرایشگر | Matchهای پرتعداد به صورت List شیء و سپس دوباره به TextRange تبدیل می‌شدند | ذخیرهٔ Offsetها در `IntArray` و جایگزینی مستقیم بر اساس Offset |
| Syntax highlighting | Lexer کامل روی Main اجرا و برای tokenها substring/Span تولید می‌کرد؛ روی هر keystroke هزینهٔ زیادی داشت | نمایش موقت ساده حین تایپ؛ آماده‌سازی snapshot روی `Dispatchers.Default` پس از ۱۸۰ms مکث؛ سقف ۹۶ هزار نویسه و cache تک‌سندی |
| Line count | `content.lines()` در render، فهرست کامل خطوط می‌ساخت | شمارش سادهٔ newline در یک پاس و cache بر اساس content |
| Search | تخصیص `text.split('
')` و اسکن مجدد تک‌تک خطوط حتی پس از پر شدن previewها | شمارش occurrenceها بدون ساخت Match list؛ جمع‌آوری preview محدود و مرحله‌ای بدون split |
| Semantic validation / file hashes | نگه‌داری List توکن‌ها، رشتهٔ join‌شده، بافر تازه و Formatter برای هر بایت Hash | توکن‌سازی جریانی SHA-256؛ بافر ۶۴KiB thread-local و تبدیل Hex با lookup جدول کاراکتر |
| FFDec Reflection | owner.methods و mapArguments در comparator و برای کلاس‌های متعدد مرتباً اجرا می‌شد | cache متد/فیلد؛ map آرگومان هر overload فقط یک‌بار در هر resolve |
| UI progress | callback پیشرفت برای هر کلاس Export به Main Looper ارسال می‌شد | حداکثر حدود 4 callback در ثانیه، به‌علاوهٔ اولین/آخرین کلاس |
| Heap reclaim | GC نرم می‌توانست هر چهار کلاس تکرار شود | فاصلهٔ حداقل 8 کلاس؛ آستانهٔ بحرانی همچنان GC فوری را مجاز می‌کند |

## رفتارهای حفظ‌شده

- پردازش SWF همچنان روی کتابخانهٔ FFDec داخلی انجام می‌شود.
- مدل SWF/ABC برای Export فقط یک بار Parse می‌شود و کلاس‌ها ترتیبی صادر می‌شوند.
- فایل `source.swf` اصلی و مسیر Build تراکنشی حفظ می‌شوند.
- سیاست‌های اعتبارسنجی Import و semantic fingerprint حذف نشده‌اند.
- ذخیرهٔ پیش‌نویس همچنان با تأخیر 650ms و ذخیرهٔ اتمیک انجام می‌شود.
- محدودیت‌های 100 MiB برای SWF و 3 MiB برای فایل متنی و سقف previewها حفظ شده‌اند.

## تست‌های اضافه‌شده

- شمارش non-overlap و جست‌وجوی case-insensitive در محدودهٔ متن.
- تطبیق primitive offsets با replace-all و count.
- قراردادهای جداسازی state ویرایشگر از والد Compose.
- قرارداد خاموش‌شدن syntax highlighting برای سند بزرگ.
- جلوگیری از split تمام فایل در Search.
- جداسازی state مربوط به ورودی‌های Search/Find و تأیید debounce محاسبات Find/line-count خارج از Main.
- اجرای Lexer به‌صورت تأخیری روی نخ پس‌زمینه و بررسی fallback متن ساده تا آماده‌شدن نتیجه.
- انتقال ساخت SearchTree و Flatten درخت‌های پروژه/جست‌وجو به نخ پس‌زمینه.
- throttle پیشرفت/GC و cache کردن metadata بازتابی FFDec.

## اعتبارسنجی این بسته

- تست‌های Python: `۴۰ تست Python` در این بازبینی با موفقیت اجرا شدند؛ دستور کامل: `python -m unittest discover -s scripts -p 'test_*.py' -v`.
- تست‌های JVM تعریف‌شده: `As3TextOpsTest`, `WorkspaceTreeTest`, `EditorTextStateTest`.
- Build کامل Gradle، بسته‌بندی FFDec JAR، D8/APK و آزمون روی دستگاه به‌دلیل نبود Android SDK/Gradle/JAR رسمی در محیط انجام نشده است. بنابراین ادعای «بالاترین سرعت» یا تأیید نبود ANR روی همهٔ گوشی‌ها نمی‌شود؛ اندازه‌گیری واقعی باید روی همان SWF و گوشی انجام شود.

## چک‌لیست پیش از انتشار

1. اجرای GitHub Actions تا مرحلهٔ assembleDebug و assembleRelease.
2. بازکردن SWF دارای حداقل چندصد ScriptPack و ثبت زمان Parse/Index/Export و تعداد GC.
3. تایپ سریع در فایل‌های AS3 با اندازه‌های 50 KiB، 100 KiB، 1 MiB و نزدیک سقف 3 MiB.
4. جست‌وجوی تک‌حرفی و پرتکرار، Find/Next/Replace All و بررسی مصرف Heap.
5. خروج از Editor، بازگشت از Search/Tree، kill process و بازیابی draft.
6. Build کد تغییرکرده و تطبیق semantic fingerprint.
7. اجرای تست روی دستگاه کم‌حافظه و دستگاه جدیدتر، ثبت Perfetto/Android Studio profiler و مقایسهٔ ANR/GC.
