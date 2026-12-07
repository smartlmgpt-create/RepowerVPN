package io.polyvpn;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;

import org.json.JSONObject;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.security.KeyStore;
import java.util.Arrays;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

final class MozillaTokenStore {
    private static final String PREFERENCES = "mozilla_auth_secure_v1";
    private static final String KEY_ALIAS = "io.repower.vpn.mozilla.oauth.v1";
    private static final String TOKENS = "tokens";
    private static final String PENDING = "pending";

    private MozillaTokenStore() {}

    static synchronized JSONObject readTokens(Context context) throws Exception {
        return read(context, TOKENS);
    }

    static synchronized void saveTokens(Context context, JSONObject tokens) throws Exception {
        write(context, TOKENS, tokens);
    }

    static synchronized JSONObject readPending(Context context) throws Exception {
        return read(context, PENDING);
    }

    static synchronized void savePending(Context context, JSONObject pending) throws Exception {
        write(context, PENDING, pending);
    }

    static synchronized void clearPending(Context context) throws Exception {
        clear(context, PENDING);
    }

    static synchronized void clearAll(Context context) throws Exception {
        SharedPreferences preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        if (!preferences.edit().clear().commit()) throw new IOException("Could not clear local auth data");
    }

    private static JSONObject read(Context context, String name) throws Exception {
        SharedPreferences preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        String stored = preferences.getString(name, null);
        if (stored == null) return null;

        byte[] encrypted = Base64.decode(stored, Base64.NO_WRAP);
        if (encrypted.length <= 12 + 16) throw new IOException("Stored auth data is invalid");
        byte[] iv = Arrays.copyOfRange(encrypted, 0, 12);
        byte[] ciphertext = Arrays.copyOfRange(encrypted, 12, encrypted.length);
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.DECRYPT_MODE, key(), new GCMParameterSpec(128, iv));
        cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
        return new JSONObject(new String(cipher.doFinal(ciphertext), StandardCharsets.UTF_8));
    }

    private static void write(Context context, String name, JSONObject value) throws Exception {
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, key());
        cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
        byte[] iv = cipher.getIV();
        byte[] ciphertext = cipher.doFinal(value.toString().getBytes(StandardCharsets.UTF_8));
        byte[] encrypted = new byte[iv.length + ciphertext.length];
        System.arraycopy(iv, 0, encrypted, 0, iv.length);
        System.arraycopy(ciphertext, 0, encrypted, iv.length, ciphertext.length);

        SharedPreferences preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        String encoded = Base64.encodeToString(encrypted, Base64.NO_WRAP);
        if (!preferences.edit().putString(name, encoded).commit()) {
            throw new IOException("Could not save encrypted auth data");
        }
    }

    private static void clear(Context context, String name) throws Exception {
        SharedPreferences preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        if (!preferences.edit().remove(name).commit()) throw new IOException("Could not clear auth data");
    }

    private static SecretKey key() throws Exception {
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        if (store.containsAlias(KEY_ALIAS)) {
            Key existing = store.getKey(KEY_ALIAS, null);
            if (!(existing instanceof SecretKey)) throw new IOException("Auth encryption key is unavailable");
            return (SecretKey) existing;
        }

        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
        KeyGenParameterSpec parameters = new KeyGenParameterSpec.Builder(
                KEY_ALIAS, KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build();
        generator.init(parameters);
        return generator.generateKey();
    }
}
