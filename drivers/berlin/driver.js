.pragma library

// Berlin and Brandenburg (BVG/VBB) through the community-run v6.bvg.transport.rest API.
.import "../../core/util.js" as Util

var BASE = "https://v6.bvg.transport.rest";

var info = {
    protocol: 1,
    id: "berlin",
    name: "Berlin",
    city: "Berlin",
    country: "DE",
    modes: ["bus", "tram", "subway", "suburban", "train", "ferry"],
    hosts: ["v6.bvg.transport.rest"],
    website: "https://v6.bvg.transport.rest",
    attribution: "Data: BVG via transport.rest",
    searchHint: "Stop name, e.g. Alexanderplatz",
    configFields: []
};

var MODES = {
    suburban: "suburban", subway: "subway", tram: "tram", bus: "bus",
    ferry: "ferry", express: "train", regional: "train"
};

function call(ctx, path, done) {
    return Util.getJson(ctx, { url: BASE + path }, function (err, status, json) {
        if (err)
            return done(err);
        if (status === 429)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (status === 404)
            return done(Util.error("notfound", "Stop not found"));
        if (status !== 200)
            return done(Util.error("server", "The Berlin service failed (HTTP " + status + ")"));
        done(null, json);
    });
}

function searchStops(query, ctx, done) {
    var path = "/locations?results=20&addresses=false&poi=false&query=" + encodeURIComponent(query);
    return call(ctx, path, function (err, json) {
        if (err)
            return done(err);
        done(null, parseStops(json));
    });
}

function departures(stopId, ctx, done) {
    var path = "/stops/" + encodeURIComponent(stopId) + "/departures?duration=60&results=40&remarks=false";
    return call(ctx, path, function (err, json) {
        if (err)
            return done(err);
        done(null, parseDepartures(json));
    });
}

function parseStops(json) {
    return (json || []).filter(function (s) {
        return s.type === "stop" || s.type === "station";
    }).map(function (s) {
        var modes = [];
        for (var product in (s.products || {})) {
            var mode = MODES[product];
            if (s.products[product] && mode && modes.indexOf(mode) === -1)
                modes.push(mode);
        }
        return { id: String(s.id), name: s.name, detail: modes.join(", ") };
    });
}

function parseDepartures(json) {
    var list = (json && json.departures) || [];
    var result = [];
    list.forEach(function (d) {
        // Cancelled trips have no "when", only "plannedWhen".
        var planned = Date.parse(d.plannedWhen || d.when);
        var expected = d.when ? Date.parse(d.when) : planned;
        if (isNaN(expected) || !d.line)
            return;
        var realtime = typeof d.delay === "number";
        result.push({
            line: d.line.name,
            direction: d.direction || "",
            mode: MODES[d.line.product] || "bus",
            time: expected,
            plannedTime: isNaN(planned) ? expected : planned,
            realtime: realtime,
            delayMinutes: realtime ? Math.round(d.delay / 60) : 0,
            platform: d.platform || d.plannedPlatform || "",
            cancelled: d.cancelled === true
        });
    });
    return result;
}
