package io.polyvpn;

import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.VpnService;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.util.Base64;
import android.util.Log;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.net.HttpURLConnection;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicInteger;

public class FenixEngine {
    private static final String TAG = "FenixEngine";
    private static final Proxy LOCAL_HTTP_PROXY =
            new Proxy(Proxy.Type.HTTP, new InetSocketAddress("127.0.0.1", 10809));
    private static final AtomicInteger KEEPER_GEN = new AtomicInteger(0);
    private static volatile boolean keeperActive = false;
    private static volatile String activeConfigJson = null;
    private static volatile String activeLabel = "Mozilla VPN";
    private static volatile long passExpiresAtSec = 0L;
    private static volatile long lastPassRefreshSec = 0L;
    private static volatile long lastHealAtMs = 0L;

    public static void connect(final Context context) {
        final Context app = context.getApplicationContext();
        new Thread(() -> {
            try {
                FenixStore store = new FenixStore(app);
                String activeId = resolveActiveId(store);
                if (activeId == null) throw new Exception("No active Mozilla account. Please login first.");

                FenixAuth auth = new FenixAuth(store);
                String accessToken = auth.accessToken(activeId);

                Log.d(TAG, "Fetching Proxy Pass...");
                FenixGuardian.PassData pass = fetchPassWithRefresh(auth, activeId, accessToken);
                long nowSec = System.currentTimeMillis() / 1000L;
                long expSec = jwtExpOrDefault(pass.token, nowSec + 3600L);
                savePassAndQuota(app, store, activeId, pass, nowSec, expSec);

                Log.d(TAG, "Testing Fastly MASQUE Servers...");
                FenixServers.Server server = FenixServers.getFastestServer(store);

                Log.d(TAG, "Building Xray Config for VpnSvc...");
                String config = FenixConfig.buildTunnelConfig(server, pass.token, 1080);

                String label = "Mozilla VPN" + (server.country != null && server.country.length() > 0 ? " (" + server.country + ")" : "");
                FenixStore.Acct acct = store.account(activeId);
                JSONObject meta = new JSONObject();
                meta.put("host", server.host);
                meta.put("address", server.address != null ? server.address : server.host);
                meta.put("port", server.port);
                meta.put("country", server.country != null ? server.country : "");
                meta.put("name", server.name != null ? server.name : "");
                meta.put("latencyMs", server.latencyMs);
                meta.put("email", acct != null && acct.email != null ? acct.email : "");
                meta.put("quotaRemaining", pass.remainingBytes);
                meta.put("quotaLimit", pass.limitBytes);

                activeLabel = label;
                activeConfigJson = config;
                lastPassRefreshSec = nowSec;
                passExpiresAtSec = expSec;
                lastHealAtMs = System.currentTimeMillis();

                String script = "window.__fenixConnectConfig&&window.__fenixConnectConfig("
                        + JSONObject.quote(config) + ","
                        + JSONObject.quote(label) + ","
                        + JSONObject.quote(meta.toString()) + ");";

                if (evalInMain(script)) {
                    Log.i(TAG, "Handed Fenix Xray config to MainActivity/VpnSvc: " + server.host);
                    startKeeper(app);
                    return;
                }

                if (VpnService.prepare(app) != null) {
                    throw new Exception("Open app to grant VPN permission first.");
                }
                startVpnService(app, config, label);
                startKeeper(app);
                Log.i(TAG, "Started VpnSvc directly with Fenix config");
            } catch (Exception e) {
                Log.e(TAG, "Fenix connect failed", e);
                final String msg = e.getMessage() != null ? e.getMessage() : e.getClass().getSimpleName();
                evalInMain("window.__fenixConnectFailed&&window.__fenixConnectFailed(" + JSONObject.quote(msg) + ");");
                new Handler(Looper.getMainLooper()).post(() ->
                        Toast.makeText(app, "Fenix: " + msg, Toast.LENGTH_LONG).show());
            }
        }).start();
    }

