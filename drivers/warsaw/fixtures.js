.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Centrum",
        replies: [[200, [
            {"type": "STOP", "id": "pl-Warszawa_centrum07-0esn2", "name": "Centrum 10", "lat": 52.230213000000006, "lon": 21.011480000000002, "modes": ["TRAM", "BUS"], "areas": [{"name": "Warszawa", "default": true}]},
            {"type": "STOP", "id": "pl-Warszawa_centrum02-0e5i2", "name": "Centrum 03", "lat": 52.231426, "lon": 21.010996000000002, "modes": ["BUS"], "areas": [{"name": "Warszawa", "default": true}]}
        ]]],
        expect: [
            {"id": "pl-Warszawa_centrum07-0esn2", "name": "Centrum 10", "detail": "Warszawa · tram, bus"},
            {"id": "pl-Warszawa_centrum02-0e5i2", "name": "Centrum 03", "detail": "Warszawa · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "pl-Warszawa_centrum07-0esn2",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "507", "headsign": "Dw. Centralny", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "517", "headsign": "Szancera", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:29:00Z", "scheduledDeparture": "2026-12-04T23:29:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "N24", "headsign": "Dw. Centralny", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:29:00Z", "scheduledDeparture": "2026-12-04T23:31:00Z"}}
        ] }]],
        expect: [
            {"line": "507", "direction": "Dw. Centralny", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426520000, "realtime": true, "platform": ""},
            {"line": "517", "direction": "Szancera", "mode": "bus", "time": 1796426940000, "plannedTime": 1796426940000, "realtime": true, "platform": ""},
            {"line": "N24", "direction": "Dw. Centralny", "mode": "bus", "time": 1796426940000, "plannedTime": 1796427060000, "realtime": true, "platform": ""}
        ]
    },
    {
        name: "stop gone",
        call: "departures",
        stopId: "gone",
        replies: [[404, { error: "not found" }]],
        expectError: "notfound"
    }
];
