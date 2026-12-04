.pragma library

// Cities served by Transitous (https://transitous.org), a community-run service
// that offers many published timetables as one API (MOTIS 2). ES5 only.
//
// Its usage policy (https://transitous.org/api/) asks for a User-Agent with a
// contact, which a script cannot set: shared/netguard.h adds it.
.import "util.js" as Util

var HOST = "api.transitous.org";
var BASE = "https://" + HOST + "/api";

var MODES = {
    BUS: "bus", COACH: "bus", ODM: "bus", FLEX: "bus",
    TRAM: "tram",
    SUBWAY: "subway",
    SUBURBAN: "suburban", METRO: "suburban",
    RAIL: "train", HIGHSPEED_RAIL: "train", LONG_DISTANCE: "train", NIGHT_RAIL: "train",
    REGIONAL_RAIL: "train", REGIONAL_FAST_RAIL: "train",
    // The protocol has no mode for funiculars and cable cars.
    FUNICULAR: "train", AERIAL_LIFT: "train", AREAL_LIFT: "train", CABLE_CAR: "train",
    FERRY: "ferry"
};

function call(ctx, path, done) {
    return Util.getJson(ctx, { url: BASE + path }, function (err, status, json) {
        if (status === 429)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (status === 404)
            return done(Util.error("notfound", "Stop not found. Add it again, its id may have changed"));
        if (err)
            return done(err);
        if (status !== 200)
            return done(Util.error("server", "Transitous failed (HTTP " + status + ")"));
        done(null, json);
    });
}

// box: [south, west, north, east]
function inside(box, place) {
    return place.lat >= box[0] && place.lat <= box[2] && place.lon >= box[1] && place.lon <= box[3];
}

function area(match) {
    var areas = match.areas || [];
    for (var i = 0; i < areas.length; i++) {
        if (areas[i]["default"])
            return areas[i].name;
    }
    return "";
}

function parseStops(box, json) {
    var result = [];
    (json || []).forEach(function (m) {
        if (!m || m.type !== "STOP" || !m.id || !inside(box, m))
            return;
        var modes = [];
        (m.modes || []).forEach(function (name) {
            var mode = MODES[name];
            if (mode && modes.indexOf(mode) === -1)
                modes.push(mode);
        });
        var detail = [area(m), modes.join(", ")].filter(function (part) { return part !== ""; });
        result.push({ id: String(m.id), name: m.name, detail: detail.join(" · ") });
    });
    return result;
}

function parseDepartures(json) {
    var result = [];
    ((json && json.stopTimes) || []).forEach(function (s) {
        var place = s.place || {};
        var mode = MODES[s.mode];
        var planned = Date.parse(place.scheduledDeparture || place.departure);
        var expected = place.departure ? Date.parse(place.departure) : planned;
        var line = s.displayName || s.routeShortName || s.routeLongName;
        if (!mode || !line || isNaN(expected))
            return;
        if (isNaN(planned))
            planned = expected;
        result.push({
            line: String(line),
            direction: s.headsign || (s.tripTo && s.tripTo.name) || "",
            mode: mode,
            time: expected,
            plannedTime: planned,
            realtime: s.realTime === true,
            delayMinutes: Math.round((expected - planned) / 60000),
            platform: place.track || "",
            cancelled: !!(s.cancelled || s.tripCancelled || place.cancelled)
        });
    });
    return result;
}

// The driver of one city. "config" holds id, name, city, country, modes,
// center ([lat, lon]), box ([south, west, north, east]) and searchHint.
function city(config) {
    var info = {
        protocol: 1,
        id: config.id,
        name: config.name,
        city: config.city,
        country: config.country,
        modes: config.modes,
        hosts: [HOST],
        website: "https://transitous.org",
        attribution: "Data: Transitous and its sources, © OpenStreetMap contributors",
        attributionUrl: "https://transitous.org/sources/",
        searchHint: config.searchHint,
        configFields: []
    };
    var box = config.box;

    return {
        info: info,
        searchStops: function (query, ctx, done) {
            // The search is worldwide unless it is given an area.
            var path = "/v1/geocode?type=STOP&numResults=20&text=" + encodeURIComponent(query)
                + "&place=" + config.center.join(",") + "&min=" + box[0] + "," + box[1]
                + "&max=" + box[2] + "," + box[3];
            return call(ctx, path, function (err, json) {
                if (err)
                    return done(err);
                done(null, parseStops(box, json));
            });
        },
        departures: function (stopId, ctx, done) {
            return call(ctx, "/v6/stoptimes?n=30&stopId=" + encodeURIComponent(stopId), function (err, json) {
                if (err)
                    return done(err);
                done(null, parseDepartures(json));
            });
        }
    };
}
