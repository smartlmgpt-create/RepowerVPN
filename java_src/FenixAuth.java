package io.polyvpn;

import android.util.Base64;
import android.util.Log;

import org.json.JSONObject;

import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.LinkedHashMap;
import java.util.Map;

final class FenixAuth {

    private static final String TAG = "FenixAuth";
    private static final String AUTH_HOST = "api.accounts.firefox.com";
    private static final String SIBLING_HOST = "oauth.accounts.firefox.com";
    private static final String AUTH_BASE = "https://" + AUTH_HOST + "/v1";

    private static final String CLIENT_ID = "5882386c6d801776";
    private static final String PKCE_CLIENT_ID = "a2270f727f45f648";
    private static final String PKCE_REDIRECT_URI = "https://accounts.firefox.com/oauth/success/" + PKCE_CLIENT_ID;
    private static final String SCOPE = "profile https://identity.mozilla.com/apps/vpn";

    static final String ACCOUNTS_URL = "https://accounts.firefox.com/";
    static final String SIGNUP_URL = "https://accounts.firefox.com/signup";
    static final String CHALLENGE_HOST = "accounts.firefox.com";

    private final FenixStore store;
    private String pendingSession;
    private String pendingEmail;
    private volatile String lastSignedIn;

    FenixAuth(FenixStore store) { this.store = store; }

    static long now() { return FenixCrypto.now(); }

    static final class ChallengeNeeded extends Exception {
        final String host;
        ChallengeNeeded(String host) { super("406 CHALLENGE_REQUIRED at " + host); this.host = host; }
    }

    static final class SignedOut extends Exception {
        SignedOut(String m) { super(m); }
    }

    static final class ApiError extends Exception {
        final Integer errno;
        final Integer status;
        ApiError(String m, Integer errno, Integer status) { super(m); this.errno = errno; this.status = status; }
    }

    boolean signIn(String email, String password) throws Exception {
        JSONObject data = login(email, password, true);
        String session = data.getString("sessionToken");
        pendingSession = session;
        pendingEmail = email.trim();
        if (!data.optBoolean("verified", false)) return true;
        complete(session);
        return false;
    }

    void verifyCode(String code) throws Exception {
        String session = pendingSession;
        if (session == null) throw new IllegalStateException("no pending sign-in");
        call("POST", "/session/verify_code", session, new JSONObject().put("code", code.trim()));
        complete(session);
    }

    void signInWithSession(String email, String sessionToken) throws Exception {
        pendingEmail = email == null ? "" : email.trim();
        complete(sessionToken);
    }

    String lastSignedIn() { return lastSignedIn; }

    String accessToken(String id) throws Exception {
        return accessToken(id, false);
    }

    String accessToken(String id, boolean force) throws Exception {
        FenixStore.Acct acct = store.account(id);
        if (acct == null) throw new SignedOut("no such account");
        if (acct.signedOut) throw new SignedOut("signed out");
        if (!force && acct.expiresAt - 120 > now()) return acct.access;
        String refresh = acct.refresh;
        if (refresh == null || refresh.length() == 0) {
            store.markSignedOut(id);
            throw new SignedOut("no refresh token");
        }

        String tokenCid = jwtClientId(acct.access);
        String primaryCid = tokenCid != null ? tokenCid : PKCE_CLIENT_ID;
        String fallbackCid = PKCE_CLIENT_ID.equals(primaryCid) ? CLIENT_ID : PKCE_CLIENT_ID;

        JSONObject data = null;
        try {
            data = refreshForm(primaryCid, refresh);
        } catch (ApiError e) {
            if (e.status != null && (e.status == 400 || e.status == 401 || e.status == 403) && tokenCid == null) {
                try {
                    data = refreshForm(fallbackCid, refresh);
                } catch (ApiError e2) {
                    handleRefreshRejected(id, e2);
                }
            } else {
                handleRefreshRejected(id, e);
            }
        } catch (ChallengeNeeded ch) {
            try {
                JSONObject legacyBody = new JSONObject()
                        .put("client_id", primaryCid)
                        .put("grant_type", "refresh_token")
                        .put("refresh_token", refresh)
                        .put("scope", SCOPE);
                data = call("POST", "/oauth/token", null, legacyBody);
            } catch (ApiError e) {
                handleRefreshRejected(id, e);
            }
        }

        String access = data != null ? data.optString("access_token", "") : "";
        if (access.length() == 0) throw new ApiError("no access token", null, null);
        String newRefresh = data.optString("refresh_token", "");
        if (newRefresh.length() == 0) newRefresh = refresh;
        store.updateTokens(id, access, newRefresh, expiry(data));
        return access;
    }

    private void handleRefreshRejected(String id, ApiError e) throws Exception {
        if (e.status != null && (e.status == 400 || e.status == 401 || e.status == 403)) {
            store.markSignedOut(id);
            throw new SignedOut(e.getMessage() != null ? e.getMessage() : "refresh rejected");
        }
        throw e;
    }

