package io.polyvpn;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;

public final class OAuthPkce {
    private static final char[] BASE64_URL =
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".toCharArray();

    private OAuthPkce() {}

    public static String createVerifier() {
        return randomToken();
    }

    public static String createState() {
        return randomToken();
    }

    public static String challenge(String verifier) throws Exception {
        if (verifier == null || verifier.length() < 43 || verifier.length() > 128) {
            throw new IllegalArgumentException("Invalid PKCE verifier");
        }
        return encodeUrlSafe(MessageDigest.getInstance("SHA-256")
                .digest(verifier.getBytes(StandardCharsets.US_ASCII)));
    }

    public static boolean matches(String expected, String actual) {
        return expected != null && actual != null
                && MessageDigest.isEqual(
                        expected.getBytes(StandardCharsets.UTF_8),
                        actual.getBytes(StandardCharsets.UTF_8));
    }

    private static String randomToken() {
        byte[] bytes = new byte[32];
        new SecureRandom().nextBytes(bytes);
        return encodeUrlSafe(bytes);
    }

    private static String encodeUrlSafe(byte[] bytes) {
        StringBuilder encoded = new StringBuilder((bytes.length * 8 + 5) / 6);
        int buffer = 0;
        int bits = 0;
        for (byte value : bytes) {
            buffer = (buffer << 8) | (value & 0xff);
            bits += 8;
            while (bits >= 6) {
                bits -= 6;
                encoded.append(BASE64_URL[(buffer >>> bits) & 0x3f]);
            }
        }
        if (bits > 0) encoded.append(BASE64_URL[(buffer << (6 - bits)) & 0x3f]);
        return encoded.toString();
    }
}
