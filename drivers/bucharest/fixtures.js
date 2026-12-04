.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Unirii",
        replies: [[200, [
            {"type": "STOP", "id": "ro-Bucuresti-Ilfov_15100", "name": "Piata Unirii", "lat": 44.42758, "lon": 26.1026, "modes": ["SUBWAY", "TRAM", "BUS"], "areas": [{"name": "București", "default": true}]},
            {"type": "STOP", "id": "ro-Bucuresti-Ilfov_6507", "name": "Bd.Unirii", "lat": 44.425650000000005, "lon": 26.118969000000003, "modes": ["BUS"], "areas": [{"name": "București", "default": true}]}
        ]]],
        expect: [
            {"id": "ro-Bucuresti-Ilfov_15100", "name": "Piata Unirii", "detail": "București · subway, tram, bus"},
            {"id": "ro-Bucuresti-Ilfov_6507", "name": "Bd.Unirii", "detail": "București · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ro-Bucuresti-Ilfov_15100",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "N106", "headsign": "Piata Unirii 2", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "N116", "headsign": "Piata Unirii 2", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:25:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "N119", "headsign": "Piata Unirii 2", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:26:00Z", "scheduledDeparture": "2026-12-04T23:26:00Z"}}
        ] }]],
        expect: [
            {"line": "N106", "direction": "Piata Unirii 2", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": true, "platform": ""},
            {"line": "N116", "direction": "Piata Unirii 2", "mode": "bus", "time": 1796426700000, "plannedTime": 1796426580000, "realtime": true, "platform": ""},
            {"line": "N119", "direction": "Piata Unirii 2", "mode": "bus", "time": 1796426760000, "plannedTime": 1796426760000, "realtime": true, "platform": ""}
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
