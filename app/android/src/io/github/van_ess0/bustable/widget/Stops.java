package io.github.van_ess0.bustable.widget;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import io.github.van_ess0.bustable.Vault;

/** What the widgets know: the saved stops, which one and which lines each shows, and its last departures. */
final class Stops {
    static final String TAG = "bustable";
    private static final String PREFERENCES = "widgets";

    private Stops() {
    }

    /** The stops saved in the app, as core/store.js shares them. */
    static JSONArray saved(Context context) {
        try {
            String text = Vault.read(context, Vault.WIDGET_STOPS);
            return text.isEmpty() ? new JSONArray() : new JSONArray(text);
        } catch (JSONException e) {
            Log.w(TAG, "Cannot read the list of stops");
            return new JSONArray();
        }
    }

    /** The stop a widget was set up for, or null if none, or it was removed in the app. */
    static JSONObject chosen(Context context, int widget) {
        String provider = preferences(context).getString("provider." + widget, null);
        String id = preferences(context).getString("stop." + widget, null);
        JSONArray stops = saved(context);
        for (int i = 0; i < stops.length(); i++) {
            JSONObject stop = stops.optJSONObject(i);
            if (stop != null && stop.optString("provider").equals(provider) && stop.optString("id").equals(id)) {
                return stop;
            }
        }
        return null;
    }

    /** The lines chosen for a widget, empty for every line; null to follow the app's filter. */
    static JSONArray lines(Context context, int widget) {
        String text = preferences(context).getString("lines." + widget, null);
        try {
            return text == null ? null : new JSONArray(text);
        } catch (JSONException e) {
            return null;
        }
    }

    /** "lines" as {@link #lines} returns them. */
    static void choose(Context context, int widget, JSONObject stop, JSONArray lines) {
        SharedPreferences.Editor editor = preferences(context).edit();
        if (lines == null) {
            editor.remove("lines." + widget);
        } else {
            editor.putString("lines." + widget, lines.toString());
        }
        editor
                .putString("provider." + widget, stop.optString("provider"))
                .putString("stop." + widget, stop.optString("id"))
                .remove("result." + widget)
                .remove("updated." + widget)
                .remove("tried." + widget)
                .apply();
    }

    /** The last result of core/widget.js, or null. */
    static JSONObject result(Context context, int widget) {
        String text = preferences(context).getString("result." + widget, null);
        try {
            return text == null ? null : new JSONObject(text);
        } catch (JSONException e) {
            return null;
        }
    }

    /** When departures last arrived, ms since the epoch, or 0. */
    static long updated(Context context, int widget) {
        return preferences(context).getLong("updated." + widget, 0);
    }

    /** When departures were last asked for and answered, or failed to. */
    static long tried(Context context, int widget) {
        return preferences(context).getLong("tried." + widget, 0);
    }

    /** Keeps a result. A failed one keeps the departures that arrived before. */
    static void keep(Context context, int widget, JSONObject result) {
        SharedPreferences.Editor editor = preferences(context).edit();
        editor.putLong("tried." + widget, System.currentTimeMillis());
        try {
            if (result.optString("error").isEmpty()) {
                editor.putLong("updated." + widget, System.currentTimeMillis());
            } else {
                JSONObject before = result(context, widget);
                if (before != null) {
                    result.put("departures", before.optJSONArray("departures"));
                }
            }
        } catch (JSONException e) {
            Log.w(TAG, "Cannot keep earlier departures");
        }
        editor.putString("result." + widget, result.toString()).apply();
    }

    static void forget(Context context, int widget) {
        preferences(context).edit()
                .remove("provider." + widget)
                .remove("stop." + widget)
                .remove("lines." + widget)
                .remove("result." + widget)
                .remove("updated." + widget)
                .remove("tried." + widget)
                .apply();
    }

    private static SharedPreferences preferences(Context context) {
        return context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
    }
}
