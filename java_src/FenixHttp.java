package io.polyvpn;

import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

final class FenixHttp {

    static final String USER_AGENT = "MozillaVPN/2.35.0 (sys:linux; iap:true)";
    private static final String FXA_USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64; rv:158.0) Gecko/20100101 Firefox/158.0";
    private static final String SOLVER_UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36";
    private static final String TAG = "FENIX";

    static final FenixCookieJar cookies = new FenixCookieJar();

    private static final ConcurrentHashMap<String, String> checkedAgent = new ConcurrentHashMap<>();
    private static final ConcurrentHashMap<String, Boolean> inBrowserName = new ConcurrentHashMap<>();
    private static final Object FASTLY_LOCK = new Object();

    private static final Pattern SCRIPT_SRC_RE = Pattern.compile("['\"]([^'\"]*/_fs-ch-[^'\"]*script\\.js[^'\"]*)['\"]");
    private static final Pattern INIT_TAIL_RE = Pattern.compile("^\\s*,\\s*[\"']([^\"']+)[\"']\\s*,\\s*[\"']([^\"']+)[\"']");

    private FenixHttp() {}

    static String siteOf(String host) {
        if (host == null) return "";
        String h = host.toLowerCase();
        if (h.equals("firefox.com") || h.endsWith(".firefox.com")) return "firefox.com";
        if (h.equals("mozilla.org") || h.endsWith(".mozilla.org")) return "mozilla.org";
        return h;
    }

    private static boolean isFxaHost(String host) {
        if (host == null) return false;
        String h = host.toLowerCase();
        return h.equals("firefox.com") || h.endsWith(".firefox.com");
    }

    static void checkPassed(String host, String userAgent) {
        if (host != null && userAgent != null && userAgent.trim().length() > 0) {
            checkedAgent.put(host.toLowerCase(), userAgent);
            checkedAgent.put(siteOf(host), userAgent);
        }
    }

    static Response execute(Request req) throws IOException {
        String host = req.url.getHost() != null ? req.url.getHost().toLowerCase() : "";
        String site = siteOf(host);
        String agent = checkedAgent.get(host);
        if (agent == null) agent = checkedAgent.get(site);
        boolean usedAgent = !isFxaHost(host) && agent != null && Boolean.TRUE.equals(inBrowserName.get(site));

        Response first = send(req, usedAgent ? agent : null, cookies);
        if (first.code != 406) return first;

        String body406 = first.text();
        first.close();
        Log.w(TAG, "HTTP 406 from " + host + " path=" + req.url.getPath());

        for (int attempt = 1; attempt <= 2; attempt++) {
            boolean solved;
            synchronized (FASTLY_LOCK) {
                solved = solveFastlyChallenge(req.url, body406);
            }
            if (!solved) break;

            Response retried = send(req, usedAgent ? agent : null, cookies);
            if (retried.code != 406) {
                Log.i(TAG, "Fastly 406 solved on " + host + " -> HTTP " + retried.code);
                return retried;
            }
            body406 = retried.text();
            retried.close();
            Log.w(TAG, "Retry after Fastly solve #" + attempt + " still 406 on " + host);
        }

        if (agent != null && !usedAgent) {
            Response again = send(req, agent, cookies);
            Log.w(TAG, host + " retry with browser UA: " + again.code);
            if (again.code != 406) {
                inBrowserName.put(site, Boolean.TRUE);
                return again;
            }
            body406 = again.text();
            again.close();
        }

        return new Response(req.url, 406, body406.getBytes(StandardCharsets.UTF_8), null);
    }

    private static HttpURLConnection openHttp(URL url) throws IOException {
        return (HttpURLConnection) NetworkPolicy.openConnection(url, NetworkPolicy.requiresTunnel());
    }

    private static Response send(Request req, String overrideAgent, FenixCookieJar jar) throws IOException {
        String host = req.url.getHost() != null ? req.url.getHost().toLowerCase() : "";
        String defaultUa = isFxaHost(host) ? FXA_USER_AGENT : USER_AGENT;

        HttpURLConnection c = openHttp(req.url);
        try {
            c.setConnectTimeout(20000);
            c.setReadTimeout(25000);
            c.setInstanceFollowRedirects(false);
            c.setRequestMethod(req.method);
            c.setRequestProperty("User-Agent", overrideAgent != null ? overrideAgent : defaultUa);
            c.setRequestProperty("Accept", "application/json");
            if (req.contentType != null) c.setRequestProperty("Content-Type", req.contentType);
            if (req.authHeader != null) c.setRequestProperty("Authorization", req.authHeader);
            for (Map.Entry<String, String> e : req.extraHeaders.entrySet()) {
                String k = e.getKey();
                String v = e.getValue();
                if (k == null || v == null) continue;
                if ("user-agent".equalsIgnoreCase(k) && isFxaHost(host) && v.startsWith("MozillaVPN/")) {
                    continue;
                }
                c.setRequestProperty(k, v);
            }
            String cookieHeader = jar.headerFor(req.url);
            if (cookieHeader.length() > 0) c.setRequestProperty("Cookie", cookieHeader);

            if (req.body != null && req.body.length > 0) {
                c.setDoOutput(true);
                c.setFixedLengthStreamingMode(req.body.length);
                OutputStream os = c.getOutputStream();
                try { os.write(req.body); } finally { os.close(); }
            } else if ("POST".equals(req.method) || "PUT".equals(req.method)) {
                c.setDoOutput(true);
                c.setFixedLengthStreamingMode(0);
                OutputStream os = c.getOutputStream();
                os.close();
            }

            int code = c.getResponseCode();
            saveHeadersCookies(req.url, c.getHeaderFields(), jar);
            byte[] body = readAll(code < 400 ? c.getInputStream() : c.getErrorStream());
            return new Response(req.url, code, body, c);
        } catch (IOException e) {
            c.disconnect();
            throw e;
        }
    }

    private static void saveHeadersCookies(URL url, Map<String, List<String>> hdrs, FenixCookieJar jar) {
        if (hdrs == null) return;
        for (Map.Entry<String, List<String>> e : hdrs.entrySet()) {
            if ("set-cookie".equalsIgnoreCase(e.getKey()) && e.getValue() != null) {
                for (String sc : e.getValue()) {
                    jar.saveFromResponse(url, sc);
                }
            }
        }
    }

    private static boolean solveFastlyChallenge(URL failedUrl, String inlineHtml) {
        String origHost = failedUrl.getHost();
        if (origHost == null) return false;

        List<String> candidateHosts = new ArrayList<>();
        candidateHosts.add(origHost);
        if ("api.accounts.firefox.com".equalsIgnoreCase(origHost) || "oauth.accounts.firefox.com".equalsIgnoreCase(origHost)) {
            candidateHosts.add("accounts.firefox.com");
        }

        for (String targetHost : candidateHosts) {
            try {
                if (solveOnHost(targetHost, targetHost.equalsIgnoreCase(origHost) ? inlineHtml : null)) {
                    return true;
                }
            } catch (Exception e) {
                Log.w(TAG, "Fastly solver error on " + targetHost + ": " + e.getMessage());
            }
        }
        return false;
    }

    private static boolean solveOnHost(String host, String inlineHtml) throws Exception {
        FenixCookieJar solveJar = new FenixCookieJar();
        String baseUrl = "https://" + host;

        Map<String, String> htmlHeaders = new LinkedHashMap<>();
        htmlHeaders.put("User-Agent", SOLVER_UA);
        htmlHeaders.put("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8");
        htmlHeaders.put("Accept-Language", "en-US,en;q=0.9");

        RawResp pageResp = rawRequest("GET", baseUrl + "/", htmlHeaders, null, solveJar, true);
        String scriptPath = extractScriptPath(pageResp.text);
        if (scriptPath == null && inlineHtml != null && inlineHtml.contains("/_fs-ch-")) {
            scriptPath = extractScriptPath(inlineHtml);
            solveJar.addAll(cookies.allCookies());
        }
        if (scriptPath == null) {
            Log.w(TAG, "No Fastly challenge script on " + host + " (code=" + pageResp.code + ")");
            return false;
        }

        String scriptUrl = scriptPath.startsWith("http")
                ? scriptPath
                : (baseUrl + (scriptPath.startsWith("/") ? "" : "/") + scriptPath);

        Map<String, String> scriptHeaders = new LinkedHashMap<>();
        scriptHeaders.put("User-Agent", SOLVER_UA);
        scriptHeaders.put("Accept", "*/*");
        scriptHeaders.put("Referer", baseUrl + "/");

        RawResp scriptResp = rawRequest("GET", scriptUrl, scriptHeaders, null, solveJar, true);
        if (scriptResp.text.length() == 0) return false;

        InitParams init = parseInitParams(scriptResp.text);
        if (init == null) {
            Log.w(TAG, "Could not parse init(...) from Fastly script on " + host);
            return false;
        }

        JSONArray challenges = init.challenges;
        String token = init.token;
        String basePath = init.basePath;
        Random rnd = new Random();

        for (int round = 1; round <= 3; round++) {
            JSONArray answers = new JSONArray();
            for (int i = 0; i < challenges.length(); i++) {
                JSONObject ch = challenges.getJSONObject(i);
                String ty = ch.optString("ty", ch.optString("type", ""));
                JSONObject data = ch.optJSONObject("data");

                if ("pow".equals(ty)) {
                    String base = firstNonEmpty(data, ch, "base", "prefix", "challenge", "salt");
                    String target = firstNonEmpty(data, ch, "target", "hash", "targetHash", "target_hash", "digest", "sha256");
                    String suffix = solvePow(base, target);
                    JSONObject ans = new JSONObject();
                    ans.put("ty", "pow");
                    ans.put("base", base);
                    ans.put("answer", suffix);
                    Object hmac = firstVal(data, ch, "hmac");
                    Object expires = firstVal(data, ch, "expires");
                    if (hmac != null) ans.put("hmac", hmac);
                    if (expires != null) ans.put("expires", expires);
                    answers.put(ans);
                } else if ("pat".equals(ty)) {
                    String patUrl = baseUrl + basePath + "/pat?token=" + URLEncoder.encode(token, "UTF-8");
                    Map<String, String> patHdrs = new LinkedHashMap<>();
                    patHdrs.put("User-Agent", SOLVER_UA);
                    patHdrs.put("Referer", baseUrl + "/");
                    String authVal = "";
                    try {
                        RawResp patResp = rawRequest("POST", patUrl, patHdrs, new byte[0], solveJar, false);
                        if (patResp.code >= 200 && patResp.code < 300 && patResp.text.startsWith("{")) {
                            authVal = new JSONObject(patResp.text).optString("auth", "");
                        }
                    } catch (Exception ignored) {}
                    JSONObject ans = new JSONObject();
                    ans.put("ty", "pat");
                    ans.put("auth", authVal);
                    answers.put(ans);
                } else if ("clientmetrics".equals(ty)) {
                    answers.put(buildClientMetrics());
                } else {
                    Log.w(TAG, "Unsupported Fastly challenge type: " + ty);
                    return false;
                }
            }

            try { Thread.sleep(250 + rnd.nextInt(350)); } catch (InterruptedException ignored) {}

            JSONObject payload = new JSONObject();
            payload.put("token", token);
            payload.put("data", answers);
            byte[] postBytes = payload.toString().getBytes(StandardCharsets.UTF_8);

            Map<String, String> postHdrs = new LinkedHashMap<>();
            postHdrs.put("User-Agent", SOLVER_UA);
            postHdrs.put("Content-Type", "application/json");
            postHdrs.put("Accept", "application/json");
            postHdrs.put("Referer", baseUrl + "/");
            postHdrs.put("Origin", baseUrl);

            RawResp postResp = rawRequest("POST", baseUrl + basePath + "/fst-post-back", postHdrs, postBytes, solveJar, false);
            if (postResp.text.length() == 0) return false;

            JSONObject res = new JSONObject(postResp.text);
            if ("success".equals(res.optString("status"))) {
                RawResp probe = rawRequest("GET", baseUrl + "/", htmlHeaders, null, solveJar, true);
                if (probe.code != 406 && !probe.text.contains("/_fs-ch-")) {
                    cookies.addAll(solveJar.allCookies());
                    Log.i(TAG, "Fastly challenge solved on " + host + " in round " + round);
                    return true;
                }
                return false;
            }
            if (res.has("ch") && res.has("tok")) {
                challenges = res.getJSONArray("ch");
                token = res.getString("tok");
            } else {
                return false;
            }
        }
        return false;
    }

    private static final class RawResp {
        final int code;
        final String text;
        RawResp(int c, String t) { this.code = c; this.text = t; }
    }

    private static RawResp rawRequest(String method, String urlStr, Map<String, String> headers,
                                      byte[] body, FenixCookieJar jar, boolean followRedirects) throws IOException {
        String current = urlStr;
        for (int hop = 0; hop < 6; hop++) {
            URL url = new URL(current);
            HttpURLConnection c = openHttp(url);
            try {
                c.setConnectTimeout(15000);
                c.setReadTimeout(20000);
                c.setInstanceFollowRedirects(false);
                c.setRequestMethod(method);
                for (Map.Entry<String, String> e : headers.entrySet()) {
                    c.setRequestProperty(e.getKey(), e.getValue());
                }
                String ch = jar.headerFor(url);
                if (ch.length() > 0) c.setRequestProperty("Cookie", ch);

                if (body != null && body.length > 0) {
                    c.setDoOutput(true);
                    c.setFixedLengthStreamingMode(body.length);
                    OutputStream os = c.getOutputStream();
                    try { os.write(body); } finally { os.close(); }
                } else if ("POST".equals(method)) {
                    c.setDoOutput(true);
                    c.setFixedLengthStreamingMode(0);
                    OutputStream os = c.getOutputStream();
                    os.close();
                }

                int code = c.getResponseCode();
                Map<String, List<String>> hdrs = c.getHeaderFields();
                saveHeadersCookies(url, hdrs, jar);

                if (followRedirects && (code == 301 || code == 302 || code == 303 || code == 307 || code == 308)) {
                    String loc = null;
                    if (hdrs != null) {
                        for (Map.Entry<String, List<String>> e : hdrs.entrySet()) {
                            if ("location".equalsIgnoreCase(e.getKey()) && e.getValue() != null && !e.getValue().isEmpty()) {
                                loc = e.getValue().get(0);
                                break;
                            }
                        }
                    }
                    c.disconnect();
                    if (loc == null || loc.length() == 0) return new RawResp(code, "");
                    current = new URL(url, loc).toString();
                    method = "GET";
                    body = null;
                    continue;
                }

                byte[] bytes = readAll(code < 400 ? c.getInputStream() : c.getErrorStream());
                return new RawResp(code, new String(bytes, StandardCharsets.UTF_8));
            } finally {
                c.disconnect();
            }
        }
        return new RawResp(0, "");
    }

    private static String extractScriptPath(String html) {
        if (html == null || html.length() == 0) return null;
        Matcher m = SCRIPT_SRC_RE.matcher(html);
        if (m.find()) return m.group(1);
        return null;
    }

    private static final class InitParams {
        final JSONArray challenges;
        final String token;
        final String basePath;
        InitParams(JSONArray c, String t, String b) { this.challenges = c; this.token = t; this.basePath = b; }
    }

    private static InitParams parseInitParams(String script) {
        int idx = script.lastIndexOf(";init(");
        if (idx < 0) idx = script.lastIndexOf("init([");
        if (idx < 0) return null;
        int arrStart = script.indexOf('[', idx);
        if (arrStart < 0) return null;

        int depth = 0;
        boolean inStr = false;
        char quote = 0;
        boolean esc = false;
        int arrEnd = -1;
        for (int i = arrStart; i < script.length(); i++) {
            char c = script.charAt(i);
            if (esc) { esc = false; continue; }
            if (inStr) {
                if (c == '\\') esc = true;
                else if (c == quote) inStr = false;
                continue;
            }
            if (c == '"' || c == '\'') { inStr = true; quote = c; continue; }
            if (c == '[') depth++;
            else if (c == ']') {
                depth--;
                if (depth == 0) { arrEnd = i; break; }
            }
        }
        if (arrEnd < 0) return null;
        try {
            JSONArray challenges = new JSONArray(script.substring(arrStart, arrEnd + 1));
            String tail = script.substring(arrEnd + 1);
            Matcher m = INIT_TAIL_RE.matcher(tail);
            if (!m.find()) return null;
            return new InitParams(challenges, m.group(1), m.group(2));
        } catch (Exception e) {
            return null;
        }
    }

    private static String solvePow(String base, String targetHex) {
        if (base == null || targetHex == null || targetHex.length() == 0) return "";
        String target = targetHex.toLowerCase();
        String chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] baseBytes = base.getBytes(StandardCharsets.UTF_8);
            byte[] buf = new byte[baseBytes.length + 2];
            System.arraycopy(baseBytes, 0, buf, 0, baseBytes.length);
            for (int i = 0; i < chars.length(); i++) {
                buf[baseBytes.length] = (byte) chars.charAt(i);
                for (int j = 0; j < chars.length(); j++) {
                    buf[baseBytes.length + 1] = (byte) chars.charAt(j);
                    md.reset();
                    byte[] digest = md.digest(buf);
                    if (toHex(digest).equals(target)) {
                        return "" + chars.charAt(i) + chars.charAt(j);
                    }
                }
            }
        } catch (Exception e) {
            Log.w(TAG, "PoW error: " + e.getMessage());
        }
        return "";
    }

    private static String toHex(byte[] bytes) {
        char[] hex = "0123456789abcdef".toCharArray();
        char[] out = new char[bytes.length * 2];
        for (int i = 0; i < bytes.length; i++) {
            int v = bytes[i] & 0xFF;
            out[i * 2] = hex[v >>> 4];
            out[i * 2 + 1] = hex[v & 0x0F];
        }
        return new String(out);
    }

    private static JSONObject buildClientMetrics() throws Exception {
        JSONObject clientData = new JSONObject();
        clientData.put("appVersion", new JSONObject().put("value", "5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"));
        clientData.put("browserKind", new JSONObject().put("value", "chrome"));
        clientData.put("browserEngineKind", new JSONObject().put("value", "chromium"));
        clientData.put("documentFocus", new JSONObject().put("value", true));
        clientData.put("userAgent", new JSONObject().put("value", SOLVER_UA));
        clientData.put("webGL", new JSONObject().put("value", new JSONObject()
                .put("vendor", "Google Inc. (Intel)")
                .put("renderer", "ANGLE (Intel, Intel(R) UHD Graphics Direct3D11 vs_5_0 ps_5_0, D3D11)")));
        clientData.put("webDriver", new JSONObject().put("value", false));
        clientData.put("languages", new JSONObject().put("value", new JSONArray("[[\"en-US\"],[\"en-US\",\"en\"]]")));
        clientData.put("pluginsLength", new JSONObject().put("value", 5));
        clientData.put("pluginsArray", new JSONObject().put("value", true));
        clientData.put("evalLength", new JSONObject().put("value", 33));
        clientData.put("productSub", new JSONObject().put("value", "20030107"));
        clientData.put("distinctiveProps", new JSONObject().put("value", new JSONObject()
                .put("selenium", false)
                .put("playwright", false)
                .put("webdriver", false)
                .put("headless_chrome", false)));

        JSONObject ans = new JSONObject();
        ans.put("ty", "clientmetrics");
        ans.put("webdriver", false);
        ans.put("bot_detection_result", new JSONObject()
                .put("bot_detected", false)
                .put("bot_kind", JSONObject.NULL));
        ans.put("browser_metrics", new JSONObject()
                .put("client_data", clientData.toString())
                .put("error_trace", JSONObject.NULL));
        ans.put("detector_results", new JSONObject()
                .put("detectWebDriver", "")
                .put("detectWebGL", "")
                .put("detectSelenium", "")
                .put("detectPluginsArray", ""));
        ans.put("v", 2);
        return ans;
    }

    private static String firstNonEmpty(JSONObject a, JSONObject b, String... keys) {
        for (String k : keys) {
            if (a != null && a.has(k) && !a.isNull(k)) {
                String v = a.optString(k, "");
                if (v.length() > 0) return v;
            }
            if (b != null && b.has(k) && !b.isNull(k)) {
                String v = b.optString(k, "");
                if (v.length() > 0) return v;
            }
        }
        return "";
    }

    private static Object firstVal(JSONObject a, JSONObject b, String key) {
        if (a != null && a.has(key) && !a.isNull(key)) return a.opt(key);
        if (b != null && b.has(key) && !b.isNull(key)) return b.opt(key);
        return null;
    }

    private static byte[] readAll(InputStream in) throws IOException {
        if (in == null) return new byte[0];
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) != -1) {
            if (out.size() + n > 4_194_304) throw new IOException("response too large");
            out.write(buf, 0, n);
        }
        in.close();
        return out.toByteArray();
    }

    static final class Request {
        final URL url;
        final String method;
        String contentType;
        String authHeader;
        byte[] body;
        final Map<String, String> extraHeaders = new LinkedHashMap<>();

        Request(URL url, String method) { this.url = url; this.method = method; }

        Request json(byte[] body) { this.contentType = "application/json"; this.body = body; return this; }
        Request form(byte[] body) { this.contentType = "application/x-www-form-urlencoded"; this.body = body; return this; }
        Request auth(String h) { this.authHeader = h; return this; }
        Request header(String k, String v) { this.extraHeaders.put(k, v); return this; }
    }

    static final class Response implements AutoCloseable {
        final URL url;
        final int code;
        final byte[] body;
        private final HttpURLConnection conn;
        private final Map<String, String> headers = new HashMap<>();

        Response(URL url, int code, byte[] body, HttpURLConnection conn) {
            this.url = url; this.code = code; this.body = body; this.conn = conn;
            if (conn != null) {
                Map<String, List<String>> hdrs = conn.getHeaderFields();
                if (hdrs != null) {
                    for (Map.Entry<String, List<String>> e : hdrs.entrySet()) {
                        if (e.getKey() == null) continue;
                        List<String> v = e.getValue();
                        if (v != null && !v.isEmpty()) headers.put(e.getKey().toLowerCase(), v.get(0));
                    }
                }
            }
        }

        String text() { return body == null ? "" : new String(body, StandardCharsets.UTF_8); }
        String header(String name) { return headers.get(name.toLowerCase()); }
        String host() { return url.getHost(); }

        @Override public void close() { if (conn != null) conn.disconnect(); }
    }

    static final class FenixCookieJar {
        private final List<HttpCookie> store = Collections.synchronizedList(new ArrayList<HttpCookie>());

        void saveFromResponse(URL url, String setCookie) {
            if (setCookie == null || url == null) return;
            String[] parts = setCookie.split(";");
            if (parts.length == 0) return;
            String pair = parts[0].trim();
            int eq = pair.indexOf('=');
            if (eq <= 0) return;
            String name = pair.substring(0, eq).trim();
            String value = pair.substring(eq + 1).trim();
            if (name.length() == 0) return;

            String domain = url.getHost().toLowerCase();
            boolean hostOnly = true;
            String path = "/";
            long expiresAt = System.currentTimeMillis() + 12L * 3600_000L;

            for (int i = 1; i < parts.length; i++) {
                String attr = parts[i].trim();
                int aeq = attr.indexOf('=');
                String ak = (aeq > 0 ? attr.substring(0, aeq) : attr).trim().toLowerCase();
                String av = aeq > 0 ? attr.substring(aeq + 1).trim() : "";
                if ("domain".equals(ak) && av.length() > 0) {
                    String d = av.startsWith(".") ? av.substring(1) : av;
                    d = d.toLowerCase();
                    if (domain.equals(d) || domain.endsWith("." + d)) {
                        domain = d;
                        hostOnly = false;
                    }
                } else if ("path".equals(ak) && av.length() > 0) {
                    path = av;
                } else if ("max-age".equals(ak)) {
                    try {
                        long sec = Long.parseLong(av);
                        expiresAt = sec <= 0 ? 0L : (System.currentTimeMillis() + sec * 1000L);
                    } catch (NumberFormatException ignored) {}
                }
            }

            addOne(new HttpCookie(name, value, domain, path, hostOnly, expiresAt));
        }

        private void addOne(HttpCookie c) {
            synchronized (store) {
                for (int i = store.size() - 1; i >= 0; i--) {
                    HttpCookie ex = store.get(i);
                    if (ex.name.equals(c.name)
                            && ex.domain.equals(c.domain)
                            && ex.path.equals(c.path)
                            && ex.hostOnly == c.hostOnly) {
                        store.remove(i);
                    }
                }
                if (c.expiresAt > System.currentTimeMillis()) {
                    store.add(c);
                }
            }
        }

        void addAll(List<HttpCookie> list) {
            if (list == null) return;
            for (HttpCookie c : list) addOne(c);
        }

        List<HttpCookie> allCookies() {
            synchronized (store) {
                return new ArrayList<>(store);
            }
        }

        String headerFor(URL url) {
            String host = url.getHost() != null ? url.getHost().toLowerCase() : "";
            String reqPath = url.getPath();
            if (reqPath == null || reqPath.length() == 0) reqPath = "/";
            long now = System.currentTimeMillis();
            StringBuilder sb = new StringBuilder();
            synchronized (store) {
                for (int i = store.size() - 1; i >= 0; i--) {
                    HttpCookie c = store.get(i);
                    if (c.expiresAt < now) {
                        store.remove(i);
                        continue;
                    }
                    boolean domainMatch = c.hostOnly
                            ? host.equals(c.domain)
                            : (host.equals(c.domain) || host.endsWith("." + c.domain));
                    if (!domainMatch) continue;
                    if (!reqPath.startsWith(c.path)) continue;
                    if (sb.length() > 0) sb.append("; ");
                    sb.append(c.name).append('=').append(c.value);
                }
            }
            return sb.toString();
        }

        void importFromWebView(String host, String header) {
            if (host == null || header == null || header.length() == 0) return;
            String cleanHost = host.toLowerCase();
            long exp = System.currentTimeMillis() + 12L * 3600_000L;
            for (String p : header.split(";")) {
                String t = p.trim();
                int eq = t.indexOf('=');
                if (eq <= 0) continue;
                String name = t.substring(0, eq).trim();
                String value = t.substring(eq + 1).trim();
                if (name.length() == 0) continue;
                addOne(new HttpCookie(name, value, cleanHost, "/", true, exp));
            }
        }

        static final class HttpCookie {
            final String name;
            final String value;
            final String domain;
            final String path;
            final boolean hostOnly;
            final long expiresAt;
            HttpCookie(String name, String value, String domain, String path, boolean hostOnly, long expiresAt) {
                this.name = name; this.value = value; this.domain = domain;
                this.path = path; this.hostOnly = hostOnly; this.expiresAt = expiresAt;
            }
        }
    }
}