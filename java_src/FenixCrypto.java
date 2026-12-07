package io.polyvpn;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/**
 * رمزنگاری پروتکل onepw فایرفاکس — پورت {@code FenixAuth} (Kotlin).
 *
 * تبدیل ایمیل/رمز به authPW (PBKDF2 + HKDF)، کلیدهای Hawk از sessionToken،
 * و سره‌ی HMAC-SHA256. همه‌چیز با {@code javax.crypto} و بدون وابستگی بیرونی،
 * سازگار با javac -source 8.
 */
final class FenixCrypto {

    private static final String PROTOCOL = "identity.mozilla.com/picl/v1/";

    private FenixCrypto() {}

    /** authPW از ایمیل و رمز — آنچه در /account/login به‌عنوان authPW فرستاده می‌شود. */
    static String authPw(String email, String password) {
        byte[] quick = pbkdf2(
                password.getBytes(StandardCharsets.UTF_8),
                (PROTOCOL + "quickStretch:" + email).getBytes(StandardCharsets.UTF_8),
                1000, 32);
        return hex(hkdf(quick, PROTOCOL + "authPW", 32));
    }

    /** شناسه و کلید Hawk از sessionToken (هگز). id هگز، کلید ۳۲ بایتی خام. */
    static HawkCredentials hawkCredentials(String sessionHex) {
        byte[] x = hkdf(unhex(sessionHex), PROTOCOL + "sessionToken", 64);
        return new HawkCredentials(hex(copyOfRange(x, 0, 32)), copyOfRange(x, 32, 64));
    }

    /** هدر Authorization: Hawk کامل، با هش بدنه وقتی بدنه داریم. */
    static String hawkHeader(String method, String host, int port, String path,
                             byte[] body, String id, byte[] key) {
        String ts = Long.toString(now());
        byte[] nonceBytes = new byte[6];
        new SecureRandom().nextBytes(nonceBytes);
        String nonce = android.util.Base64.encodeToString(nonceBytes,
                android.util.Base64.URL_SAFE | android.util.Base64.NO_PADDING | android.util.Base64.NO_WRAP);

        String hash = "";
        if (body != null && body.length > 0) {
            MessageDigest md = newDigest();
            md.update("hawk.1.payload\napplication/json\n".getBytes(StandardCharsets.UTF_8));
            md.update(body);
            md.update("\n".getBytes(StandardCharsets.UTF_8));
            hash = android.util.Base64.encodeToString(md.digest(), android.util.Base64.NO_WRAP);
        }

        String normalized = "hawk.1.header\n" + ts + "\n" + nonce + "\n"
                + method.toUpperCase() + "\n" + path + "\n" + host + "\n" + port + "\n"
                + hash + "\n\n";
        String mac = android.util.Base64.encodeToString(
                hmac(key, normalized.getBytes(StandardCharsets.UTF_8)), android.util.Base64.NO_WRAP);

        StringBuilder sb = new StringBuilder();
        sb.append("Hawk id=\"").append(id).append("\", ts=\"").append(ts)
                .append("\", nonce=\"").append(nonce).append("\", mac=\"").append(mac).append("\"");
        if (!hash.isEmpty()) sb.append(", hash=\"").append(hash).append("\"");
        return sb.toString();
    }

    // ── توابع خام ────────────────────────────────────────────────────────────────

    static byte[] hmac(byte[] key, byte[] data) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key, "HmacSHA256"));
            return mac.doFinal(data);
        } catch (Exception e) {
            throw new RuntimeException("HmacSHA256 unavailable", e);
        }
    }

    static byte[] hkdf(byte[] ikm, String info, int length) {
        byte[] prk = hmac(new byte[32], ikm);
        byte[] out = new byte[length];
        byte[] prev = new byte[0];
        int done = 0;
        int i = 1;
        byte[] infoBytes = info.getBytes(StandardCharsets.UTF_8);
        while (done < length) {
            byte[] buf = new byte[prev.length + infoBytes.length + 1];
            System.arraycopy(prev, 0, buf, 0, prev.length);
            System.arraycopy(infoBytes, 0, buf, prev.length, infoBytes.length);
            buf[buf.length - 1] = (byte) i;
            prev = hmac(prk, buf);
            int n = Math.min(prev.length, length - done);
            System.arraycopy(prev, 0, out, done, n);
            done += n;
            i++;
        }
        return out;
    }

    static byte[] pbkdf2(byte[] password, byte[] salt, int rounds, int length) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(password, "HmacSHA256"));
            int blocks = (length + 31) / 32;
            byte[] out = new byte[blocks * 32];
            for (int b = 1; b <= blocks; b++) {
                byte[] salted = new byte[salt.length + 4];
                System.arraycopy(salt, 0, salted, 0, salt.length);
                ByteBuffer.wrap(salted, salt.length, 4).putInt(b);
                byte[] u = mac.doFinal(salted);
                byte[] t = u.clone();
                for (int r = 1; r < rounds; r++) {
                    u = mac.doFinal(u);
                    for (int k = 0; k < t.length; k++) t[k] = (byte) (t[k] ^ u[k]);
                }
                System.arraycopy(t, 0, out, (b - 1) * 32, 32);
            }
            return copyOfRange(out, 0, length);
        } catch (Exception e) {
            throw new RuntimeException("PBKDF2 unavailable", e);
        }
    }

    static long now() { return System.currentTimeMillis() / 1000L; }

    static String hex(byte[] b) {
        StringBuilder sb = new StringBuilder(b.length * 2);
        for (byte x : b) sb.append(String.format("%02x", x & 0xff));
        return sb.toString();
    }

    static byte[] unhex(String s) {
        int len = s.length();
        byte[] out = new byte[len / 2];
        for (int i = 0; i < out.length; i++) {
            out[i] = (byte) Integer.parseInt(s.substring(i * 2, i * 2 + 2), 16);
        }
        return out;
    }

    private static byte[] copyOfRange(byte[] src, int from, int to) {
        byte[] out = new byte[to - from];
        System.arraycopy(src, from, out, 0, out.length);
        return out;
    }

    private static MessageDigest newDigest() {
        try { return MessageDigest.getInstance("SHA-256"); }
        catch (Exception e) { throw new RuntimeException("SHA-256 unavailable", e); }
    }

    /** شناسه‌ی Hawk (هگز) و کلید آن (۳۲ بایت خام). */
    static final class HawkCredentials {
        final String id;
        final byte[] key;
        HawkCredentials(String id, byte[] key) { this.id = id; this.key = key; }
    }
}
