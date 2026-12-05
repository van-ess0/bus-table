.pragma library

// Madrid EMT city buses through the MobilityLabs API (https://mobilitylabs.emtmadrid.es).
.import "../../core/util.js" as Util

var BASE = "https://openapi.emtmadrid.es";

// "estimateArrive" holds 888888 or 999999 (seconds) when there is no estimate.
var NO_ESTIMATE = 888888;

var info = {
    protocol: 1,
    id: "madrid",
    name: "Madrid (EMT buses)",
    city: "Madrid",
    country: "ES",
    modes: ["bus"],
    hosts: ["openapi.emtmadrid.es"],
    website: "https://mobilitylabs.emtmadrid.es",
    attribution: "Powered by EMT de Madrid",
    attributionUrl: "https://www.emtmadrid.es",
    searchHint: "Stop number or name",
    help: "You need a free EMT MobilityLabs account. There is no separate key.\n" +
        "1. Open the page below and choose \"Regístrate\" (register). EN at the top switches to English.\n" +
        "2. Fill in the form and confirm your e-mail address if asked.\n" +
        "3. Enter the same e-mail and password here.",
    configFields: [
        { key: "email", label: "MobilityLabs e-mail", secret: false, required: true },
        { key: "password", label: "MobilityLabs password", secret: true, required: true }
    ]
};

function codeError(json) {
    var code = json && json.code;
    if (code === "98")
        return Util.error("limit", "The daily limit of the EMT API is used up");
    if (code === "89" || code === "92")
        return Util.error("auth", "EMT rejected the e-mail or password");
    // EMT descriptions can be whole database dumps.
    var text = (json && json.description) || "";
    return Util.error("server", "The EMT service failed" + (text ? ": " + text.slice(0, 120) : ""));
}

function login(ctx, chain, done) {
    var account = ctx.settings.email + "\n" + ctx.settings.password;
    var cached = ctx.cache.token;
    if (cached && cached.account === account && cached.expires > ctx.now)
        return done(null, cached.value);
    chain.set(Util.getJson(ctx, {
        url: BASE + "/v1/mobilitylabs/user/login/",
        headers: { email: ctx.settings.email, password: ctx.settings.password }
    }, function (err, status, json) {
        if (err)
            return done(err);
        var data = json.data && json.data[0];
        if ((json.code !== "00" && json.code !== "01") || !data || !data.accessToken)
            return done(codeError(json));
        var expiry = data.tokenDteExpiration && data.tokenDteExpiration.$date;
        ctx.cache.token = {
            account: account,
            value: data.accessToken,
            expires: typeof expiry === "number" ? expiry - 60000 : ctx.now + 30 * 60000
        };
        done(null, data.accessToken);
    }));
}

// Calls an endpoint with a token, logging in again once if the token was refused.
// accept(json) decides whether the reply is usable.
function authorized(ctx, options, accept, done) {
    var chain = Util.chain();
    function attempt(mayRetry) {
        login(ctx, chain, function (err, token) {
            if (err)
                return done(err);
            chain.set(Util.getJson(ctx, {
                method: options.method,
                url: BASE + options.path,
                body: options.body,
                headers: { accessToken: token }
            }, function (err, status, json) {
                if (err)
                    return done(err);
                if (accept(json))
                    return done(null, json);
                // Code 80 covers both a bad token and an unknown stop.
                if ((status === 401 || json.code === "80") && mayRetry) {
                    ctx.cache.token = null;
                    return attempt(false);
                }
                if (options.singleStop && (json.code === "80" || json.code === "90"))
                    return done(Util.error("notfound", "EMT does not know this stop"));
                done(codeError(json));
            }));
        });
    }
    attempt(true);
    return chain;
}

function ok(json) {
    return json.code === "00";
}

// Always logs in afresh, so that a changed password is really tried.
function checkSettings(ctx, done) {
    var chain = Util.chain();
    ctx.cache.token = null;
    login(ctx, chain, function (err) { done(err || null); });
    return chain;
}

function searchStops(query, ctx, done) {
    if (/^\d+$/.test(query))
        return stopByNumber(query, ctx, done);
    if (ctx.cache.stops) {
        done(null, matchStops(ctx.cache.stops, query));
        return null;
    }
    // The list must be requested without a body: EMT fails on an empty object.
    return authorized(ctx, { method: "POST", path: "/v1/transport/busemtmad/stops/list/" }, ok,
                      function (err, json) {
        if (err)
            return done(err);
        ctx.cache.stops = parseStopList(json);
        done(null, matchStops(ctx.cache.stops, query));
    });
}

function stopByNumber(number, ctx, done) {
    var path = "/v1/transport/busemtmad/stops/" + number + "/detail/";
    return authorized(ctx, { method: "GET", path: path, singleStop: true }, ok, function (err, json) {
        if (err)
            return done(err.kind === "notfound" ? null : err, []);
        done(null, parseStopDetail(json, number));
    });
}

function departures(stopId, ctx, done) {
    var options = {
        method: "POST",
        singleStop: true,
        path: "/v2/transport/busemtmad/stops/" + encodeURIComponent(stopId) + "/arrives/",
        body: { cultureInfo: "EN", stopId: String(stopId), Text_EstimationsRequired_YN: "Y" }
    };
    return authorized(ctx, options, ok, function (err, json) {
        if (err)
            return done(err);
        done(null, parseArrivals(json, ctx.now));
    });
}

function parseStopList(json) {
    return ((json && json.data) || []).map(function (s) {
        return { id: String(s.node), name: s.name || "", detail: "Stop " + s.node };
    });
}

function fold(text) {
    var from = "áéíóúüñ", to = "aeiouun";
    return text.toLowerCase().replace(/[áéíóúüñ]/g, function (c) { return to.charAt(from.indexOf(c)); });
}

function matchStops(stops, query) {
    var words = fold(query).split(/\s+/);
    return stops.filter(function (s) {
        var name = fold(s.name);
        return words.every(function (word) { return name.indexOf(word) !== -1; });
    }).slice(0, 50);
}

function parseStopDetail(json, number) {
    var entry = json.data && json.data[0];
    var stop = entry && entry.stops && entry.stops[0];
    if (!stop)
        return [];
    var lines = (stop.dataLine || []).map(function (l) { return l.label; });
    return [{
        id: String(number),
        name: stop.name || ("Stop " + number),
        detail: lines.length ? "Lines " + lines.join(", ") : "Stop " + number
    }];
}

function parseArrivals(json, now) {
    var arrivals = (json && json.data && json.data[0] && json.data[0].Arrive) || [];
    var result = [];
    arrivals.forEach(function (a) {
        var seconds = Number(a.estimateArrive);
        if (isNaN(seconds) || seconds < 0 || seconds >= NO_ESTIMATE)
            return;
        var time = now + seconds * 1000;
        result.push({
            line: String(a.line),
            direction: a.destination || "",
            mode: "bus",
            time: time,
            plannedTime: time,
            realtime: true,
            delayMinutes: 0,
            platform: "",
            cancelled: false
        });
    });
    return result;
}
