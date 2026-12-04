.pragma library

// The driver protocol: what a driver must declare and what it may return.
// The description for driver authors is docs/drivers.md. ES5 only.

var VERSION = 1;

var MODES = ["bus", "tram", "subway", "suburban", "train", "ferry"];

var ERROR_KINDS = ["network", "auth", "config", "notfound", "limit", "server"];

function isText(value) {
    return typeof value === "string" && value !== "";
}

// Returns a list of problems; an empty list means the driver can be used.
function validateDriver(driver) {
    var info = driver && driver.info;
    if (!info)
        return ["no \"info\" object"];
    var problems = [];
    if (info.protocol !== VERSION)
        problems.push("info.protocol must be " + VERSION);
    if (!/^[a-z][a-z0-9]*(-[a-z0-9]+)*$/.test(info.id || ""))
        problems.push("info.id must be lower case words joined by \"-\"");
    ["name", "city", "attribution", "website", "searchHint"].forEach(function (key) {
        if (!isText(info[key]))
            problems.push("info." + key + " is missing");
    });
    if (!/^[A-Z]{2}$/.test(info.country || ""))
        problems.push("info.country must be a two-letter ISO 3166 code");
    if (!info.modes || !info.modes.length || !info.modes.every(function (m) { return MODES.indexOf(m) !== -1; }))
        problems.push("info.modes must list some of: " + MODES.join(", "));
    if (!info.hosts || !info.hosts.length || !info.hosts.every(function (h) { return /^[a-z0-9.-]+$/.test(h); }))
        problems.push("info.hosts must list the host names the driver talks to");
    if (!info.configFields || typeof info.configFields.length !== "number") {
        problems.push("info.configFields must be a list (may be empty)");
    } else {
        info.configFields.forEach(function (f) {
            if (!isText(f.key) || !isText(f.label) || typeof f.secret !== "boolean" || typeof f.required !== "boolean")
                problems.push("every config field needs key, label, secret and required");
        });
    }
    ["searchStops", "departures"].forEach(function (name) {
        if (typeof driver[name] !== "function")
            problems.push("function " + name + " is missing");
    });
    return problems;
}

function validateStop(stop) {
    var problems = [];
    if (!stop || !isText(stop.id))
        problems.push("id must be a non-empty string");
    if (!stop || !isText(stop.name))
        problems.push("name must be a non-empty string");
    if (stop && typeof stop.detail !== "string")
        problems.push("detail must be a string");
    return problems;
}

function validateDeparture(d) {
    if (!d)
        return ["not an object"];
    var problems = [];
    if (!isText(d.line))
        problems.push("line must be a non-empty string");
    if (typeof d.direction !== "string")
        problems.push("direction must be a string");
    if (MODES.indexOf(d.mode) === -1)
        problems.push("mode must be one of: " + MODES.join(", "));
    ["time", "plannedTime", "delayMinutes"].forEach(function (key) {
        if (typeof d[key] !== "number" || !isFinite(d[key]))
            problems.push(key + " must be a number");
    });
    ["realtime", "cancelled"].forEach(function (key) {
        if (typeof d[key] !== "boolean")
            problems.push(key + " must be true or false");
    });
    if (typeof d.platform !== "string")
        problems.push("platform must be a string");
    return problems;
}

// Text from a server must not be taken for rich text, which could load remote
// images. Nothing is rich text without a "<".
function plain(text) {
    return String(text).replace(/</g, "\u2039");
}

// A copy of a result with its displayed texts made plain.
function plainItem(item) {
    var copy = {};
    for (var key in item) {
        var shown = ["name", "detail", "line", "direction", "platform"].indexOf(key) !== -1;
        copy[key] = shown ? plain(item[key]) : item[key];
    }
    return copy;
}

// Drops items that break the protocol, so that one bad entry cannot break a screen.
// What remains has its texts made plain.
function keepValid(list, validate, driverId) {
    return list.filter(function (item) {
        var problems = validate(item);
        if (problems.length)
            console.warn("Driver " + driverId + " returned an invalid item: " + problems.join("; "));
        return problems.length === 0;
    }).map(plainItem);
}

// Drivers may only use HTTPS, and only towards the hosts they declare.
function allowedUrl(info, url) {
    var match = /^https:\/\/([A-Za-z0-9.-]+)(:\d+)?([\/?#]|$)/.exec(url || "");
    return !!match && info.hosts.indexOf(match[1].toLowerCase()) !== -1;
}
