package io.polyvpn;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;

import org.json.JSONArray;
import org.json.JSONObject;

import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.security.KeyStore;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/**
 * همه‌چیزِ نگهداری‌شده‌ی FENIX — پورت {@code FenixStore}: حساب‌ها (توکن/pass/سهمیه) در یک
 * فهرست مهرشده با Keystore؛ فهرست سرورها، کشور انتخابی و پینگ‌ها ساده. با AES/GCM و
 * AndroidKeyStore مهر می‌شود (همان الگوی MozillaTokenStore موجود).
 */
final class FenixStore {

    private static final String PREFS = "fenix";
    private static final String KEY_ALIAS = "io.repower.vpn.fenix.v1";
    private static final String ACCOUNTS = "accounts";

    private final SharedPreferences p;

    FenixStore(Context context) {
        this.p = context.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    // ── انواع داده ────────────────────────────────────────────────────────────────

    /** proxy-pass کوتاه‌مدت Guardian. زمان‌ها epoch-seconds. */
    static final class Pass {
        final String token;
        final long issuedAt;
        final long expiresAt;
        final Long quotaLimit;
        final Long quotaRemaining;
        final Long quotaReset; // epoch-seconds بازنشانی ماهانه
        Pass(String token, long issuedAt, long expiresAt, Long l, Long r, Long z) {
            this.token = token; this.issuedAt = issuedAt; this.expiresAt = expiresAt;
            this.quotaLimit = l; this.quotaRemaining = r; this.quotaReset = z;
        }
        Pass(String token, long issuedAt, long expiresAt) { this(token, issuedAt, expiresAt, null, null, null); }
    }

    /** سهمیه‌ی ماهانه آن‌گونه که Guardian آخرین بار گزارش کرد. at به ms. */
    static final class Quota {
        final Long limit;
        final Long remaining;
        final Long resetAt;
        final long at;
        Quota(Long limit, Long remaining, Long resetAt, long at) {
            this.limit = limit; this.remaining = remaining; this.resetAt = resetAt; this.at = at;
        }
    }

    /** یک حساب فایرفاکس. */
    static final class Acct {
        final String id;
        final String email;
        String access;
        String refresh;
        long expiresAt; // epoch-seconds
        Pass pass;
        Quota quota;
        boolean signedOut;
        long lastUsedAt; // ms
        final long addedAt; // ms
        Acct(String id, String email, String access, String refresh, long expiresAt, long addedAt) {
            this.id = id; this.email = email; this.access = access; this.refresh = refresh;
            this.expiresAt = expiresAt; this.addedAt = addedAt;
        }
    }

    // ── حساب‌ها ────────────────────────────────────────────────────────────────────

    private List<Acct> cache;

    synchronized List<Acct> accounts() {
        if (cache != null) return cache;
        String sealed = secret(ACCOUNTS);
        cache = sealed != null ? decode(sealed) : new ArrayList<Acct>();
        return cache;
    }

    Acct account(String id) {
        if (id == null) return null;
        for (Acct a : accounts()) if (a.id.equals(id)) return a;
        return null;
    }

    synchronized String upsert(String email, String access, String refresh, long expiresAt) {
        List<Acct> cur = accounts();
        for (Acct a : cur) {
            if (email != null && email.length() > 0 && a.email.equalsIgnoreCase(email)) {
                a.access = access;
                if (refresh != null && refresh.length() > 0) a.refresh = refresh;
                a.expiresAt = expiresAt;
                a.signedOut = false;
                persist();
                return a.id;
            }
        }
        String id = UUID.randomUUID().toString().substring(0, 8);
        Acct a = new Acct(id, email, access, refresh, expiresAt, System.currentTimeMillis());
        cur.add(a);
        persist();
        return id;
    }

    synchronized void updateTokens(String id, String access, String refresh, long expiresAt) {
        for (Acct a : accounts()) {
            if (a.id.equals(id)) {
                a.access = access; a.refresh = refresh; a.expiresAt = expiresAt;
                persist(); return;
            }
        }
    }

    synchronized void setPass(String id, Pass pass) {
        for (Acct a : accounts()) {
            if (a.id.equals(id)) { a.pass = pass; persist(); return; }
        }
    }

    synchronized void setQuota(String id, Quota quota) {
        for (Acct a : accounts()) {
            if (a.id.equals(id)) { a.quota = quota; persist(); return; }
        }
    }

    synchronized void markSignedOut(String id) {
        for (Acct a : accounts()) {
            if (a.id.equals(id)) { a.signedOut = true; persist(); return; }
        }
    }

    synchronized void setLastUsed(String id, long ms) {
        for (Acct a : accounts()) {
            if (a.id.equals(id)) { a.lastUsedAt = ms; persist(); return; }
        }
    }

    synchronized void remove(String id) {
        List<Acct> cur = accounts();
        List<Acct> next = new ArrayList<>();
        for (Acct a : cur) if (!a.id.equals(id)) next.add(a);
        cache = next;
        putSecret(ACCOUNTS, encode(next));
        if (id.equals(activeId())) setActiveId(null);
    }

    /** حسابی که تونل در حال اجرا از آن استفاده می‌کند. */
    String activeId() { return p.getString("active", null); }
    void setActiveId(String v) { p.edit().putString("active", v).apply(); }

    // ── کشور / ساده ────────────────────────────────────────────────────────────────

    String country() { return p.getString("country", FenixServers.FASTEST); }
    void setCountry(String v) { p.edit().putString("country", v).apply(); }

    boolean forMae() { return p.getBoolean("for_mae", true); }
    void setForMae(boolean v) { p.edit().putBoolean("for_mae", v).apply(); }

    boolean http1() { return p.getBoolean("http1", false); }
    void setHttp1(boolean v) { p.edit().putBoolean("http1", v).apply(); }

    String serversJson() { return p.getString("servers", null); }
    long serversAt() { return p.getLong("servers_at", 0L); }
    void saveServers(String json) {
        p.edit().putString("servers", json).putLong("servers_at", System.currentTimeMillis()).apply();
    }

    Map<String, Long> pings() {
        try {
            String s = p.getString("pings", "{}");
            JSONObject o = new JSONObject(s);
            Map<String, Long> out = new LinkedHashMap<>();
            for (Iterator<String> it = o.keys(); it.hasNext(); ) {
                String k = it.next();
                out.put(k, o.getLong(k));
            }
            return out;
        } catch (Exception e) { return Collections.emptyMap(); }
    }

    long pingsAt() { return p.getLong("pings_at", 0L); }

    void savePings(Map<String, Long> m) {
        try {
            JSONObject o = new JSONObject();
            for (Map.Entry<String, Long> e : m.entrySet()) o.put(e.getKey(), e.getValue());
            p.edit().putString("pings", o.toString()).putLong("pings_at", System.currentTimeMillis()).apply();
        } catch (Exception ignored) {}
    }

    Map<String, String> exitSeen() {
        try {
            JSONObject o = new JSONObject(p.getString("exits", "{}"));
            Map<String, String> out = new LinkedHashMap<>();
            for (Iterator<String> it = o.keys(); it.hasNext(); ) {
                String k = it.next(); out.put(k, o.getString(k));
            }
            return out;
        } catch (Exception e) { return Collections.emptyMap(); }
    }

    void saveExitSeen(String country, String seen) {
        try {
            JSONObject o = new JSONObject(p.getString("exits", "{}"));
            o.put(country, seen);
            p.edit().putString("exits", o.toString()).apply();
        } catch (Exception ignored) {}
    }

    // ── مهرشدن/رمزگشایی ────────────────────────────────────────────────────────────

    private synchronized void persist() {
        if (cache == null) cache = new ArrayList<>();
        putSecret(ACCOUNTS, encode(cache));
    }

    private void putSecret(String key, String plain) {
        if (plain == null) { p.edit().remove(key).apply(); return; }
        // Keystore خراب روی برخی دستگاه‌ها: به‌جای از دست دادن ورود، ساده نگه می‌داریم.
        String sealed = Sealed.seal(plain);
        p.edit().putString(key, sealed != null ? sealed : plain).apply();
    }

    private String secret(String key) {
        String raw = p.getString(key, null);
        if (raw == null) return null;
        return Sealed.isSealed(raw) ? Sealed.open(raw) : raw;
    }

    // ── کد/دی‌کد JSON ──────────────────────────────────────────────────────────────

    private static String encode(List<Acct> list) {
        try {
            JSONArray a = new JSONArray();
            for (Acct x : list) {
                JSONObject o = new JSONObject();
                o.put("id", x.id).put("email", x.email == null ? "" : x.email)
                        .put("access", x.access == null ? "" : x.access)
                        .put("refresh", x.refresh == null ? "" : x.refresh)
                        .put("exp", x.expiresAt).put("out", x.signedOut)
                        .put("used", x.lastUsedAt).put("added", x.addedAt);
                if (x.pass != null) {
                    o.put("pass", new JSONObject()
                            .put("t", x.pass.token).put("iat", x.pass.issuedAt).put("exp", x.pass.expiresAt));
                }
                if (x.quota != null) {
                    o.put("quota", new JSONObject()
                            .put("l", x.quota.limit == null ? -1 : x.quota.limit)
                            .put("r", x.quota.remaining == null ? -1 : x.quota.remaining)
                            .put("z", x.quota.resetAt == null ? -1 : x.quota.resetAt)
                            .put("at", x.quota.at));
                }
                a.put(o);
            }
            return a.toString();
        } catch (Exception e) {
            return "[]";
        }
    }

    private static List<Acct> decode(String json) {
        try {
            JSONArray a = new JSONArray(json);
            List<Acct> out = new ArrayList<>(a.length());
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Acct x = new Acct(
                        o.getString("id"),
                        o.optString("email", ""),
                        o.optString("access", ""),
                        o.optString("refresh", ""),
                        o.optLong("exp"),
                        o.optLong("added"));
                x.signedOut = o.optBoolean("out");
                x.lastUsedAt = o.optLong("used");
                JSONObject p = o.optJSONObject("pass");
                if (p != null) {
                    String t = p.optString("t", "");
                    if (t.length() > 0) x.pass = new Pass(t, p.optLong("iat"), p.optLong("exp"));
                }
                JSONObject q = o.optJSONObject("quota");
                if (q != null) {
                    x.quota = new Quota(
                            optNonNeg(q, "l"), optNonNeg(q, "r"),
                            optNonNeg(q, "z"), q.optLong("at"));
                }
                out.add(x);
            }
            return out;
        } catch (Exception e) {
            return new ArrayList<>();
        }
    }

