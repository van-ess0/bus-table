.pragma library

// Template for a new driver. Create a copy with: tools/drivers.py new <id>
// The protocol is described in docs/drivers.md. ES5 only.
.import "../../core/util.js" as Util

var BASE = "https://api.example.org";

var info = {
    protocol: 1,
    id: "_template",
    name: "City (Operator)",
    city: "City",
    country: "XX",                  // ISO 3166
    modes: ["bus"],
    hosts: ["api.example.org"],     // every host the driver talks to
    website: "https://example.org",
    attribution: "Data: Operator",
    searchHint: "Stop name",
    configFields: []                // { key, label, secret, required }
};

function call(ctx, path, done) {
    return Util.getJson(ctx, { url: BASE + path }, function (err, status, json) {
        if (err)
            return done(err);
        if (status !== 200)
            return done(Util.error("server", "The service failed (HTTP " + status + ")"));
        done(null, json);
    });
}

// done(error, [Stop])
function searchStops(query, ctx, done) {
    return call(ctx, "/stops?q=" + encodeURIComponent(query), function (err, json) {
        if (err)
            return done(err);
        done(null, json.stops.map(function (s) {
            return { id: String(s.id), name: s.name, detail: "" };
        }));
    });
}

// done(error, [Departure])
function departures(stopId, ctx, done) {
    return call(ctx, "/stops/" + encodeURIComponent(stopId) + "/departures", function (err, json) {
        if (err)
            return done(err);
        done(null, json.departures.map(function (d) {
            var time = ctx.now + d.seconds * 1000;
            return {
                line: String(d.line), direction: d.destination, mode: "bus",
                time: time, plannedTime: time, realtime: true, delayMinutes: 0,
                platform: "", cancelled: false
            };
        }));
    });
}
