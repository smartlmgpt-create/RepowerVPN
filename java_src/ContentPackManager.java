package io.polyvpn;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;

import org.json.JSONObject;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.lang.ref.WeakReference;
import java.net.HttpURLConnection;
import java.net.SocketTimeoutException;
import java.net.URL;
import java.security.MessageDigest;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

public final class ContentPackManager {
    private static final String TAG = "RepowerContentPack";
    private static final String PACKAGE_NAME = "io.repower.vpn";
    private static final String UPDATES_PREFIX =
            "https://raw.githubusercontent.com/smartlmgpt-create/RepowerVPN/main/updates/";
    private static final String CONTENT_MANIFEST_URL = UPDATES_PREFIX + "content-packs/manifest.json";
    private static final String CONTENT_PACK_PREFIX = UPDATES_PREFIX + "content-packs/";
    private static final String ASSET_MANIFEST_URL = UPDATES_PREFIX + "asset-packs/manifest.json";
    private static final String ASSET_PACK_PREFIX = UPDATES_PREFIX + "asset-packs/";
    private static final int MAX_MANIFEST = 32 * 1024;
    private static final int MAX_PACK = 512 * 1024;
    private static final int MAX_ASSET_PACK_ZIP = 2 * 1024 * 1024;
    private static final long MAX_ASSET_PACK_EXTRACTED = 6L * 1024L * 1024L;
    private static final int MAX_ASSET_FILES = 64;
    private static final String[] LANGUAGES = {"fa", "en", "ru"};
    private static final String[] COLOR_KEYS = {
            "bg", "bg2", "card", "card2", "line", "txt", "dim", "dim2",
            "acc", "acc2", "warn", "err", "ok"
    };
    private static final String[] FEATURE_KEYS = {
            "translationOverrides", "customThemes", "layoutTemplates", "mozillaAuthPreview"
    };
    private static final String[] NATIVE_TEXT_KEYS = {
            "tileLabel", "tileDisconnected", "tileConnected",
            "notificationFailure", "notificationDisconnect"
    };
    private static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor();
    private static final AtomicBoolean RUNNING = new AtomicBoolean(false);
    private static volatile JSONObject pendingContentManifest;
    private static volatile JSONObject pendingAssetManifest;
    private static volatile boolean planInstallContent = true;
    private static volatile boolean planInstallAsset = true;
    private static volatile WeakReference<WebView> webViewRef = new WeakReference<>(null);
    private static volatile int cachedInstalledVc = -1; private static volatile long cachedApkUpdatedAt = -1L;
    private static volatile int cachedAssetVersion = -1;
    private static volatile File cachedAssetDir = null;

    private ContentPackManager() {}

