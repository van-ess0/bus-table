import QtQuick 2.6
import "../../../core"
import "../../../core/store.js" as Store
import "../../../core/transit.js" as Transit

// The departures of one stop, and its line filter.
Item {
    id: board

    property var stop: null
    property var departures: []
    property var selected: []
    // The filter as it was when the stop was opened: buttons must not jump.
    property var pinned: []
    property string message: ""
    property double now: Date.now()
    property double updated: 0
    readonly property alias busy: request.busy

    readonly property var visibleDepartures: Transit.filterByLines(departures, selected)
    readonly property var lines: Transit.filterChoices(departures, selected, pinned)
    readonly property bool filteredOut: departures.length > 0 && visibleDepartures.length === 0

    function show(next) {
        if (stop && stop.provider === next.provider && stop.id === next.id)
            return
        request.cancel()
        departures = []
        message = ""
        updated = 0
        selected = next.lines.slice()
        pinned = next.lines.slice()
        stop = next
    }

    function forget(provider, id) {
        if (stop && stop.provider === provider && stop.id === id) {
            request.cancel()
            stop = null
            departures = []
            selected = []
            pinned = []
        }
    }

    function refresh() {
        if (!stop)
            return
        var target = stop
        request.start(function (done) {
            return Transit.departures(target.provider, target.id, Store.settings(target.provider), done)
        }, function (error, list) {
            board.now = Date.now()
            if (error) {
                // Old departures stay on screen, below the error.
                board.message = error.message
                board.departures = Transit.sortUpcoming(board.departures, board.now)
            } else {
                board.message = ""
                board.departures = list
                board.updated = board.now
            }
        })
    }

    function select(chosen) {
        selected = chosen
        stop = { provider: stop.provider, id: stop.id, name: stop.name, lines: chosen }
        Store.saveStop(stop)
    }

    function toggle(line) {
        var next = selected.slice()
        var i = next.indexOf(line)
        if (i === -1)
            next.push(line)
        else
            next.splice(i, 1)
        select(next)
    }

    function countdown(departure) {
        if (departure.cancelled)
            return "–"
        var minutes = Transit.minutesUntil(departure.time, now)
        return minutes === 0 ? qsTr("now") : qsTr("%1 min").arg(minutes)
    }

    TransitRequest { id: request }
}
