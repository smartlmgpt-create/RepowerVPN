package io.polyvpn;

import android.util.Base64;
import android.util.Log;
import org.json.JSONObject;
import java.net.URL;
import java.nio.charset.StandardCharsets;

public class FenixGuardian {
    private static final String TAG = "FenixGuardian";
    private static final String ENDPOINT = "https://vpn.mozilla.org/api/v1/fpn";
    private static final long DEFAULT_FREE_QUOTA = 50L * 1024L * 1024L * 1024L;

    public static volatile String WEBVIEW_USER_AGENT =
            "Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36";
    public static volatile String WEBVIEW_COOKIES = "";

    public static class PassData {
        public String token;
        public long remainingBytes = -1L;
        public long limitBytes = -1L;
        public long resetAt = 0L;
    }

    public static void activateQuietly(String accessToken) {
        try {
            activate(accessToken);
        } catch (Exception e) {
            Log.w(TAG, "activateQuietly: " + e.getMessage());
        }
    }

    static void fetchAndSaveQuotaQuietly(FenixStore store, String accountId, String accessToken) {
        try {
            activateQuietly(accessToken);
            PassData p = getPass(accessToken);
            if (p != null && (p.limitBytes >= 0 || p.remainingBytes >= 0)) {
                store.setQuota(accountId, new FenixStore.Quota(
                        p.limitBytes >= 0 ? p.limitBytes : null,
                        p.remainingBytes >= 0 ? p.remainingBytes : null,
                        p.resetAt > 0 ? p.resetAt : null,
                        System.currentTimeMillis()));
            }
        } catch (Exception e) {
            Log.w(TAG, "fetchAndSaveQuotaQuietly: " + e.getMessage());
        }
    }

    public static void activate(String accessToken) throws Exception {
        URL url = new URL(ENDPOINT + "/activate");
        FenixHttp.Request req = new FenixHttp.Request(url, "POST")
                .header("Content-Type", "application/json")
                .auth("Bearer " + accessToken);
        try (FenixHttp.Response r = FenixHttp.execute(req)) {
            if (r.code == 406) throw new FenixAuth.ChallengeNeeded(url.getHost());
            Log.i(TAG, "Guardian /activate -> HTTP " + r.code);
        }
    }

    public static PassData getPass(String accessToken) throws Exception {
        if (WEBVIEW_COOKIES != null && WEBVIEW_COOKIES.length() > 0) {
            FenixHttp.cookies.importFromWebView("vpn.mozilla.org", WEBVIEW_COOKIES);
        }
        URL url = new URL(ENDPOINT + "/token");
        FenixHttp.Request req = new FenixHttp.Request(url, "GET")
                .header("Content-Type", "application/json")
                .auth("Bearer " + accessToken);

        PassData data;
        try (FenixHttp.Response r = FenixHttp.execute(req)) {
            if (r.code == 403 || r.code == 404) {
                activate(accessToken);
                try (FenixHttp.Response r2 = FenixHttp.execute(req)) {
                    data = parsePassResponse(url, r2);
                }
            } else {
                data = parsePassResponse(url, r);
            }
        }

        if (data.remainingBytes < 0 || data.limitBytes < 0) {
            enrichQuotaFromStatus(accessToken, data);
        }
        Log.i(TAG, "Quota remaining=" + data.remainingBytes + " limit=" + data.limitBytes + " reset=" + data.resetAt);
        return data;
    }

    private static void enrichQuotaFromStatus(String accessToken, PassData data) {
        try {
            URL url = new URL(ENDPOINT + "/status");
            FenixHttp.Request req = new FenixHttp.Request(url, "GET")
                    .header("Content-Type", "application/json")
                    .auth("Bearer " + accessToken);
            try (FenixHttp.Response r = FenixHttp.execute(req)) {
                if (r.code == 200) {
                    long hRem = parseLongHeader(r.header("X-Quota-Remaining"), -1L);
                    long hLim = parseLongHeader(r.header("X-Quota-Limit"), -1L);
                    long hRes = parseLongHeader(r.header("X-Quota-Reset"), 0L);
                    if (data.remainingBytes < 0 && hRem >= 0) data.remainingBytes = hRem;
                    if (data.limitBytes < 0 && hLim >= 0) data.limitBytes = hLim;
                    if (data.resetAt <= 0 && hRes > 0) data.resetAt = hRes;

                    JSONObject o = new JSONObject(r.text());
                    long maxB = o.optLong("maxBytes", o.optLong("max_bytes", -1L));
                    long remB = o.optLong("remainingBytes", o.optLong("remaining_bytes", -1L));
                    long usedB = o.optLong("usedBytes", o.optLong("used_bytes", -1L));
                    boolean limited = o.optBoolean("limited_bandwidth", false);
                    if (data.limitBytes < 0) {
                        if (maxB > 0) data.limitBytes = maxB;
                        else if (limited) data.limitBytes = DEFAULT_FREE_QUOTA;
                    }
                    if (data.remainingBytes < 0) {
                        if (remB >= 0) data.remainingBytes = remB;
                        else if (usedB >= 0 && data.limitBytes > 0) data.remainingBytes = Math.max(0L, data.limitBytes - usedB);
                    }
                }
            }
        } catch (Exception e) {
            Log.w(TAG, "enrichQuotaFromStatus: " + e.getMessage());
        }
    }

    private static PassData parsePassResponse(URL url, FenixHttp.Response r) throws Exception {
        if (r.code == 406) throw new FenixAuth.ChallengeNeeded(url.getHost());
        if (r.code == 401 || r.code == 403) throw new Exception("AUTH_REJECTED");
        if (r.code == 429) throw new Exception("QUOTA_EXCEEDED");
        if (r.code != 200) throw new Exception("Guardian failed: HTTP " + r.code);

        JSONObject res = new JSONObject(r.text());
        PassData data = new PassData();
        data.token = res.optString("token", "");
        if (data.token.length() == 0) throw new Exception("Guardian empty token");
        data.remainingBytes = parseLongHeader(r.header("X-Quota-Remaining"),
                res.optLong("remaining_bytes", res.optLong("remainingBytes", -1L)));
        data.limitBytes = parseLongHeader(r.header("X-Quota-Limit"),
                res.optLong("limit_bytes", res.optLong("maxBytes", -1L)));
        data.resetAt = parseLongHeader(r.header("X-Quota-Reset"),
                res.optLong("reset_at", 0L));

        if (data.remainingBytes < 0 || data.limitBytes < 0) {
            try {
                String[] parts = data.token.split("\\.");
                if (parts.length >= 2) {
                    StringBuilder pad = new StringBuilder(parts[1]);
                    while (pad.length() % 4 != 0) pad.append('=');
                    JSONObject claims = new JSONObject(new String(
                            Base64.decode(pad.toString(), Base64.URL_SAFE | Base64.NO_WRAP),
                            StandardCharsets.UTF_8));
                    if (data.limitBytes < 0) {
                        long l = claims.optLong("quota_limit", claims.optLong("maxBytes", -1L));
                        if (l > 0) data.limitBytes = l;
                    }
                    if (data.remainingBytes < 0) {
                        long rem = claims.optLong("quota_remaining", claims.optLong("remainingBytes", -1L));
                        if (rem >= 0) data.remainingBytes = rem;
                    }
                }
            } catch (Exception ignored) {}
        }
        return data;
    }

    private static long parseLongHeader(String v, long def) {
        if (v == null || v.trim().length() == 0) return def;
        try { return Long.parseLong(v.trim()); } catch (Exception e) { return def; }
    }
}