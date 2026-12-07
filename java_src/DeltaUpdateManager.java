package io.polyvpn;

import android.app.Activity;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageInstaller;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.util.Log;
import android.webkit.WebView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.ref.WeakReference;
import java.net.HttpURLConnection;
import java.net.SocketTimeoutException;
import java.net.URL;
import java.security.MessageDigest;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.regex.Pattern;

public final class DeltaUpdateManager {

    private static final String TAG = "RepowerUpdater";
    private static final String PACKAGE_NAME = "io.repower.vpn";
    private static final String RAW_MANIFEST_URL =
            "https://raw.githubusercontent.com/smartlmgpt-create/RepowerVPN/main/updates/release-manifest.json";
    private static final String LATEST_MANIFEST_URL =
            "https://github.com/smartlmgpt-create/RepowerVPN/releases/latest/download/update-manifest.json";
    private static final String RELEASE_API =
            "https://api.github.com/repos/smartlmgpt-create/RepowerVPN/releases/latest";
    private static final String RELEASE_PREFIX =
            "https://github.com/smartlmgpt-create/RepowerVPN/releases/download/";
    private static final long MAX_MANIFEST = 256 * 1024;
    private static final long MAX_RELEASE_JSON = 2 * 1024 * 1024;
    private static final long MAX_PATCH = 128L * 1024L * 1024L;
    private static final long MAX_APK = 256L * 1024L * 1024L;
    private static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor();
    private static final AtomicBoolean RUNNING = new AtomicBoolean(false);
    private static final AtomicBoolean INSTALL_PENDING = new AtomicBoolean(false);
    private static volatile WeakReference<WebView> webViewRef = new WeakReference<>(null);
    private static volatile PendingRelease pendingRelease = null;

    private static final class PendingRelease {
        final int versionCode;
        final String versionName;
        final String apkUrl;
        final long apkSize;
        final String apkHash;
        final String patchUrl;
        final long patchSize;
        final String patchHash;
        final String notes;
        final boolean legacy;

        PendingRelease(int versionCode, String versionName, String apkUrl, long apkSize, String apkHash,
                       String patchUrl, long patchSize, String patchHash, String notes, boolean legacy) {
            this.versionCode = versionCode;
            this.versionName = versionName;
            this.apkUrl = apkUrl;
            this.apkSize = apkSize;
            this.apkHash = apkHash;
            this.patchUrl = patchUrl;
            this.patchSize = patchSize;
            this.patchHash = patchHash;
            this.notes = notes;
            this.legacy = legacy;
        }
    }

    private DeltaUpdateManager() {}

