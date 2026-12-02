.pragma library

// Helpers for drivers: the only core file a driver imports. ES5 only.

// Error kinds: network, auth, config, notfound, limit, server.
function error(kind, message) {
    return { kind: kind, message: message };
}

// Performs a request and parses the JSON body.
// done(error, status, json); json is null only when error is set.
function getJson(ctx, options, done) {
    return ctx.http(options, function (err, status, text) {
        if (err)
            return done(err, status, null);
        var json = null;
        try {
            json = JSON.parse(text);
        } catch (e) {
            json = null;
        }
        if (json === null)
            return done(error(status === 429 ? "limit" : "server",
                              "Unexpected reply from the server (HTTP " + status + ")"), status, null);
        done(null, status, json);
    });
}

// Lets a driver chain requests while the caller keeps a single handle to abort.
function chain() {
    var current = null;
    var aborted = false;
    return {
        set: function (handle) {
            current = handle;
            if (aborted && current)
                current.abort();
        },
        aborted: function () { return aborted; },
        abort: function () {
            aborted = true;
            if (current)
                current.abort();
        }
    };
}
