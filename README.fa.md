# FlashForge 1.4.3.5 — میزکار آفلاین ActionScript 3 و SWF

**معماری این نسخه محلی است:** APK شامل FFDec CLI، یک JRE لینوکسی، rootfs دبیان و لانچر native مبتنی بر PRoot است. برای پردازش SWF به VPS، API، نصب Termux جداگانه یا دسترسی root نیاز نیست. فایل‌ها و کدهای SWF از دستگاه خارج نمی‌شوند.

## معماری اجرا

```text
FlashForge APK
├── Kotlin + Jetpack Compose UI
├── LocalFfdecEngine
│   ├── Project storage (app-private files)
│   ├── Safe AS3 editor/search/replace
│   └── Process supervisor + runtime verifier
├── Android native libraries (per ABI)
│   ├── Termux PRoot 5.1.107.104
│   ├── PRoot loader
│   ├── libtalloc
│   └── libandroid-shmem
└── Bundled Linux rootfs (per ABI)
    ├── Debian userland
    ├── Debian OpenJDK 21 JRE (armhf/arm64/amd64)
    ├── Xvfb + fonts + AWT/X11 dependencies
    └── JPEXS FFDec 26.6.0 CLI
```

این راهکار FFDec را به ART/Dalvik تبدیل نمی‌کند؛ یک محیط Linux واقعی و کوچک را داخل sandbox فایل‌های خود اپ اجرا می‌کند. PRoot فقط لایهٔ سازگاری user-space است و sandbox امنیتی مجزا محسوب نمی‌شود؛ پردازهٔ مهمان همان UID و دسترسی‌های Android خود برنامه را دارد. لانچر و loader در `nativeLibraryDir` قرار می‌گیرند و از آنجا اجرا می‌شوند تا با محدودیت W^X اندرویدهای جدید سازگار باشند. محیط میزبان PRoot حداقلی است؛ وابستگی‌های پویا مثل `libproot.so` و کتابخانه‌های همراه با `DT_RUNPATH=$ORIGIN` از همان پوشهٔ `nativeLibraryDir` بارگذاری می‌شوند؛ loader کوچک PRoot عمداً static است و نباید RUNPATH یا وابستگی پویا داشته باشد. هیچ `LD_LIBRARY_PATH` اندرویدی به محیط glibc مهمان نشت نمی‌کند.

نسخهٔ stable FFDec روی `26.6.0` pin شده است. نسخهٔ PRoot روی `5.1.107.104` pin شده است. فایل `.deb` فقط وقتی استخراج می‌شود که نام بسته، نسخه، معماری، مسیر و SHA-256 آن با رکورد همان معماری در `Packages.gz` مخزن Termux مطابقت داشته باشد. این تطبیق به‌همراه HTTPS انجام می‌شود؛ امضای OpenPGP فایل Release به‌صورت مستقل در این workflow verify نمی‌شود و نباید آن را معادل اعتبارسنجی کامل زنجیرهٔ امضای APT دانست. محیط پایهٔ Linux از Debian Trixie و بستهٔ `openjdk-21-jre` استفاده می‌کند؛ این بسته برای معماری `armhf` نیز موجود است و به همین دلیل rootfs سی‌ودو بیتی ARM واقعاً 32-bit ساخته می‌شود. فرمان‌های استخراج و واردسازی با CLI رسمی FFDec هماهنگ شده‌اند: `-export script` و `-importScript`. لانچر از `--link2symlink` و `--sysvipc` برای سازگاری فایل‌سیستم/IPC اندروید و `--kill-on-exit` برای پاک‌سازی پردازه‌های فرزند استفاده می‌کند.

## قابلیت‌ها