    public static void start(final Activity activity, final WebView webView, String vpnState) {
        if (activity == null || webView == null || !RUNNING.compareAndSet(false, true)) {
            report("busy", "", 0);
            return;
        }
        webViewRef = new WeakReference<>(webView);
        final WeakReference<Activity> activityRef = new WeakReference<>(activity);
        final boolean tunnelFirst = NetworkPolicy.requiresTunnel();
        EXECUTOR.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    checkForRelease(activityRef, tunnelFirst);
                } catch (SocketTimeoutException e) {
                    Log.w(TAG, "Update request timed out");
                    report("timeout", "", 0);
                } catch (Exception e) {
                    Log.w(TAG, "Update check failed", e);
                    report("failed", "", 0);
                } finally {
                    RUNNING.set(false);
                }
            }
        });
    }

    public static void installPending(final Activity activity, final WebView webView) {
        final PendingRelease pending = pendingRelease;
        if (activity == null || webView == null || pending == null) {
            report("failed", "", 0);
            return;
        }
        webViewRef = new WeakReference<>(webView);
        if (Build.VERSION.SDK_INT >= 26 && !activity.getPackageManager().canRequestPackageInstalls()) {
            report("install_permission", pending.versionName, 0);
            final Intent permissionSettings = new Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + activity.getPackageName()));
            activity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    activity.startActivity(permissionSettings);
                }
            });
            return;
        }
        if (!RUNNING.compareAndSet(false, true)) {
            report("busy", "", 0);
            return;
        }
        final WeakReference<Activity> activityRef = new WeakReference<>(activity);
        final boolean tunnelFirst = NetworkPolicy.requiresTunnel();
        EXECUTOR.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    downloadAndInstall(activityRef, pending, tunnelFirst);
                } catch (SocketTimeoutException e) {
                    Log.w(TAG, "Update download timed out");
                    report("timeout", "", 0);
                } catch (Exception e) {
                    Log.w(TAG, "Update install failed", e);
                    report("failed", "", 0);
                } finally {
                    if (!INSTALL_PENDING.get()) {
                        RUNNING.set(false);
                    }
                }
            }
        });
    }

    private static void checkForRelease(WeakReference<Activity> activityRef, boolean tunnelFirst) throws Exception {
        Activity activity = activityRef.get();
        if (activity == null || activity.isFinishing()) {
            report("failed", "", 0);
            return;
        }
        report("checking", "", 0);
        int currentVersionCode = activity.getPackageManager().getPackageInfo(PACKAGE_NAME, 0).versionCode;

        String[] resolvedOut = new String[1];
        JSONObject manifest = getOptionalJson(RAW_MANIFEST_URL, MAX_MANIFEST, tunnelFirst, resolvedOut);
        String releaseBase = null;
        if (manifest == null) {
            manifest = getOptionalJson(LATEST_MANIFEST_URL, MAX_MANIFEST, tunnelFirst, resolvedOut);
            if (manifest != null && resolvedOut[0] != null) {
                int slash = resolvedOut[0].lastIndexOf('/');
                if (slash > 0) releaseBase = resolvedOut[0].substring(0, slash + 1);
            }
        }
        if (manifest == null) {
            JSONObject release = getJson(RELEASE_API, MAX_RELEASE_JSON, tunnelFirst, null);
            JSONArray assets = release.optJSONArray("assets");
            if (assets == null) throw new IOException("release assets missing");
            JSONObject manifestAsset = findAsset(assets, "update-manifest.json");
            if (manifestAsset == null) {
                String tagName = release.optString("tag_name", "");
                if (!releaseTagIsNewer(tagName, currentVersionName(activity))) {
                    pendingRelease = null;
                    report("up_to_date", "", 0);
                    return;
                }
                JSONObject fullAsset = findApkAsset(assets);
                if (fullAsset == null) throw new IOException("release APK missing");
                long fullSize = fullAsset.optLong("size", 0);
                PendingRelease legacy = new PendingRelease(
                        -1, tagName, assetUrl(fullAsset), fullSize, null,
                        null, 0, null, release.optString("name", ""), true);
                pendingRelease = legacy;
                notifyAvailable(legacy);
                return;
            }
            manifest = getJson(assetUrl(manifestAsset), MAX_MANIFEST, tunnelFirst, resolvedOut);
            if (resolvedOut[0] != null) {
                int slash = resolvedOut[0].lastIndexOf('/');
                if (slash > 0) releaseBase = resolvedOut[0].substring(0, slash + 1);
            }
        }

        if (manifest.optInt("schema", 0) != 1 || !PACKAGE_NAME.equals(manifest.optString("packageName", ""))) {
            throw new IOException("invalid update manifest");
        }
        int targetVersionCode = manifest.optInt("versionCode", -1);
        String targetVersionName = manifest.optString("versionName", "");
        if (targetVersionCode <= 0 || !targetVersionName.matches("[A-Za-z0-9._+-]{1,32}")) {
            throw new IOException("invalid update version metadata");
        }
        if (targetVersionCode <= currentVersionCode) {
            pendingRelease = null;
            report("up_to_date", "", 0);
            return;
        }
        JSONObject apkInfo = manifest.optJSONObject("apk");
        if (apkInfo == null) throw new IOException("APK metadata missing");
        String apkName = safeAssetName(apkInfo.optString("name", ""));
        String apkHash = validHash(apkInfo.optString("sha256", ""));
        long apkSize = apkInfo.optLong("size", -1);
        if (apkHash == null || apkSize <= 0 || apkSize > MAX_APK) {
            throw new IOException("full APK metadata invalid");
        }
        String tag = manifest.optString("tag", "v" + targetVersionName);
        if (releaseBase == null) releaseBase = RELEASE_PREFIX + tag + "/";
        String apkUrl = apkInfo.optString("url", "");
        if (apkUrl.isEmpty()) apkUrl = releaseBase + apkName;

        String patchUrl = null;
        long patchSize = 0;
        String patchHash = null;
        String basePath = activity.getPackageManager().getApplicationInfo(PACKAGE_NAME, 0).sourceDir;
        JSONObject patch = findCompatiblePatch(manifest.optJSONArray("patches"), currentVersionCode, basePath);
        if (patch != null) {
            String patchName = safeAssetName(patch.optString("name", ""));
            String pHash = validHash(patch.optString("sha256", ""));
            long pSize = patch.optLong("size", -1);
            if (pHash != null && pSize > 0 && pSize <= MAX_PATCH) {
                patchHash = pHash;
                patchSize = pSize;
                patchUrl = patch.optString("url", "");
                if (patchUrl.isEmpty()) patchUrl = releaseBase + patchName;
            }
        }

        PendingRelease pr = new PendingRelease(
                targetVersionCode, targetVersionName, apkUrl, apkSize, apkHash,
                patchUrl, patchSize, patchHash, manifest.optString("notes", ""), false);
        pendingRelease = pr;
        notifyAvailable(pr);
    }

    private static void notifyAvailable(PendingRelease pr) throws Exception {
        JSONObject info = new JSONObject();
        info.put("versionCode", pr.versionCode);
        info.put("versionName", pr.versionName);
        boolean hasDelta = pr.patchUrl != null && pr.patchSize > 0;
        info.put("mode", hasDelta ? "delta" : "full");
        info.put("downloadSize", hasDelta ? pr.patchSize : pr.apkSize);
        info.put("fullSize", pr.apkSize);
        info.put("notes", pr.notes == null ? "" : pr.notes);
        report("available", pr.versionName, 0);
        final WebView webView = webViewRef.get();
        if (webView == null) return;
        final String script = "window.__appUpdateAvailable&&window.__appUpdateAvailable("
                + JSONObject.quote(info.toString()) + ")";
        webView.post(new Runnable() {
            @Override
            public void run() {
                webView.evaluateJavascript(script, null);
            }
        });
    }

    private static void downloadAndInstall(
            WeakReference<Activity> activityRef, PendingRelease pending, boolean tunnelFirst) throws Exception {
        Activity activity = activityRef.get();
        if (activity == null || activity.isFinishing()) {
            report("failed", "", 0);
            return;
        }
        File result = File.createTempFile("repower-update-", ".apk", activity.getCacheDir());
        File patchFile = null;
        boolean reconstructed = false;
        try {
            if (!pending.legacy && pending.patchUrl != null && pending.patchHash != null) {
                patchFile = File.createTempFile("repower-update-", ".rpd", activity.getCacheDir());
                try {
                    downloadAsset(pending.patchUrl, patchFile, MAX_PATCH, pending.patchSize,
                            pending.patchHash, "download_delta", pending.versionName, tunnelFirst);
                    String basePath = activity.getPackageManager()
                            .getApplicationInfo(PACKAGE_NAME, 0).sourceDir;
                    DeltaPatch.apply(new File(basePath), patchFile, result, pending.apkSize);
                    if (!pending.apkHash.equals(hashFile(result))) {
                        throw new IOException("reconstructed APK hash mismatch");
                    }
                    reconstructed = true;
                } catch (Exception patchError) {
                    Log.w(TAG, "Delta unavailable; falling back to full APK", patchError);
                    report("delta_fallback", pending.versionName, 0);
                }
            }
            if (!reconstructed) {
                downloadAsset(pending.apkUrl, result, MAX_APK,
                        pending.legacy ? -1 : pending.apkSize,
                        pending.legacy ? null : pending.apkHash,
                        "download_full", pending.versionName, tunnelFirst);
            }
            verifyApk(activity, result, pending.legacy ? -1 : pending.versionCode,
                    pending.legacy ? null : pending.versionName);
            report("installing", pending.versionName, 0);
            install(activity, result);
            pendingRelease = null;
        } finally {
            deleteQuietly(result);
            if (patchFile != null) deleteQuietly(patchFile);
        }
    }

    private static JSONObject findCompatiblePatch(JSONArray patches, int currentVersionCode, String basePath)
            throws Exception {
        if (patches == null) return null;
        String installedHash = hashFile(new File(basePath));
        for (int i = 0; i < patches.length(); i++) {
            JSONObject patch = patches.optJSONObject(i);
            if (patch != null
                    && patch.optInt("fromVersionCode", -1) == currentVersionCode
                    && installedHash.equals(validHash(patch.optString("baseSha256", "")))) {
                return patch;
            }
        }
        return null;
    }

    private static void verifyApk(Activity activity, File apk, int expectedVersionCode, String expectedVersionName)
            throws Exception {
        PackageManager manager = activity.getPackageManager();
        int flags = Build.VERSION.SDK_INT >= 28
                ? PackageManager.GET_SIGNING_CERTIFICATES
                : PackageManager.GET_SIGNATURES;
        PackageInfo candidate = manager.getPackageArchiveInfo(apk.getAbsolutePath(), flags);
        if (candidate == null || !PACKAGE_NAME.equals(candidate.packageName)) {
            throw new IOException("APK package mismatch");
        }
        PackageInfo installed = manager.getPackageInfo(PACKAGE_NAME, flags);
        if (expectedVersionCode > 0 && candidate.versionCode != expectedVersionCode) {
            throw new IOException("APK version mismatch");
        }
        if (candidate.versionCode <= installed.versionCode) {
            throw new IOException("APK is not a newer version");
        }
        if (expectedVersionName != null && !expectedVersionName.equals(candidate.versionName)) {
            throw new IOException("APK version name mismatch");
        }
        if (!signingCertificate(candidate).equals(signingCertificate(installed))) {
            throw new IOException("APK signing certificate mismatch");
        }
    }

    private static String signingCertificate(PackageInfo info) throws Exception {
        Signature[] signatures;
        if (Build.VERSION.SDK_INT >= 28) {
            if (info.signingInfo == null) throw new IOException("APK signer missing");
            signatures = info.signingInfo.getApkContentsSigners();
        } else {
            signatures = info.signatures;
        }
        if (signatures == null || signatures.length != 1) {
            throw new IOException("unsupported APK signer set");
        }
        return hex(MessageDigest.getInstance("SHA-256").digest(signatures[0].toByteArray()));
    }

    private static void install(Activity activity, File apk) throws Exception {
        PackageInstaller installer = activity.getPackageManager().getPackageInstaller();
        PackageInstaller.SessionParams params =
                new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
        params.setAppPackageName(PACKAGE_NAME);
        params.setSize(apk.length());
        int sessionId = installer.createSession(params);
        PackageInstaller.Session session = null;
        try {
            session = installer.openSession(sessionId);
            try (InputStream input = new BufferedInputStream(new FileInputStream(apk));
                 OutputStream output = new BufferedOutputStream(session.openWrite("base.apk", 0, apk.length()))) {
                byte[] buffer = new byte[32768];
                int count;
                while ((count = input.read(buffer)) != -1) {
                    output.write(buffer, 0, count);
                }
                output.flush();
                session.fsync(output);
            }
            Intent status = new Intent(activity, UpdateInstallReceiver.class);
            status.setAction(UpdateInstallReceiver.ACTION_STATUS + sessionId);
            int pendingIntentFlags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= 31) pendingIntentFlags |= PendingIntent.FLAG_MUTABLE;
            PendingIntent pending = PendingIntent.getBroadcast(
                    activity, sessionId, status, pendingIntentFlags);
            INSTALL_PENDING.set(true);
            session.commit(pending.getIntentSender());
        } catch (Exception e) {
            INSTALL_PENDING.set(false);
            if (session != null) session.abandon();
            else installer.abandonSession(sessionId);
            throw e;
        } finally {
            if (session != null) session.close();
        }
    }

    private static JSONObject getOptionalJson(
            String address, long maxBytes, boolean tunnelFirst, String[] finalUrlOut) throws Exception {
        return withConnection(address, tunnelFirst, true, finalUrlOut, new ConnectionWork<JSONObject>() {
            @Override
            public JSONObject run(HttpURLConnection connection) throws Exception {
                connection.setRequestProperty("Accept", "application/json");
                int status = connection.getResponseCode();
                if (status == HttpURLConnection.HTTP_NOT_FOUND) return null;
                if (status != HttpURLConnection.HTTP_OK) throw new IOException("GitHub returned HTTP " + status);
                byte[] body = readLimited(connection.getInputStream(), maxBytes);
                return new JSONObject(new String(body, "UTF-8"));
            }
        });
    }

    private static JSONObject getJson(
            String address, long maxBytes, boolean tunnelFirst, String[] finalUrlOut) throws Exception {
        return withConnection(address, tunnelFirst, false, finalUrlOut, new ConnectionWork<JSONObject>() {
            @Override
            public JSONObject run(HttpURLConnection connection) throws Exception {
                connection.setRequestProperty("Accept", "application/vnd.github+json");
                int status = connection.getResponseCode();
                if (status != HttpURLConnection.HTTP_OK) throw new IOException("GitHub returned HTTP " + status);
                byte[] body = readLimited(connection.getInputStream(), maxBytes);
                return new JSONObject(new String(body, "UTF-8"));
            }
        });
    }

    private static void downloadAsset(
            String address, File destination, long maxBytes, long expectedSize, String expectedHash,
            String state, String versionName, boolean tunnelFirst) throws Exception {
        withConnection(address, tunnelFirst, false, null, new ConnectionWork<Void>() {
            @Override
            public Void run(HttpURLConnection connection) throws Exception {
                int status = connection.getResponseCode();
                if (status != HttpURLConnection.HTTP_OK) {
                    throw new IOException("GitHub asset returned HTTP " + status);
                }
                MessageDigest digest = MessageDigest.getInstance("SHA-256");
                long written = 0;
                long total = expectedSize > 0 ? expectedSize : connection.getContentLengthLong();
                try (InputStream input = new BufferedInputStream(connection.getInputStream());
                     OutputStream output = new BufferedOutputStream(new FileOutputStream(destination))) {
                    byte[] buffer = new byte[32768];
                    int count;
                    int previousProgress = -1;
                    while ((count = input.read(buffer)) != -1) {
                        written += count;
                        if (written > maxBytes || (expectedSize > 0 && written > expectedSize)) {
                            throw new IOException("download size limit exceeded");
                        }
                        digest.update(buffer, 0, count);
                        output.write(buffer, 0, count);
                        if (total > 0) {
                            int progress = (int) Math.min(100, written * 100 / total);
                            if (progress >= previousProgress + 5) {
                                report(state, versionName, progress);
                                previousProgress = progress;
                            }
                        }
                    }
                }
                if (expectedSize > 0 && written != expectedSize) {
                    throw new IOException("download length mismatch");
                }
                if (expectedHash != null && !expectedHash.equals(hex(digest.digest()))) {
                    throw new IOException("download hash mismatch");
                }
                return null;
            }
        });
    }

    private interface ConnectionWork<T> {
        T run(HttpURLConnection connection) throws Exception;
    }

    private static <T> T withConnection(
            String address, boolean tunnelFirst, boolean allow404, String[] finalUrlOut, ConnectionWork<T> work)
            throws Exception {
        int attempts = tunnelFirst ? 2 : 1;
        IOException lastFailure = null;
        for (int attempt = 0; attempt < attempts; attempt++) {
            HttpURLConnection connection = null;
            try {
                boolean useTunnel = tunnelFirst && attempt == 0;
                String current = address;
                for (int hop = 0; hop < 6; hop++) {
                    connection = open(current, useTunnel);
                    int code = connection.getResponseCode();
                    if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
                        String loc = connection.getHeaderField("Location");
                        connection.disconnect();
                        connection = null;
                        if (loc == null || loc.isEmpty()) throw new IOException("missing redirect target");
                        current = new URL(new URL(current), loc).toString();
                        continue;
                    }
                    if (finalUrlOut != null && finalUrlOut.length > 0) finalUrlOut[0] = current;
                    if (allow404 && code == HttpURLConnection.HTTP_NOT_FOUND) return null;
                    return work.run(connection);
                }
                throw new IOException("too many redirects");
            } catch (IOException e) {
                lastFailure = e;
            } finally {
                if (connection != null) connection.disconnect();
            }
        }
        if (lastFailure != null) throw lastFailure;
        throw new IOException("update request failed");
    }

    private static HttpURLConnection open(String address, boolean throughTunnel) throws Exception {
        URL url = new URL(address);
        String host = url.getHost() == null ? "" : url.getHost().toLowerCase(Locale.US);
        String path = url.getPath() == null ? "" : url.getPath();
        boolean trusted = "https".equalsIgnoreCase(url.getProtocol()) && (
                ("github.com".equals(host) && path.startsWith("/smartlmgpt-create/RepowerVPN/"))
                || ("api.github.com".equals(host) && path.startsWith("/repos/smartlmgpt-create/RepowerVPN/"))
                || ("raw.githubusercontent.com".equals(host) && path.startsWith("/smartlmgpt-create/RepowerVPN/"))
                || "objects.githubusercontent.com".equals(host)
                || "release-assets.githubusercontent.com".equals(host)
                || "github-releases.githubusercontent.com".equals(host));
        if (!trusted) {
            throw new IOException("untrusted update URL: " + host);
        }
        HttpURLConnection connection = (HttpURLConnection) NetworkPolicy.openConnection(url, throughTunnel);
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(45000);
        connection.setInstanceFollowRedirects(false);
        connection.setRequestProperty("User-Agent", "RepowerVPN-Android-Updater");
        return connection;
    }

    private static byte[] readLimited(InputStream input, long limit) throws Exception {
        try (InputStream in = input; ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[8192];
            int count;
            long total = 0;
            while ((count = in.read(buffer)) != -1) {
                total += count;
                if (total > limit) throw new IOException("response size limit exceeded");
                output.write(buffer, 0, count);
            }
            return output.toByteArray();
        }
    }

    private static JSONObject findAsset(JSONArray assets, String name) {
        for (int i = 0; i < assets.length(); i++) {
            JSONObject asset = assets.optJSONObject(i);
            if (asset != null && name.equals(asset.optString("name", ""))) return asset;
        }
        return null;
    }

    private static JSONObject findApkAsset(JSONArray assets) {
        for (int i = 0; i < assets.length(); i++) {
            JSONObject asset = assets.optJSONObject(i);
            if (asset != null && asset.optString("name", "").toLowerCase(Locale.US).endsWith(".apk")) return asset;
        }
        return null;
    }

    private static String assetUrl(JSONObject asset) throws Exception {
        String address = asset.optString("browser_download_url", "");
        if (!address.startsWith(RELEASE_PREFIX)) throw new IOException("invalid GitHub release asset URL");
        return address;
    }

    private static String safeAssetName(String name) throws Exception {
        if (name.isEmpty() || name.length() > 120 || !name.matches("[A-Za-z0-9._-]+")) {
            throw new IOException("invalid update asset name");
        }
        return name;
    }

    private static String validHash(String value) {
        return value != null && value.matches("(?i)[0-9a-f]{64}") ? value.toLowerCase(Locale.US) : null;
    }

    private static String hashFile(File file) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        try (InputStream input = new BufferedInputStream(new FileInputStream(file))) {
            byte[] buffer = new byte[32768];
            int count;
            while ((count = input.read(buffer)) != -1) digest.update(buffer, 0, count);
        }
        return hex(digest.digest());
    }

    private static String hex(byte[] bytes) {
        StringBuilder result = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) result.append(String.format(Locale.US, "%02x", value & 0xff));
        return result.toString();
    }

    private static boolean releaseTagIsNewer(String tag, String currentVersion) throws Exception {
        int[] remote = versionParts(tag);
        int[] current = versionParts(currentVersion);
        if (remote == null || current == null) throw new IOException("release version is invalid");
        for (int i = 0; i < remote.length; i++) {
            if (remote[i] != current[i]) return remote[i] > current[i];
        }
        return false;
    }

    private static int[] versionParts(String value) {
        java.util.regex.Matcher matcher = Pattern.compile("(\\d+)\\.(\\d+)\\.(\\d+)").matcher(value);
        if (!matcher.find()) return null;
        try {
            return new int[] {
                    Integer.parseInt(matcher.group(1)),
                    Integer.parseInt(matcher.group(2)),
                    Integer.parseInt(matcher.group(3))
            };
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static String currentVersionName(Activity activity) throws Exception {
        return activity.getPackageManager().getPackageInfo(PACKAGE_NAME, 0).versionName;
    }

    static void reportInstallStatus(Context context, String status) {
        report(status, "", 0);
    }

    static void finishInstallStatus(Context context, String status) {
        INSTALL_PENDING.set(false);
        RUNNING.set(false);
        report(status, "", 0);
    }

    private static void report(String status, String version, int progress) {
        final WebView webView = webViewRef.get();
        if (webView == null) return;
        final String script = "window.__appUpdateStatus&&window.__appUpdateStatus("
                + JSONObject.quote(status) + "," + JSONObject.quote(version == null ? "" : version)
                + "," + Math.max(0, Math.min(100, progress)) + ")";
        webView.post(new Runnable() {
            @Override
            public void run() {
                webView.evaluateJavascript(script, null);
            }
        });
    }

    private static void deleteQuietly(File file) {
        if (file != null && file.exists() && !file.delete()) {
            Log.w(TAG, "Could not remove temporary update file");
        }
    }
}