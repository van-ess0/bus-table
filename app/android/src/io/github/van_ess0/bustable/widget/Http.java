package io.github.van_ess0.bustable.widget;

import android.content.Context;
import android.content.pm.PackageManager;
import android.util.Log;

import org.json.JSONException;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Iterator;

/**
 * The requests of the widget script. It does what shared/netguard.h does for the
 * app: redirects stay on the same server, and Transitous learns who is asking.
 * Which hosts a driver may use is checked by the script, in core/transit.js.
 */
final class Http {
    private static final int TIMEOUT = 15000;
    private static final int REDIRECTS = 5;
    private static final int LARGEST = 8 * 1024 * 1024;

    static final class Reply {
        /** 0: the server could not be reached. */
        final int status;
        final String body;

        Reply(int status, String body) {
            this.status = status;
            this.body = body;
        }
    }

    private Http() {
    }

    static Reply send(Context context, String json) {
        try {
            JSONObject request = new JSONObject(json);
            URL url = new URL(request.getString("url"));
            for (int hop = 0; hop <= REDIRECTS; hop++) {
                if (!"https".equals(url.getProtocol())) {
                    break;
                }
                HttpURLConnection connection = open(context, url, request);
                try {
                    int status = connection.getResponseCode();
                    String location = connection.getHeaderField("Location");
                    if (status >= 300 && status < 400 && location != null) {
                        URL next = new URL(url, location);
                        if (!sameServer(url, next)) {
                            break;
                        }
                        url = next;
                        continue;
                    }
                    InputStream stream = status < 400 ? connection.getInputStream() : connection.getErrorStream();
                    return new Reply(status, stream == null ? "" : read(stream));
                } finally {
                    connection.disconnect();
                }
            }
        } catch (IOException | JSONException e) {
            // The message could quote an address with a key in it.
            Log.w(Stops.TAG, "Request failed: " + e.getClass().getSimpleName());
        }
        return new Reply(0, "");
    }

    private static HttpURLConnection open(Context context, URL url, JSONObject request)
            throws IOException, JSONException {
        HttpURLConnection connection = (HttpURLConnection) url.openConnection();
        connection.setInstanceFollowRedirects(false);
        connection.setConnectTimeout(TIMEOUT);
        connection.setReadTimeout(TIMEOUT);
        connection.setRequestMethod(request.getString("method"));
        JSONObject headers = request.getJSONObject("headers");
        for (Iterator<String> names = headers.keys(); names.hasNext();) {
            String name = names.next();
            connection.setRequestProperty(name, headers.getString(name));
        }
        if ("api.transitous.org".equals(url.getHost())) {
            connection.setRequestProperty("User-Agent",
                    "bustable/" + version(context) + " (https://github.com/van-ess0/bus-table)");
        }
        if (request.has("body")) {
            connection.setRequestProperty("Content-Type", "application/json");
            connection.setDoOutput(true);
            try (OutputStream out = connection.getOutputStream()) {
                out.write(request.getString("body").getBytes(StandardCharsets.UTF_8));
            }
        }
        return connection;
    }

    private static boolean sameServer(URL a, URL b) {
        return a.getProtocol().equals(b.getProtocol()) && a.getHost().equalsIgnoreCase(b.getHost())
                && port(a) == port(b);
    }

    private static int port(URL url) {
        return url.getPort() == -1 ? url.getDefaultPort() : url.getPort();
    }

    private static String read(InputStream stream) throws IOException {
        try (InputStream in = stream) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] part = new byte[8192];
            for (int read = in.read(part); read >= 0; read = in.read(part)) {
                out.write(part, 0, read);
                if (out.size() > LARGEST) {
                    throw new IOException("reply too large");
                }
            }
            return new String(out.toByteArray(), StandardCharsets.UTF_8);
        }
    }

    private static String version(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionName;
        } catch (PackageManager.NameNotFoundException e) {
            return "";
        }
    }
}
