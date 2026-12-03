# Repower VPN

**Android VPN client with a WebView interface, Xray-based connections, and an optional Cloudflare WARP fallback.**

This repository contains the Repower VPN 1.1.0 Android project and build helpers. The matching signed APK and native Xray libraries are provided as assets on the GitHub release. The Android project is apktool-based; some Android bridge classes are supplied as prebuilt DEX files.

[![Latest release](https://img.shields.io/github/v/release/smartlmgpt-create/RepowerVPN?label=release)](https://github.com/smartlmgpt-create/RepowerVPN/releases)
[![GitHub stars](https://img.shields.io/github/stars/smartlmgpt-create/RepowerVPN?style=social)](https://github.com/smartlmgpt-create/RepowerVPN)
[![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)](#download)
[![Languages](https://img.shields.io/badge/languages-EN%20%7C%20FA%20%7C%20RU-blue)](#features)
[![Telegram channel](https://img.shields.io/badge/Telegram-Join%20channel-26A5E4?logo=telegram&logoColor=white)](https://t.me/repowervpn)

<p align="center">
  <img src="docs/images/app-preview.png" alt="Repower VPN app preview; the example server address is obscured" width="360">
</p>
<p align="center"><em>App preview — illustrative image; the displayed server address has been obscured.</em></p>

**Guides:** [Install](docs/INSTALLATION.md) · [Roadmap](docs/ROADMAP.md) · [Licensing](docs/LICENSING.md)

## Features

- VLESS, VMess, Trojan, Shadowsocks, SOCKS, and HTTP configurations
- Subscription import and management
- Connection monitoring and automatic failover
- Optional Cloudflare WARP fallback
- English, Persian, and Russian interface
- Xray native libraries for ARM64, ARMv7, x86, and x86_64

## Download

The [v1.1.0-warp release](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp) includes:

- [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) — signed Android package
- [`RepowerVpn-1.1.0-native-libraries.zip`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-native-libraries.zip) — Xray libraries for all supported ABIs

Review and install APK files only if you trust their publisher.

## Installation, roadmap, and licensing

- **Install:** See the [step-by-step Android installation and checksum guide](docs/INSTALLATION.md).
- **Roadmap:** See [planned work](docs/ROADMAP.md). Roadmap items are proposals, not release commitments; feature requests are welcome via GitHub Issues.
- **License:** No license has been specified for the original Repower VPN source. See the [licensing notes](docs/LICENSING.md) and bundled [third-party notices](app/assets/LICENSES.txt) before reusing or distributing any part of the project.

## Community

Follow project news and announcements on [Telegram](https://t.me/repowervpn).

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

Before building, download the native-libraries ZIP from the release and extract it from the repository root:

```bash
unzip RepowerVpn-1.1.0-native-libraries.zip -d app/lib
```

Optional JavaScript checks (Node.js 18+):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## Repository contents

- `app/` — apktool Android project, including assets, smali, and resources; native libraries are distributed in the release ZIP
- `java_src/` — Java sources for additional Android classes
- `prebuilt/` — DEX files required by the build script
- `scripts/` — build and validation helpers
- `CHANGES.md` — project change history (Persian)

The signing keystore and its `.idsig` file are intentionally not included. The project does not currently specify an overall open-source license; third-party notices are in [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt).

---

# رپاور وی‌پی‌ان

**کلاینت VPN اندرویدی با رابط WebView، اتصال مبتنی بر Xray و مسیر جایگزین اختیاری Cloudflare WARP.**

این مخزن شامل پروژهٔ اندرویدی نسخهٔ ۱.۱.۰ و ابزارهای ساخت است. فایل APK امضاشده و کتابخانه‌های بومی Xray به‌صورت دارایی‌های صفحهٔ انتشار GitHub ارائه شده‌اند. پروژهٔ اندروید بر پایهٔ apktool آماده شده و بعضی کلاس‌های رابط اندروید به‌شکل فایل‌های DEX ازپیش‌ساخته‌شده ارائه شده‌اند.

## امکانات

- پشتیبانی از کانفیگ‌های VLESS، VMess، Trojan، Shadowsocks، SOCKS و HTTP
- افزودن و مدیریت اشتراک‌ها
- پایش اتصال و جابه‌جایی خودکار در صورت اختلال
- مسیر جایگزین اختیاری Cloudflare WARP
- رابط کاربری انگلیسی، فارسی و روسی
- کتابخانه‌های بومی Xray برای ARM64، ARMv7، x86 و x86_64

## دریافت

در [انتشار نسخهٔ ۱.۱.۰ وارپ](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp) این فایل‌ها موجودند:

- [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) — بستهٔ امضاشدهٔ اندروید
- [`RepowerVpn-1.1.0-native-libraries.zip`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-native-libraries.zip) — کتابخانه‌های Xray برای همهٔ ABIهای پشتیبانی‌شده

فقط فایل‌های APK منتشرشده از منبع مورداعتماد خود را بررسی و نصب کنید.

## راهنمای نصب، نقشهٔ راه و مجوز

- **نصب:** راهنمای [نصب مرحله‌به‌مرحلهٔ اندروید و بررسی checksum](docs/INSTALLATION.md) را ببینید.
- **نقشهٔ راه:** [کارهای پیشنهادی آینده](docs/ROADMAP.md) را ببینید. موارد نقشهٔ راه پیشنهاد هستند، نه تعهد قطعی برای انتشار؛ از پیشنهادها در GitHub Issues استقبال می‌شود.
- **مجوز:** برای سورس اصلی Repower VPN هنوز مجوزی تعیین نشده است. پیش از استفادهٔ مجدد یا بازنشر هر بخشی از پروژه، [توضیحات مجوزها](docs/LICENSING.md) و [اعلان‌های وابستگی‌های ثالث](app/assets/LICENSES.txt) را بخوانید.

## انجمن و اخبار

خبرها و اطلاعیه‌های پروژه را در [کانال تلگرام Repower VPN](https://t.me/repowervpn) دنبال کنید.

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

پیش از بیلد، فایل ZIP کتابخانه‌های بومی را از صفحهٔ انتشار دریافت و از ریشهٔ مخزن استخراج کنید:

```bash
unzip RepowerVpn-1.1.0-native-libraries.zip -d app/lib
```

آزمون‌های اختیاری JavaScript (نیازمند Node.js نسخهٔ ۱۸ یا جدیدتر):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## محتوای مخزن

- `app/` — پروژهٔ اندروید apktool شامل assetها، smali و منابع؛ کتابخانه‌های بومی در ZIP صفحهٔ انتشار هستند
- `java_src/` — کدهای Java کلاس‌های تکمیلی اندروید
- `prebuilt/` — فایل‌های DEX موردنیاز اسکریپت ساخت
- `scripts/` — ابزارهای ساخت و بررسی
- `CHANGES.md` — تاریخچهٔ تغییرات پروژه

فایل keystore امضا و فایل `.idsig` عمداً در مخزن قرار نگرفته‌اند. مجوز کلی متن‌باز برای پروژه مشخص نشده است؛ اعلان مجوزهای وابستگی‌های ثالث در [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt) آمده است.
