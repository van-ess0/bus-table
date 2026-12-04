.pragma library

// Stockholm (SL) through the SL Transport API, published on Trafiklab.se:
// https://www.trafiklab.se/api/our-apis/sl/transport/
.import "../../core/util.js" as Util

var BASE = "https://transport.integration.sl.se/v1";

// The list of sites (over a megabyte) is fetched at most once a day.
var SITES_TTL = 24 * 3600000;

var info = {
    protocol: 1,
    id: "stockholm",
    name: "Stockholm (SL)",
    city: "Stockholm",
    country: "SE",
    modes: ["bus", "tram", "subway", "suburban", "ferry"],
    hosts: ["transport.integration.sl.se"],
    website: "https://www.trafiklab.se/api/our-apis/sl/transport/",
    attribution: "Based on information retrieved from Trafiklab.se",
    attributionUrl: "https://www.trafiklab.se",
    searchHint: "Stop name, e.g. Slussen",
    configFields: []
};

var MODES = {
    BUS: "bus", TRAM: "tram", METRO: "subway", TRAIN: "suburban",
    SHIP: "ferry", FERRY: "ferry", TAXI: "bus"
};

// Departure states of trips that have already left.
var GONE = ["DEPARTED", "PASSED", "ASSUMEDDEPARTED"];

function call(ctx, path, done) {
    return Util.getJson(ctx, { url: BASE + path }, function (err, status, json) {
        if (status === 429)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (status === 404)
            return done(Util.error("notfound", "SL does not know this stop"));
        if (err)
            return done(err);
        if (status !== 200)
            return done(Util.error("server", "The SL service failed (HTTP " + status + ")"));
        done(null, json);
    });
}

function searchStops(query, ctx, done) {
    var cached = ctx.cache.sites;
    if (cached && cached.expires > ctx.now) {
        done(null, matchSites(cached.list, query));
        return null;
    }
    return call(ctx, "/sites?expand=false", function (err, json) {
        if (err)
            return done(err);
        if (!json.length)
            return done(Util.error("server", "SL sent no list of stops"));
        ctx.cache.sites = { list: json, expires: ctx.now + SITES_TTL };
        done(null, matchSites(json, query));
    });
}

function departures(stopId, ctx, done) {
    var path = "/sites/" + encodeURIComponent(stopId) + "/departures?forecast=120";
    return call(ctx, path, function (err, json) {
        if (err)
            return done(err);
        if (!json.departures)
            return done(Util.error("server", "SL could not list the departures"));
        done(null, parseDepartures(json.departures, ctx.now));
    });
}

function fold(text) {
    var from = "åäöéü", to = "aaoeu";
    return String(text).toLowerCase().replace(/[åäöéü]/g, function (c) {
        return to.charAt(from.indexOf(c));
    });
}

// Every word of the query must occur in the name, an alias or the note.
// Names that start with the query come first, shorter ones before longer ones.
function matchSites(sites, query) {
    var wanted = fold(query);
    var words = wanted.split(/\s+/);
    var found = [];
    sites.forEach(function (s) {
        var name = fold(s.name);
        var text = fold([s.name].concat(s.alias || [], s.note || []).join(" "));
        var matches = words.every(function (word) { return text.indexOf(word) !== -1; });
        if (matches)
            found.push({ site: s, rank: name === wanted ? 0 : (name.indexOf(wanted) === 0 ? 1 : 2) });
    });
    found.sort(function (a, b) {
        return a.rank - b.rank || a.site.name.length - b.site.name.length || a.site.id - b.site.id;
    });
    return found.slice(0, 40).map(function (f) {
        return { id: String(f.site.id), name: f.site.name, detail: f.site.note || "" };
    });
}

// 01:00 UTC on the last Sunday of a month (0 = January) with 31 days.
function lastSunday(year, month) {
    var end = new Date(Date.UTC(year, month, 31));
    return Date.UTC(year, month, 31 - end.getUTCDay(), 1);
}

// SL gives Swedish local time without an offset: CET, or CEST between the last
// Sundays of March and October. In the hour that occurs twice in October, the
// first occurrence is taken unless it is long past at "now".
function localTime(text, now) {
    var m = /^(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d)(?::(\d\d))?/.exec(text || "");
    if (!m)
        return NaN;
    var year = Number(m[1]);
    var wall = Date.UTC(year, Number(m[2]) - 1, Number(m[3]), Number(m[4]), Number(m[5]), Number(m[6] || 0));
    var from = lastSunday(year, 2), to = lastSunday(year, 9);
    var summer = wall - 2 * 3600000;
    var winter = wall - 3600000;
    var isSummer = summer >= from && summer < to;
    var isWinter = winter < from || winter >= to;
    if (isSummer && isWinter)
        return summer >= now - 30 * 60000 ? summer : winter;
    return isSummer ? summer : winter;
}

function parseDepartures(list, now) {
    var result = [];
    list.forEach(function (d) {
        var journey = d.journey || {};
        var line = d.line || {};
        var planned = localTime(d.scheduled, now);
        var expected = d.expected ? localTime(d.expected, now) : planned;
        if (isNaN(expected) || GONE.indexOf(d.state) !== -1)
            return;
        if (isNaN(planned))
            planned = expected;
        var cancelled = d.state === "CANCELLED" || d.state === "NOTCALLED" ||
            journey.state === "CANCELLED" || journey.state === "NOTRUN";
        // Trips without a vehicle report only repeat the timetable.
        var realtime = journey.prediction_state === "NORMAL" || expected !== planned;
        result.push({
            line: String(line.designation || line.id || ""),
            direction: d.destination || d.direction || "",
            mode: MODES[line.transport_mode] || "bus",
            time: expected,
            plannedTime: planned,
            realtime: realtime,
            delayMinutes: Math.round((expected - planned) / 60000),
            platform: (d.stop_point && d.stop_point.designation) || "",
            cancelled: cancelled
        });
    });
    return result;
}