    private JSONObject refreshForm(String clientId, String refresh) throws Exception {
        Map<String, String> form = new LinkedHashMap<>();
        form.put("client_id", clientId);
        form.put("grant_type", "refresh_token");
        form.put("refresh_token", refresh);
        form.put("scope", SCOPE);
        return redeemTokenForm(form);
    }

    private void complete(String session) throws Exception {
        JSONObject data = null;
        Exception pkceErr = null;
        try {
            data = completeWithPkce(session);
        } catch (Exception e) {
            pkceErr = e;
            Log.w(TAG, "PKCE /oauth/authorization failed, trying legacy /oauth/token: " + e.getMessage());
        }

        if (data == null) {
            try {
                data = call("POST", "/oauth/token", session, new JSONObject()
                        .put("client_id", CLIENT_ID).put("grant_type", "fxa-credentials")
                        .put("scope", SCOPE).put("access_type", "offline"));
            } catch (Exception legacyErr) {
                if (pkceErr instanceof ChallengeNeeded) throw pkceErr;
                throw legacyErr;
            }
        }

        lastSignedIn = store.upsert(
                pendingEmail == null ? "" : pendingEmail,
                data.getString("access_token"),
                data.optString("refresh_token", ""),
                expiry(data));
        store.setActiveId(lastSignedIn);
        pendingSession = null;
    }

    private JSONObject completeWithPkce(String session) throws Exception {
        SecureRandom rng = new SecureRandom();
        byte[] verBytes = new byte[32];
        rng.nextBytes(verBytes);
        String verifier = Base64.encodeToString(verBytes, Base64.URL_SAFE | Base64.NO_PADDING | Base64.NO_WRAP);

        byte[] stBytes = new byte[16];
        rng.nextBytes(stBytes);
        String state = Base64.encodeToString(stBytes, Base64.URL_SAFE | Base64.NO_PADDING | Base64.NO_WRAP);

        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] digest = md.digest(verifier.getBytes(StandardCharsets.US_ASCII));
        String challenge = Base64.encodeToString(digest, Base64.URL_SAFE | Base64.NO_PADDING | Base64.NO_WRAP);

        JSONObject authReq = new JSONObject()
                .put("response_type", "code")
                .put("client_id", PKCE_CLIENT_ID)
                .put("redirect_uri", PKCE_REDIRECT_URI)
                .put("scope", SCOPE)
                .put("state", state)
                .put("access_type", "offline")
                .put("code_challenge", challenge)
                .put("code_challenge_method", "S256");

        JSONObject authResp = call("POST", "/oauth/authorization", session, authReq);
        String code = authResp.optString("code", "");
        if (code.length() == 0) {
            throw new ApiError("missing authorization code", null, null);
        }

