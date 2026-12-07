# In-app update releases

The rebuilt v1.3.0 app (`versionCode` 11) checks the latest GitHub Release when the user taps **Check for updates**. A release must include its full signed APK and `update-manifest.json`; it may also include one or more `.rpd` delta assets. The updater downloads a delta only when both the installed version code and the SHA-256 of the installed base APK match the manifest. It reconstructs the complete APK locally, then verifies its package name, version, SHA-256, and signing certificate against the installed app before invoking Android's installer.

Android installs complete APK packages, not individual changed files. Delta updates reduce network transfer, but they still reconstruct and install the full APK locally. Android requires the user to allow app installs from Repower VPN and confirm the installation. If the manifest or a compatible delta is unavailable, the updater uses the full APK fallback.

## Publishing a future release

1. Increase both `versionName` and `versionCode` in `app/AndroidManifest.xml`. Build and sign the APK with the same signing certificate used by the installed version.
2. Keep the exact signed APK that users installed as the delta base. A re-signed or rebuilt APK is not an interchangeable base even if its version number is identical.
3. Generate assets for an update from v1.3.0 (`versionCode` 11) to v1.4.0 (`versionCode` 12):

   ```sh
   python scripts/create_delta_release.py \
     --base-apk path/to/exact-installed-1.3.0.apk \
     --target-apk path/to/RepowerVpn-1.4.0.apk \
     --from-version-code 11 \
     --version-name 1.4.0 \
     --version-code 12 \
     --output-dir path/to/release-assets
   ```

4. Run `python scripts/test_delta_patch.py` and verify the target APK's signature, package, and version before publishing.
5. Upload the target full APK and the generated `update-manifest.json` to the GitHub Release. If the script includes a patch in the manifest, also upload that named `.rpd` file. Always upload the full APK so users without a matching base can still update.

The generator omits a patch from the manifest if it is not sufficiently smaller than the full APK or exceeds the updater's 128 MiB patch limit. The manifest contains the expected SHA-256 values and file sizes; the app rejects mismatched or oversized assets. Release assets should be immutable after publication because users' installed-base hashes bind each delta to an exact APK.

The APK delta updater and separate content-pack manager are available in this build. Users on older builds without those features need a one-time manual APK update. APK installs still require Android's install confirmation.

## Data-only content packs

The app checks `updates/content-packs/manifest.json` in this repository at most once per 24 hours. It shows the localized description, version, and download size before downloading anything. The user can accept or decline; only an accepted pack is downloaded and applied. A manual **Check language and appearance packs** button is also available.

Content packs update existing UI translation keys, a small allowlist of native tile/notification text, allowlisted theme colors, the built-in compact/comfortable layout choices, and supported feature switches. These switches can enable or disable only behavior already implemented in the APK; they cannot add functions or configure OAuth. Mozilla OAuth PKCE, secure token storage, login state, and the Android redirect handler are present, but sign-in remains disabled until an authorized RepowerVPN client, endpoints, scopes, and redirect are configured in a signed APK. See `docs/FENIX_AUTH.md`. Mozilla sign-in alone does not grant VPN access, a 50 GB quota, or server configuration. Packs are JSON data only: the app rejects unknown fields, unsupported colors/layouts, unsafe text, oversized files, mismatched sizes, and SHA-256 mismatches. No JavaScript, HTML, CSS, or other executable content is accepted. New executable behavior still requires a signed APK update.

To publish a pack, add `content-pack-N.json` under `updates/content-packs/` and regenerate the manifest:

```sh
python scripts/create_content_pack_manifest.py \
  --pack-file updates/content-packs/content-pack-2.json \
  --version 2 \
  --min-version-code 6 \
  --description-fa "توضیح کوتاه تغییرات" \
  --description-en "Short update description" \
  --description-ru "Краткое описание обновления"
```

Commit the pack and generated `manifest.json` to the `main` branch. Keep each versioned pack file available because the manifest hash binds the download to its exact contents. The current schema limits packs to 512 KiB and supports the existing `fa`, `en`, and `ru` interface languages.

---

# انتشار به‌روزرسانی درون‌برنامه‌ای

نسخهٔ بازسازی‌شدهٔ ۱.۳.۰ (`versionCode` 11) هنگام انتخاب دکمهٔ **بررسی به‌روزرسانی** آخرین GitHub Release را بررسی می‌کند. انتشار باید APK کاملِ امضاشده و فایل `update-manifest.json` داشته باشد و می‌تواند یک یا چند فایل delta با پسوند `.rpd` نیز داشته باشد. به‌روزرسان فقط وقتی delta را می‌گیرد که هم کد نسخه و هم SHA-256 فایل APK پایهٔ نصب‌شده با Manifest مطابقت کند. سپس APK کامل را در دستگاه بازسازی و نام بسته، نسخه، SHA-256 و گواهی امضای آن را با برنامهٔ نصب‌شده بررسی می‌کند و نصب‌کنندهٔ اندروید را باز می‌کند.

اندروید بستهٔ کامل APK را نصب می‌کند، نه فایل‌های تغییرکرده را به‌تنهایی. delta فقط حجم انتقال شبکه را کم می‌کند و APK کامل در دستگاه بازسازی و نصب می‌شود. کاربر باید اجازهٔ نصب از Repower VPN را فعال کند و نصب را در اندروید تأیید کند. اگر Manifest یا delta سازگار موجود نباشد، APK کامل به‌عنوان جایگزین دریافت می‌شود.

