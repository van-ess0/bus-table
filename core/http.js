.pragma library

// Minimal HTTP wrapper. ES5 only: this file also has to run on Qt 5.6 (Sailfish OS).
// done(error, status, text) is called once, unless the request is aborted.
function request(options, done) {
    var xhr = new XMLHttpRequest();
    var aborted = false;
    xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4 || aborted)
            return;
        if (xhr.status === 0)
            done({ kind: "network", message: "No connection to the server" }, 0, "");
        else
            done(null, xhr.status, xhr.responseText);
    };
    xhr.open(options.method || "GET", options.url);
    var headers = options.headers || {};
    for (var name in headers)
        xhr.setRequestHeader(name, headers[name]);
    // Redirects must not leave this server; shared/netguard.h enforces it.
    var origin = /^[a-z]+:\/\/[^\/?#]+/i.exec(options.url);
    if (origin)
        xhr.setRequestHeader("X-Bustable-Origin", origin[0]);
    if (options.body !== undefined) {
        xhr.setRequestHeader("Content-Type", "application/json");
        xhr.send(JSON.stringify(options.body));
    } else {
        xhr.send();
    }
    return {
        abort: function () {
            aborted = true;
            xhr.abort();
        }
    };
}
