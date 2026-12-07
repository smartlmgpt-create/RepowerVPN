# Permissions and local data

Repower VPN 1.3.0 uses the following Android permissions and package visibility:

| Permission or declaration | Purpose |
| --- | --- |
| `INTERNET` | Connect to VPN endpoints and retrieve user-configured subscriptions and supported service data. |
| `ACCESS_NETWORK_STATE` | Detect connectivity changes and support reconnection behavior. |
| `FOREGROUND_SERVICE` | Keep the VPN service running while connected. |
| `WAKE_LOCK` | Support VPN service operation when the device is idle. |
| `POST_NOTIFICATIONS` | Show VPN status and its disconnect action on Android 13 and later. The user can deny or later revoke notification access. |
| `REQUEST_INSTALL_PACKAGES` | Start Android's installer for an update the user requested. The user must allow installs from this app and confirm each installation. |
| `BIND_VPN_SERVICE` on the VPN service | Allows Android's VPN system to bind to the app's VPN service; it is not a user-granted runtime permission. |
| `BIND_JOB_SERVICE` on the job service | Allows Android to run the app's scheduled background job; it is not a user-granted runtime permission. |
| `<queries>` for `MAIN` / `LAUNCHER` | Limits package visibility to launchable apps so the per-app VPN picker can show apps a user can open. The broad `QUERY_ALL_PACKAGES` permission is not requested. |

## Data stored on the device

- Server configurations, subscription addresses, preferences, the selected language, and the per-app bypass list are stored in the app's WebView local storage or private app preferences.
- Recently fetched channel messages are cached locally for offline viewing.
- The accepted content pack and appearance choices are stored in the app's local WebView storage; the small set of native tile/notification text overrides is stored in private app preferences. They are separate from VPN configurations and are not included in the encrypted configuration backup.
- Update downloads are temporarily stored in the app cache. A compatible delta is applied to the exact installed base APK; the app reconstructs and verifies a complete APK locally before handing it to Android. Temporary APK and patch files are removed after the installer request.
- The WARP identity, including its private key and account credentials, is stored in app-local data. In this version it is **not encrypted at rest**. Password-encrypted backups do not change how the active identity is stored.
- Mozilla OAuth access/refresh tokens and the short-lived PKCE verifier/state are stored as AES-GCM ciphertext in private preferences, with the encryption key held in Android Keystore. If Mozilla issues a refresh token, the app attempts to refresh an expired access token automatically; a failed refresh requires signing in again. Tokens are not exposed to the WebView or written to logs. Sign-out removes the app's local token data and cancels in-flight local refreshes; it does not revoke a Mozilla browser session.
- Diagnostic logs are kept locally; crash reports may be written to the app-specific files directory. Use the in-app redacted log export before sharing diagnostics.
- Android device backup is enabled in the manifest. Android backup behavior is governed by the device and account settings.

Use **Settings → Privacy & backups → Clear app data**, or Android's app-storage controls, to remove local app data. Clearing app data also removes the stored WARP identity and local configuration. Exported backups and shared configuration links can contain connection secrets; share them only with trusted recipients.

The app makes network requests when a user connects, refreshes configured subscriptions or sources, requests channel content, uses WARP, or checks for updates. APK update checks use the GitHub Releases API. A small data-only content-pack manifest is checked at most once per 24 hours against this project's GitHub repository; pack data is downloaded only after the user accepts the update prompt. The pack may contain plain-text UI and tile/notification language overrides, allowlisted theme colors, fixed layout choices, and supported content-pack switches. It cannot provide or execute code or configure OAuth. If an authorized Mozilla OAuth client is configured in a future signed build, sign-in occurs in the external browser and the app exchanges the authorization code only with the configured HTTPS token endpoint. Destinations for other requests depend on the selected configuration and enabled features. This document does not promise that those destinations or services are operated by Repower VPN.

The in-app updater downloads only a delta when a valid matching patch is published, but Android still installs a complete reconstructed APK and always asks the user to confirm. If no compatible delta exists, the updater can download the full APK instead. It verifies the package name, version, SHA-256 digest, and signing certificate before opening the installer.

## VPN traffic routing and exclusions

While the VPN is active, Android is configured to route default IPv4 (`0.0.0.0/0`) and IPv6 (`::/0`) traffic through the VPN interface. Xray intercepts DNS requests from that interface and uses HTTPS DNS-over-HTTPS endpoints (`https://1.1.1.1/dns-query` and `https://8.8.8.8/dns-query`) with IP-literal hosts, avoiding a plaintext DNS bootstrap or ISP-DNS fallback. These DoH requests follow Xray's routing rules and use the selected proxy by default.

The VPN interface and foreground service remain active while a replacement server is being established. If an attempt fails, the localized notification retains an explicit disconnect action, and traffic can be dropped inside the tunnel rather than falling back to the device's direct route. If all failover candidates fail, the app's existing terminal-failure behavior disconnects the VPN; Android then resumes its normal direct network routing.

