# Repower VPN

**Android VPN client with a WebView interface, Xray-based connections, and an optional Cloudflare WARP fallback.**

This repository contains the Repower VPN 1.3.0 Android source and build helpers. The latest published signed APK is still v1.1.0. Version 1.3.0 uses the same signing certificate as the v1.2.0 APK in this repository, so it can update that installation; it cannot update the separately signed v1.1.0 release. The Android project is apktool-based; some Android bridge classes are supplied as prebuilt DEX files.

**Privacy note:** Backups are password-encrypted, but the WARP identity stored by the app itself is not encrypted at rest in v1.3.0. See the [permissions and local data guide](docs/PRIVACY.md).

[![Latest release](https://img.shields.io/github/v/release/smartlmgpt-create/RepowerVPN?label=release)](https://github.com/smartlmgpt-create/RepowerVPN/releases)
[![GitHub stars](https://img.shields.io/github/stars/smartlmgpt-create/RepowerVPN?style=social)](https://github.com/smartlmgpt-create/RepowerVPN)
[![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)](#download)
[![Languages](https://img.shields.io/badge/languages-FA%20%7C%20EN%20%7C%20RU-blue)](#features)
[![Telegram channel](https://img.shields.io/badge/Telegram-Join%20channel-26A5E4?logo=telegram&logoColor=white)](https://t.me/repowervpn)

<p align="center">
  <img src="docs/images/app-preview.png" alt="Repower VPN app preview; the example server address is obscured" width="360">
</p>
<p align="center"><em>App preview — illustrative image; the displayed server address has been obscured.</em></p>

**Guides:** [Install](docs/INSTALLATION.md) · [Privacy and permissions](docs/PRIVACY.md) · [Roadmap](docs/ROADMAP.md) · [Licensing](docs/LICENSING.md)

## Features

- VLESS, VMess, Trojan, Shadowsocks, SOCKS, and HTTP configurations
- Subscription import and management
- Connection monitoring and automatic failover
- Full IPv4/IPv6 VPN routes, encrypted DNS-over-HTTPS, and tunnel continuity while switching servers
- Optional Cloudflare WARP fallback
- Encrypted configuration backups, QR import/export, and Android share-sheet import
- Reconnect after network recovery or app resume, privacy controls, and redacted log export
- English, Persian, and Russian interface
- Quick Settings connection tile and an actionable VPN notification
- A GitHub in-app updater that downloads a verified delta when available and falls back to the full APK; Android confirms installation
- Launcher-app visibility for per-app routing without `QUERY_ALL_PACKAGES`
- Xray native libraries for ARM64, ARMv7, x86, and x86_64

## Download

The [v1.1.0-warp release](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp) includes:

- [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) — signed Android package
- [`RepowerVpn-1.1.0-native-libraries.zip`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-native-libraries.zip) — Xray libraries for all supported ABIs

Review and install APK files only if you trust their publisher.

## Installation, roadmap, and licensing

- **Install:** See the [step-by-step Android installation and checksum guide](docs/INSTALLATION.md).
- **Privacy:** See [requested permissions and local data handling](docs/PRIVACY.md).
- **In-app updates:** See the [release update guide](docs/UPDATES.md). The rebuilt v1.3.0 APK contains the updater; previously built APKs need one manual update first.
- **Roadmap:** See [planned work](docs/ROADMAP.md). Roadmap items are proposals, not release commitments.
- **License:** Original project code is licensed under [MIT](LICENSE). Third-party assets and components keep their own terms; review the [licensing notes](docs/LICENSING.md) and [notices](app/assets/LICENSES.txt).

## Community

Follow project news and announcements on [Telegram](https://t.me/repowervpn).

## Build

The build script targets Linux or WSL and requires:

- JDK 11 or later
- apktool 2.9 or later (`apktool.jar`)
- Android Build Tools 34, including `zipalign`, `apksigner`, and `aapt`
- Android Platform 34 (`android.jar`) and Build Tools `d8`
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

On Windows, `scripts\build.ps1` provides a native PowerShell build and packages the four ABI libraries from a local source checkout. Set `ANDROID_SDK_ROOT` and pass that checkout with `-SourceDir`; the script prompts for the keystore password without saving it. For a disposable test build, `-UseDebugKey` uses Android's local debug key instead:

```powershell
$env:ANDROID_SDK_ROOT = "$env:LOCALAPPDATA\Android\Sdk"
.\scripts\build.ps1 -SourceDir "C:\path\to\repower" -KeyStore "$HOME\.android\debug - Copy.keystore" -KeyAlias "androiddebugkey" -OutputPath ".\RepowerVpn-1.3.0.apk"
# Or create a debug-signed APK for a fresh test install:
.\scripts\build.ps1 -SourceDir "C:\path\to\repower" -UseDebugKey
```

An APK signed with a different key cannot update an existing installation; do not uninstall an app with local data just to test a debug-signed build.

Optional JavaScript checks (Node.js 18+):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## Repository contents

- `app/` — apktool Android project, including assets, smali, and resources; native libraries are distributed in the release ZIP
- `java_src/` — Java sources for additional Android classes
- `prebuilt/` — existing DEX files required by the build script; updater DEX is compiled from `java_src/` during each build
- `scripts/` — build and validation helpers
- `CHANGES.md` — project change history (Persian)

The signing keystore and its `.idsig` file are intentionally not included. The v1.3.0 update requires the same signing certificate as the installed v1.2.0 APK; the build script requests the keystore password locally and does not save it. Original project code is licensed under MIT; third-party components remain subject to their own terms in [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt).

---

# رپاور وی‌پی‌ان

**کلاینت VPN اندرویدی با رابط WebView، اتصال مبتنی بر Xray و مسیر جایگزین اختیاری Cloudflare WARP.**

سورس این مخزن نسخهٔ ۱.۳.۰ است؛ آخرین APK امضاشدهٔ منتشرشده هنوز نسخهٔ ۱.۱.۰ است. نسخهٔ ۱.۳.۰ با همان گواهی امضای APK نسخهٔ ۱.۲.۰ موجود در مخزن ساخته می‌شود و می‌تواند روی آن نصبِ به‌روزرسانی شود؛ اما جایگزین مستقیم انتشار جداگانهٔ ۱.۱.۰ نیست. پروژهٔ اندروید بر پایهٔ apktool آماده شده و بعضی کلاس‌های رابط اندروید به‌شکل فایل‌های DEX ازپیش‌ساخته‌شده ارائه شده‌اند.

**نکتهٔ حریم خصوصی:** فایل‌های پشتیبان با رمز کاربر محافظت می‌شوند؛ اما هویت WARP ذخیره‌شده در برنامه در نسخهٔ ۱.۳.۰ هنگام ذخیره‌سازی رمزگذاری نمی‌شود. [راهنمای مجوزها و داده‌های محلی](docs/PRIVACY.md) را بخوانید.

## امکانات

- پشتیبانی از کانفیگ‌های VLESS، VMess، Trojan، Shadowsocks، SOCKS و HTTP
- افزودن و مدیریت اشتراک‌ها
- پایش اتصال و جابه‌جایی خودکار در صورت اختلال
- هدایت مسیرهای IPv4 و IPv6 به VPN، DNS رمزگذاری‌شده با DoH و حفظ تونل هنگام تعویض سرور
- مسیر جایگزین اختیاری Cloudflare WARP
- پشتیبان رمزگذاری‌شدهٔ کانفیگ‌ها، ساخت و خواندن QR و دریافت کانفیگ از منوی اشتراک‌گذاری اندروید
- اتصال مجدد پس از بازگشت اینترنت یا بازگشت به برنامه، ابزارهای حریم خصوصی و خروجی لاگ پالایش‌شده
- رابط کاربری انگلیسی، فارسی و روسی
- کاشی اتصال در Quick Settings و اعلان VPN دارای عملیات قطع اتصال
- به‌روزرسان درون‌برنامه‌ای GitHub: در صورت وجود delta معتبر فقط تغییرات را دریافت می‌کند و در غیر این صورت APK کامل را می‌گیرد؛ نصب با تأیید اندروید انجام می‌شود
- محدودکردن رؤیت برنامه‌ها به برنامه‌های دارای آیکن اجرا، بدون مجوز `QUERY_ALL_PACKAGES`
- کتابخانه‌های بومی Xray برای ARM64، ARMv7، x86 و x86_64

## دریافت

در [انتشار نسخهٔ ۱.۱.۰ وارپ](https://github.com/smartlmgpt-create/RepowerVPN/releases/tag/v1.1.0-warp) این فایل‌ها موجودند:

- [`RepowerVpn-1.1.0-warp.apk`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-warp.apk) — بستهٔ امضاشدهٔ اندروید
- [`RepowerVpn-1.1.0-native-libraries.zip`](https://github.com/smartlmgpt-create/RepowerVPN/releases/download/v1.1.0-warp/RepowerVpn-1.1.0-native-libraries.zip) — کتابخانه‌های Xray برای همهٔ ABIهای پشتیبانی‌شده

فقط فایل‌های APK منتشرشده از منبع مورداعتماد خود را بررسی و نصب کنید.

## راهنمای نصب، نقشهٔ راه و مجوز

- **نصب:** راهنمای [نصب مرحله‌به‌مرحلهٔ اندروید و بررسی checksum](docs/INSTALLATION.md) را ببینید.
- **حریم خصوصی:** [مجوزها و نحوهٔ نگهداری داده‌های محلی](docs/PRIVACY.md) را ببینید.
- **به‌روزرسانی درون‌برنامه‌ای:** راهنمای [انتشار به‌روزرسانی](docs/UPDATES.md) را ببینید. به‌روزرسان در APK بازسازی‌شدهٔ ۱.۳.۰ وجود دارد؛ APKهای قدیمی‌تر ابتدا باید یک بار دستی به‌روزرسانی شوند.
- **نقشهٔ راه:** [کارهای پیشنهادی آینده](docs/ROADMAP.md) را ببینید. موارد نقشهٔ راه پیشنهاد هستند، نه تعهد قطعی برای انتشار.
- **مجوز:** کد اصلی پروژه با مجوز [MIT](LICENSE) منتشر شده است. اجزا و assetهای شخص‌ثالث تابع مجوزهای خودشان هستند؛ [توضیحات مجوزها](docs/LICENSING.md) و [اعلان‌ها](app/assets/LICENSES.txt) را بخوانید.

## انجمن و اخبار

خبرها و اطلاعیه‌های پروژه را در [کانال تلگرام Repower VPN](https://t.me/repowervpn) دنبال کنید.

## ساخت

اسکریپت ساخت برای Linux یا WSL نوشته شده و به موارد زیر نیاز دارد:

- JDK نسخهٔ ۱۱ یا جدیدتر
- apktool نسخهٔ ۲.۹ یا جدیدتر (`apktool.jar`)
- Android Build Tools 34 شامل `zipalign`، `apksigner` و `aapt`
- Android Platform 34 (`android.jar`) و ابزار `d8` از Build Tools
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

در ویندوز، اسکریپت `scripts\build.ps1` با PowerShell ساخت را انجام می‌دهد و کتابخانه‌های چهار ABI را از یک نسخهٔ محلی سورس می‌گیرد. متغیر `ANDROID_SDK_ROOT` را تنظیم و مسیر سورس را با `-SourceDir` بدهید؛ رمز keystore به‌صورت محلی پرسیده می‌شود و ذخیره نمی‌شود. برای ساخت آزمایشی موقت می‌توانید از `-UseDebugKey` استفاده کنید:

```powershell
$env:ANDROID_SDK_ROOT = "$env:LOCALAPPDATA\Android\Sdk"
.\scripts\build.ps1 -SourceDir "C:\path\to\repower" -KeyStore "$HOME\.android\debug - Copy.keystore" -KeyAlias "androiddebugkey" -OutputPath ".\RepowerVpn-1.3.0.apk"
# یا ساخت APK آزمایشی با کلید محلی اندروید:
.\scripts\build.ps1 -SourceDir "C:\path\to\repower" -UseDebugKey
```

APK با کلید متفاوت نمی‌تواند روی نصب قبلی به‌روزرسانی شود؛ برای آزمایش APK آزمایشی، برنامهٔ دارای دادهٔ محلی را صرفاً برای نصب پاک نکنید.

آزمون‌های اختیاری JavaScript (نیازمند Node.js نسخهٔ ۱۸ یا جدیدتر):

```bash
node scripts/check_index_js.js app/assets/index.html
node scripts/x25519_fuzz.js app/assets/index.html
```

## محتوای مخزن

- `app/` — پروژهٔ اندروید apktool شامل assetها، smali و منابع؛ کتابخانه‌های بومی در ZIP صفحهٔ انتشار هستند
- `java_src/` — کدهای Java کلاس‌های تکمیلی اندروید
- `prebuilt/` — فایل‌های DEX موجود؛ DEX به‌روزرسان هنگام ساخت از `java_src/` کامپایل می‌شود
- `scripts/` — ابزارهای ساخت و بررسی
- `CHANGES.md` — تاریخچهٔ تغییرات پروژه

فایل keystore امضا و فایل `.idsig` عمداً در مخزن قرار نگرفته‌اند. برای نصب به‌روزرسانی نسخهٔ ۱.۲، گواهی امضای نسخهٔ ۱.۳ باید همان باشد؛ اسکریپت رمز keystore را فقط به‌صورت محلی می‌پرسد و ذخیره نمی‌کند. کد اصلی پروژه با مجوز MIT منتشر شده و اجزای شخص‌ثالث تابع شرایط خودشان هستند؛ اعلان‌های مربوط در [`app/assets/LICENSES.txt`](./app/assets/LICENSES.txt) آمده است.
