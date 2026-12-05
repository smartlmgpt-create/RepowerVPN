# Roadmap

This roadmap is a set of proposed priorities, not a promise or release schedule. Priorities may change based on maintainer capacity, user feedback, and upstream dependencies. Open an issue to discuss an idea before starting substantial work.

## Current repository baseline

The Android manifest in this repository identifies the app as Repower VPN 1.2.0 (`versionCode` 3). This describes the repository source and does not imply that a v1.2.0 APK is the latest GitHub Release.

- [x] Support VLESS, VMess, Trojan, Shadowsocks, SOCKS, and HTTP configurations.
- [x] Provide multi-source subscriptions with auto-refresh, Xray latency checks, best-server selection, and automatic failover.
- [x] Include smart routing, per-app bypass, and the optional WARP fallback.
- [x] Maintain the bilingual project documentation, safe-install guidance, build requirements, and licensing notes.

## Next priorities

- [ ] Add a repeatable, non-secret CI workflow for source checks and build validation.
- [ ] Document app permissions, local data handling, and privacy considerations.
- [ ] Expand automated regression checks for configuration import and connection fallback.
- [ ] Improve release notes and publish compatibility/testing information for each release.

## Future ideas

- [ ] Improve onboarding and accessibility across supported interface languages.
- [ ] Add a documented process for reporting bugs and requesting features.
- [ ] Evaluate dependency updates and supported Android versions regularly.

## Contributing roadmap ideas

Please open a GitHub Issue with the problem, expected benefit, and affected Android versions. Do not include VPN subscription links, private keys, passwords, or other sensitive connection details.

---

# نقشهٔ راه

این نقشه مجموعه‌ای از اولویت‌های پیشنهادی است، نه وعده یا زمان‌بندی انتشار. اولویت‌ها ممکن است با توجه به ظرفیت نگهداری، بازخورد کاربران و وابستگی‌های بالادستی تغییر کنند. پیش از شروع کار گسترده، برای گفتگو دربارهٔ ایده یک Issue باز کنید.

## نسخهٔ مبنای مخزن

Manifest اندروید در مخزن، نسخهٔ برنامه را ۱.۲.۰ (`versionCode` 3) مشخص می‌کند. این مورد نسخهٔ سورس مخزن را بیان می‌کند و به معنی جدیدترین انتشار APK در GitHub نیست.

- [x] پشتیبانی از کانفیگ‌های VLESS، VMess، Trojan، Shadowsocks، SOCKS و HTTP.
- [x] اشتراک‌های چندمنبعی با به‌روزرسانی خودکار، بررسی تأخیر Xray، انتخاب بهترین سرور و failover خودکار.
- [x] مسیریابی هوشمند، دورزدن VPN برای برنامه‌های انتخابی و مسیر جایگزین اختیاری WARP.
- [x] نگهداری مستندات دوزبانهٔ پروژه، راهنمای نصب امن، پیش‌نیازهای ساخت و نکات مجوزدهی.

## اولویت‌های بعدی

- [ ] افزودن CI قابل‌تکرار و بدون اطلاعات محرمانه برای بررسی سورس و اعتبارسنجی ساخت.
- [ ] مستندسازی مجوزهای برنامه، نگهداری داده‌های محلی و نکات حریم خصوصی.
- [ ] گسترش آزمون‌های خودکار برای واردکردن کانفیگ و مسیر جایگزین اتصال.
- [ ] بهبود یادداشت‌های انتشار و انتشار اطلاعات سازگاری/آزمایش برای هر نسخه.

## ایده‌های آینده

- [ ] بهبود راه‌اندازی اولیه و دسترس‌پذیری در زبان‌های رابط پشتیبانی‌شده.
- [ ] مستندسازی روند گزارش باگ و درخواست قابلیت.
- [ ] بررسی منظم به‌روزرسانی وابستگی‌ها و نسخه‌های پشتیبانی‌شدهٔ اندروید.

## پیشنهاد ایده برای نقشهٔ راه

یک GitHub Issue شامل مشکل، فایدهٔ موردانتظار و نسخه‌های اندروید مربوط باز کنید. لینک اشتراک VPN، کلید خصوصی، رمز یا اطلاعات حساس اتصال را ارسال نکنید.