- بازکردن SWF از Storage Access Framework و کپی امن آن به فضای خصوصی اپ
- استخراج واقعی ActionScript با FFDec CLI محلی
- درخت `scripts/`، پکیج‌ها و کلاس‌ها
- جست‌وجوی literal در تمام فایل‌های AS3 با پیش‌نمایش خط تطبیق و یک خط قبل/بعد آن
- فیلتر دوباره روی متن کامل فایل‌های نتایج جست‌وجوی اول
- Replace All فقط روی فایل‌های نتایج فیلترشده، با staging و rollback در خطای commit
- ویرایشگر AS3 با جست‌وجو، شمارنده، Previous/Next، Replace Current، Replace All و تشخیص تغییرات ذخیره‌نشده
- ذخیرهٔ فایل AS3 به‌صورت atomic
- بازسازی SWF با FFDec و اعتبارسنجی امضای خروجی FWS/CWS/ZWS
- پردازش سریالی FFDec و محدودیت زمان برای جلوگیری از اجرای هم‌زمان فرمان‌های سنگین

## ساخت APK با GitHub Actions

این پروژه سه APK جدا می‌سازد تا هر APK فقط runtime سازگار با ABI خودش را حمل کند:

| Artifact | معماری | دستگاه هدف |
|---|---|---|
| `FlashForge-arm32-debug-offline` | `armeabi-v7a` / Termux `arm` / Debian `armhf` | گوشی‌های ARM سی‌ودو بیتی |
| `FlashForge-arm64-debug-offline` | `arm64-v8a` / Debian `arm64` | گوشی‌های ARM شصت‌وچهار بیتی |
| `FlashForge-x64-debug-offline` | `x86_64` / Debian `amd64` | شبیه‌سازها و دستگاه‌های Android x86_64 |

1. ZIP پروژه را Extract کن.
2. محتویات پوشهٔ `flashforge` را در ریشهٔ یک GitHub Repository قرار بده.
3. روی شاخهٔ `main` Push کن.
4. از تب **Actions** اجرای `Build FlashForge Offline APKs` را باز کن.
5. از Artifacts، برای گوشی 32 بیتی خودت دقیقاً `FlashForge-arm32-debug-offline` را دانلود کن؛ فایل‌های `arm64` و `x64` روی گوشی ARM 32-bit نصب/اجرا نمی‌شوند.

در CI، Docker Buildx برای معماری همان APK یک rootfs می‌سازد؛ برای گوشی 32 بیتی، پلتفرم `linux/arm/v7` به Debian `armhf` و Java 21 سی‌ودو بیتی منتهی می‌شود. بسته‌های native از endpoint رسمی CDN مخزن Termux دریافت می‌شوند. سپس اسکریپت `scripts/fetch_termux_native.py` بسته‌های PRoot، `libtalloc` و `libandroid-shmem` را با نسخهٔ دقیق pin‌شده از مخزن رسمی Termux دریافت می‌کند و SHA-256 هر بسته را با فیلد SHA256 در Packages index مخصوص همان معماری تطبیق می‌دهد؛ نسخه و نام فایل نیز pin هستند. این کنترل از دانلود فایل با نام مشابه و معماری اشتباه جلوگیری می‌کند. runtime به assets و jniLibs همان flavor اضافه شده و بعد APK ساخته می‌شود.

**نیازمندی SDK برای کامپایل:** این نسخه برای هماهنگی با نسخه‌های Compose/AndroidX فعلی روی `compileSdk 37.1` ساخته می‌شود و Workflow دقیقاً `platforms;android-37.1` و `build-tools;36.0.0` (نسخهٔ پیش‌فرض AGP 9.3) را نصب می‌کند. `targetSdk` همچنان 35 و `minSdk` همچنان 26 است؛ بالا بردن compileSdk به معنی حذف پشتیبانی گوشی‌های قدیمی نیست.

**ساخت دستی صرفاً با `gradle assemble` کامل نیست:** ابتدا باید rootfs، manifest و native libraries همان flavor ساخته شوند. فایل workflow این مرحله‌ها را خودکار انجام می‌دهد.

## اجرای اولین‌بار و فضای ذخیره‌سازی