    public static void registerActiveConfig(Context context, String cfgJson) {
        if (context == null || cfgJson == null || cfgJson.length() < 20) return;
        activeConfigJson = cfgJson;
        startKeeper(context.getApplicationContext());
    }

    public static void stopKeeper() {
        keeperActive = false;
        KEEPER_GEN.incrementAndGet();
    }

    private static void startKeeper(final Context app) {
        keeperActive = true;
        final int gen = KEEPER_GEN.incrementAndGet();
        Thread t = new Thread(() -> keeperLoop(app, gen), "fenix-keeper");
        t.setDaemon(true);
        t.start();
    }

    private static void keeperLoop(Context app, int gen) {
        if (!sleepAbortable(25000L, gen)) return;
        int cycle = 0;
        int failStreak = 0;
        while (keeperActive && KEEPER_GEN.get() == gen) {
            if (!sleepAbortable(30000L, gen)) return;
            cycle++;

            String st = readVpnState();
            if ("disconnected".equals(st) || (st != null && st.startsWith("error:"))) {
                if (!sleepAbortable(3000L, gen)) return;
                st = readVpnState();
                if ("disconnected".equals(st) || (st != null && st.startsWith("error:"))) {
                    Log.i(TAG, "VpnSvc stopped (" + st + "); Fenix keeper exiting");
                    stopKeeper();
                    return;
                }
            }
            if (!isFenixServiceOwner()) {
                Log.i(TAG, "Non-Fenix VPN active; Fenix keeper exiting");
                stopKeeper();
                return;
            }
            if ("connecting".equals(st) || "checking".equals(st)) {
                continue;
            }

            long nowSec = System.currentTimeMillis() / 1000L;
            boolean needRefresh = (passExpiresAtSec > 0 && nowSec >= passExpiresAtSec - 900L)
                    || (nowSec - lastPassRefreshSec >= 1500L);

            if (!needRefresh && (cycle % 2 == 0) && hasNetwork(app)) {
                if (probeTunnel()) {
                    failStreak = 0;
                } else {
                    if (!sleepAbortable(4000L, gen)) return;
                    if (probeTunnel()) {
                        failStreak = 0;
                    } else {
                        failStreak++;
                        Log.w(TAG, "Fenix tunnel probe failed (streak=" + failStreak + ")");
                    }
                }
            }

            if ((cycle % 3 == 0) && hasNetwork(app)) {
                syncQuotaQuietly(app);
            }

            if ((needRefresh || failStreak >= 2)
                    && (System.currentTimeMillis() - lastHealAtMs >= 60000L)
                    && hasNetwork(app)) {
                boolean switchServer = failStreak >= 2;
                if (refreshAndReloadVpn(app, switchServer)) {
                    failStreak = 0;
                }
                lastHealAtMs = System.currentTimeMillis();
            }
        }
    }

