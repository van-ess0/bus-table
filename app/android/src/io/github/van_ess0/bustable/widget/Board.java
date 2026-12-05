package io.github.van_ess0.bustable.widget;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.Paint;
import android.net.Uri;
import android.text.format.DateFormat;
import android.view.View;
import android.widget.RemoteViews;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Date;

import io.github.van_ess0.bustable.R;

/** Draws one widget. */
final class Board {
    /** Heights in dp, as laid out in res/layout/widget*.xml. */
    private static final int ROW = 26;
    private static final int AROUND_ROWS = 72;

    private Board() {
    }

    /** Returns true if there are fewer departures left than there is room for. */
    static boolean draw(Context context, int widget, boolean loading) {
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.widget);
        views.removeAllViews(R.id.widget_rows);
        JSONObject stop = Stops.chosen(context, widget);
        if (stop == null) {
            views.setTextViewText(R.id.widget_title, context.getString(R.string.widget_name));
            views.setViewVisibility(R.id.widget_refresh, View.GONE);
            message(views, context.getString(R.string.widget_choose));
            views.setTextViewText(R.id.widget_footer, "");
            views.setOnClickPendingIntent(R.id.widget_root, configure(context, widget));
            manager.updateAppWidget(widget, views);
            return false;
        }

        views.setTextViewText(R.id.widget_title, stop.optString("name"));
        views.setViewVisibility(R.id.widget_refresh, View.VISIBLE);
        views.setOnClickPendingIntent(R.id.widget_refresh, StopWidget.refresh(context, widget));
        views.setOnClickPendingIntent(R.id.widget_root, open(context));

        int height = manager.getAppWidgetOptions(widget).getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 180);
        int room = Math.max(1, (height - AROUND_ROWS) / ROW);
        JSONObject result = Stops.result(context, widget);
        JSONArray departures = result == null ? null : result.optJSONArray("departures");
        long now = System.currentTimeMillis();
        long first = 0;
        int shown = 0;
        for (int i = 0; departures != null && i < departures.length() && shown < room; i++) {
            JSONObject departure = departures.optJSONObject(i);
            if (departure == null || departure.optLong("time") < now - 60000) {
                continue;
            }
            if (shown == 0) {
                first = departure.optLong("time");
            }
            views.addView(R.id.widget_rows, row(context, departure));
            shown++;
        }

        String error = result == null ? "" : result.optString("error");
        if (loading || result == null) {
            message(views, context.getString(R.string.widget_loading));
        } else if (!error.isEmpty()) {
            message(views, error);
        } else if (shown == 0) {
            message(views, context.getString(R.string.widget_none));
        } else {
            views.setViewVisibility(R.id.widget_message, View.GONE);
        }

        long updated = Stops.updated(context, widget);
        StringBuilder footer = new StringBuilder(result == null ? "" : result.optString("attribution"));
        if (updated > 0) {
            footer.append(" · ").append(context.getString(R.string.widget_updated, clock(context, updated)));
        }
        views.setTextViewText(R.id.widget_footer, footer);
        manager.updateAppWidget(widget, views);

        if (shown > 0) {
            // Once the first departure has left, but not too often.
            long next = Math.min(Math.max(first + 60000, now + 60000), now + 10 * 60000L);
            StopWidget.schedule(context, widget, next);
        }
        return shown < room;
    }

    private static void message(RemoteViews views, String text) {
        views.setViewVisibility(R.id.widget_message, View.VISIBLE);
        views.setTextViewText(R.id.widget_message, text);
    }

    private static RemoteViews row(Context context, JSONObject departure) {
        RemoteViews row = new RemoteViews(context.getPackageName(), R.layout.widget_row);
        row.setTextViewText(R.id.widget_line, departure.optString("line"));
        row.setInt(R.id.widget_line, "setBackgroundColor", Color.parseColor(departure.optString("color", "#95276e")));
        row.setTextViewText(R.id.widget_direction, departure.optString("direction"));
        boolean cancelled = departure.optBoolean("cancelled");
        int delay = departure.optInt("delayMinutes");
        String time = clock(context, departure.optLong("time"));
        if (!departure.optBoolean("realtime")) {
            time = "~" + time;
        }
        row.setTextViewText(R.id.widget_time, time);
        if (cancelled) {
            row.setInt(R.id.widget_direction, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG | Paint.ANTI_ALIAS_FLAG);
            row.setInt(R.id.widget_time, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG | Paint.ANTI_ALIAS_FLAG);
        }
        if (cancelled || delay > 2) {
            row.setTextColor(R.id.widget_time, context.getColor(R.color.widget_late));
        }
        return row;
    }

    private static String clock(Context context, long time) {
        return DateFormat.getTimeFormat(context).format(new Date(time));
    }

    private static PendingIntent open(Context context) {
        Intent intent = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
        return PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_IMMUTABLE);
    }

    private static PendingIntent configure(Context context, int widget) {
        Intent intent = new Intent(context, ConfigureActivity.class)
                .setData(Uri.parse("bustable://widget/" + widget))
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widget)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
        return PendingIntent.getActivity(context, widget, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }
}