    private static Long optNonNeg(JSONObject o, String k) {
        long v = o.optLong(k, -1);
        if (k.equals("z")) return v > 0 ? v : null;
        return v >= 0 ? v : null;
    }

    // ── مهرشدن AES/GCM با AndroidKeyStore ──────────────────────────────────────────

    /** مهر/گشودن ساده با AndroidKeyStore؛ با پیشوند «seald:» از داده‌ی ساده جدا می‌شود. */
    static final class Sealed {
        private static final String PREFIX = "seald:";

        static boolean isSealed(String s) { return s != null && s.startsWith(PREFIX); }

        static String seal(String plain) {
            try {
                Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
                cipher.init(Cipher.ENCRYPT_MODE, key());
                byte[] iv = cipher.getIV();
                byte[] ct = cipher.doFinal(plain.getBytes(StandardCharsets.UTF_8));
                byte[] out = new byte[iv.length + ct.length];
                System.arraycopy(iv, 0, out, 0, iv.length);
                System.arraycopy(ct, 0, out, iv.length, ct.length);
                return PREFIX + Base64.encodeToString(out, Base64.NO_WRAP);
            } catch (Exception e) {
                return null;
            }
        }

        static String open(String sealed) {
            try {
                byte[] data = Base64.decode(sealed.substring(PREFIX.length()), Base64.NO_WRAP);
                if (data.length <= 12 + 16) return null;
                byte[] iv = Arrays.copyOfRange(data, 0, 12);
                byte[] ct = Arrays.copyOfRange(data, 12, data.length);
                Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
                cipher.init(Cipher.DECRYPT_MODE, key(), new GCMParameterSpec(128, iv));
                return new String(cipher.doFinal(ct), StandardCharsets.UTF_8);
            } catch (Exception e) {
                return null;
            }
        }

        private static SecretKey key() throws Exception {
            KeyStore store = KeyStore.getInstance("AndroidKeyStore");
            store.load(null);
            if (store.containsAlias(KEY_ALIAS)) {
                Key existing = store.getKey(KEY_ALIAS, null);
                if (existing instanceof SecretKey) return (SecretKey) existing;
                throw new java.io.IOException("fenix key unavailable");
            }
            KeyGenerator gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
            gen.init(new KeyGenParameterSpec.Builder(KEY_ALIAS,
                    KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setRandomizedEncryptionRequired(true)
                    .build());
            return gen.generateKey();
        }
    }
}
