// The only entry point the user interfaces use to talk to city drivers.
// It enforces the protocol, so that neither side has to trust the other:
// results are validated, driver exceptions become errors, done is called
// exactly once, and requests are limited to the driver's declared hosts.
.import "registry.js" as Registry
.import "protocol.js" as Protocol
.import "http.js" as Http
.import "util.js" as Util

// Per-driver memory (access tokens, stop lists). Lives as long as the app.
var caches = {};

function missingSettings(driverId, settings) {
    var driver = Registry.get(driverId);
    if (!driver)
        return [];
    return driver.info.configFields.filter(function (field) {
        return field.required && !(settings && settings[field.key]);
    });
}

// Calls driver[name](args..., ctx, done) and returns a handle that aborts it.
function invoke(driverId, name, args, settings, done, overrides) {
    var driver = Registry.get(driverId);
    if (!driver) {
        done(Util.error("config", "No driver for \"" + driverId + "\""));
        return null;
    }
    if (missingSettings(driverId, settings).length > 0) {
        done(Util.error("config", driver.info.name + " needs to be set up first"));
        return null;
    }

    var finished = false;
    function finish(err, result) {
        if (finished)
            return;
        finished = true;
        // Error messages can quote the server.
        done(err ? Util.error(err.kind, Protocol.plain(err.message)) : null, result);
    }
    function crashed(exception) {
        console.warn("Driver " + driverId + " failed in " + name + ": " + exception);
        finish(Util.error("server", driver.info.name + ": the driver failed"));
    }

    if (!caches[driverId])
        caches[driverId] = {};
    var options = overrides || {};
    var transport = options.http || Http.request;
    var ctx = {
        settings: settings || {},
        cache: caches[driverId],
        now: options.now !== undefined ? options.now : Date.now(),
        http: function (request, reply) {
            if (!Protocol.allowedUrl(driver.info, request.url)) {
                crashed("request to an undeclared host or without HTTPS");
                return null;
            }
            return transport(request, function (err, status, text) {
                // Replies arrive later, outside of the try below.
                try {
                    reply(err, status, text);
                } catch (e) {
                    crashed(e);
                }
            });
        }
    };

    try {
        return driver[name].apply(null, args.concat([ctx, finish])) || null;
    } catch (e) {
        crashed(e);
        return null;
    }
}

// done(error, [Stop])
function searchStops(driverId, query, settings, done, overrides) {
    return invoke(driverId, "searchStops", [query.trim()], settings, function (err, stops) {
        done(err, err ? [] : Protocol.keepValid(stops || [], Protocol.validateStop, driverId));
    }, overrides);
}

// done(error, [Departure]), upcoming ones first
function departures(driverId, stopId, settings, done, overrides) {
    var now = overrides && overrides.now !== undefined ? overrides.now : Date.now();
    return invoke(driverId, "departures", [stopId], settings, function (err, list) {
        done(err, err ? [] : sortUpcoming(Protocol.keepValid(list || [], Protocol.validateDeparture, driverId), now));
    }, overrides);
}

// Asks the driver whether the service accepts the account. done(error)
function checkSettings(driverId, settings, done, overrides) {
    var driver = Registry.get(driverId);
    if (driver && !driver.checkSettings) {
        done(null);
        return null;
    }
    return invoke(driverId, "checkSettings", [], settings, function (err) { done(err); }, overrides);
}

// Sorted by expected time; departures more than a minute in the past are dropped.
function sortUpcoming(list, now) {
    return list.filter(function (d) { return d.time >= now - 60000; })
               .sort(function (a, b) { return a.time - b.time; });
}

function lineNames(list) {
    var seen = {};
    var names = [];
    list.forEach(function (d) {
        if (!seen.hasOwnProperty(d.line)) {
            seen[d.line] = true;
            names.push(d.line);
        }
    });
    return names.sort(compareLines);
}

function compareLines(a, b) {
    var na = parseInt(a, 10), nb = parseInt(b, 10);
    if (!isNaN(na) && !isNaN(nb) && na !== nb)
        return na - nb;
    return a < b ? -1 : (a > b ? 1 : 0);
}

// The lines offered as filters: those with departures plus the selected ones,
// which stay offered without trips. "pinned" lines come first, so that a saved
// filter is on screen when the timetable opens.
function filterChoices(list, selected, pinned) {
    var names = lineNames(list);
    selected.forEach(function (line) {
        if (names.indexOf(line) === -1)
            names.push(line);
    });
    names.sort(compareLines);
    function isPinned(line) { return pinned.indexOf(line) !== -1; }
    return names.filter(isPinned).concat(names.filter(function (line) { return !isPinned(line); }));
}

// An empty selection means "show every line".
function filterByLines(list, lines) {
    if (!lines || lines.length === 0)
        return list;
    return list.filter(function (d) { return lines.indexOf(d.line) !== -1; });
}

// Badge colour of a line, shared by all user interfaces.
function modeColor(mode) {
    var colors = { suburban: "#008d4f", subway: "#115d91", tram: "#be1414",
                   train: "#e2001a", ferry: "#0080ba", bus: "#95276e" };
    return colors[mode] || colors.bus;
}

function minutesUntil(time, now) {
    return Math.max(0, Math.floor((time - now) / 60000));
}