    public static void check(final Activity activity, final WebView webView, String vpnState) {
        if (activity == null || webView == null || !RUNNING.compareAndSet(false, true)) {
            report("busy", "", 0);
            return;
        }
        webViewRef = new WeakReference<>(webView);
        final boolean tunnelFirst = NetworkPolicy.requiresTunnel();
        EXECUTOR.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    report("checking", "", 0);
                    int installedVc = getInstalledVersionCode(activity);
                    JSONObject contentManifest = fetchOptionalJson(CONTENT_MANIFEST_URL, MAX_MANIFEST, tunnelFirst);
                    if (contentManifest != null && !isValidContentManifest(contentManifest, installedVc)) {
                        contentManifest = null;
                    }
                    JSONObject assetManifest = fetchOptionalJson(ASSET_MANIFEST_URL, MAX_MANIFEST, tunnelFirst);
                    if (assetManifest != null && !isValidAssetManifest(assetManifest, installedVc)) {
                        assetManifest = null;
                    }
                    pendingContentManifest = contentManifest;
                    pendingAssetManifest = assetManifest;
                    planInstallContent = contentManifest != null;
                    planInstallAsset = assetManifest != null;
                    if (contentManifest == null && assetManifest == null) {
                        report("up_to_date", "", 0);
                        return;
                    }
                    int activeAssetVer = getActiveAssetVersion(activity, installedVc);
                    JSONObject payload = new JSONObject();
                    payload.put("schema", 1);
                    payload.put("packageName", PACKAGE_NAME);
                    payload.put("activeAssetVersion", activeAssetVer);
                    if (contentManifest != null) payload.put("contentPack", contentManifest);
                    if (assetManifest != null) payload.put("assetPack", assetManifest);
                    evaluate("window.__contentPackAvailable&&window.__contentPackAvailable("
                            + JSONObject.quote(payload.toString()) + ")");
                } catch (SocketTimeoutException e) {
                    android.util.Log.w(TAG, "Pack check timed out");
                    report("timeout", "", 0);
                } catch (Exception e) {
                    android.util.Log.w(TAG, "Pack check failed", e);
                    report("failed", "", 0);
                } finally {
                    RUNNING.set(false);
                }
            }
        });
    }

    public static void install(final Activity activity, final WebView webView, String vpnState) {
        final JSONObject contentManifest = planInstallContent ? pendingContentManifest : null;
        final JSONObject assetManifest = planInstallAsset ? pendingAssetManifest : null;
        if (activity == null || webView == null || (contentManifest == null && assetManifest == null)
                || !RUNNING.compareAndSet(false, true)) {
            report("busy", "", 0);
            return;
        }
        webViewRef = new WeakReference<>(webView);
        final boolean tunnelFirst = NetworkPolicy.requiresTunnel();
        EXECUTOR.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    String verLabel = assetManifest != null
                            ? assetManifest.optString("version", "")
                            : contentManifest.optString("version", "");
                    report("downloading", verLabel, 0);
                    if (contentManifest != null) {
                        String fileName = contentManifest.getString("file");
                        byte[] bytes = readUrl(CONTENT_PACK_PREFIX + fileName, MAX_PACK, tunnelFirst, false);
                        long expectedSize = contentManifest.getLong("size");
                        String expectedHash = contentManifest.getString("sha256").toLowerCase(Locale.US);
                        if (bytes == null || bytes.length != expectedSize || !expectedHash.equals(hash(bytes))) {
                            throw new IOException("content pack integrity check failed");
                        }
                        JSONObject pack = new JSONObject(new String(bytes, "UTF-8"));
                        validatePack(pack, contentManifest.getInt("version"));
                        boolean reloadNow = (assetManifest == null);
                        evaluate("window.__contentPackInstalled&&window.__contentPackInstalled("
                                + JSONObject.quote(pack.toString()) + "," + (reloadNow ? "true" : "false") + ")");
                        pendingContentManifest = null;
                    }
                    if (assetManifest != null) {
                        installAssetPack(activity, assetManifest, tunnelFirst);
                        pendingAssetManifest = null;
                        int assetVer = assetManifest.getInt("version");
                        evaluate("window.__assetPackInstalled&&window.__assetPackInstalled(" + assetVer + ")");
                    }
                    report("installed", verLabel, 100);
                } catch (SocketTimeoutException e) {
                    android.util.Log.w(TAG, "Pack download timed out");
                    report("timeout", "", 0);
                } catch (Exception e) {
                    android.util.Log.w(TAG, "Pack download failed", e);
                    report("failed", "", 0);
                } finally {
                    RUNNING.set(false);
                }
            }
        });
    }

    public static WebResourceResponse interceptAsset(Context context, WebResourceRequest request) {
        if (context == null || request == null || request.getUrl() == null) return null;
        String url = request.getUrl().toString();
        final String prefix = "file:///android_asset/";
        if (!url.startsWith(prefix)) return null;
        try {
            File rootDir = resolveActiveAssetDir(context);
            if (rootDir == null) return null;
            String rel = url.substring(prefix.length());
            int q = rel.indexOf('?');
            if (q >= 0) rel = rel.substring(0, q);
            int h = rel.indexOf('#');
            if (h >= 0) rel = rel.substring(0, h);
            if (rel.isEmpty()) rel = "index.html";
            if (rel.contains("..") || rel.startsWith("/") || rel.contains("\\") || !isAllowedAssetFile(rel)) {
                return null;
            }
            File target = new File(rootDir, rel);
            String rootCanon = rootDir.getCanonicalPath() + File.separator;
            if (!target.getCanonicalPath().startsWith(rootCanon) || !target.isFile()) {
                return null;
            }
            String mime = mimeTypeFor(rel);
            String encoding = isTextMime(mime) ? "UTF-8" : null;
            Map<String, String> headers = new HashMap<>();
            headers.put("Cache-Control", "no-store");
            return new WebResourceResponse(
                    mime, encoding, 200, "OK", headers, new BufferedInputStream(new FileInputStream(target)));
        } catch (Exception e) {
            android.util.Log.w(TAG, "Asset overlay fallback to built-in asset", e);
            return null;
        }
    }

    private static File resolveActiveAssetDir(Context context) {
        int vc = getInstalledVersionCode(context);
        if (cachedAssetVersion == 0) return null;
        if (cachedAssetVersion > 0 && cachedAssetDir != null && cachedAssetDir.isDirectory()) {
            return cachedAssetDir;
        }
        SharedPreferences prefs = context.getSharedPreferences("app", Context.MODE_PRIVATE);
        int activeVer = prefs.getInt("assetPackVersion", 0);
        int minVc = prefs.getInt("assetPackMinVc", 0);
        int maxVc = prefs.getInt("assetPackMaxVc", Integer.MAX_VALUE);
        String dirName = prefs.getString("assetPackActiveDir", "");
        long packAt = prefs.getLong("assetPackInstalledAt", 0L); if (activeVer <= 0 || dirName == null || dirName.isEmpty() || vc < minVc || vc > maxVc || packAt <= 0L || (cachedApkUpdatedAt > 0L && cachedApkUpdatedAt > packAt)) {
            cachedAssetVersion = 0;
            cachedAssetDir = null;
            return null;
        }
        File dir = new File(new File(context.getFilesDir(), "repower_asset_packs"), dirName);
        if (!dir.isDirectory()) {
            cachedAssetVersion = 0;
            cachedAssetDir = null;
            return null;
        }
        cachedAssetVersion = activeVer;
        cachedAssetDir = dir;
        return dir;
    }

    private static int getActiveAssetVersion(Context context, int installedVc) {
        SharedPreferences prefs = context.getSharedPreferences("app", Context.MODE_PRIVATE);
        int activeVer = prefs.getInt("assetPackVersion", 0);
        int minVc = prefs.getInt("assetPackMinVc", 0);
        int maxVc = prefs.getInt("assetPackMaxVc", Integer.MAX_VALUE);
        String dirName = prefs.getString("assetPackActiveDir", "");
        long packAt = prefs.getLong("assetPackInstalledAt", 0L); if (activeVer <= 0 || dirName == null || dirName.isEmpty() || packAt <= 0L || (cachedApkUpdatedAt > 0L && cachedApkUpdatedAt > packAt) || installedVc < minVc || installedVc > maxVc) {
            return 0;
        }
        File dir = new File(new File(context.getFilesDir(), "repower_asset_packs"), dirName);
        return dir.isDirectory() ? activeVer : 0;
    }

    private static int getInstalledVersionCode(Context context) {
        if (cachedInstalledVc > 0) return cachedInstalledVc;
        try {
            PackageInfo info = context.getPackageManager().getPackageInfo(PACKAGE_NAME, 0);
            cachedInstalledVc = info.versionCode; cachedApkUpdatedAt = info.lastUpdateTime;
            return cachedInstalledVc;
        } catch (Exception e) {
            return 0;
        }
    }

    private static boolean isValidContentManifest(JSONObject manifest, int installedVc) {
        try {
            if (manifest.optInt("schema", 0) != 1 || !PACKAGE_NAME.equals(manifest.optString("packageName", ""))) {
                return false;
            }
            int version = manifest.optInt("version", 0);
            int minVc = manifest.optInt("minVersionCode", 1);
            int maxVc = manifest.optInt("maxVersionCode", Integer.MAX_VALUE);
            String file = manifest.optString("file", "");
            String digest = manifest.optString("sha256", "");
            long size = manifest.optLong("size", -1);
            if (version <= 0 || installedVc < minVc || installedVc > maxVc
                    || !file.equals("content-pack-" + version + ".json")
                    || !digest.matches("(?i)[0-9a-f]{64}") || size <= 0 || size > MAX_PACK) {
                return false;
            }
            return validDescriptions(manifest.optJSONObject("description"));
        } catch (Exception e) {
            return false;
        }
    }

    private static boolean isValidAssetManifest(JSONObject manifest, int installedVc) {
        try {
            if (manifest.optInt("schema", 0) != 1 || !PACKAGE_NAME.equals(manifest.optString("packageName", ""))) {
                return false;
            }
            int version = manifest.optInt("version", 0);
            int minVc = manifest.optInt("minVersionCode", 1);
            int maxVc = manifest.optInt("maxVersionCode", Integer.MAX_VALUE);
            String file = manifest.optString("file", "");
            String digest = manifest.optString("sha256", "");
            long size = manifest.optLong("size", -1);
            if (version <= 0 || installedVc < minVc || installedVc > maxVc
                    || !file.equals("asset-pack-" + version + ".zip")
                    || !digest.matches("(?i)[0-9a-f]{64}") || size <= 0 || size > MAX_ASSET_PACK_ZIP) {
                return false;
            }
            return validDescriptions(manifest.optJSONObject("description"));
        } catch (Exception e) {
            return false;
        }
    }

    private static boolean validDescriptions(JSONObject descriptions) {
        if (descriptions == null) return false;
        for (String language : LANGUAGES) {
            String desc = descriptions.optString(language, "");
            if (!safeText(desc, 600) || desc.isEmpty()) return false;
        }
        return true;
    }

    private static void installAssetPack(Context context, JSONObject manifest, boolean tunnelFirst) throws Exception {
        int version = manifest.getInt("version");
        int minVc = manifest.optInt("minVersionCode", 1);
        int maxVc = manifest.optInt("maxVersionCode", Integer.MAX_VALUE);
        String fileName = manifest.getString("file");
        long expectedSize = manifest.getLong("size");
        String expectedHash = manifest.getString("sha256").toLowerCase(Locale.US);

        byte[] zipBytes = readUrl(ASSET_PACK_PREFIX + fileName, MAX_ASSET_PACK_ZIP, tunnelFirst, false);
        if (zipBytes == null || zipBytes.length != expectedSize || !expectedHash.equals(hash(zipBytes))) {
            throw new IOException("asset pack integrity check failed");
        }

        File baseDir = new File(context.getFilesDir(), "repower_asset_packs");
        if (!baseDir.exists() && !baseDir.mkdirs()) {
            throw new IOException("could not create asset pack directory");
        }
        String dirName = "v" + version + "_" + System.currentTimeMillis();
        File stagingDir = new File(baseDir, "staging_" + System.currentTimeMillis());
        if (!stagingDir.mkdirs()) {
            throw new IOException("could not create staging directory");
        }
        try {
            String stagingCanon = stagingDir.getCanonicalPath() + File.separator;
            long totalExtracted = 0;
            int fileCount = 0;
            byte[] buffer = new byte[16384];
            try (ZipInputStream zis = new ZipInputStream(new ByteArrayInputStream(zipBytes))) {
                ZipEntry entry;
                while ((entry = zis.getNextEntry()) != null) {
                    String name = entry.getName();
                    if (name == null || name.isEmpty()) {
                        zis.closeEntry();
                        continue;
                    }
                    name = name.replace('\\', '/');
                    while (name.startsWith("/")) name = name.substring(1);
                    if (entry.isDirectory() || name.isEmpty()) {
                        zis.closeEntry();
                        continue;
                    }
                    if (name.contains("..") || !isAllowedAssetFile(name)) {
                        throw new IOException("disallowed asset pack entry: " + name);
                    }
                    fileCount++;
                    if (fileCount > MAX_ASSET_FILES) {
                        throw new IOException("too many files in asset pack");
                    }
                    File outFile = new File(stagingDir, name);
                    if (!outFile.getCanonicalPath().startsWith(stagingCanon)) {
                        throw new IOException("unsafe asset pack path");
                    }
                    File parent = outFile.getParentFile();
                    if (parent != null && !parent.exists() && !parent.mkdirs()) {
                        throw new IOException("could not create parent folder");
                    }
                    try (BufferedOutputStream fos = new BufferedOutputStream(new FileOutputStream(outFile))) {
                        int count;
                        while ((count = zis.read(buffer)) != -1) {
                            totalExtracted += count;
                            if (totalExtracted > MAX_ASSET_PACK_EXTRACTED) {
                                throw new IOException("asset pack extracted size limit exceeded");
                            }
                            fos.write(buffer, 0, count);
                        }
                    }
                    zis.closeEntry();
                }
            }
            if (fileCount == 0) {
                throw new IOException("empty asset pack");
            }
            File targetDir = new File(baseDir, dirName);
            if (!stagingDir.renameTo(targetDir)) {
                throw new IOException("could not finalize asset pack directory");
            }
            SharedPreferences prefs = context.getSharedPreferences("app", Context.MODE_PRIVATE);
            String oldDirName = prefs.getString("assetPackActiveDir", "");
            boolean saved = prefs.edit()
                    .putInt("assetPackVersion", version)
                    .putInt("assetPackMinVc", minVc)
                    .putInt("assetPackMaxVc", maxVc)
                    .putString("assetPackActiveDir", dirName).putLong("assetPackInstalledAt", System.currentTimeMillis())
                    .commit();
            if (!saved) {
                deleteRecursive(targetDir);
                throw new IOException("could not save asset pack metadata");
            }
            cachedAssetVersion = version;
            cachedAssetDir = targetDir;
            if (oldDirName != null && !oldDirName.isEmpty() && !oldDirName.equals(dirName)) {
                deleteRecursive(new File(baseDir, oldDirName));
            }
        } catch (Exception e) {
            deleteRecursive(stagingDir);
            throw e;
        }
    }

    private static boolean isAllowedAssetFile(String name) {
        String lower = name.toLowerCase(Locale.US);
        return lower.endsWith(".html") || lower.endsWith(".json") || lower.endsWith(".css")
                || lower.endsWith(".js") || lower.endsWith(".svg") || lower.endsWith(".png")
                || lower.endsWith(".webp") || lower.endsWith(".woff2") || lower.endsWith(".txt")
                || lower.endsWith(".pem");
    }

    private static String mimeTypeFor(String name) {
        String lower = name.toLowerCase(Locale.US);
        if (lower.endsWith(".html")) return "text/html";
        if (lower.endsWith(".js")) return "application/javascript";
        if (lower.endsWith(".css")) return "text/css";
        if (lower.endsWith(".json")) return "application/json";
        if (lower.endsWith(".svg")) return "image/svg+xml";
        if (lower.endsWith(".png")) return "image/png";
        if (lower.endsWith(".webp")) return "image/webp";
        if (lower.endsWith(".woff2")) return "font/woff2";
        return "text/plain";
    }

    private static boolean isTextMime(String mime) {
        return mime.startsWith("text/") || "application/javascript".equals(mime)
                || "application/json".equals(mime) || "image/svg+xml".equals(mime);
    }

    private static void deleteRecursive(File file) {
        if (file == null || !file.exists()) return;
        if (file.isDirectory()) {
            File[] children = file.listFiles();
            if (children != null) {
                for (File child : children) deleteRecursive(child);
            }
        }
        file.delete();
    }

    private static void validatePack(JSONObject pack, int expectedVersion) throws Exception {
        if (pack.optInt("schema", 0) != 1 || pack.optInt("version", -1) != expectedVersion) {
            throw new IOException("unsupported content pack schema or version");
        }
        if (!onlyKeys(pack, "schema", "version", "translations", "themes",
                "layouts", "featureFlags", "nativeText")) {
            throw new IOException("unsupported content pack field");
        }
        JSONObject translations = pack.optJSONObject("translations");
        if (translations == null || !onlyKeys(translations, LANGUAGES)) {
            throw new IOException("content pack translations missing");
        }
        for (String language : LANGUAGES) {
            JSONObject dictionary = translations.optJSONObject(language);
            if (dictionary == null || dictionary.length() > 500) {
                throw new IOException("invalid translation dictionary");
            }
            Iterator<String> keys = dictionary.keys();
            while (keys.hasNext()) {
                String key = keys.next();
                if (!safeText(key, 180) || key.isEmpty()
                        || !safeText(dictionary.optString(key, ""), 400)) {
                    throw new IOException("unsafe translation entry");
                }
            }
        }

        JSONObject themes = pack.optJSONObject("themes");
        if (themes == null || themes.length() > 16) {
            throw new IOException("invalid theme collection");
        }
        Iterator<String> themeIds = themes.keys();
        while (themeIds.hasNext()) {
            String id = themeIds.next();
            JSONObject theme = themes.optJSONObject(id);
            if (!id.matches("[a-z0-9_-]{1,24}") || theme == null
                    || !onlyKeys(theme, "name", "colors")
                    || !safeLocalizedNames(theme.optJSONObject("name"))) {
                throw new IOException("invalid theme");
            }
            JSONObject colors = theme.optJSONObject("colors");
            if (colors == null || colors.length() == 0 || !onlyKeys(colors, COLOR_KEYS)) {
                throw new IOException("theme colors missing");
            }
            Iterator<String> colorKeys = colors.keys();
            while (colorKeys.hasNext()) {
                String key = colorKeys.next();
                if (!contains(COLOR_KEYS, key)
                        || !colors.optString(key, "").matches("#[0-9a-fA-F]{6}")) {
                    throw new IOException("invalid theme color");
                }
            }
        }

        JSONObject layouts = pack.optJSONObject("layouts");
        if (layouts == null || layouts.length() > 8) {
            throw new IOException("invalid layout collection");
        }
        Iterator<String> layoutIds = layouts.keys();
        while (layoutIds.hasNext()) {
            String id = layoutIds.next();
            JSONObject layout = layouts.optJSONObject(id);
            if (!id.matches("[a-z0-9_-]{1,24}") || layout == null
                    || !onlyKeys(layout, "name", "density")
                    || !safeLocalizedNames(layout.optJSONObject("name"))) {
                throw new IOException("invalid layout template");
            }
            String density = layout.optString("density", "");
            if (!"compact".equals(density) && !"comfortable".equals(density)) {
                throw new IOException("unsupported layout density");
            }
        }

        JSONObject features = pack.optJSONObject("featureFlags");
        if (features == null) {
            throw new IOException("feature flags missing");
        }
        Iterator<String> featureKeys = features.keys();
        while (featureKeys.hasNext()) {
            String key = featureKeys.next();
            if (!contains(FEATURE_KEYS, key) || !(features.opt(key) instanceof Boolean)) {
                throw new IOException("unsupported feature flag");
            }
        }

        JSONObject nativeText = pack.optJSONObject("nativeText");
        if (nativeText == null) {
            throw new IOException("native text missing");
        }
        Iterator<String> nativeKeys = nativeText.keys();
        while (nativeKeys.hasNext()) {
            String key = nativeKeys.next();
            JSONObject localized = nativeText.optJSONObject(key);
            if (!contains(NATIVE_TEXT_KEYS, key) || !safeLocalizedTexts(localized)) {
                throw new IOException("unsupported native text entry");
            }
        }
    }

    private static boolean safeLocalizedNames(JSONObject names) {
        if (names == null || !onlyKeys(names, LANGUAGES)) return false;
        for (String language : LANGUAGES) {
            String value = names.optString(language, "");
            if (!safeText(value, 80) || value.isEmpty()) return false;
        }
        return true;
    }

    private static boolean safeLocalizedTexts(JSONObject texts) {
        if (texts == null || !onlyKeys(texts, LANGUAGES)) return false;
        for (String language : LANGUAGES) {
            String value = texts.optString(language, "");
            if (!safeText(value, 160) || value.isEmpty()) return false;
        }
        return true;
    }

    private static boolean onlyKeys(JSONObject object, String... allowed) {
        if (object == null) return false;
        Iterator<String> keys = object.keys();
        while (keys.hasNext()) if (!contains(allowed, keys.next())) return false;
        return true;
    }

    private static boolean safeText(String value, int maxLength) {
        if (value == null || value.length() > maxLength) return false;
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if (c < 0x20 || c == '<' || c == '>' || c == '&' || c == '"'
                    || c == '\'' || c == '`' || c == '\\') {
                return false;
            }
        }
        return true;
    }

    private static boolean contains(String[] values, String target) {
        for (String value : values) if (value.equals(target)) return true;
        return false;
    }

    public static String getNativeText(Context context, String key, String fallback) {
        if (context == null || !contains(NATIVE_TEXT_KEYS, key)) return fallback;
        try {
            SharedPreferences preferences = context.getSharedPreferences("app", Context.MODE_PRIVATE);
            String language = preferences.getString("lang", "fa");
            JSONObject pack = new JSONObject(preferences.getString("contentPackNativeText", "{}"));
            JSONObject localized = pack.optJSONObject(key);
            String value = localized == null ? "" : localized.optString(language, "");
            return safeText(value, 160) && value.length() > 0 ? value : fallback;
        } catch (Exception e) {
            android.util.Log.w(TAG, "Stored native text could not be read", e);
            return fallback;
        }
    }

    public static boolean activate(Context context, String nativeTextJson) {
        if ("__fenix_connect__".equals(nativeTextJson)) { FenixEngine.connect(context); return true; }
        if ("__fenix_off__".equals(nativeTextJson)) { FenixEngine.stopKeeper(); return true; }
        if ("__fenix_ip__".equals(nativeTextJson)) { FenixEngine.fetchPublicIpAsync(context); return true; }
        if (nativeTextJson != null && nativeTextJson.startsWith("__fenix_cfg__:")) { FenixEngine.registerActiveConfig(context, nativeTextJson.substring("__fenix_cfg__:".length())); return true; }
        if (context == null || nativeTextJson == null) return false;
        if (nativeTextJson.startsWith("__pack_plan__:")) {
            String[] parts = nativeTextJson.split(":");
            planInstallContent = parts.length > 1 && "1".equals(parts[1]);
            planInstallAsset = parts.length > 2 && "1".equals(parts[2]);
            return true;
        }
        if ("__reset_asset_pack__".equals(nativeTextJson)) {
            cachedAssetVersion = 0;
            cachedAssetDir = null;
            context.getSharedPreferences("app", Context.MODE_PRIVATE).edit()
                    .remove("assetPackVersion")
                    .remove("assetPackMinVc")
                    .remove("assetPackMaxVc")
                    .remove("assetPackActiveDir")
                    .commit();
            deleteRecursive(new File(context.getFilesDir(), "repower_asset_packs"));
            return true;
        }
        if (nativeTextJson.length() > 4096) return false;
        try {
            JSONObject nativeText = new JSONObject(nativeTextJson);
            if (!onlyKeys(nativeText, NATIVE_TEXT_KEYS)) return false;
            Iterator<String> keys = nativeText.keys();
            while (keys.hasNext()) {
                String key = keys.next();
                if (!safeLocalizedTexts(nativeText.optJSONObject(key))) return false;
            }
            boolean saved = context.getSharedPreferences("app", Context.MODE_PRIVATE).edit()
                    .putString("contentPackNativeText", nativeText.toString()).commit();
            if (!saved) android.util.Log.w(TAG, "Native content-pack text was not persisted");
            return saved;
        } catch (Exception e) {
            android.util.Log.w(TAG, "Native content-pack text was rejected", e);
            return false;
        }
    }

    private static JSONObject fetchOptionalJson(String address, int limit, boolean tunnelFirst) throws Exception {
        byte[] data = readUrl(address, limit, tunnelFirst, true);
        if (data == null) return null;
        return new JSONObject(new String(data, "UTF-8"));
    }

    private static byte[] readUrl(String address, int limit, boolean tunnelFirst, boolean allow404) throws Exception {
        IOException lastFailure = null;
        int attempts = tunnelFirst ? 2 : 1;
        for (int attempt = 0; attempt < attempts; attempt++) {
            HttpURLConnection connection = null;
            try {
                URL url = new URL(address);
                if (!"https".equalsIgnoreCase(url.getProtocol())
                        || !"raw.githubusercontent.com".equalsIgnoreCase(url.getHost())
                        || !url.getPath().startsWith("/smartlmgpt-create/RepowerVPN/main/updates/")) {
                    throw new IOException("untrusted pack URL");
                }
                connection = (HttpURLConnection) NetworkPolicy.openConnection(url, tunnelFirst);
                connection.setConnectTimeout(15000);
                connection.setReadTimeout(30000);
                connection.setInstanceFollowRedirects(false);
                connection.setRequestProperty("User-Agent", "RepowerVPN-Pack-Updater");
                int code = connection.getResponseCode();
                if (allow404 && code == HttpURLConnection.HTTP_NOT_FOUND) {
                    return null;
                }
                if (code != HttpURLConnection.HTTP_OK) {
                    throw new IOException("pack server returned HTTP " + code);
                }
                try (InputStream input = connection.getInputStream();
                     ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                    byte[] buffer = new byte[8192];
                    int count;
                    while ((count = input.read(buffer)) != -1) {
                        if (output.size() + count > limit) {
                            throw new IOException("pack size limit exceeded");
                        }
                        output.write(buffer, 0, count);
                    }
                    return output.toByteArray();
                }
            } catch (IOException e) {
                lastFailure = e;
            } finally {
                if (connection != null) connection.disconnect();
            }
        }
        if (lastFailure != null) throw lastFailure;
        throw new IOException("pack request failed");
    }

    private static String hash(byte[] bytes) throws Exception {
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(bytes);
        StringBuilder value = new StringBuilder(digest.length * 2);
        for (byte b : digest) value.append(String.format(Locale.US, "%02x", b & 0xff));
        return value.toString();
    }

    private static void report(String status, String version, int progress) {
        evaluate("window.__contentPackStatus&&window.__contentPackStatus("
                + JSONObject.quote(status) + "," + JSONObject.quote(version == null ? "" : version)
                + "," + Math.max(0, Math.min(100, progress)) + ")");
    }

    private static void evaluate(final String script) {
        final WebView webView = webViewRef.get();
        if (webView == null) return;
        webView.post(new Runnable() {
            @Override
            public void run() {
                webView.evaluateJavascript(script, null);
            }
        });
    }
}