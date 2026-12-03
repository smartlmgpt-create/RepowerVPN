# Repower VPN

**Android VPN client with a WebView interface, Xray-based connections, and an optional Cloudflare WARP fallback.**

This repository contains the Repower VPN 1.1.0 Android project, its build helpers, and the matching signed APK. The Android project is an apktool-based project; some Android bridge classes are supplied as prebuilt DEX files.

## Features

- VLESS, VMess, Trojan, Shadowsocks, SOCKS, and HTTP configurations
- Subscription import and management
- Connection monitoring and automatic failover
- Optional Cloudflare WARP fallback
- English, Persian, and Russian interface
- Xray native libraries for ARM64, ARMv7, x86, and x86_64

## Download

The release APK is [`RepowerVpn-1.1.0-warp.apk`](./RepowerVpn-1.1.0-warp.apk). Review and install APK files only if you trust their publisher.

## Build

The build script targets Linux or WSL and requires:

- JDK 11 or later
- apktool 2.9 or later (`apktool.jar`)
- Android Build Tools 34, including `zipalign`, `apksigner`, and `aapt`
- `zip`, `unzip`, and `grep`

Set `BT` to the Android Build Tools directory and provide your own signing keystore and credentials. Do not commit keystores or passwords:

```bash
export BT=/path/to/android/build-tools/34.0.0
export KS=/path/to/your-signing-key.jks
export KS_PASS='your-keystore-password'
export KS_ALIAS='your-key-alias'
export APKTOOL=/path/to/apktool.jar
bash scripts/build.sh
```

The script requires `KS_PASS` to be set and does not contain a default signing password. For local testing, use a test key; never publish private signing material.

Optional JavaScript checks (Node.js 18+):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## Repository contents

- `app/` — apktool Android project, including assets, smali, resources, and native libraries
- `java_src/` — Java sources for additional Android classes
- `prebuilt/` — DEX files required by the build script
- `scripts/` — build and validation helpers
- `CHANGES.md` — project change history (Persian)

The signing keystore and its `.idsig` file are intentionally not included. The project does not currently specify an overall open-source license; third-party notices are in [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt).

---

# رپاور وی‌پی‌ان

**کلاینت VPN اندرویدی با رابط WebView، اتصال مبتنی بر Xray و مسیر جایگزین اختیاری Cloudflare WARP.**

این مخزن شامل پروژه اندرویدی نسخه ۱.۱.۰، ابزارهای ساخت و فایل APK امضاشدهٔ متناظر است. پروژهٔ اندروید بر پایهٔ apktool آماده شده و بعضی کلاس‌های رابط اندروید به‌شکل فایل‌های DEX ازپیش‌ساخته‌شده ارائه شده‌اند.

## امکانات

- پشتیبانی از کانفیگ‌های VLESS، VMess، Trojan، Shadowsocks، SOCKS و HTTP
- افزودن و مدیریت اشتراک‌ها
- پایش اتصال و جابه‌جایی خودکار در صورت اختلال
- مسیر جایگزین اختیاری Cloudflare WARP
- رابط کاربری انگلیسی، فارسی و روسی
- کتابخانه‌های بومی Xray برای ARM64، ARMv7، x86 و x86_64

## دریافت

فایل APK نسخهٔ منتشرشده: [`RepowerVpn-1.1.0-warp.apk`](./RepowerVpn-1.1.0-warp.apk). فقط فایل‌های APK منتشرشده از منبع مورداعتماد خود را بررسی و نصب کنید.

## ساخت

اسکریپت ساخت برای Linux یا WSL نوشته شده و به موارد زیر نیاز دارد:

- JDK نسخهٔ ۱۱ یا جدیدتر
- apktool نسخهٔ ۲.۹ یا جدیدتر (`apktool.jar`)
- Android Build Tools 34 شامل `zipalign`، `apksigner` و `aapt`
- ابزارهای `zip`، `unzip` و `grep`

مسیر Build Tools را در `BT` قرار دهید و کلید امضا و اطلاعات آن را خودتان فراهم کنید. فایل keystore و رمز آن را در مخزن قرار ندهید:

```bash
export BT=/path/to/android/build-tools/34.0.0
export KS=/path/to/your-signing-key.jks
export KS_PASS='your-keystore-password'
export KS_ALIAS='your-key-alias'
export APKTOOL=/path/to/apktool.jar
bash scripts/build.sh
```

اسکریپت به متغیر `KS_PASS` نیاز دارد و رمز پیش‌فرضی در آن قرار ندارد. برای آزمایش محلی از کلید آزمایشی استفاده کنید و اطلاعات خصوصی امضا را منتشر نکنید.

آزمون‌های اختیاری JavaScript (نیازمند Node.js نسخهٔ ۱۸ یا جدیدتر):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## محتوای مخزن

- `app/` — پروژهٔ اندروید apktool شامل assetها، smali، منابع و کتابخانه‌های بومی
- `java_src/` — کدهای Java کلاس‌های تکمیلی اندروید
- `prebuilt/` — فایل‌های DEX موردنیاز اسکریپت ساخت
- `scripts/` — ابزارهای ساخت و بررسی
- `CHANGES.md` — تاریخچهٔ تغییرات پروژه

فایل keystore امضا و فایل `.idsig` عمداً در مخزن قرار نگرفته‌اند. مجوز کلی متن‌باز برای پروژه مشخص نشده است؛ اعلان مجوزهای وابستگی‌های ثالث در [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt) آمده است.
