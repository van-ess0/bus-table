.pragma library

// Vienna (Wiener Linien) through the open government data real-time interface.
// https://www.wienerlinien.at/open-data
.import "../../core/util.js" as Util

var BASE = "https://www.wienerlinien.at/ogd_realtime";
var STOP_LIST = BASE + "/doku/ogd/wienerlinien-ogd-haltestellen.csv";

var info = {
    protocol: 1,
    id: "vienna",
    name: "Vienna (Wiener Linien)",
    city: "Vienna",
    country: "AT",
    modes: ["bus", "tram", "subway", "suburban"],
    hosts: ["www.wienerlinien.at"],
    website: "https://www.wienerlinien.at/open-data",
    attribution: "Datenquelle: Wiener Linien / Stadt Wien – data.wien.gv.at (CC BY 4.0)",
    attributionUrl: "https://data.wien.gv.at",
    searchHint: "Stop name, e.g. Stephansplatz",
    configFields: []
};

var MODES = {
    ptMetro: "subway", ptTram: "tram", ptTramWLB: "tram", ptTrainS: "suburban",
    ptBusCity: "bus", ptBusNight: "bus", ptRufBus: "bus"
};

function httpError(status) {
    if (status === 429)
        return Util.error("limit", "Too many requests, try again in a minute");
    return Util.error("server", "Wiener Linien failed (HTTP " + status + ")");
}

function searchStops(query, ctx, done) {
    if (ctx.cache.stops) {
        done(null, matchStops(ctx.cache.stops, query));
        return null;
    }
    return ctx.http({ url: STOP_LIST }, function (err, status, text) {
        if (err)
            return done(err);
        if (status !== 200)
            return done(httpError(status));
        var stops = parseStopList(text);
        if (!stops)
            return done(Util.error("server", "Wiener Linien sent an unexpected stop list"));
        ctx.cache.stops = stops;
        done(null, matchStops(stops, query));
    });
}

// The stop id is the DIVA number, which covers all platforms of a stop.
function departures(stopId, ctx, done) {
    var url = BASE + "/monitor?diva=" + encodeURIComponent(stopId);
    return Util.getJson(ctx, { url: url }, function (err, status, json) {
        if (err)
            return done(err);
        if (status !== 200)
            return done(httpError(status));
        var message = json.message || {};
        // Error numbers of the interface documentation, section 3.1.4.
        if (message.messageCode === 312)
            return done(Util.error("notfound", "Wiener Linien does not know this stop"));
        if (message.messageCode === 316)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (message.messageCode === 322)
            return done(null, []);
        if (!json.data || !json.data.monitors)
            return done(Util.error("server", "Wiener Linien failed (code " + message.messageCode + ")"));
        done(null, parseMonitors(json.data.monitors, ctx.now));
    });
}

// "DIVA;PlatformText;Municipality;MunicipalityID;Longitude;Latitude", unquoted.
function parseStopList(text) {
    var rows = String(text).replace(/^﻿/, "").split(/\r?\n/);
    var header = rows[0].split(";");
    var id = header.indexOf("DIVA");
    var name = header.indexOf("PlatformText");
    var town = header.indexOf("Municipality");
    if (id < 0 || name < 0 || town < 0)
        return null;
    var stops = [];
    for (var i = 1; i < rows.length; i++) {
        var cells = rows[i].split(";");
        if (cells[id] && cells[name])
            stops.push({ id: cells[id], name: cells[name], detail: cells[town] || "" });
    }
    return stops;
}

function fold(text) {
    return text.toLowerCase()
        .replace(/ä/g, "a").replace(/ö/g, "o").replace(/ü/g, "u")
        .replace(/ß/g, "ss").replace(/stra(ss|ß)e/g, "str").replace(/strasse/g, "str");
}

// Every word must occur; names that start with the query and Viennese stops come first.
function matchStops(stops, query) {
    var wanted = fold(query);
    var words = wanted.split(/\s+/);
    var found = [];
    stops.forEach(function (stop, index) {
        var name = fold(stop.name);
        if (!words.every(function (word) { return name.indexOf(word) !== -1; }))
            return;
        var rank = (name.indexOf(wanted) === 0 ? 0 : 2) + (stop.detail === "Wien" ? 0 : 1);
        found.push({ stop: stop, rank: rank, index: index });
    });
    found.sort(function (a, b) { return a.rank - b.rank || a.index - b.index; });
    return found.slice(0, 50).map(function (f) { return f.stop; });
}

// "2026-12-05T00:05:00.000+0100". Parsed by hand: engines differ on this offset form.
function parseTime(text) {
    var m = /^(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)(?:\.\d+)?(?:Z|([+-])(\d\d):?(\d\d))$/.exec(text || "");
    if (!m)
        return NaN;
    var offset = m[7] ? (m[7] === "-" ? -1 : 1) * (Number(m[8]) * 60 + Number(m[9])) : 0;
    return Date.UTC(+m[1], m[2] - 1, +m[3], +m[4], +m[5], +m[6]) - offset * 60000;
}

function trim(text) {
    return String(text || "").replace(/^\s+|\s+$/g, "");
}

function parseMonitors(monitors, now) {
    var result = [];
    monitors.forEach(function (monitor) {
        (monitor.lines || []).forEach(function (line) {
            ((line.departures && line.departures.departure) || []).forEach(function (d) {
                var times = d.departureTime || {};
                // Present only when it differs from the line, e.g. for a short run.
                var vehicle = d.vehicle || {};
                var planned = parseTime(times.timePlanned);
                var real = parseTime(times.timeReal);
                var realtime = !isNaN(real);
                var time = realtime ? real : planned;
                if (isNaN(time) && typeof times.countdown === "number")
                    time = now + times.countdown * 60000;
                var name = trim(vehicle.name || line.name);
                if (isNaN(time) || !name)
                    return;
                if (isNaN(planned))
                    planned = time;
                result.push({
                    line: name,
                    direction: trim(vehicle.towards || line.towards),
                    mode: MODES[vehicle.type || line.type] || "bus",
                    time: time,
                    plannedTime: planned,
                    realtime: realtime,
                    delayMinutes: Math.round((time - planned) / 60000),
                    platform: trim(vehicle.platform || line.platform),
                    cancelled: false
                });
            });
        });
    });
    return result;
}
