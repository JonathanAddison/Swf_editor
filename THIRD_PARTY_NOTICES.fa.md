# فهرست وابستگی‌های شخص ثالث FlashForge 1.4.3

این فایل خلاصهٔ منشأ و نسخهٔ dependencyهایی است که Workflow داخل APK بسته‌بندی می‌کند؛ جایگزین متن کامل مجوزهای upstream نیست.

| جزء | نسخه | مجوز/منبع |
|---|---:|---|
| JPEXS FFDec CLI | 26.6.0 | مجوز و سورس upstream: https://github.com/jindrapetrik/jpexs-decompiler |
| Termux PRoot + static loader stub | 5.1.107.104 | GPL-2.0؛ باینری‌ها از بستهٔ رسمی Termux با مسیر و SHA-256 قفل‌شده دریافت می‌شوند؛ سورس: https://github.com/termux/proot |
| Termux libtalloc | 2.5.0 | مجوز Samba/Talloc؛ سورس: https://github.com/samba-team/samba/tree/master/lib/talloc |
| Termux libandroid-shmem | 0.7 | BSD-3-Clause؛ سورس: https://github.com/termux/libandroid-shmem |
| Eclipse Debian OpenJDK JRE | 21 | GPLv2 with Classpath Exception؛ https://adoptium.net/temurin |
| Apache Commons Compress | 1.28.0 | Apache-2.0؛ https://commons.apache.org/proper/commons-compress/ |
| AndroidX Compose / Activity | pinned by Gradle declarations | Apache-2.0; see Gradle dependency metadata |

نسخهٔ PRoot عمداً به نسخهٔ `5.1.107.104` hash-pin شده است؛ این lock ادعای «آخرین نسخه» ندارد و برای ارتقای آن باید checksumهای معتبر هر دو ABI و آزمون اجرای PRoot روی Android ثبت شوند.

برای توزیع binary، متن کامل مجوزها و امکان دریافت سورس نسخه‌های متناظر را طبق شرایط هر پروژه در صفحهٔ انتشار ارائه کن. PRoot و FFDec را به‌صورت فرآیندهای جداگانه اجرا می‌کنیم؛ بااین‌حال بسته‌بندی و توزیع باید از نظر تعهدات GPL/LGPL با متن مجوز upstream تطبیق داده شود.
