.pragma library

// Oslo and Akershus through Entur's open APIs (https://developer.entur.org):
// the geocoder for stop search and the Journey Planner (GraphQL) for departures.
.import "../../core/util.js" as Util

var GEOCODER = "https://api.entur.io/geocoder/v1/autocomplete";
var PLANNER = "https://api.entur.io/journey-planner/v3/graphql";

// Entur asks every client to name itself as "<company>-<application>".
var CLIENT = "bustable-app";

// County ids of Oslo and Akershus.
var COUNTIES = "KVE:TopographicPlace:03,KVE:TopographicPlace:32";

var info = {
    protocol: 1,
    id: "oslo",
    name: "Oslo and Akershus",
    city: "Oslo",
    country: "NO",
    modes: ["bus", "tram", "subway", "train", "ferry"],
    hosts: ["api.entur.io"],
    website: "https://developer.entur.org",
    attribution: "Contains data under the Norwegian licence for Open Government data (NLOD) distributed by Entur",
    attributionUrl: "https://data.norge.no/nlod/en/2.0",
    searchHint: "Stop name, e.g. Jernbanetorget",
    configFields: []
};

// Entur transport modes. Others (such as flights) are left out.
var MODES = {
    bus: "bus", coach: "bus", trolleybus: "bus", tram: "tram", metro: "subway",
    rail: "train", water: "ferry"
};

var QUERY = "query($id:String!){stopPlace(id:$id){" +
    "estimatedCalls(numberOfDepartures:40,timeRange:86400,includeCancelledTrips:true){" +
    "realtime cancellation aimedDepartureTime expectedDepartureTime quay{publicCode}" +
    "destinationDisplay{frontText}serviceJourney{line{publicCode name transportMode}}}}}";

function call(ctx, options, done) {
    var headers = { "ET-Client-Name": CLIENT };
    return Util.getJson(ctx, {
        method: options.method, url: options.url, body: options.body, headers: headers
    }, function (err, status, json) {
        if (status === 429)
            return done(Util.error("limit", "Too many requests, try again in a minute"));
        if (err)
            return done(err);
        if (status !== 200)
            return done(Util.error("server", "Entur failed (HTTP " + status + ")"));
        done(null, json);
    });
}

function searchStops(query, ctx, done) {
    var url = GEOCODER + "?size=20&layers=venue&lang=no&boundary.county_ids=" + COUNTIES +
        "&text=" + encodeURIComponent(query);
    return call(ctx, { url: url }, function (err, json) {
        if (err)
            return done(err);
        done(null, parseStops(json));
    });
}

function departures(stopId, ctx, done) {
    var options = { method: "POST", url: PLANNER, body: { query: QUERY, variables: { id: stopId } } };
    return call(ctx, options, function (err, json) {
        if (err)
            return done(err);
        var data = json.data;
        if (data && data.stopPlace === null)
            return done(Util.error("notfound", "Entur does not know this stop"));
        if (!data || !data.stopPlace)
            return done(Util.error("server", "Entur could not list the departures"));
        done(null, parseDepartures(data.stopPlace.estimatedCalls));
    });
}

function parseStops(json) {
    var result = [];
    ((json && json.features) || []).forEach(function (feature) {
        var p = feature.properties || {};
        // The layer also holds places and groups of stops, which have no departures.
        if (String(p.id).indexOf("NSR:StopPlace:") !== 0)
            return;
        var modes = [];
        (p.mode || []).forEach(function (entry) {
            for (var name in entry) {
                var mode = MODES[name];
                if (mode && modes.indexOf(mode) === -1)
                    modes.push(mode);
            }
        });
        var detail = [p.locality, modes.join(", ")].filter(function (t) { return !!t; });
        result.push({ id: String(p.id), name: p.name, detail: detail.join(" · ") });
    });
    return result;
}

function parseDepartures(calls) {
    var result = [];
    (calls || []).forEach(function (c) {
        var line = (c.serviceJourney && c.serviceJourney.line) || {};
        var mode = MODES[line.transportMode];
        var planned = Date.parse(c.aimedDepartureTime);
        var expected = Date.parse(c.expectedDepartureTime || c.aimedDepartureTime);
        if (!mode || isNaN(expected))
            return;
        if (isNaN(planned))
            planned = expected;
        result.push({
            line: String(line.publicCode || line.name || ""),
            direction: (c.destinationDisplay && c.destinationDisplay.frontText) || "",
            mode: mode,
            time: expected,
            plannedTime: planned,
            realtime: c.realtime === true,
            delayMinutes: Math.round((expected - planned) / 60000),
            platform: (c.quay && c.quay.publicCode) || "",
            cancelled: c.cancellation === true
        });
    });
    return result;
}
