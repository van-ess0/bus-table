.pragma library

// London through the Transport for London Unified API (https://api.tfl.gov.uk).
.import "../../core/util.js" as Util

var BASE = "https://api.tfl.gov.uk";
var SEARCH_MODES = "bus,tube,dlr,overground,elizabeth-line,tram,river-bus";

// A group of stops is asked about one stop at a time.
var MAX_STOPS = 8;

var info = {
    protocol: 1,
    id: "london",
    name: "London (TfL)",
    city: "London",
    country: "GB",
    modes: ["bus", "tram", "subway", "suburban", "ferry"],
    hosts: ["api.tfl.gov.uk"],
    website: "https://api-portal.tfl.gov.uk",
    attribution: "Powered by TfL Open Data. Contains OS data © Crown copyright and database rights 2016 " +
                 "and Geomni UK Map data © and database rights [2019]",
    attributionUrl: "https://tfl.gov.uk/corporate/terms-and-conditions/transport-data-service",
    searchHint: "Stop or station name, or bus stop code",
    help: "You need a free Transport for London API account and a key.\n" +
        "1. Open the registration page below and choose Register.\n" +
        "2. Activate the account with the link sent by e-mail (check the spam folder too).\n" +
        "3. Sign in, open Products and subscribe to the \"500 requests\" plan.\n" +
        "4. Under Profile, copy your key and paste it here.",
    configFields: [{ key: "appKey", label: "TfL app key", secret: true, required: true }]
};

var MODES = {
    bus: "bus", tube: "subway", dlr: "subway", overground: "suburban",
    "elizabeth-line": "suburban", tram: "tram", "river-bus": "ferry"
};

// Only these lines have the timetable-aware "ArrivalDepartures" endpoint.
var RAIL_MODES = ["overground", "elizabeth-line"];

// done(error, json)
function call(ctx, path, done) {
    var url = BASE + path + (path.indexOf("?") === -1 ? "?" : "&") +
              "app_key=" + encodeURIComponent(ctx.settings.appKey || "");
    return ctx.http({ url: url }, function (err, status, text) {
        if (err)
            return done(err);
        // A wrong key is answered with status 429 and a plain text body.
        if (status === 401 || status === 403 || /invalid app_key/i.test(text.slice(0, 200)))
            return done(Util.error("auth", "TfL rejected the app key"));
        if (status === 429)
            return done(Util.error("limit", "Too many requests to TfL, try again in a minute"));
        if (status === 404)
            return done(Util.error("notfound", "TfL does not know this stop"));
        var json = null;
        try {
            json = JSON.parse(text);
        } catch (e) {
            json = null;
        }
        if (status !== 200 || json === null)
            return done(Util.error("server", "The TfL service failed (HTTP " + status + ")"));
        done(null, json);
    });
}

function checkSettings(ctx, done) {
    return call(ctx, "/Line/victoria", function (err) { done(err || null); });
}

function searchStops(query, ctx, done) {
    if (!query) {
        done(null, []);
        return null;
    }
    var path = "/StopPoint/Search?query=" + encodeURIComponent(query) +
               "&modes=" + SEARCH_MODES + "&maxResults=25";
    return call(ctx, path, function (err, json) {
        if (err)
            return done(err);
        done(null, parseStops(json));
    });
}

function parseStops(json) {
    return ((json && json.matches) || []).map(function (m) {
        var modes = (m.modes || []).filter(function (mode) { return MODES.hasOwnProperty(mode); });
        var detail = [modes.map(modeName).join(", ")];
        if (m.stopLetter)
            detail.push("stop " + m.stopLetter);
        if (m.towards)
            detail.push("towards " + m.towards);
        // A hub stands for its stations; its bus stops are listed on their own.
        if (/^HUB/.test(m.id) && modes.length > 1)
            detail[0] = modes.filter(function (mode) { return mode !== "bus"; }).map(modeName).join(", ");
        else if (/^490G/.test(m.id))
            detail.push("all directions");
        return {
            id: String(m.id),
            name: cleanName(m.name),
            detail: detail.filter(function (part) { return part; }).join(", ")
        };
    });
}

function modeName(mode) {
    return mode === "elizabeth-line" ? "Elizabeth line" : (mode === "river-bus" ? "river bus" : mode);
}

function cleanName(name) {
    return String(name || "").replace(/ (Underground|Rail|DLR) Station$/, "").replace(/\s+/g, " ");
}

// Groups ("HUB...", "490G...") and railway stations ("910G...") have to be
// looked up first, to learn which requests give their departures.
function departures(stopId, ctx, done) {
    var chain = Util.chain();
    if (!/^(HUB|490G|910G)/.test(stopId)) {
        runPlan(ctx, chain, [{ stop: stopId }], done);
        return chain;
    }
    if (!ctx.cache.plans)
        ctx.cache.plans = {};
    if (ctx.cache.plans.hasOwnProperty(stopId)) {
        runPlan(ctx, chain, ctx.cache.plans[stopId], done);
        return chain;
    }
    chain.set(call(ctx, "/StopPoint/" + encodeURIComponent(stopId), function (err, json) {
        if (err)
            return done(err);
        var plan = makePlan(json, stopId);
        ctx.cache.plans[stopId] = plan;
        runPlan(ctx, chain, plan, done);
    }));
    return chain;
}

