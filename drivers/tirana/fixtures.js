.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Skënderbej",
        replies: [[200, [
            {"type": "STOP", "id": "al-tirana_385", "name": "Skënder Luarasi", "lat": 41.34597, "lon": 19.783749999999998, "modes": ["BUS"], "areas": [{"name": "Tiranë", "default": true}]},
            {"type": "STOP", "id": "al-tirana_385", "name": "Skënder Luarasi", "lat": 41.34597, "lon": 19.783749999999998, "modes": ["BUS"], "areas": [{"name": "Tiranë", "default": true}]}
        ]]],
        expect: [
            {"id": "al-tirana_385", "name": "Skënder Luarasi", "detail": "Tiranë · bus"},
            {"id": "al-tirana_385", "name": "Skënder Luarasi", "detail": "Tiranë · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "al-tirana_385",
        now: "2026-12-05T04:48:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "6", "headsign": "Muzeu Kombëtar B", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T04:49:00Z", "scheduledDeparture": "2026-12-05T04:49:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "6", "headsign": "Muzeu Kombëtar B", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:09:00Z", "scheduledDeparture": "2026-12-05T05:09:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "6", "headsign": "Muzeu Kombëtar B", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:29:00Z", "scheduledDeparture": "2026-12-05T05:29:00Z"}}
        ] }]],
        expect: [
            {"line": "6", "direction": "Muzeu Kombëtar B", "mode": "bus", "time": 1796446140000, "plannedTime": 1796446140000, "realtime": false, "platform": ""},
            {"line": "6", "direction": "Muzeu Kombëtar B", "mode": "bus", "time": 1796447340000, "plannedTime": 1796447340000, "realtime": false, "platform": ""},
            {"line": "6", "direction": "Muzeu Kombëtar B", "mode": "bus", "time": 1796448540000, "plannedTime": 1796448540000, "realtime": false, "platform": ""}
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
