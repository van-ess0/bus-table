package io.github.van_ess0.bustable.widget;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.Paint;
import android.net.Uri;
import android.os.Bundle;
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
    private static final int ROW = 28;
    private static final int AROUND_ROWS = 84;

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
            message(views, context.getString(R.string.widget_choose), R.drawable.ic_widget_choose,
                    context.getColor(R.color.widget_accent));
            views.setTextViewText(R.id.widget_footer, "");
            views.setOnClickPendingIntent(R.id.widget_root, configure(context, widget));
            manager.updateAppWidget(widget, views);
            return false;
        }

        Bundle options = manager.getAppWidgetOptions(widget);
        int width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250);
        int height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 180);
        boolean narrow = width < 230;
        views.setTextViewText(R.id.widget_title, stop.optString("name"));
        views.setViewVisibility(R.id.widget_refresh, View.VISIBLE);
        views.setOnClickPendingIntent(R.id.widget_refresh, StopWidget.refresh(context, widget));
        views.setOnClickPendingIntent(R.id.widget_root, open(context));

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
            views.addView(R.id.widget_rows, row(context, departure, narrow));
            shown++;
        }

        String error = result == null ? "" : result.optString("error");
        int secondary = context.getColor(R.color.widget_secondary);
        // Too little height for an icon above the text.
        boolean icons = height >= 130;
        if (shown > 0) {
            // Stale rows are better than a blank card.
            views.setViewVisibility(R.id.widget_state, View.GONE);
        } else if (loading || result == null) {
            message(views, context.getString(R.string.widget_loading), 0, secondary);
        } else if (!error.isEmpty()) {
            message(views, error, icons ? R.drawable.ic_widget_error : 0, secondary);
        } else {
            message(views, context.getString(R.string.widget_none), icons ? R.drawable.ic_widget_empty : 0, secondary);
        }

        long updated = Stops.updated(context, widget);
        StringBuilder footer = new StringBuilder(result == null ? "" : result.optString("attribution"));
        if (updated > 0 && !narrow) {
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

    /** Shows the centred state block; icon 0 hides the icon. */
    private static void message(RemoteViews views, String text, int icon, int color) {
        views.setViewVisibility(R.id.widget_state, View.VISIBLE);
        views.setTextViewText(R.id.widget_message, text);
        views.setTextColor(R.id.widget_message, color);
        views.setViewVisibility(R.id.widget_state_icon, icon == 0 ? View.GONE : View.VISIBLE);
        if (icon != 0) {
            views.setImageViewResource(R.id.widget_state_icon, icon);
        }
    }

    private static RemoteViews row(Context context, JSONObject departure, boolean narrow) {
        RemoteViews row = new RemoteViews(context.getPackageName(), R.layout.widget_row);
        row.setTextViewText(R.id.widget_line, departure.optString("line"));
        row.setInt(R.id.widget_line_bg, "setColorFilter", Color.parseColor(departure.optString("color", "#95276e")));
        row.setTextViewText(R.id.widget_direction, departure.optString("direction"));
        boolean cancelled = departure.optBoolean("cancelled");
        int delay = departure.optInt("delayMinutes");
        String time = clock(context, departure.optLong("time"));
        if (!departure.optBoolean("realtime")) {
            // Typeface cannot be set remotely, so scheduled times differ by colour and the tilde.
            time = "~" + time;
            row.setTextColor(R.id.widget_time, context.getColor(R.color.widget_secondary));
        }
        row.setTextViewText(R.id.widget_time, time);
        if (cancelled) {
            row.setInt(R.id.widget_direction, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG | Paint.ANTI_ALIAS_FLAG);
            row.setInt(R.id.widget_time, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG | Paint.ANTI_ALIAS_FLAG);
        }
        if (cancelled || delay > 2) {
            row.setTextColor(R.id.widget_time, context.getColor(R.color.widget_late));
        }
        if (delay > 2 && !cancelled && !narrow) {
            row.setViewVisibility(R.id.widget_delay, View.VISIBLE);
            row.setTextViewText(R.id.widget_delay, "+" + delay);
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
