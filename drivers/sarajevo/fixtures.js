.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Baščaršija",
        replies: [[200, [
            {"type": "STOP", "id": "ba-Sarajevo-MSKS_1454", "name": "Baščaršija", "lat": 43.860043, "lon": 18.431385000000002, "modes": ["TRAM", "BUS"], "areas": [{"name": "MZ \"Baščaršija\"", "default": true}]},
            {"type": "STOP", "id": "ba-Sarajevo-MSKS_626", "name": "Baščaršija Terminal", "lat": 43.860588, "lon": 18.431461000000002, "modes": ["BUS"], "areas": [{"name": "MZ \"Medrese\"", "default": true}]}
        ]]],
        expect: [
            {"id": "ba-Sarajevo-MSKS_1454", "name": "Baščaršija", "detail": "MZ \"Baščaršija\" · tram, bus"},
            {"id": "ba-Sarajevo-MSKS_626", "name": "Baščaršija Terminal", "detail": "MZ \"Medrese\" · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ba-Sarajevo-MSKS_1454",
        now: "2026-12-04T23:44:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "TRAM", "realTime": false, "displayName": "3", "headsign": "Baščaršija - Ilidža", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:45:00Z", "scheduledDeparture": "2026-12-04T23:45:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "3", "headsign": "Baščaršija - Ilidža", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T00:30:00Z", "scheduledDeparture": "2026-12-05T00:30:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "3", "headsign": "Baščaršija - Ilidža", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T01:15:00Z", "scheduledDeparture": "2026-12-05T01:15:00Z"}}
        ] }]],
        expect: [
            {"line": "3", "direction": "Baščaršija - Ilidža", "mode": "tram", "time": 1796427900000, "plannedTime": 1796427900000, "realtime": false, "platform": ""},
            {"line": "3", "direction": "Baščaršija - Ilidža", "mode": "tram", "time": 1796430600000, "plannedTime": 1796430600000, "realtime": false, "platform": ""},
            {"line": "3", "direction": "Baščaršija - Ilidža", "mode": "tram", "time": 1796433300000, "plannedTime": 1796433300000, "realtime": false, "platform": ""}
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