// TfL answers a request for a station with the whole hub around it.
function findNode(node, id) {
    if (!node)
        return null;
    if (node.id === id || node.naptanId === id)
        return node;
    var children = node.children || [];
    for (var i = 0; i < children.length; i++) {
        var found = findNode(children[i], id);
        if (found)
            return found;
    }
    return null;
}

function collect(node, types, found) {
    if (types.indexOf(node.stopType) !== -1)
        found.push(node);
    (node.children || []).forEach(function (child) { collect(child, types, found); });
    return found;
}

function stationRequests(stops) {
    var plan = [];
    stops.forEach(function (stop) {
        if (stop.stopType !== "NaptanRailStation") {
            plan.push({ stop: stop.id });
            return;
        }
        (stop.lineModeGroups || []).forEach(function (group) {
            if (RAIL_MODES.indexOf(group.modeName) === -1)
                return;
            (group.lineIdentifier || []).forEach(function (line) {
                plan.push({ stop: stop.id, line: line, name: lineName(stop, line), mode: MODES[group.modeName] });
            });
        });
    });
    return plan;
}

// A list of requests: { stop } for predictions, { stop, line, name, mode } for a railway line.
function makePlan(json, stopId) {
    var root = findNode(json, stopId) || json || {};
    var plan = stationRequests(collect(root, ["NaptanRailStation", "NaptanMetroStation", "NaptanFerryPort"], []));
    // A railway station without TfL trains must not hide the buses around it.
    if (!plan.length) {
        plan = collect(root, ["NaptanPublicBusCoachTram"], []).map(function (stop) {
            return { stop: stop.id };
        });
    }
    return plan.slice(0, MAX_STOPS);
}

function lineName(stop, id) {
    var lines = stop.lines || [];
    for (var i = 0; i < lines.length; i++) {
        if (lines[i].id === id && lines[i].name)
            return lines[i].name;
    }
    return id === "elizabeth" ? "Elizabeth line" : id.charAt(0).toUpperCase() + id.slice(1);
}

function runPlan(ctx, chain, plan, done) {
    var results = [];
    var seen = {};
    function next(index) {
        if (index >= plan.length)
            return done(null, results);
        var step = plan[index];
        var path = "/StopPoint/" + encodeURIComponent(step.stop) +
                   (step.line ? "/ArrivalDepartures?lineIds=" + encodeURIComponent(step.line) : "/Arrivals");
        chain.set(call(ctx, path, function (err, json) {
            if (err)
                return done(err);
            var parsed = step.line ? parseRail(json, step) : parsePredictions(json);
            // Stations of one hub report the same train more than once.
            var added = {};
            parsed.forEach(function (d) {
                var key = d.line + "|" + d.direction + "|" + d.plannedTime;
                if (!seen.hasOwnProperty(key)) {
                    added[key] = true;
                    results.push(d);
                }
            });
            for (var key in added)
                seen[key] = true;
            next(index + 1);
        }));
    }
    next(0);
}

function platformName(text) {
    if (!text || /^(null|n\/a)$/i.test(text) || /unknown/i.test(text))
        return "";
    var numbered = /Platform (\w+)/i.exec(text);
    return numbered ? numbered[1] : String(text);
}

function parsePredictions(json) {
    var result = [];
    (json || []).forEach(function (p) {
        var time = Date.parse(p.expectedArrival);
        // Trips that end here cannot be boarded.
        if (isNaN(time) || !p.lineName || (p.destinationNaptanId && p.destinationNaptanId === p.naptanId))
            return;
        result.push({
            line: p.lineName,
            direction: cleanName(p.destinationName || p.towards || ""),
            mode: MODES[p.modeName] || "bus",
            time: time,
            plannedTime: time,
            realtime: true,
            delayMinutes: 0,
            platform: platformName(p.platformName),
            cancelled: false
        });
    });
    return result;
}

function parseRail(json, step) {
    var result = [];
    (json || []).forEach(function (d) {
        var planned = Date.parse(d.scheduledTimeOfDeparture || "");
        var expected = Date.parse(d.estimatedTimeOfDeparture || "");
        var cancelled = d.departureStatus === "Cancelled";
        // Arriving trains that end here have no departure time at all.
        if (isNaN(planned) && isNaN(expected))
            return;
        if (d.destinationNaptanId && d.destinationNaptanId === d.naptanId)
            return;
        var realtime = !isNaN(expected) && !cancelled;
        var time = realtime ? expected : (isNaN(planned) ? expected : planned);
        if (isNaN(planned))
            planned = time;
        result.push({
            line: step.name,
            direction: cleanName(d.destinationName),
            mode: step.mode,
            time: time,
            plannedTime: planned,
            realtime: realtime,
            delayMinutes: realtime ? Math.round((time - planned) / 60000) : 0,
            platform: platformName(d.platformName),
            cancelled: cancelled
        });
    });
    return result;
}
