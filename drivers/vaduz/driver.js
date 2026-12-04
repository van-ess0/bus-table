.pragma library

// Vaduz (Liechtenstein) through the community-run Swiss public transport API
// (https://transport.opendata.ch), which serves the national timetable and
// real-time data of opentransportdata.swiss.
.import "../../core/util.js" as Util

var BASE = "https://transport.opendata.ch/v1";

// Only these parts of a station board are requested: the full reply lists every
// later stop of every journey.
var FIELDS = [
    "station/id", "stationboard/category", "stationboard/categoryCode", "stationboard/number",
    "stationboard/to", "stationboard/cancelled", "stationboard/stop/departureTimestamp",
    "stationboard/stop/delay", "stationboard/stop/platform", "stationboard/stop/prognosis/platform"
];

var info = {
    protocol: 1,
    id: "vaduz",
    name: "Vaduz",
    city: "Vaduz",
    country: "LI",
    modes: ["bus", "train", "suburban"],
    hosts: ["transport.opendata.ch"],
    website: "https://transport.opendata.ch",
    attribution: "Data: opentransportdata.swiss via transport.opendata.ch",
    attributionUrl: "https://opentransportdata.swiss",
    searchHint: "Stop name, e.g. Vaduz, Post",
    configFields: []
};

function call(ctx, path, done) {
    return Util.getJson(ctx, { url: BASE + path }, function (err, status, json) {
        if (status === 429)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (err)
            return done(err);
        if (status !== 200)
            return done(Util.error("server", "The Swiss transport service failed (HTTP " + status + ")"));
        done(null, json);
    });
}

function searchStops(query, ctx, done) {
    return call(ctx, "/locations?type=station&query=" + encodeURIComponent(query), function (err, json) {
        if (err)
            return done(err);
        done(null, parseStops(json));
    });
}

function departures(stopId, ctx, done) {
    var path = "/stationboard?limit=40&showCancelled=1&id=" + encodeURIComponent(stopId);
    FIELDS.forEach(function (field) {
        path += "&" + encodeURIComponent("fields[]") + "=" + encodeURIComponent(field);
    });
    return call(ctx, path, function (err, json) {
        if (err)
            return done(err);
        if (!json.station)
            return done(Util.error("notfound", "Stop not found"));
        done(null, parseDepartures(json));
    });
}

function parseStops(json) {
    return ((json && json.stations) || []).filter(function (s) {
        return s.id && s.name;
    }).map(function (s) {
        return { id: String(s.id), name: s.name, detail: s.icon || "" };
    });
}

// "categoryCode": 0-3 and 8 trains, 4 boat, 5 S-Bahn, 6 bus,
// 7 cableway or funicular, 9 tram or metro.
function modeOf(journey) {
    var code = journey.categoryCode;
    if (code === 4)
        return "ferry";
    if (code === 5)
        return "suburban";
    if (code === 9)
        return journey.category === "M" ? "subway" : "tram";
    if (code === 0 || code === 1 || code === 2 || code === 3 || code === 7 || code === 8)
        return "train";
    return "bus";
}

// Trains are known by category and line ("S5", "IC61"), others by their number
// alone. Journeys without a line number carry a long trip number instead.
function lineOf(journey, mode) {
    var category = String(journey.category || "");
    var number = String(journey.number || "");
    if (/^(00\d+|\d{4,})$/.test(number))
        number = "";
    if (!number)
        return category;
    if ((mode === "train" || mode === "suburban") && /^\d/.test(number))
        return category + number;
    return number;
}

function parseDepartures(json) {
    var result = [];
    ((json && json.stationboard) || []).forEach(function (journey) {
        var stop = journey.stop || {};
        var mode = modeOf(journey);
        var line = lineOf(journey, mode);
        if (typeof stop.departureTimestamp !== "number" || !line)
            return;
        var planned = stop.departureTimestamp * 1000;
        // Minutes; null without real-time data.
        var realtime = typeof stop.delay === "number";
        var delay = realtime ? stop.delay : 0;
        result.push({
            line: line,
            direction: journey.to || "",
            mode: mode,
            time: planned + delay * 60000,
            plannedTime: planned,
            realtime: realtime,
            delayMinutes: delay,
            platform: (stop.prognosis && stop.prognosis.platform) || stop.platform || "",
            cancelled: journey.cancelled === true
        });
    });
    return result;
}
