.pragma library

// The departures behind a home screen widget. Android and iOS widgets run
// without Qt, in their own JavaScript engine, from a bundle that
// tools/bundle.py makes of this file and everything it imports. ES5 only.
.import "transit.js" as Transit
.import "registry.js" as Registry

// Replies still expected, by request number.
var waiting = {};
var requests = 0;

// host.send(number, request as JSON): make the request, then call reply().
// request: { url, method, headers, body }, body a string or absent.
function transport(host) {
    return function (options, done) {
        var number = ++requests;
        waiting[number] = done;
        host.send(number, JSON.stringify({
            url: options.url,
            method: options.method || "GET",
            headers: options.headers || {},
            body: options.body === undefined ? undefined : JSON.stringify(options.body)
        }));
        return { abort: function () { delete waiting[number]; } };
    };
}

// status 0: the server could not be reached.
function reply(number, status, text) {
    var done = waiting[number];
    if (!done)
        return;
    delete waiting[number];
    if (status === 0)
        done({ kind: "network", message: "No connection to the server" }, 0, "");
    else
        done(null, status, text);
}

// Loads the departures of a saved stop and calls host.finished(result as JSON):
// { departures, lines, error, attribution }. "job" is { stop, settings, now } and
// optionally "lines", the widget's own choice of lines ([] for every line) in
// place of the stop's filter. The result's "lines" are all that were found.
function load(job, host) {
    var stop = job.stop;
    var driver = Registry.get(stop.provider);
    var attribution = driver ? driver.info.attribution : "";
    var options = { http: transport(host), now: job.now };
    Transit.departures(stop.provider, stop.id, job.settings || {}, function (error, list) {
        var shown = Transit.filterByLines(list || [], job.lines || stop.lines).slice(0, 30);
        host.finished(JSON.stringify({
            error: error ? error.message : "",
            attribution: attribution,
            lines: Transit.lineNames(list || []),
            departures: shown.map(function (d) {
                return {
                    line: d.line, direction: d.direction, color: Transit.modeColor(d.mode),
                    time: d.time, delayMinutes: d.delayMinutes, realtime: d.realtime,
                    cancelled: d.cancelled
                };
            })
        }));
    }, options);
}
