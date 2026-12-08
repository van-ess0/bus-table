package io.github.van_ess0.bustable.widget;

import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;
import android.os.Build;
import android.util.Log;
import android.util.SparseArray;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import io.github.van_ess0.bustable.Vault;

/** Fetches the departures of one widget, whose id is the id of the job. */
public class RefreshJob extends JobService {
    private final SparseArray<Engine> running = new SparseArray<>();

    /** "now" asks for the job to run at once, as after a tap. */
    static void start(Context context, int widget, boolean now) {
        JobInfo.Builder job = new JobInfo.Builder(widget, new ComponentName(context, RefreshJob.class))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY);
        if (now && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            job.setExpedited(true);
        }
        JobScheduler scheduler = context.getSystemService(JobScheduler.class);
        // Expedited jobs have a quota; without it the job runs as usual.
        if (scheduler.schedule(job.build()) != JobScheduler.RESULT_SUCCESS && now) {
            start(context, widget, false);
        }
    }

    static void cancel(Context context, int widget) {
        context.getSystemService(JobScheduler.class).cancel(widget);
    }

    @Override
    public boolean onStartJob(JobParameters parameters) {
        int widget = parameters.getJobId();
        JSONObject stop = Stops.chosen(this, widget);
        if (stop == null) {
            Board.draw(this, widget, false);
            return false;
        }
        try {
            String account = Vault.read(this, stop.getString("provider"));
            JSONObject request = new JSONObject()
                    .put("stop", stop)
                    .put("settings", account.isEmpty() ? new JSONObject() : new JSONObject(account))
                    .put("now", System.currentTimeMillis());
            JSONArray lines = Stops.lines(this, widget);
            if (lines != null) {
                request.put("lines", lines);
            }
            Engine engine = new Engine(this, request, result -> {
                running.remove(widget);
                Stops.keep(this, widget, result);
                Board.draw(this, widget, false);
                jobFinished(parameters, false);
            });
            running.put(widget, engine);
            engine.start();
            return true;
        } catch (JSONException | RuntimeException e) {
            // RuntimeException: a device without a usable WebView.
            Log.w(Stops.TAG, "Cannot refresh a widget: " + e.getClass().getSimpleName());
            return false;
        }
    }

    @Override
    public boolean onStopJob(JobParameters parameters) {
        Engine engine = running.get(parameters.getJobId());
        if (engine != null) {
            engine.close();
            running.remove(parameters.getJobId());
        }
        return true;
    }
}
