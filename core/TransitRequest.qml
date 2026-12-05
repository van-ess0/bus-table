import QtQuick 2.6

// Runs one driver call at a time: a new call cancels the previous one,
// and a call that takes too long ends with a network error.
Item {
    id: root
    property bool busy: false
    property int timeout: 20000

    property var _handle: null
    property var _done: null
    property int _serial: 0

    // start(function (done) { return Transit.xxx(..., done) }, function (error, result) {})
    function start(call, done) {
        cancel();
        var serial = ++_serial;
        busy = true;
        _done = done;
        watchdog.restart();
        var handle = call(function (error, result) {
            if (serial !== root._serial || !root.busy)
                return;
            root._finish();
            done(error, result);
        });
        if (busy && serial === _serial)
            _handle = handle;
    }

    function cancel() {
        if (_handle && busy)
            _handle.abort();
        _finish();
    }

    // A page can go away, on folding for one, with a request on its way.
    Component.onDestruction: if (_handle && busy) _handle.abort()

    function _finish() {
        watchdog.stop();
        busy = false;
        _handle = null;
        _done = null;
    }

    Timer {
        id: watchdog
        interval: root.timeout
        onTriggered: {
            var done = root._done;
            root.cancel();
            if (done)
                done({ kind: "network", message: "The server did not answer in time" }, []);
        }
    }
}
