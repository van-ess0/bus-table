package io.github.van_ess0.bustable.widget;

import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import io.github.van_ess0.bustable.R;
import io.github.van_ess0.bustable.Vault;

/** Asks which saved stop a widget shows, and then which of its lines. */
public class ConfigureActivity extends Activity {
    private int widget = AppWidgetManager.INVALID_APPWIDGET_ID;
    /** The stop whose lines are being chosen, or null while choosing a stop. */
    private JSONObject picked;
    /** Fetches the departures that say which lines there are. */
    private Engine engine;
    /** Whether the departures arrived, so that the list has more than the lines known before. */
    private boolean loaded;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        // Leaving without a choice means no widget.
        setResult(RESULT_CANCELED);
        widget = getIntent().getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID);
        if (widget == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish();
            return;
        }
        setContentView(R.layout.widget_configure);
        findViewById(R.id.configure_open).setOnClickListener(view -> {
            startActivity(getPackageManager().getLaunchIntentForPackage(getPackageName()));
            finish();
        });
        findViewById(R.id.configure_back).setOnClickListener(view -> showStops());
        findViewById(R.id.configure_done).setOnClickListener(view -> done());
        findViewById(R.id.configure_all).setOnClickListener(view -> tickAll(true));
        findViewById(R.id.configure_none).setOnClickListener(view -> tickAll(false));
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (widget != AppWidgetManager.INVALID_APPWIDGET_ID && picked == null) {
            showStops();
        }
    }

    @Override
    protected void onDestroy() {
        stopLoading();
        super.onDestroy();
    }

    private void showStops() {
        stopLoading();
        picked = null;
        this.<TextView>findViewById(R.id.configure_title).setText(R.string.widget_which);
        findViewById(R.id.configure_lines_page).setVisibility(View.GONE);
        JSONArray stops = Stops.saved(this);
        List<String> names = new ArrayList<>();
        for (int i = 0; i < stops.length(); i++) {
            JSONObject stop = stops.optJSONObject(i);
            JSONArray lines = stop.optJSONArray("lines");
            StringBuilder name = new StringBuilder(stop.optString("name")).append('\n').append(stop.optString("city"));
            for (int j = 0; lines != null && j < lines.length(); j++) {
                name.append(j == 0 ? " · " : ", ").append(lines.optString(j));
            }
            names.add(name.toString());
        }
        findViewById(R.id.configure_empty).setVisibility(names.isEmpty() ? View.VISIBLE : View.GONE);
        ListView list = findViewById(R.id.configure_list);
        list.setVisibility(View.VISIBLE);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, names));
        list.setOnItemClickListener((parent, view, position, id) -> showLines(stops.optJSONObject(position)));
    }

    /**
     * Ticked at first are the lines the widget shows now. Those known already
     * are listed at once; the rest follow from the departures, if they load.
     */
    private void showLines(JSONObject stop) {
        JSONObject before = Stops.chosen(this, widget);
        boolean same = before != null && before.optString("provider").equals(stop.optString("provider"))
                && before.optString("id").equals(stop.optString("id"));
        JSONArray own = same ? Stops.lines(this, widget) : null;
        Set<String> ticked = strings(own != null ? own : stop.optJSONArray("lines"));

        picked = stop;
        loaded = false;
        this.<TextView>findViewById(R.id.configure_title).setText(R.string.widget_which_lines);
        findViewById(R.id.configure_list).setVisibility(View.GONE);
        findViewById(R.id.configure_lines_page).setVisibility(View.VISIBLE);
        Set<String> known = strings(stop.optJSONArray("lines"));
        known.addAll(ticked);
        listLines(known, ticked);

        TextView status = findViewById(R.id.configure_status);
        status.setText(R.string.widget_loading);
        status.setVisibility(View.VISIBLE);
        try {
            String account = Vault.read(this, stop.getString("provider"));
            JSONObject request = new JSONObject()
                    .put("stop", stop)
                    .put("settings", account.isEmpty() ? new JSONObject() : new JSONObject(account))
                    .put("now", System.currentTimeMillis());
            engine = new Engine(this, request, result -> {
                engine = null;
                Set<String> all = strings(result.optJSONArray("lines"));
                all.addAll(known);
                listLines(all, ticked());
                String error = result.optString("error");
                loaded = error.isEmpty();
                status.setText(error);
                status.setVisibility(error.isEmpty() ? View.GONE : View.VISIBLE);
            });
            engine.start();
        } catch (JSONException | RuntimeException e) {
            // RuntimeException: a device without a usable WebView.
            Log.w(Stops.TAG, "Cannot load the lines: " + e.getClass().getSimpleName());
            status.setText(R.string.widget_failed);
        }
    }

    private void listLines(Set<String> lines, Set<String> ticked) {
        List<String> names = new ArrayList<>(lines);
        ListView list = findViewById(R.id.configure_lines);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_multiple_choice, names));
        for (int i = 0; i < names.size(); i++) {
            list.setItemChecked(i, ticked.contains(names.get(i)));
        }
    }

    private void tickAll(boolean tick) {
        ListView list = findViewById(R.id.configure_lines);
        for (int i = 0; i < list.getCount(); i++) {
            list.setItemChecked(i, tick);
        }
    }

    private Set<String> ticked() {
        ListView list = findViewById(R.id.configure_lines);
        Set<String> ticked = new LinkedHashSet<>();
        for (int i = 0; i < list.getCount(); i++) {
            if (list.isItemChecked(i)) {
                ticked.add((String) list.getItemAtPosition(i));
            }
        }
        return ticked;
    }

    private void done() {
        Set<String> ticked = ticked();
        // All of them means every line, also those not departing just now.
        if (loaded && ticked.size() == this.<ListView>findViewById(R.id.configure_lines).getCount()) {
            ticked.clear();
        }
        // Left as the app's filter has it, the widget goes on following the app.
        boolean follow = ticked.equals(strings(picked.optJSONArray("lines")));
        Stops.choose(this, widget, picked, follow ? null : new JSONArray(ticked));
        Board.draw(this, widget, true);
        RefreshJob.start(this, widget, true);
        setResult(RESULT_OK, new Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widget));
        finish();
    }

    private void stopLoading() {
        if (engine != null) {
            engine.close();
            engine = null;
        }
    }

    private static Set<String> strings(JSONArray array) {
        Set<String> strings = new LinkedHashSet<>();
        for (int i = 0; array != null && i < array.length(); i++) {
            strings.add(array.optString(i));
        }
        return strings;
    }
}