The VPN app itself is excluded from its own VPN so it can establish and manage the proxy connection. Apps explicitly selected in the Per-App bypass list are also outside the tunnel. Their traffic, and traffic before the VPN connects or after it is disconnected/revoked, is not protected by this tunnel.

---

# مجوزها و داده‌های محلی

نسخهٔ ۱.۳.۰ رپاور وی‌پی‌ان از مجوزها و قابلیت رؤیت بسته‌های زیر استفاده می‌کند:

| مجوز یا اعلان | کاربرد |
| --- | --- |
| `INTERNET` | اتصال به سرورهای VPN و دریافت اشتراک‌های تنظیم‌شده توسط کاربر و دادهٔ سرویس‌های پشتیبانی‌شده. |
| `ACCESS_NETWORK_STATE` | تشخیص تغییر وضعیت اینترنت و پشتیبانی از اتصال مجدد. |
| `FOREGROUND_SERVICE` | فعال نگه‌داشتن سرویس VPN هنگام اتصال. |
| `WAKE_LOCK` | پشتیبانی از عملکرد سرویس VPN هنگام بی‌کار بودن دستگاه. |
| `POST_NOTIFICATIONS` | نمایش وضعیت VPN و دکمهٔ قطع اتصال در Android 13 و جدیدتر؛ کاربر می‌تواند اجازهٔ اعلان را ندهد یا بعداً لغو کند. |
| `REQUEST_INSTALL_PACKAGES` | برای اجرای نصب‌کنندهٔ اندروید پس از درخواست صریح کاربر برای به‌روزرسانی استفاده می‌شود. کاربر باید اجازهٔ نصب از این برنامه را فعال کند و هر نصب را جداگانه تأیید کند. |
| `BIND_VPN_SERVICE` روی سرویس VPN | اجازه می‌دهد سیستم VPN اندروید به سرویس برنامه متصل شود؛ مجوز زمان‌اجرای کاربر نیست. |
| `BIND_JOB_SERVICE` روی سرویس زمان‌بندی | اجازه می‌دهد اندروید کار پس‌زمینهٔ زمان‌بندی‌شده را اجرا کند؛ مجوز زمان‌اجرای کاربر نیست. |
| `<queries>` برای `MAIN` / `LAUNCHER` | رؤیت برنامه‌های دارای آیکن اجرا را برای فهرست Per-App محدود می‌کند. مجوز گستردهٔ `QUERY_ALL_PACKAGES` درخواست نمی‌شود. |

## داده‌هایی که روی دستگاه می‌مانند

- کانفیگ سرورها، نشانی اشتراک‌ها، تنظیمات، زبان انتخابی و فهرست برنامه‌های خارج از VPN در local storage رابط WebView یا تنظیمات خصوصی برنامه نگهداری می‌شوند.
- پیام‌های تازهٔ کانال برای مشاهدهٔ آفلاین به‌صورت محلی ذخیره می‌شوند.
- بستهٔ محتوای پذیرفته‌شده و انتخاب ظاهر در local storage رابط WebView ذخیره می‌شوند؛ چند متن محدود tile/اعلان نیز در تنظیمات خصوصی برنامه قرار می‌گیرند. این داده‌ها جدا از کانفیگ‌های VPN هستند و داخل پشتیبان رمزگذاری‌شدهٔ کانفیگ قرار نمی‌گیرند.
- فایل‌های موقت به‌روزرسانی در cache برنامه نگهداری می‌شوند. اگر delta با APK پایهٔ دقیقِ نصب‌شده سازگار باشد، برنامه از آن استفاده می‌کند و APK کامل را محلی بازسازی و بررسی می‌کند؛ سپس آن را به نصب‌کنندهٔ اندروید می‌دهد. فایل‌های APK و patch موقت پس از درخواست نصب حذف می‌شوند.
- هویت WARP شامل کلید خصوصی و اطلاعات حساب در داده‌های محلی برنامه ذخیره می‌شود. در این نسخه این اطلاعات **هنگام ذخیره‌سازی رمزگذاری نمی‌شوند**. رمزگذاری پشتیبان به معنی رمزگذاری هویت فعال روی دستگاه نیست.
- توکن‌های دسترسی/نوسازی OAuth Mozilla و verifier/state موقت PKCE به‌صورت AES-GCM در تنظیمات خصوصی رمزگذاری می‌شوند و کلید رمزگذاری در Android Keystore می‌ماند. اگر Mozilla توکن نوسازی بدهد، برنامه پس از انقضای توکن دسترسی به‌طور خودکار نوسازی را امتحان می‌کند؛ در صورت شکست باید دوباره وارد شوید. توکن به WebView داده یا در لاگ نوشته نمی‌شود. خروج، توکن محلی را پاک و نوسازی درحال‌اجرا را لغو می‌کند؛ اما نشست مرورگر Mozilla را باطل نمی‌کند.
- لاگ‌های عیب‌یابی محلی‌اند؛ گزارش خطا ممکن است در پوشهٔ فایل‌های اختصاصی برنامه نوشته شود. پیش از اشتراک‌گذاری، از خروجی پالایش‌شدهٔ لاگ استفاده کنید.
- پشتیبان‌گیری اندروید در Manifest فعال است. رفتار پشتیبان‌گیری اندروید تابع تنظیمات دستگاه و حساب کاربر است.

