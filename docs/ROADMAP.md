# Roadmap

This roadmap is a set of proposed priorities, not a promise or release schedule. Priorities may change based on maintainer capacity, user feedback, and upstream dependencies.

## Current repository baseline

The Android manifest in this repository identifies the app as Repower VPN 1.3.0 (`versionCode` 11). The latest published GitHub APK may still be older; check the Releases page for the current downloadable build.

- [x] Support VLESS, VMess, Trojan, Shadowsocks, SOCKS, and HTTP configurations.
- [x] Provide multi-source subscriptions with auto-refresh, Xray latency checks, best-server selection, and automatic failover.
- [x] Include smart routing, per-app bypass, and the optional WARP fallback.
- [x] Route IPv4 and IPv6 through the VPN, use encrypted DNS, and preserve the tunnel during server changes.
- [x] Limit package visibility to launchable apps without `QUERY_ALL_PACKAGES`.
- [x] Document requested permissions, local data, installation, and release-time delta update generation.
- [x] Add a GitHub in-app updater that verifies delta or full APK assets and leaves final installation confirmation to Android.
- [x] Add user-approved, data-only content packs for language overrides, themes, layout templates, and supported feature flags.
- [x] Add Mozilla OAuth PKCE, secure local token storage, login state, and Android redirect handling; sign-in awaits an authorized RepowerVPN OAuth client.
- [ ] Integrate VPN entitlements and quota only after an official service API and account authorization are available.

## Next priorities

- [ ] Add a repeatable, non-secret CI workflow for source checks and build validation.
- [ ] Publish the rebuilt v1.3.0 APK and validate the update and install-consent flow on supported Android devices.
- [ ] Expand automated regression checks for configuration import and connection fallback.
- [ ] Add automated tests for update manifests, delta fallback, and release asset integrity.

## Future ideas

- [ ] Improve onboarding and accessibility across supported interface languages.
- [ ] Evaluate dependency updates and supported Android versions regularly.

---

# نقشهٔ راه

این نقشه مجموعه‌ای از اولویت‌های پیشنهادی است، نه وعده یا زمان‌بندی انتشار. اولویت‌ها ممکن است با توجه به ظرفیت نگهداری، بازخورد کاربران و وابستگی‌های بالادستی تغییر کنند.

## نسخهٔ مبنای مخزن

Manifest اندروید در مخزن، نسخهٔ برنامه را ۱.۳.۰ (`versionCode` 11) مشخص می‌کند. آخرین APK منتشرشده در GitHub ممکن است قدیمی‌تر باشد؛ برای نسخهٔ قابل‌دریافت صفحهٔ Releases را بررسی کنید.

- [x] پشتیبانی از کانفیگ‌های VLESS، VMess، Trojan، Shadowsocks، SOCKS و HTTP.
- [x] اشتراک‌های چندمنبعی با به‌روزرسانی خودکار، بررسی تأخیر Xray، انتخاب بهترین سرور و failover خودکار.
- [x] مسیریابی هوشمند، دورزدن VPN برای برنامه‌های انتخابی و مسیر جایگزین اختیاری WARP.
- [x] عبور IPv4 و IPv6 از VPN، استفاده از DNS رمزگذاری‌شده و حفظ تونل هنگام تعویض سرور.
- [x] محدودکردن رؤیت بسته‌ها به برنامه‌های دارای آیکن اجرا، بدون `QUERY_ALL_PACKAGES`.
- [x] مستندسازی مجوزها، داده‌های محلی، نصب و ساخت delta هنگام انتشار.
- [x] افزودن به‌روزرسان درون‌برنامه‌ای GitHub با بررسی delta یا APK کامل و واگذاری تأیید نصب به اندروید.
- [x] افزودن بسته‌های محتوای داده‌ای با تأیید کاربر برای ترجمه، تم، قالب چیدمان و فلگ‌های پشتیبانی‌شده.
- [x] افزودن OAuth PKCE برای Mozilla، نگهداری امن محلی توکن، وضعیت ورود و دریافت callback اندروید؛ ورود تا دریافت OAuth client مجاز برای RepowerVPN غیرفعال است.
- [ ] اتصال سهمیه و سرویس VPN فقط پس از دریافت API رسمی سرویس و مجوز حساب.

## اولویت‌های بعدی

- [ ] افزودن CI قابل‌تکرار و بدون اطلاعات محرمانه برای بررسی سورس و اعتبارسنجی ساخت.
- [ ] انتشار APK بازسازی‌شدهٔ ۱.۳.۰ و آزمایش به‌روزرسانی و اجازهٔ نصب روی دستگاه‌های اندرویدی پشتیبانی‌شده.
- [ ] گسترش آزمون‌های خودکار برای واردکردن کانفیگ و مسیر جایگزین اتصال.
- [ ] افزودن آزمون خودکار برای Manifest به‌روزرسانی، جایگزینی delta و صحت فایل‌های انتشار.

## ایده‌های آینده

- [ ] بهبود راه‌اندازی اولیه و دسترس‌پذیری در زبان‌های رابط پشتیبانی‌شده.
- [ ] بررسی منظم به‌روزرسانی وابستگی‌ها و نسخه‌های پشتیبانی‌شدهٔ اندروید.