- برنامه در اولین اجرا rootfs بسته‌بندی‌شده را در `filesDir` استخراج و hash آن را با manifest بررسی می‌کند. marker نصب، نسخه و SHA-256 را با هم ثبت می‌کند؛ بنابراین تغییر محتوای rootfs حتی با ثابت‌ماندن رشتهٔ نسخه نیز باعث به‌روزرسانی می‌شود. فعال‌سازی rootfs جدید به‌صورت مرحله‌ای انجام می‌شود تا نسخهٔ قبلی پیش از موفقیت جایگزینی حذف نشود.
- حجم APK به rootfs همان معماری وابسته است. برنامه اندازهٔ فشرده و اندازهٔ بازشدهٔ rootfs را از manifest می‌خواند و پیش از نصب، فضای موردنیاز واقعی، نسخهٔ runtime قبلی هنگام به‌روزرسانی، و 160 MiB فضای امن را محاسبه می‌کند؛ بنابراین عدد ثابت و گمراه‌کننده‌ای برای همهٔ گوشی‌ها فرض نشده است.
- استخراج اولیهٔ runtime ممکن است چند دقیقه طول بکشد. پس از نصب و استخراج، عملیات SWF بدون اینترنت انجام می‌شود.
- پروژه‌ها در پوشهٔ خصوصی اپ نگه‌داری می‌شوند؛ حذف داده‌های اپ، پروژه‌های محلی را هم پاک می‌کند.
- اندازهٔ SWF ورودی حداکثر 100 MiB و اندازهٔ هر فایل AS3 برای ویرایش متنی حداکثر 3 MiB است.

## محدودهٔ پشتیبانی و ریسک‌های فنی

- سه flavor مستقل `armeabi-v7a`، `arm64-v8a` و `x86_64` ساخته می‌شود. در flavor سی‌ودو بیتی، PRoot از بستهٔ Termux با معماری `arm`، rootfs از Debian `armhf` و OpenJDK 21 سی‌ودو بیتی ساخته می‌شود. CI کلاس ELF32، ماشین ARM، linker برابر `/system/bin/linker`، وابستگی‌ها و حداقل هم‌ترازی 4 KiB را کنترل می‌کند. برای ABIهای 64 بیتی هم کنترل ELF64 و هم‌ترازی 16 KiB حفظ می‌شود.
- PRoot نسبت به `chroot` واقعی syscallها را ترجمه می‌کند؛ سرعت و سازگاری آن می‌تواند روی دستگاه‌ها/نسخه‌های Android متفاوت باشد. runtime روی emulator یا گوشی واقعی باید smoke-test شود.
- FFDec هنگام Import اسکریپت‌های AS3 را با compiler خودش بازسازی می‌کند. بعضی SWFها به `playerglobal`, AIR SDK، کلاس‌های خارجی، کتابخانه‌های ناقص یا الگوهای کد خاص وابسته‌اند؛ بنابراین هر فایل decompileشده الزاماً بدون خطا دوباره کامپایل نمی‌شود.
- PRoot ابزار امنیتی برای اجرای کد غیرقابل‌اعتماد نیست. FFDec و Linux userland از همان sandbox/UID برنامه استفاده می‌کنند. فایل‌های SWF ناشناس را با احتیاط باز کن.
- اگر runtime start نشد، متن کامل خطا را از برنامه کپی کن؛ خطای loader، ABI، نبود فضای خالی، یا کتابخانهٔ native باید جداگانه بررسی شود.

## تست و سطح اطمینان

تست‌های unit برای عملیات متنی و جست‌وجوی literal حفظ شده‌اند. Workflow همچنین وجود فایل‌های runtime در APK و معماری ELF را بررسی می‌کند. **ساخت CI و آزمون واقعی روی چند مدل گوشی در این محیط اجرا نشده است**؛ بنابراین صحت نهایی اجرای PRoot و FFDec روی دستگاه کاربر هنوز نیاز به تأیید روی گوشی/شبیه‌ساز دارد. این پروژه عمداً «کاملاً تست‌شده روی گوشی» ادعا نمی‌کند.

