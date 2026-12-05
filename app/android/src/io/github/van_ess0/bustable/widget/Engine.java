package io.github.van_ess0.bustable.widget;

import android.annotation.SuppressLint;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONException;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.function.Consumer;

import io.github.van_ess0.bustable.R;

/**
 * Runs core/widget.js, bundled into assets/widget.js, for one load. The engine
 * is a WebView that is never shown: it runs only the bundled script and cannot
 * reach the network itself, {@link Http} makes its requests. Qt is not started.
 * Used on the main thread only.
 */
final class Engine {
    private static final long TIMEOUT = 40000;

    private final Context context;
    private final JSONObject request;
    private final Consumer<JSONObject> done;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final ExecutorService network = Executors.newSingleThreadExecutor();
    private final Runnable timeout = () -> fail(R.string.widget_timeout);
    private WebView view;

    Engine(Context context, JSONObject request, Consumer<JSONObject> done) {
        this.context = context.getApplicationContext();
        this.request = request;
        this.done = done;
    }

    @SuppressLint({"SetJavaScriptEnabled", "AddJavascriptInterface"})
    void start() {
        view = new WebView(context);
        WebSettings settings = view.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setBlockNetworkLoads(true);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        view.addJavascriptInterface(this, "host");
        view.setWebViewClient(new WebViewClient() {
            private boolean loaded;

            @Override
            public void onPageFinished(WebView page, String url) {
                if (loaded || view == null) {
                    return;
                }
                loaded = true;
                try {
                    page.evaluateJavascript(script(), null);
                    page.evaluateJavascript("Widget.load(" + request + ", host)", null);
                } catch (IOException e) {
                    fail(R.string.widget_failed);
                }
            }
        });
        main.postDelayed(timeout, TIMEOUT);
        view.loadData("<!DOCTYPE html>", "text/html", "utf-8");
    }

    void close() {
        main.removeCallbacks(timeout);
        network.shutdownNow();
        if (view != null) {
            view.destroy();
            view = null;
        }
    }

    /** Called by the script, on a thread of the WebView. */
    @JavascriptInterface
    public void send(int number, String json) {
        main.post(() -> {
            if (view == null) {
                return;
            }
            network.execute(() -> {
                Http.Reply reply = Http.send(context, json);
                main.post(() -> {
                    if (view != null) {
                        view.evaluateJavascript("Widget.reply(" + number + "," + reply.status + ","
                                + JSONObject.quote(reply.body) + ")", null);
                    }
                });
            });
        });
    }

    /** Called by the script, on a thread of the WebView. */
    @JavascriptInterface
    public void finished(String json) {
        main.post(() -> {
            if (view == null) {
                return;
            }
            try {
                finish(new JSONObject(json));
            } catch (JSONException e) {
                fail(R.string.widget_failed);
            }
        });
    }

    private void fail(int message) {
        try {
            finish(new JSONObject().put("error", context.getString(message)));
        } catch (JSONException e) {
            Log.w(Stops.TAG, "Cannot report a failure");
        }
    }

    private void finish(JSONObject result) {
        if (view == null) {
            return;
        }
        close();
        done.accept(result);
    }

    private String script() throws IOException {
        try (InputStream stream = context.getAssets().open("widget.js");
                BufferedReader reader = new BufferedReader(new InputStreamReader(stream, StandardCharsets.UTF_8))) {
            StringBuilder text = new StringBuilder();
            char[] part = new char[8192];
            for (int read = reader.read(part); read >= 0; read = reader.read(part)) {
                text.append(part, 0, read);
            }
            return text.toString();
        }
    }
}
