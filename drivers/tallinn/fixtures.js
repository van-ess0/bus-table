.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Viru",
        replies: [[200, [
            {"type": "STOP", "id": "ee-tallinn_1292", "name": "Viru", "lat": 59.435474, "lon": 24.749665999999998, "modes": ["TRAM", "BUS"], "areas": [{"name": "Tallinn", "default": true}]},
            {"type": "STOP", "id": "ee-tallinn_3890", "name": "Viru keskus 4", "lat": 59.435795000000006, "lon": 24.756403, "modes": ["BUS"], "areas": [{"name": "Tallinn", "default": true}]}
        ]]],
        expect: [
            {"id": "ee-tallinn_1292", "name": "Viru", "detail": "Tallinn · tram, bus"},
            {"id": "ee-tallinn_3890", "name": "Viru keskus 4", "detail": "Tallinn · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ee-tallinn_1292",
        now: "2026-12-05T02:57:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "TRAM", "realTime": false, "displayName": "T2", "headsign": "Lennujaam", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:58:00Z", "scheduledDeparture": "2026-12-05T02:58:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "T1", "headsign": "Kopli", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:59:00Z", "scheduledDeparture": "2026-12-05T02:59:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "T6", "headsign": "Kopli", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:07:00Z", "scheduledDeparture": "2026-12-05T03:07:00Z"}}
        ] }]],
        expect: [
            {"line": "T2", "direction": "Lennujaam", "mode": "tram", "time": 1796439480000, "plannedTime": 1796439480000, "realtime": false, "platform": ""},
            {"line": "T1", "direction": "Kopli", "mode": "tram", "time": 1796439540000, "plannedTime": 1796439540000, "realtime": false, "platform": ""},
            {"line": "T6", "direction": "Kopli", "mode": "tram", "time": 1796440020000, "plannedTime": 1796440020000, "realtime": false, "platform": ""}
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
