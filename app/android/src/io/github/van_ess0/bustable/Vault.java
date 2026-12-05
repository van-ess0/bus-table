package io.github.van_ess0.bustable;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import android.util.Log;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.Key;
import java.security.KeyStore;

import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.spec.GCMParameterSpec;

import io.github.van_ess0.bustable.widget.StopWidget;

/**
 * City accounts, and the list of stops shared with the widgets, encrypted with
 * AES-GCM under a key that never leaves the Android Keystore. Written from
 * app/vault/android.cpp; the widgets read it too.
 */
public final class Vault {
    /** The name core/store.js gives the list of stops. */
    public static final String WIDGET_STOPS = "widget:stops";
    private static final String TAG = "bustable";
    private static final String KEYSTORE = "AndroidKeyStore";
    private static final String ALIAS = "bustable.accounts";
    private static final String PREFERENCES = "accounts";
    private static final String CIPHER = "AES/GCM/NoPadding";

    private Vault() {
    }

    public static String read(Context context, String name) {
        String stored = preferences(context).getString(name, null);
        if (stored == null) {
            return "";
        }
        try {
            String[] parts = stored.split(":", 2);
            if (parts.length != 2) {
                return "";
            }
            Cipher cipher = Cipher.getInstance(CIPHER);
            cipher.init(Cipher.DECRYPT_MODE, key(), new GCMParameterSpec(128, decode(parts[0])));
            // Binds the text to its name, so that entries cannot be swapped.
            cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
            return new String(cipher.doFinal(decode(parts[1])), StandardCharsets.UTF_8);
        } catch (GeneralSecurityException | IOException | IllegalArgumentException e) {
            Log.w(TAG, "Cannot read an account: " + e.getClass().getSimpleName());
            return "";
        }
    }

    public static boolean write(Context context, String name, String text) {
        try {
            Cipher cipher = Cipher.getInstance(CIPHER);
            cipher.init(Cipher.ENCRYPT_MODE, key());
            cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
            byte[] sealed = cipher.doFinal(text.getBytes(StandardCharsets.UTF_8));
            String stored = encode(cipher.getIV()) + ":" + encode(sealed);
            boolean written = preferences(context).edit().putString(name, stored).commit();
            if (written) {
                // The stops or an account changed.
                StopWidget.refreshAll(context.getApplicationContext());
            }
            return written;
        } catch (GeneralSecurityException | IOException e) {
            Log.w(TAG, "Cannot store an account: " + e.getClass().getSimpleName());
            return false;
        }
    }

    private static SharedPreferences preferences(Context context) {
        return context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
    }

    private static synchronized Key key() throws GeneralSecurityException, IOException {
        KeyStore store = KeyStore.getInstance(KEYSTORE);
        store.load(null);
        Key key = store.getKey(ALIAS, null);
        if (key != null) {
            return key;
        }
        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE);
        generator.init(new KeyGenParameterSpec.Builder(
                ALIAS, KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build());
        return generator.generateKey();
    }

    private static String encode(byte[] bytes) {
        return Base64.encodeToString(bytes, Base64.NO_WRAP);
    }

    private static byte[] decode(String text) {
        return Base64.decode(text, Base64.NO_WRAP);
    }
}