## مجوزها و منابع شخص ثالث

- JPEXS FFDec: رابط/برنامه و کتابخانه‌ها مجوزهای upstream خود را دارند؛ فایل‌های LICENSE و شرایط توزیع باید همراه نسخهٔ منتشرشده نگه داشته شوند. منبع: `https://github.com/jindrapetrik/jpexs-decompiler`
- Termux PRoot: GPL-2.0؛ منبع: `https://github.com/termux/proot`
- Termux `libtalloc` و `libandroid-shmem`: مجوزهای upstream متناظر؛ منابع در `https://github.com/termux/termux-packages` و مخازن upstream آن‌ها.
- Docker base image: `debian:trixie-slim` با بستهٔ توزیع Debian یعنی `openjdk-21-jre`؛ مجوز Java مطابق بسته‌بندی OpenJDK در Debian است.

پیش از انتشار عمومی، متن کامل مجوزها و سورس متناظر dependencyهای باینری را کنار APK منتشر کن. فایل `THIRD_PARTY_NOTICES.fa.md` فهرست نسخه‌ها و مسیرهای منبع را ثبت می‌کند.


## اصلاحیه 1.4.3.3

- خروجی `rootfs.tar.gz` ابتدا در `/tmp` ساخته می‌شود و پس از اتمام `tar` به `/artifact` منتقل می‌شود. این کار خطای `tar: ./artifact/rootfs.tar.gz: file changed as we read it` را برطرف می‌کند؛ چون فایل خروجی دیگر هنگام پیمایش `/` داخل همان درختی نیست که `tar` می‌خواند.


## اصلاحیه 1.4.3.5

- نسخهٔ Android به `1.4.3.5` و `versionCode` به `10` افزایش یافت.
- پروژهٔ فعال پس از بسته‌شدن برنامه یا بازسازی Activity از پوشهٔ خصوصی برنامه بازیابی می‌شود.
- مسیر فایل انتخاب‌شده و تب فعال در وضعیت ذخیره‌شدهٔ Android نگه‌داری می‌شوند؛ متن ویرایش‌نشده در فایل پیش‌نویس جداگانه و اتمیک ذخیره می‌شود تا متن بزرگ وارد `Bundle` نشود.
- پیش‌نویس فقط پس از فشردن Save وارد فایل AS3 اصلی می‌شود؛ در نتیجه بستن ناگهانی برنامه به معنی ثبت تغییر در سورس اصلی نیست.
- مسیر خروجی موقت SWF در وضعیت ذخیره‌شده نگه‌داری می‌شود تا بازسازی Activity هنگام بازبودن پنجرهٔ ذخیره، فایل خروجی را گم نکند؛ خروجی‌های رهاشده پس از ۲۴ ساعت پاک می‌شوند.
- حداکثر سه پروژهٔ اخیر نگه‌داری می‌شوند و پروژه‌های غیرفعال پس از ۱۴ روز یا هنگام عبور از سقف نگه‌داری پاک می‌شوند. پروژهٔ فعال هرگز توسط این پاک‌سازی انتخاب نمی‌شود.
- فهرست کتابخانه‌های سیستمی و بسته‌بندی‌شدهٔ ELF در `scripts/native_elf_policy.py` یکپارچه شد. `libc++_shared.so` بدون بسته‌بندی واقعی دیگر به‌عنوان کتابخانهٔ سیستمی فرض نمی‌شود.
- فایل‌های `__pycache__` و `.pyc` از بستهٔ منبع حذف شده‌اند.

یادآوری: این اصلاحیه تست‌های مستقل Python و بررسی‌های ایستا را پوشش می‌دهد؛ ساخت کامل APK و آزمایش روی دستگاه Android باید در GitHub Actions و سپس روی گوشی انجام شود.
