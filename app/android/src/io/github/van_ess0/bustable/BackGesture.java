package io.github.van_ess0.bustable;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.window.BackEvent;
import android.window.OnBackAnimationCallback;
import android.window.OnBackInvokedDispatcher;

/**
 * Passes the predictive back gesture of Android 14 and later to the QML pages
 * (app/backgesture.cpp). While it is not wanted, no callback is registered, so
 * the system keeps the back handling it has: the first page leaves the app.
 */
public final class BackGesture {
    private static final int STARTED = 0;
    private static final int PROGRESSED = 1;
    private static final int CANCELLED = 2;
    private static final int INVOKED = 3;

    private BackGesture() {
    }

    private static native void nativeEvent(int kind, float progress, int edge);

    public static void setEnabled(Context context, final boolean enabled) {
        if (Build.VERSION.SDK_INT < 34 || !(context instanceof Activity)) {
            return;
        }
        final Activity activity = (Activity) context;
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                Callback.set(activity, enabled);
            }
        });
    }

    /** Kept apart so that older systems never load the API 34 classes. */
    private static final class Callback implements OnBackAnimationCallback {
        private static Callback registered;

        static void set(Activity activity, boolean enabled) {
            OnBackInvokedDispatcher dispatcher = activity.getOnBackInvokedDispatcher();
            if (enabled && registered == null) {
                registered = new Callback();
                dispatcher.registerOnBackInvokedCallback(
                        OnBackInvokedDispatcher.PRIORITY_DEFAULT, registered);
            } else if (!enabled && registered != null) {
                dispatcher.unregisterOnBackInvokedCallback(registered);
                registered = null;
            }
        }

        @Override
        public void onBackStarted(BackEvent event) {
            nativeEvent(STARTED, event.getProgress(), event.getSwipeEdge());
        }

        @Override
        public void onBackProgressed(BackEvent event) {
            nativeEvent(PROGRESSED, event.getProgress(), event.getSwipeEdge());
        }

        @Override
        public void onBackCancelled() {
            nativeEvent(CANCELLED, 0, 0);
        }

        @Override
        public void onBackInvoked() {
            nativeEvent(INVOKED, 1, 0);
        }
    }
}
