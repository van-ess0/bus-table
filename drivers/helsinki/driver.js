.pragma library

// Helsinki region (HSL) through the Digitransit routing API (GraphQL):
// https://digitransit.fi/en/developers/apis/1-routing-api/
.import "../../core/util.js" as Util

var URL = "https://api.digitransit.fi/routing/v2/hsl/gtfs/v1";

var info = {
    protocol: 1,
    id: "helsinki",
    name: "Helsinki (HSL)",
    city: "Helsinki",
    country: "FI",
    modes: ["bus", "tram", "subway", "suburban", "ferry"],
    hosts: ["api.digitransit.fi"],
    website: "https://portal-api.digitransit.fi",
    attribution: "© Digitransit, data licensed under CC BY 4.0",
    attributionUrl: "https://digitransit.fi/en/developers/apis/7-terms-of-use/",
    searchHint: "Stop name or code, e.g. Rautatientori",
    help: "Register at portal-api.digitransit.fi, subscribe to the Digitransit API " +
        "and enter the subscription key shown in your profile.",
    configFields: [
        { key: "apiKey", label: "Digitransit subscription key", secret: true, required: true }
    ]
};

// Digitransit route and stop modes.
var MODES = {
    BUS: "bus", COACH: "bus", TROLLEYBUS: "bus", TRAM: "tram", SUBWAY: "subway",
    RAIL: "suburban", FERRY: "ferry"
};

var SEARCH = "query($name:String!){stops(name:$name){gtfsId name code platformCode vehicleMode}}";

var DEPARTURES = "query($id:String!){stop(id:$id){" +
    "stoptimesWithoutPatterns(numberOfDepartures:40,omitCanceled:false,omitNonPickups:true){" +
    "serviceDay scheduledDeparture realtimeDeparture realtime realtimeState headsign " +
    "stop{platformCode}trip{route{shortName mode}}}}}";

function call(ctx, query, variables, done) {
    var options = {
        method: "POST",
        url: URL,
        headers: { "digitransit-subscription-key": ctx.settings.apiKey },
        body: { query: query, variables: variables }
    };
    return Util.getJson(ctx, options, function (err, status, json) {
        if (status === 401)
            return done(Util.error("auth", "Digitransit rejected the subscription key"));
        // Digitransit answers 403 when the quota is exceeded.
        if (status === 403 || status === 429)
            return done(Util.error("limit", "Digitransit refused the request: too many requests?"));
        if (err)
            return done(err);
        if (status !== 200 || !json.data) {
            var reason = json.errors && json.errors[0] && json.errors[0].message;
            return done(Util.error("server", "Digitransit failed (HTTP " + status + ")" +
                                   (reason ? ": " + String(reason).slice(0, 120) : "")));
        }
        done(null, json.data);
    });
}

function checkSettings(ctx, done) {
    return call(ctx, "{feeds{feedId}}", {}, function (err) { done(err || null); });
}

function searchStops(query, ctx, done) {
    return call(ctx, SEARCH, { name: query }, function (err, data) {
        if (err)
            return done(err);
        done(null, parseStops(data.stops));
    });
}

function departures(stopId, ctx, done) {
    return call(ctx, DEPARTURES, { id: stopId }, function (err, data) {
        if (err)
            return done(err);
        if (!data.stop)
            return done(Util.error("notfound", "Digitransit does not know this stop"));
        done(null, parseDepartures(data.stop.stoptimesWithoutPatterns));
    });
}

function parseStops(stops) {
    var result = [];
    (stops || []).forEach(function (s) {
        if (!s || !s.gtfsId)
            return;
        var detail = [];
        if (s.code)
            detail.push(s.code);
        if (s.platformCode)
            detail.push("platform " + s.platformCode);
        if (MODES[s.vehicleMode])
            detail.push(MODES[s.vehicleMode]);
        result.push({ id: s.gtfsId, name: s.name, detail: detail.join(" · ") });
    });
    return result.slice(0, 50);
}

function parseDepartures(list) {
    var result = [];
    (list || []).forEach(function (d) {
        var route = (d.trip && d.trip.route) || {};
        if (typeof d.serviceDay !== "number" || typeof d.scheduledDeparture !== "number" || !route.shortName)
            return;
        var cancelled = d.realtimeState === "CANCELED";
        var realtime = d.realtime === true && typeof d.realtimeDeparture === "number";
        // serviceDay is in Unix seconds; the other times count from it.
        var planned = (d.serviceDay + d.scheduledDeparture) * 1000;
        var expected = realtime ? (d.serviceDay + d.realtimeDeparture) * 1000 : planned;
        result.push({
            line: String(route.shortName),
            direction: d.headsign || "",
            mode: MODES[route.mode] || "bus",
            time: expected,
            plannedTime: planned,
            realtime: realtime,
            delayMinutes: Math.round((expected - planned) / 60000),
            platform: (d.stop && d.stop.platformCode) || "",
            cancelled: cancelled
        });
    });
    return result;
}
