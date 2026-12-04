.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Casino",
        replies: [[200, [
            {"type": "STOP", "id": "mc-horaires-reseau-urbain-compagnie-des-autobus-de-monaco_0-10", "name": "PLACE DU CASINO", "lat": 43.74, "lon": 7.427512999999999, "modes": ["BUS"], "areas": [{"name": "Monaco", "default": true}]},
            {"type": "STOP", "id": "mc-horaires-reseau-urbain-compagnie-des-autobus-de-monaco_0-10", "name": "PLACE DU CASINO", "lat": 43.74, "lon": 7.427512999999999, "modes": ["BUS"], "areas": [{"name": "Monaco", "default": true}]}
        ]]],
        expect: [
            {"id": "mc-horaires-reseau-urbain-compagnie-des-autobus-de-monaco_0-10", "name": "PLACE DU CASINO", "detail": "Monaco · bus"},
            {"id": "mc-horaires-reseau-urbain-compagnie-des-autobus-de-monaco_0-10", "name": "PLACE DU CASINO", "detail": "Monaco · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "mc-horaires-reseau-urbain-compagnie-des-autobus-de-monaco_0-10",
        now: "2026-12-05T05:57:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "1", "headsign": "SAINT-ROMAN", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:58:00Z", "scheduledDeparture": "2026-12-05T05:58:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "1", "headsign": "SAINT-ROMAN", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T06:23:00Z", "scheduledDeparture": "2026-12-05T06:23:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "6", "headsign": "LARVOTTO", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T06:28:00Z", "scheduledDeparture": "2026-12-05T06:28:00Z"}}
        ] }]],
        expect: [
            {"line": "1", "direction": "SAINT-ROMAN", "mode": "bus", "time": 1796450280000, "plannedTime": 1796450280000, "realtime": false, "platform": ""},
            {"line": "1", "direction": "SAINT-ROMAN", "mode": "bus", "time": 1796451780000, "plannedTime": 1796451780000, "realtime": false, "platform": ""},
            {"line": "6", "direction": "LARVOTTO", "mode": "bus", "time": 1796452080000, "plannedTime": 1796452080000, "realtime": false, "platform": ""}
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
