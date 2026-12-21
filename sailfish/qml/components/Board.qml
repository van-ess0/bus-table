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
    // How many stops are saved, as of the last count().
    property int saved: 0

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

    // Departures are counted down on the device, so the server is asked
    // rarely: coming back inside this time shows what is already here.
    readonly property int freshFor: 120000

    function refreshIfStale() {
        if (stop && (Date.now() - updated > freshFor || message !== ""))
            refresh()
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

    function count() { saved = Store.stops().length }

    // Moves to the next saved stop, after the last one to the first. With no
    // stop yet, it starts at the first.
    function next() {
        var list = Store.stops()
        saved = list.length
        if (list.length === 0)
            return
        var current = stop ? Store.indexOfStop(list, stop.provider, stop.id) : -1
        show(list[(current + 1) % list.length])
        refresh()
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
