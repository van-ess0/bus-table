package io.github.van_ess0.bustable.widget;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;

/**
 * A home screen widget with the next departures of one saved stop. It is drawn
 * from the last result; {@link RefreshJob} fetches new ones.
 */
public class StopWidget extends AppWidgetProvider {
    private static final String REFRESH = "io.github.van_ess0.bustable.widget.REFRESH";
    private static final String TICK = "io.github.van_ess0.bustable.widget.TICK";
    /** Departures are fetched again after this long, sooner if few are left. */
    private static final long STALE = 10 * 60000L;
    private static final long SOON = 3 * 60000L;

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] widgets) {
        for (int widget : widgets) {
            Board.draw(context, widget, false);
            RefreshJob.start(context, widget, false);
        }
    }

    @Override
    public void onAppWidgetOptionsChanged(Context context, AppWidgetManager manager, int widget, Bundle options) {
        Board.draw(context, widget, false);
    }

    @Override
    public void onDeleted(Context context, int[] widgets) {
        for (int widget : widgets) {
            RefreshJob.cancel(context, widget);
            context.getSystemService(AlarmManager.class).cancel(tick(context, widget));
            Stops.forget(context, widget);
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        int widget = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID);
        if (REFRESH.equals(intent.getAction())) {
            Board.draw(context, widget, true);
            RefreshJob.start(context, widget, true);
        } else if (TICK.equals(intent.getAction())) {
            // Drops departures that have left, and fetches when that is not enough.
            boolean few = Board.draw(context, widget, false);
            // Counted from the last attempt, so that errors are not retried in a hurry.
            long age = System.currentTimeMillis() - Stops.tried(context, widget);
            if (age >= (few ? SOON : STALE)) {
                RefreshJob.start(context, widget, false);
            }
        } else {
            super.onReceive(context, intent);
        }
    }

    /** Called when the app changed its stops or an account. */
    public static void refreshAll(Context context) {
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        for (int widget : manager.getAppWidgetIds(new ComponentName(context, StopWidget.class))) {
            Board.draw(context, widget, false);
            RefreshJob.start(context, widget, false);
        }
    }

    static PendingIntent refresh(Context context, int widget) {
        return broadcast(context, REFRESH, widget);
    }

    /**
     * Draws the widget again at the given time. The alarm does not wake the
     * device: with the screen off there is nothing to keep current.
     */
    static void schedule(Context context, int widget, long when) {
        context.getSystemService(AlarmManager.class).set(AlarmManager.RTC, when, tick(context, widget));
    }

    private static PendingIntent tick(Context context, int widget) {
        return broadcast(context, TICK, widget);
    }

    private static PendingIntent broadcast(Context context, String action, int widget) {
        Intent intent = new Intent(context, StopWidget.class)
                .setAction(action)
                // Tells the intents of different widgets apart.
                .setData(Uri.parse("bustable://widget/" + widget))
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widget);
        return PendingIntent.getBroadcast(context, widget, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }
}