    private static boolean refreshAndReloadVpn(Context app, boolean switchServer) {
        PowerManager.WakeLock wl = null;
        try {
            PowerManager pm = (PowerManager) app.getSystemService(Context.POWER_SERVICE);
            if (pm != null) {
                wl = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "repower:fenix_heal");
                wl.setReferenceCounted(false);
                wl.acquire(20000L);
            }
            if (VpnService.prepare(app) != null) return false;
            String baseCfg = activeConfigJson;
            if (baseCfg == null) return false;

            FenixStore store = new FenixStore(app);
            String activeId = resolveActiveId(store);
            if (activeId == null) return false;
            FenixAuth auth = new FenixAuth(store);
            String accessToken = auth.accessToken(activeId);
            FenixGuardian.PassData pass = fetchPassWithRefresh(auth, activeId, accessToken);
            long nowSec = System.currentTimeMillis() / 1000L;
            long expSec = jwtExpOrDefault(pass.token, nowSec + 3600L);
            savePassAndQuota(app, store, activeId, pass, nowSec, expSec);

            FenixServers.Server newServer = switchServer ? FenixServers.getFastestServer(store) : null;
            String updatedCfg = patchTunnelConfig(baseCfg, pass.token, newServer);
            String label = activeLabel;
            if (newServer != null) {
                label = "Mozilla VPN" + (newServer.country != null && newServer.country.length() > 0
                        ? " (" + newServer.country + ")" : "");
                activeLabel = label;
            }
            activeConfigJson = updatedCfg;
            lastPassRefreshSec = nowSec;
            passExpiresAtSec = expSec;

            if (!keeperActive) return false;
            startVpnService(app, updatedCfg, label);
            Log.i(TAG, "Fenix keeper refreshed tunnel silently (switchServer=" + switchServer + ")");
            return true;
        } catch (Exception e) {
            Log.w(TAG, "Fenix keeper refresh failed: " + e.getMessage());
            return false;
        } finally {
            if (wl != null && wl.isHeld()) {
                try { wl.release(); } catch (Exception ignored) {}
            }
        }
    }

    private static String patchTunnelConfig(String cfgJson, String newPassToken, FenixServers.Server newServer)
            throws Exception {
        JSONObject root = new JSONObject(cfgJson);
        JSONArray outbounds = root.optJSONArray("outbounds");
        if (outbounds != null) {
            for (int i = 0; i < outbounds.length(); i++) {
                JSONObject ob = outbounds.optJSONObject(i);
                if (ob != null && "fenix-out".equals(ob.optString("tag", ""))) {
                    JSONObject settings = ob.optJSONObject("settings");
                    if (settings != null) {
                        JSONObject headers = settings.optJSONObject("headers");
                        if (headers == null) {
                            headers = new JSONObject();
                            settings.put("headers", headers);
                        }
                        headers.put("Proxy-Authorization", "Bearer " + newPassToken);
                        if (newServer != null) {
                            String dial = (newServer.address != null && newServer.address.length() > 0)
                                    ? newServer.address : newServer.host;
                            JSONArray servers = settings.optJSONArray("servers");
                            if (servers != null && servers.length() > 0) {
                                JSONObject srvObj = servers.optJSONObject(0);
                                if (srvObj != null) {
                                    srvObj.put("address", dial);
                                    srvObj.put("port", newServer.port);
                                }
                            }
                        }
                    }
                    JSONObject ss = ob.optJSONObject("streamSettings");
                    if (ss != null) {
                        if (ss.optJSONObject("sockopt") == null) {
                            ss.put("sockopt", new JSONObject()
                                    .put("tcpKeepAliveInterval", 25)
                                    .put("tcpKeepAliveIdle", 30)
                                    .put("tcpNoDelay", true));
                        }
                        if (newServer != null) {
                            JSONObject tls = ss.optJSONObject("tlsSettings");
                            if (tls != null) tls.put("serverName", newServer.host);
                        }
                    }
                    break;
                }
            }
        }
        return root.toString();
    }

    private static boolean probeTunnel() {
        String[] urls = {
                "https://www.gstatic.com/generate_204",
                "https://cp.cloudflare.com/generate_204"
        };
        for (String u : urls) {
            HttpURLConnection conn = null;
            try {
                conn = (HttpURLConnection) new URL(u).openConnection(LOCAL_HTTP_PROXY);
                conn.setConnectTimeout(5000);
                conn.setReadTimeout(5000);
                conn.setInstanceFollowRedirects(false);
                int code = conn.getResponseCode();
                if (code == 204 || code == 200) return true;
            } catch (Exception ignored) {
            } finally {
                if (conn != null) conn.disconnect();
            }
        }
        return false;
    }

    private static boolean hasNetwork(Context context) {
        try {
            ConnectivityManager cm = (ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
            if (cm == null) return true;
            if (Build.VERSION.SDK_INT >= 23) {
                Network n = cm.getActiveNetwork();
                if (n == null) return false;
                NetworkCapabilities caps = cm.getNetworkCapabilities(n);
                return caps != null && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET);
            }
            android.net.NetworkInfo info = cm.getActiveNetworkInfo();
            return info != null && info.isConnected();
        } catch (Exception e) {
            return true;
        }
    }

    private static void startVpnService(Context app, String config, String label) {
        Intent intent = new Intent();
        intent.setClassName(app, "io.polyvpn.VpnSvc");
        intent.setAction("connect");
        intent.putExtra("config", config);
        intent.putExtra("name", label);
        if (Build.VERSION.SDK_INT >= 26) app.startForegroundService(intent);
        else app.startService(intent);
    }

    private static String resolveActiveId(FenixStore store) {
        String activeId = store.activeId();
        if (activeId == null) {
            for (FenixStore.Acct a : store.accounts()) {
                if (!a.signedOut) {
                    activeId = a.id;
                    store.setActiveId(activeId);
                    break;
                }
            }
        }
        return activeId;
    }

    private static FenixGuardian.PassData fetchPassWithRefresh(FenixAuth auth, String activeId, String accessToken)
            throws Exception {
        try {
            return FenixGuardian.getPass(accessToken);
        } catch (Exception firstErr) {
            if ("AUTH_REJECTED".equals(firstErr.getMessage())) {
                String fresh = auth.accessToken(activeId, true);
                return FenixGuardian.getPass(fresh);
            }
            throw firstErr;
        }
    }

    private static void savePassAndQuota(
            Context app, FenixStore store, String activeId, FenixGuardian.PassData pass, long nowSec, long expSec) {
        store.setPass(activeId, new FenixStore.Pass(
                pass.token, nowSec, expSec,
                pass.limitBytes >= 0 ? pass.limitBytes : null,
                pass.remainingBytes >= 0 ? pass.remainingBytes : null,
                pass.resetAt > 0 ? pass.resetAt : null));
        if (pass.limitBytes >= 0 || pass.remainingBytes >= 0) {
            store.setQuota(activeId, new FenixStore.Quota(
                    pass.limitBytes >= 0 ? pass.limitBytes : null,
                    pass.remainingBytes >= 0 ? pass.remainingBytes : null,
                    pass.resetAt > 0 ? pass.resetAt : null,
                    System.currentTimeMillis()));
        }
        MozillaAuthManager.notifyUi(app);
    }

    private static long jwtExpOrDefault(String jwt, long fallback) {
        try {
            if (jwt == null) return fallback;
            String[] parts = jwt.split("\\.");
            if (parts.length < 2) return fallback;
            StringBuilder pad = new StringBuilder(parts[1]);
            while (pad.length() % 4 != 0) pad.append('=');
            byte[] dec = Base64.decode(pad.toString(), Base64.URL_SAFE | Base64.NO_WRAP);
            JSONObject claims = new JSONObject(new String(dec, StandardCharsets.UTF_8));
            long exp = claims.optLong("exp", 0L);
            return exp > 0L ? exp : fallback;
        } catch (Exception e) {
            return fallback;
        }
    }

    private static String readVpnState() {
        try {
            Class<?> cls = Class.forName("io.polyvpn.VpnSvc");
            Field f = cls.getDeclaredField("state");
            f.setAccessible(true);
            Object v = f.get(null);
            return v instanceof String ? (String) v : null;
        } catch (Throwable t) {
            return null;
        }
    }

    private static boolean isFenixServiceOwner() {
        try {
            Class<?> mainCls = Class.forName("io.polyvpn.MainActivity");
            Field curF = mainCls.getDeclaredField("current");
            curF.setAccessible(true);
            Object main = curF.get(null);
            if (main == null) return true;
            // Also check activeLabel match if VpnSvc is running
            return activeConfigJson != null;
        } catch (Throwable t) {
            return activeConfigJson != null;
        }
    }

    private static boolean sleepAbortable(long ms, int gen) {
        long deadline = System.currentTimeMillis() + ms;
        while (keeperActive && KEEPER_GEN.get() == gen) {
            long rem = deadline - System.currentTimeMillis();
            if (rem <= 0) return true;
            try {
                Thread.sleep(Math.min(rem, 2000L));
            } catch (InterruptedException e) {
                return false;
            }
        }
        return false;
    }

    private static boolean evalInMain(String script) {
        try {
            Class<?> cls = Class.forName("io.polyvpn.MainActivity");
            Field cur = cls.getDeclaredField("current");
            cur.setAccessible(true);
            if (cur.get(null) == null) return false;
            Method js = cls.getDeclaredMethod("js", String.class);
            js.setAccessible(true);
            js.invoke(null, script);
            return true;
        } catch (Throwable t) {
            Log.w(TAG, "MainActivity.js unavailable: " + t.getMessage());
            return false;
        }
    }

    public static void fetchPublicIpAsync(final Context context) {
        if (context == null) return;
        final Context app = context.getApplicationContext();
        new Thread(() -> {
            String[] urls = {
                    "https://api.ipify.org?format=json",
                    "https://ipinfo.io/json",
                    "https://www.cloudflare.com/cdn-cgi/trace",
                    "https://api.ip.sb/geoip",
                    "https://ipwho.is/"
            };
            for (String u : urls) {
                HttpURLConnection conn = null;
                try {
                    conn = (HttpURLConnection) new URL(u).openConnection(LOCAL_HTTP_PROXY);
                    conn.setConnectTimeout(6000);
                    conn.setReadTimeout(6000);
                    conn.setInstanceFollowRedirects(true);
                    conn.setRequestProperty("User-Agent", "Mozilla/5.0");
                    int code = conn.getResponseCode();
                    if (code < 200 || code >= 300) continue;
                    java.io.InputStream is = conn.getInputStream();
                    java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
                    byte[] buf = new byte[4096];
                    int n;
                    while ((n = is.read(buf)) > 0 && bos.size() < 65536) bos.write(buf, 0, n);
                    is.close();
                    String body = new String(bos.toByteArray(), StandardCharsets.UTF_8).trim();
                    String ip = "";
                    String cc = "";
                    if (u.contains("cdn-cgi/trace")) {
                        for (String line : body.split("\n")) {
                            if (line.startsWith("ip=")) ip = line.substring(3).trim();
                            else if (line.startsWith("loc=")) cc = line.substring(4).trim().toUpperCase();
                        }
                    } else if (body.startsWith("{")) {
                        JSONObject j = new JSONObject(body);
                        ip = j.optString("ip", j.optString("query", j.optString("ip_addr", "")));
                        cc = j.optString("country_code", j.optString("country", "")).toUpperCase();
                        if (cc.length() > 2 && j.has("country_code")) cc = j.optString("country_code", "").toUpperCase();
                    }
                    if (ip.length() > 0) {
                        evalInMain("window.__fenixIpResult&&window.__fenixIpResult("
                                + JSONObject.quote(ip) + "," + JSONObject.quote(cc) + ");");
                        return;
                    }
                } catch (Exception ignored) {
                } finally {
                    if (conn != null) conn.disconnect();
                }
            }
        }, "fenix-ip").start();
    }

    private static void syncQuotaQuietly(Context app) {
        try {
            FenixStore store = new FenixStore(app);
            String activeId = resolveActiveId(store);
            if (activeId == null) return;
            FenixAuth auth = new FenixAuth(store);
            String at = auth.accessToken(activeId);
            FenixGuardian.fetchAndSaveQuotaQuietly(store, activeId, at);
            MozillaAuthManager.notifyUi(app);
        } catch (Exception ignored) {}
    }
}
