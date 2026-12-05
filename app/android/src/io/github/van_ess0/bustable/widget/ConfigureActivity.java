package io.github.van_ess0.bustable.widget;

import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.ListView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

import io.github.van_ess0.bustable.R;

/** Asks which saved stop a widget shows. */
public class ConfigureActivity extends Activity {
    private int widget = AppWidgetManager.INVALID_APPWIDGET_ID;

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
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (widget == AppWidgetManager.INVALID_APPWIDGET_ID) {
            return;
        }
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
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, names));
        list.setOnItemClickListener((parent, view, position, id) -> {
            Stops.choose(this, widget, stops.optJSONObject(position));
            Board.draw(this, widget, true);
            RefreshJob.start(this, widget, true);
            setResult(RESULT_OK, new Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widget));
            finish();
        });
    }
}