## انتشار نسخهٔ آینده

۱. هر دو مقدار `versionName` و `versionCode` را در `app/AndroidManifest.xml` افزایش دهید. APK را با همان گواهی امضای نسخهٔ نصب‌شده بسازید.
۲. دقیقاً همان APK امضاشده‌ای را که کاربر نصب کرده به‌عنوان پایهٔ delta نگه دارید. APK با امضای مجدد یا ساخت مجدد، حتی با شماره‌نسخهٔ یکسان، پایهٔ قابل‌جایگزینی نیست.
۳. برای نمونه، فایل‌های به‌روزرسانی از نسخهٔ ۱.۳.۰ (`versionCode` 11) به ۱.۴.۰ (`versionCode` 12) را بسازید:

   ```sh
   python scripts/create_delta_release.py \
     --base-apk path/to/exact-installed-1.3.0.apk \
     --target-apk path/to/RepowerVpn-1.4.0.apk \
     --from-version-code 11 \
     --version-name 1.4.0 \
     --version-code 12 \
     --output-dir path/to/release-assets
   ```

۴. دستور `python scripts/test_delta_patch.py` را اجرا کنید و پیش از انتشار، امضا، نام بسته و نسخهٔ APK مقصد را بررسی کنید.
۵. APK کامل مقصد و `update-manifest.json` را در GitHub Release بارگذاری کنید. اگر اسکریپت patch را در Manifest قرار داد، فایل `.rpd` با همان نام را هم بارگذاری کنید. APK کامل را همیشه منتشر کنید تا کاربرانی که پایهٔ سازگار ندارند نیز بتوانند به‌روزرسانی کنند.

اگر delta به‌اندازهٔ کافی از APK کامل کوچک‌تر نباشد یا از سقف ۱۲۸ مگابایتی به‌روزرسان بیشتر باشد، سازنده آن را از Manifest حذف می‌کند. Manifest شامل SHA-256 و اندازهٔ موردانتظار فایل‌هاست و برنامه فایل‌های نامعتبر یا بیش‌ازحد بزرگ را نمی‌پذیرد. پس از انتشار، فایل‌های Release را تغییر ندهید؛ SHA-256 پایه، هر delta را به APK دقیق نصب‌شده پیوند می‌دهد.

به‌روزرسان و مدیر بسته‌های محتوای جداگانه در این بیلد موجودند. کاربران نسخه‌های قدیمی‌تر که این قابلیت‌ها را ندارند باید یک بار APK را دستی به‌روزرسانی کنند. نصب همچنان به تأیید اندروید نیاز دارد.

## بسته‌های محتوای داده‌ای

برنامه حداکثر هر ۲۴ ساعت Manifest مسیر `updates/content-packs/manifest.json` را در همین مخزن بررسی می‌کند. پیش از دریافت، توضیح محلی‌شده، نسخه و حجم به کاربر نشان داده می‌شود. کاربر می‌تواند به‌روزرسانی را بپذیرد یا رد کند؛ فقط پس از پذیرش، بسته دریافت و اعمال می‌شود. دکمهٔ **بررسی بسته‌های زبان و ظاهر** نیز برای بررسی دستی وجود دارد.

بسته‌ها کلیدهای ترجمهٔ موجود در رابط، تعدادی متن ثابت tile/اعلان، رنگ‌های مجاز تم، چیدمان‌های فشرده/راحتِ ازپیش‌پیاده‌سازی‌شده و فلگ‌های پشتیبانی‌شده را تغییر می‌دهند؛ بسته نمی‌تواند OAuth را پیکربندی یا فعال کند. زیرساخت PKCE، نگهداری امن توکن، وضعیت ورود و callback اندروید در APK وجود دارد، اما تا دریافت client، endpoint، scope و redirect مجاز برای RepowerVPN ورود غیرفعال است. جزئیات در `docs/FENIX_AUTH.md` است. ورود Mozilla به‌تنهایی دسترسی VPN، سهمیهٔ ۵۰ گیگابایت یا کانفیگ سرور نمی‌دهد. بسته JSON داده‌ای است: فیلد ناشناخته، رنگ یا چیدمان پشتیبانی‌نشده، متن ناامن، فایل بزرگ‌تر از حد، اندازهٔ نادرست و SHA-256 نامطابق رد می‌شود. JavaScript، HTML، CSS یا کد اجرایی پذیرفته نمی‌شود. قابلیت اجرایی جدید همچنان به APK امضاشده نیاز دارد.

برای انتشار بسته، فایل `content-pack-N.json` را در `updates/content-packs/` قرار دهید و Manifest را بسازید:

```sh
python scripts/create_content_pack_manifest.py \
  --pack-file updates/content-packs/content-pack-2.json \
  --version 2 \
  --min-version-code 6 \
  --description-fa "توضیح کوتاه تغییرات" \
  --description-en "Short update description" \
  --description-ru "Краткое описание обновления"
```

بسته و `manifest.json` تولیدشده را در شاخهٔ `main` ثبت کنید. فایل هر نسخه را نگه دارید، چون هش Manifest دانلود را به محتوای دقیق همان فایل متصل می‌کند. سقف فعلی ۵۱۲ کیلوبایت است و زبان‌های موجود فارسی، انگلیسی و روسی پشتیبانی می‌شوند.
