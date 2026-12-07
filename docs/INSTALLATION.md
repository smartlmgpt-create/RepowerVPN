# Installation guide

## Install the Android app

1. Download [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) from the official [GitHub release](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp).
2. Verify the download before installing. The published SHA-256 digest is:

   ```text
   f3a7cc52538073781fea809ce9e390d2574073c5d046b4490fc05815b2e806d9
   ```

   On Windows PowerShell, run:

   ```powershell
   Get-FileHash .\RepowerVpn-1.1.0-warp.apk -Algorithm SHA256
   ```

   On Linux or macOS, run:

   ```sh
   sha256sum RepowerVpn-1.1.0-warp.apk
   ```

   Install only if the calculated digest matches and you trust the publisher.
3. Open the APK on your Android device. If Android asks, allow your file manager or browser to install this app. The exact setting name varies by Android version and device manufacturer.
4. Review the requested VPN permission and approve it only if you intend to use the app.

The app requires Android 7.0 (API 24) or later. Android may show its standard warning for apps installed outside an app store. Do not bypass security warnings unless you have independently verified the file and publisher.

### In-app updates

The updater is included in the rebuilt v1.3.0 APK, not in older APK builds. Install that rebuilt APK once from a trusted source before using in-app updates. When an update is available, Android may ask you to allow Repower VPN to install apps; the updater then opens Android's installer and requires your confirmation. A compatible delta downloads only changed data, but the app reconstructs a complete APK locally because Android installs packages, not individual APK components. If a valid delta is unavailable, the updater can fall back to the full APK. See the [release update guide](UPDATES.md) for publisher instructions.

### If installation or update fails

- Confirm the SHA-256 digest matches the release value and download the APK again if it does not.
- Confirm the device runs Android 7.0 or later.
- If an existing installation was signed with a different key, Android may reject an in-place update. Uninstalling first can erase the app's local data; back up anything important before doing so.
- The APK is distributed as a GitHub Release asset. The repository's native Xray libraries are provided separately in `RepowerVpn-1.1.0-native-libraries.zip`.

## Build from source

The build script targets Linux or WSL. Follow the [build requirements and signing instructions in the main README](../README.md#build). Before building, download the native-libraries ZIP from the release and extract it into `app/lib`:

```sh
unzip RepowerVpn-1.1.0-native-libraries.zip -d app/lib
```

Provide your own signing keystore and credentials locally. Never publish a private signing key or its password.

---

# راهنمای نصب

## نصب برنامهٔ اندروید

۱. فایل [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) را از [انتشار رسمی GitHub](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp) دریافت کنید.
۲. پیش از نصب، صحت فایل را بررسی کنید. مقدار SHA-256 منتشرشده:

   ```text
   f3a7cc52538073781fea809ce9e390d2574073c5d046b4490fc05815b2e806d9
   ```

   در Windows PowerShell:

   ```powershell
   Get-FileHash .\RepowerVpn-1.1.0-warp.apk -Algorithm SHA256
   ```

   در Linux یا macOS:

   ```sh
   sha256sum RepowerVpn-1.1.0-warp.apk
   ```

   فقط در صورت تطبیق مقدار و اعتماد به ناشر، نصب را ادامه دهید.
۳. فایل APK را در دستگاه اندرویدی باز کنید. اگر اندروید درخواست کرد، اجازهٔ نصب برنامه را برای فایل‌منیجر یا مرورگر خود فعال کنید. نام و محل این تنظیم بسته به نسخهٔ اندروید و سازندهٔ دستگاه متفاوت است.
۴. مجوز VPN را بررسی کنید و فقط در صورت تمایل به استفاده از برنامه، آن را تأیید کنید.

این برنامه به اندروید ۷.۰ (API 24) یا جدیدتر نیاز دارد. اندروید ممکن است هشدار معمول نصب برنامه از خارج فروشگاه را نشان دهد. هشدارهای امنیتی را بدون بررسی مستقل فایل و ناشر نادیده نگیرید.

### به‌روزرسانی درون‌برنامه‌ای

به‌روزرسان در APK بازسازی‌شدهٔ نسخهٔ ۱.۳.۰ قرار دارد و در APKهای قدیمی‌تر نیست. ابتدا APK بازسازی‌شده را از منبع مورداعتماد نصب کنید. هنگام وجود نسخهٔ جدید، ممکن است اندروید اجازهٔ نصب برنامه برای Repower VPN را بخواهد؛ سپس نصب‌کنندهٔ اندروید باز می‌شود و تأیید شما لازم است. اگر delta سازگار منتشر شده باشد فقط داده‌های تغییرکرده دریافت می‌شوند، اما چون اندروید مؤلفه‌های جداگانهٔ APK را نصب نمی‌کند، برنامه در دستگاه APK کامل را بازسازی می‌کند. اگر delta معتبر موجود نباشد، دریافت APK کامل جایگزین می‌شود. راهنمای [انتشار به‌روزرسانی](UPDATES.md) را ببینید.

### اگر نصب یا به‌روزرسانی انجام نشد

- مقدار SHA-256 را با مقدار انتشار مقایسه کنید؛ اگر برابر نیست، فایل را دوباره دریافت کنید.
- مطمئن شوید دستگاه اندروید ۷.۰ یا بالاتر دارد.
- اگر نسخهٔ نصب‌شده با کلید دیگری امضا شده باشد، اندروید ممکن است به‌روزرسانی مستقیم را نپذیرد. حذف نسخهٔ قبلی می‌تواند اطلاعات محلی برنامه را پاک کند؛ پیش از آن از اطلاعات مهم پشتیبان بگیرید.
- فایل APK به‌صورت دارایی GitHub Release منتشر شده است. کتابخانه‌های بومی Xray جداگانه در فایل `RepowerVpn-1.1.0-native-libraries.zip` قرار دارند.

## ساخت از سورس

اسکریپت ساخت برای Linux یا WSL است. پیش‌نیازها و راهنمای امضا را در بخش [ساخت README اصلی](../README.md#build) ببینید. پیش از بیلد، ZIP کتابخانه‌های بومی را از انتشار دریافت و در `app/lib` استخراج کنید:

```sh
unzip RepowerVpn-1.1.0-native-libraries.zip -d app/lib
```

کلید امضای خودتان و اطلاعات آن را فقط به‌صورت محلی فراهم کنید. کلید خصوصی یا رمز آن را منتشر نکنید.