از مسیر **تنظیمات ← حریم خصوصی و پشتیبان‌گیری ← پاک‌کردن داده‌ها** یا تنظیمات فضای ذخیره‌سازی برنامه در اندروید برای حذف داده‌های محلی استفاده کنید. این کار هویت WARP و کانفیگ‌های ذخیره‌شده را نیز حذف می‌کند. پشتیبان‌های خروجی و لینک‌های اشتراک‌گذاری کانفیگ ممکن است اطلاعات محرمانهٔ اتصال داشته باشند؛ آن‌ها را فقط با گیرندگان مورداعتماد به اشتراک بگذارید.

برنامه هنگام اتصال، تازه‌سازی اشتراک‌ها یا منابع تنظیم‌شده، دریافت محتوای کانال، استفاده از WARP یا بررسی به‌روزرسانی درخواست شبکه می‌فرستد. بررسی APK از GitHub Releases API استفاده می‌کند. Manifest بستهٔ داده‌ای حداکثر هر ۲۴ ساعت یک‌بار از مخزن همین پروژه در GitHub بررسی می‌شود؛ بسته فقط پس از تأیید کاربر دریافت می‌شود. بسته می‌تواند متن ترجمهٔ رابط و tile/اعلان، رنگ‌های مجاز تم، چیدمان‌های ثابت و فلگ‌های دسته‌های پشتیبانی‌شده داشته باشد و نمی‌تواند کد اجراشدنی ارائه یا اجرا کند یا OAuth را پیکربندی کند. اگر در بیلد امضاشده‌ای در آینده OAuth client مجاز Mozilla تنظیم شود، ورود در مرورگر خارجی انجام می‌شود و برنامه کد را فقط به token endpoint امن تنظیم‌شده می‌فرستد. مقصدهای دیگر به کانفیگ انتخاب‌شده و قابلیت‌های فعال بستگی دارند. این مستند ادعا نمی‌کند که مقصدها یا سرویس‌ها متعلق به نگه‌دارندهٔ Repower VPN هستند.

به‌روزرسان درون‌برنامه‌ای فقط وقتی delta معتبر و سازگار منتشر شده باشد همان تغییرات را دریافت می‌کند؛ بااین‌حال اندروید در نهایت APK کاملِ بازسازی‌شده را نصب می‌کند و همیشه تأیید کاربر لازم است. اگر delta سازگار موجود نباشد، فایل کامل APK دریافت می‌شود. پیش از بازکردن نصب‌کننده، نام بسته، نسخه، SHA-256 و گواهی امضای APK بررسی می‌شوند.

## مسیریابی ترافیک VPN و استثناها

تا زمانی که VPN فعال است، اندروید مسیر پیش‌فرض IPv4 (`0.0.0.0/0`) و IPv6 (`::/0`) را به رابط VPN هدایت می‌کند. Xray درخواست‌های DNS ورودی از این رابط را رهگیری می‌کند و از DoH روی HTTPS (`https://1.1.1.1/dns-query` و `https://8.8.8.8/dns-query`) با نشانی‌های IP مستقیم استفاده می‌کند؛ بنابراین برای راه‌اندازی DNS از DNS متنی یا DNS اپراتور fallback نمی‌شود. این درخواست‌های DoH از قواعد مسیریابی Xray پیروی می‌کنند و به‌طور پیش‌فرض از پراکسی انتخاب‌شده می‌روند.

هنگام برقراری اتصال به سرور جایگزین، رابط VPN و سرویس foreground فعال می‌مانند. اگر تلاشی شکست بخورد، اعلان محلی‌شده امکان قطع صریح را حفظ می‌کند و ممکن است ترافیک داخل تونل متوقف شود، اما به مسیر مستقیم دستگاه برنمی‌گردد. اگر همهٔ تلاش‌های failover شکست بخورند، رفتار نهایی فعلی برنامه VPN را قطع می‌کند و اندروید دوباره مسیر عادی و مستقیم شبکه را فعال می‌کند.

خود برنامهٔ VPN از تونل خودش مستثنا است تا بتواند اتصال پراکسی را برقرار و مدیریت کند. برنامه‌هایی که کاربر در فهرست Per-App برای دورزدن انتخاب کرده نیز خارج از تونل هستند. ترافیک آن‌ها و ترافیک پیش از اتصال VPN یا پس از قطع/لغو آن توسط تونل محافظت نمی‌شود.
