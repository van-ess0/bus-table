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
    help: "You need a free Digitransit account (HSL's sign-in service) and a key.\n" +
        "1. Open the registration page below and choose Sign up, then Create an account.\n" +
        "2. Confirm your e-mail address and choose how to receive sign-in codes.\n" +
        "3. Under Products, open \"Digitransit developer API\", choose Subscribe and answer the short questionnaire.\n" +
        "4. Under Profile, choose Show next to your key and paste it here. The primary or the secondary key will do.",
    configFields: [
        { key: "apiKey", label: "Digitransit subscription key", secret: true, required: true }
    ]
};

// Digitransit route and stop modes.
var MODES = {
    BUS: "bus", COACH: "bus", TROLLEYBUS: "bus", TRAM: "tram", SUBWAY: "subway",
    RAIL: "suburban", FERRY: "ferry"
};

var SEARCH = "query($name:String!){stops(name:$name){gtfsId name code platformCode vehicleMode " +
    "lat lon parentStation{gtfsId}}}";

var FIELDS = "serviceDay scheduledDeparture realtimeDeparture realtime realtimeState headsign " +
    "stop{platformCode}trip{route{shortName mode}}";

function departuresQuery(head, count) {
    return head + "{stoptimesWithoutPatterns(numberOfDepartures:" + count +
        ",omitCanceled:false,omitNonPickups:true){" + FIELDS + "}}}";
}

var DEPARTURES = departuresQuery("query($id:String!){stop(id:$id)", 40);
// A combined entry asks for all its stops at once, with fewer departures each.
var COMBINED = departuresQuery("query($ids:[String]){stops(ids:$ids)", 20);

// The id of a combined entry is the ids of its stops, joined by this.
var SEPARATOR = ",";
// Stops of one name this close to each other are offered as one, in metres.
var NEARBY = 300;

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
    var ids = stopId.split(SEPARATOR);
    var combined = ids.length > 1;
    var query = combined ? COMBINED : DEPARTURES;
    return call(ctx, query, combined ? { ids: ids } : { id: stopId }, function (err, data) {
        if (err)
            return done(err);
        var stops = (combined ? data.stops || [] : [data.stop]).filter(function (s) { return !!s; });
        if (stops.length === 0)
            return done(Util.error("notfound", "Digitransit does not know this stop"));
        var list = [];
        stops.forEach(function (s) {
            list = list.concat(s.stoptimesWithoutPatterns || []);
        });
        done(null, parseDepartures(list));
    });
}

function distance(a, b) {
    if (typeof a.lat !== "number" || typeof a.lon !== "number" ||
            typeof b.lat !== "number" || typeof b.lon !== "number")
        return Infinity;
    var metresPerDegree = 111320;
    var north = (a.lat - b.lat) * metresPerDegree;
    var east = (a.lon - b.lon) * metresPerDegree * Math.cos(a.lat * Math.PI / 180);
    return Math.sqrt(north * north + east * east);
}

// Platforms of one station, or stops of one name next to each other.
function belongTogether(a, b) {
    var station = a.parentStation && a.parentStation.gtfsId;
    if (station && b.parentStation && b.parentStation.gtfsId === station)
        return true;
    return a.name === b.name && distance(a, b) <= NEARBY;
}

// Sorts the stops into groups, in the order of each group's first stop.
function group(stops) {
    var groups = [];
    stops.forEach(function (stop) {
        var home = null;
        groups = groups.filter(function (members) {
            if (!members.some(function (other) { return belongTogether(stop, other); }))
                return true;
            if (home === null) {
                home = members;
                return true;
            }
            // This stop links two groups: they are one.
            Array.prototype.push.apply(home, members);
            return false;
        });
        if (home === null)
            groups.push([stop]);
        else
            home.push(stop);
    });
    return groups;
}

function describe(stop) {
    var detail = [];
    if (stop.code)
        detail.push(stop.code);
    if (stop.platformCode)
        detail.push("platform " + stop.platformCode);
    if (MODES[stop.vehicleMode])
        detail.push(MODES[stop.vehicleMode]);
    return { id: stop.gtfsId, name: stop.name, detail: detail.join(" · ") };
}

function combine(members) {
    var modes = [];
    members.forEach(function (s) {
        var mode = MODES[s.vehicleMode];
        if (mode && modes.indexOf(mode) === -1)
            modes.push(mode);
    });
    var detail = ["All " + members.length + " platforms and stops"];
    if (modes.length > 0)
        detail.push(modes.join(", "));
    return {
        id: members.map(function (s) { return s.gtfsId; }).join(SEPARATOR),
        name: members[0].name,
        detail: detail.join(" · ")
    };
}

// A group of several stops is offered combined first, then stop by stop.
function parseStops(stops) {
    var known = (stops || []).filter(function (s) { return !!(s && s.gtfsId); });
    var result = [];
    group(known).forEach(function (members) {
        if (members.length > 1)
            result.push(combine(members));
        members.forEach(function (s) { result.push(describe(s)); });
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
