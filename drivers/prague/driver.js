.pragma library

// Prague Integrated Transport (PID): departures from the Golemio API
// (https://api.golemio.cz/pid/docs/openapi/), stop names from PID open data
// (https://pid.cz/o-systemu/opendata/).
.import "../../core/util.js" as Util

var API = "https://api.golemio.cz/v2/pid/departureboards";
// About 9 MB of GeoJSON, 0.6 MB as transferred. It lists every platform.
var STOP_LIST = "https://data.pid.cz/geodata/Zastavky_WGS84.json";

var info = {
    protocol: 1,
    id: "prague",
    name: "Prague (PID)",
    city: "Prague",
    country: "CZ",
    modes: ["bus", "tram", "subway", "suburban", "train", "ferry"],
    hosts: ["api.golemio.cz", "data.pid.cz"],
    website: "https://api.golemio.cz/api-keys",
    attribution: "Data: PID (ROPID) and Golemio, CC BY 4.0",
    attributionUrl: "https://pid.cz/o-systemu/opendata/",
    searchHint: "Stop name, e.g. Anděl",
    help: "You need a free Golemio account and an API key.\n" +
        "1. Open the page below and follow \"zde\" (here) to create an account. EN switches to English.\n" +
        "2. Read the terms linked there, then create the account and confirm your e-mail address if asked.\n" +
        "3. Sign in, create an API key and paste it here.",
    configFields: [
        { key: "apiKey", label: "Golemio API key", secret: true, required: true }
    ]
};

// GTFS route types: 7 is the funicular, 11 the trolleybus.
var MODES = { 0: "tram", 1: "subway", 2: "train", 3: "bus", 4: "ferry", 7: "train", 11: "bus" };

function httpError(status) {
    if (status === 401 || status === 403)
        return Util.error("auth", "Golemio rejected the API key");
    if (status === 404)
        return Util.error("notfound", "Stop not found");
    if (status === 429)
        return Util.error("limit", "Too many requests, try again in a minute");
    return Util.error("server", "The Prague service failed (HTTP " + status + ")");
}

function board(ctx, query, done) {
    var options = { url: API + "?" + query, headers: { "X-Access-Token": ctx.settings.apiKey } };
    return Util.getJson(ctx, options, function (err, status, json) {
        if (status && status !== 200)
            return done(httpError(status));
        if (err)
            return done(err);
        done(null, json);
    });
}

// A stop is a whole "node" of the PID stop numbering: all platforms of a place.
function boardQuery(node, limit) {
    return encodeURIComponent("aswIds[]") + "=" + encodeURIComponent(node) +
           "&minutesAfter=180&limit=" + limit;
}

function checkSettings(ctx, done) {
    return board(ctx, boardQuery("1040", 1), function (err) { done(err || null); });
}

// The stop list is public: no key is sent to it.
function searchStops(query, ctx, done) {
    if (ctx.cache.stops) {
        done(null, matchStops(ctx.cache.stops, query));
        return null;
    }
    return Util.getJson(ctx, { url: STOP_LIST }, function (err, status, json) {
        if (status && status !== 200)
            return done(Util.error("server", "The PID stop list failed (HTTP " + status + ")"));
        if (err)
            return done(err);
        if (!json.features)
            return done(Util.error("server", "PID sent an unexpected stop list"));
        ctx.cache.stops = parseStopList(json);
        done(null, matchStops(ctx.cache.stops, query));
    });
}

function departures(stopId, ctx, done) {
    return board(ctx, boardQuery(stopId, 40), function (err, json) {
        if (err)
            return done(err);
        done(null, parseDepartures(json));
    });
}

function fold(text) {
    var from = "áčďéěíňóřšťúůýžäöü";
    var to = "acdeeinorstuuyzaou";
    return text.toLowerCase().replace(/[^a-z0-9 ]/g, function (c) {
        var i = from.indexOf(c);
        return i < 0 ? " " : to.charAt(i);
    }).replace(/ +/g, " ").replace(/^ | $/g, "");
}

// One entry per node, with the lines of all its platforms.
function parseStopList(json) {
    var nodes = {};
    var order = [];
    json.features.forEach(function (feature) {
        var p = feature.properties || {};
        var id = String(p.asw_node_id || "");
        if (!id || !p.stop_name)
            return;
        var node = nodes["n" + id];
        if (!node) {
            node = nodes["n" + id] = { id: id, name: p.stop_name, key: fold(p.stop_name), lines: [] };
            order.push(node);
        }
        String(p.routes_names || "").split(",").forEach(function (line) {
            if (line && line !== "-" && node.lines.indexOf(line) === -1)
                node.lines.push(line);
        });
    });
    return order;
}

// Metro and other lettered lines first, then by number.
function compareLines(a, b) {
    var na = parseInt(a, 10) || 0, nb = parseInt(b, 10) || 0;
    return na - nb || (a < b ? -1 : (a > b ? 1 : 0));
}

// Every word must occur; exact names come first, then names starting with the query.
function matchStops(stops, query) {
    var wanted = fold(query);
    if (!wanted)
        return [];
    var words = wanted.split(" ");
    var found = [];
    stops.forEach(function (stop) {
        if (!words.every(function (word) { return stop.key.indexOf(word) !== -1; }))
            return;
        var rank = stop.key === wanted ? 0 : (stop.key.indexOf(wanted) === 0 ? 1 : 2);
        found.push({ stop: stop, rank: rank });
    });
    found.sort(function (a, b) {
        return a.rank - b.rank || b.stop.lines.length - a.stop.lines.length ||
               (a.stop.key < b.stop.key ? -1 : (a.stop.key > b.stop.key ? 1 : 0));
    });
    return found.slice(0, 50).map(function (f) {
        var lines = f.stop.lines.slice().sort(compareLines);
        var shown = lines.slice(0, 8).join(", ") + (lines.length > 8 ? ", …" : "");
        return { id: f.stop.id, name: f.stop.name, detail: shown ? "Lines " + shown : "" };
    });
}

function parseDepartures(json) {
    var result = [];
    ((json && json.departures) || []).forEach(function (d) {
        var times = d.departure_timestamp || {};
        var route = d.route || {};
        var trip = d.trip || {};
        var planned = Date.parse(times.scheduled);
        var expected = Date.parse(times.predicted);
        var realtime = !!(d.delay && d.delay.is_available) && !isNaN(expected);
        if (!realtime)
            expected = planned;
        if (isNaN(expected) || !route.short_name)
            return;
        if (isNaN(planned))
            planned = expected;
        var mode = MODES[route.type] || "bus";
        if (route.type === 2 && /^S\d/.test(route.short_name))
            mode = "suburban";
        result.push({
            line: String(route.short_name),
            direction: trip.headsign || "",
            mode: mode,
            time: expected,
            plannedTime: planned,
            realtime: realtime,
            delayMinutes: Math.round((expected - planned) / 60000),
            platform: (d.stop && d.stop.platform_code) || "",
            cancelled: trip.is_canceled === true
        });
    });
    return result;
}