        Map<String, String> form = new LinkedHashMap<>();
        form.put("client_id", PKCE_CLIENT_ID);
        form.put("grant_type", "authorization_code");
        form.put("code", code);
        form.put("code_verifier", verifier);
        form.put("redirect_uri", PKCE_REDIRECT_URI);
        return redeemTokenForm(form);
    }

    private JSONObject redeemTokenForm(Map<String, String> params) throws Exception {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : params.entrySet()) {
            if (sb.length() > 0) sb.append('&');
            sb.append(URLEncoder.encode(e.getKey(), "UTF-8"))
              .append('=')
              .append(URLEncoder.encode(e.getValue(), "UTF-8"));
        }
        byte[] bytes = sb.toString().getBytes(StandardCharsets.UTF_8);

        String[] endpoints = {
                "https://" + AUTH_HOST + "/v1/token",
                "https://" + SIBLING_HOST + "/v1/token",
                "https://" + AUTH_HOST + "/v1/oauth/token",
                "https://" + SIBLING_HOST + "/v1/oauth/token"
        };

        boolean saw406 = false;
        ApiError lastErr = null;
        for (String ep : endpoints) {
            URL url = new URL(ep);
            FenixHttp.Request req = new FenixHttp.Request(url, "POST").form(bytes);
            try (FenixHttp.Response r = FenixHttp.execute(req)) {
                String text = r.text();
                if (r.code >= 200 && r.code < 300) {
                    return text.trim().length() == 0 ? new JSONObject() : new JSONObject(text);
                }
                if (r.code == 406) {
                    saw406 = true;
                    continue;
                }
                if (r.code == 404 || r.code == 405 || r.code == 451) {
                    continue;
                }
                JSONObject err = parseSafe(text);
                lastErr = new ApiError(
                        err.optString("message", err.optString("error", "HTTP " + r.code)),
                        err.has("errno") ? err.optInt("errno") : null,
                        r.code);
                if (r.code == 400 || r.code == 401 || r.code == 403) {
                    throw lastErr;
                }
            } catch (ApiError ae) {
                throw ae;
            } catch (Exception ex) {
                Log.w(TAG, "Token endpoint " + ep + " failed: " + ex.getMessage());
            }
        }
        if (lastErr != null) throw lastErr;
        if (saw406) throw new ChallengeNeeded(AUTH_HOST);
        throw new ApiError("token endpoint unreachable", null, null);
    }

    private JSONObject login(String email, String password, boolean withMethod) throws Exception {
        JSONObject body = new JSONObject()
                .put("email", email).put("authPW", FenixCrypto.authPw(email, password));
        if (withMethod) body.put("verificationMethod", "email-2fa");
        try {
            return call("POST", "/account/login", null, body);
        } catch (ApiError e) {
            if (e.errno != null && e.errno == 107 && withMethod) return login(email, password, false);
            throw e;
        }
    }

    private JSONObject call(String method, String path, String session, JSONObject json) throws Exception {
        byte[] bytes = json.toString().getBytes(StandardCharsets.UTF_8);
        URL primaryUrl = new URL(AUTH_BASE + path);
        FenixHttp.Response primaryResp = executeJsonWithHawk(method, primaryUrl, session, bytes);
        try {
            String text = primaryResp.text();
            if (primaryResp.code != 406 && primaryResp.code != 451) {
                return handleJsonResponse(primaryResp.code, text);
            }
        } finally {
            primaryResp.close();
        }

        URL siblingUrl = new URL("https://" + SIBLING_HOST + "/v1" + path);
        try (FenixHttp.Response sibResp = executeJsonWithHawk(method, siblingUrl, session, bytes)) {
            String sibText = sibResp.text();
            if (sibResp.code == 406) throw new ChallengeNeeded(primaryUrl.getHost());
            if (sibResp.code == 404 || sibResp.code == 405 || sibResp.code == 451) {
                throw new ChallengeNeeded(primaryUrl.getHost());
            }
            return handleJsonResponse(sibResp.code, sibText);
        }
    }

    private static FenixHttp.Response executeJsonWithHawk(String method, URL url, String session, byte[] bytes) throws Exception {
        FenixHttp.Request req = new FenixHttp.Request(url, method).json(bytes);
        if (session != null && session.length() > 0) {
            FenixCrypto.HawkCredentials hawk = FenixCrypto.hawkCredentials(session);
            String hawkPath = url.getPath() + (url.getQuery() != null ? "?" + url.getQuery() : "");
            int port = url.getPort();
            if (port == -1) port = url.getDefaultPort();
            req.auth(FenixCrypto.hawkHeader(method, url.getHost(), port, hawkPath, bytes, hawk.id, hawk.key));
        }
        return FenixHttp.execute(req);
    }

    private static JSONObject handleJsonResponse(int code, String text) throws ApiError {
        if (code >= 400) {
            JSONObject err = parseSafe(text);
            throw new ApiError(
                    err.optString("message", "HTTP " + code),
                    err.has("errno") ? err.optInt("errno") : null,
                    code);
        }
        if (text == null || text.trim().length() == 0) return new JSONObject();
        try {
            return new JSONObject(text);
        } catch (Exception e) {
            return new JSONObject();
        }
    }

    private static JSONObject parseSafe(String text) {
        try { return new JSONObject(text); } catch (Exception e) { return new JSONObject(); }
    }

    private static long expiry(JSONObject data) {
        long e = data.optLong("expires_in", 0);
        return now() + (e > 0 ? e : 86400L);
    }

    private static String jwtClientId(String jwt) {
        try {
            if (jwt == null) return null;
            String[] parts = jwt.split("\\.");
            if (parts.length < 2) return null;
            StringBuilder pad = new StringBuilder(parts[1]);
            while (pad.length() % 4 != 0) pad.append('=');
            byte[] dec = Base64.decode(pad.toString(), Base64.URL_SAFE | Base64.NO_WRAP);
            JSONObject o = new JSONObject(new String(dec, StandardCharsets.UTF_8));
            String cid = o.optString("client_id", "");
            return cid.length() > 0 ? cid : null;
        } catch (Exception e) {
            return null;
        }
    }

    static long[] jwtClaims(String jwt) {
        try {
            String[] parts = jwt.split("\\.");
            if (parts.length < 2) return new long[]{0, 0};
            StringBuilder pad = new StringBuilder(parts[1]);
            while (pad.length() % 4 != 0) pad.append('=');
            byte[] dec = Base64.decode(pad.toString(), Base64.URL_SAFE | Base64.NO_WRAP);
            JSONObject o = new JSONObject(new String(dec, StandardCharsets.UTF_8));
            long iat = o.optLong("iat", 0);
            if (iat <= 0) iat = o.optLong("nbf", 0);
            long exp = o.optLong("exp", 0);
            return new long[]{iat, exp};
        } catch (Exception e) {
            Log.w(TAG, "jwt claims failed: " + e.getClass().getSimpleName());
            return new long[]{0, 0};
        }
    }
}