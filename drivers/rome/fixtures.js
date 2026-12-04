.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Termini",
        replies: [[200, [
            {"type": "STOP", "id": "it-Lazio-Rome_AD12", "name": "Termini", "lat": 41.900966999999994, "lon": 12.499870999999999, "modes": ["SUBWAY"], "areas": [{"name": "Roma", "default": true}]},
            {"type": "STOP", "id": "it-trenitalia_08409:station", "name": "Roma Termini", "lat": 41.900503, "lon": 12.502027, "modes": ["HIGHSPEED_RAIL", "LONG_DISTANCE", "NIGHT_RAIL", "REGIONAL_RAIL", "BUS"], "areas": [{"name": "Roma", "default": true}]}
        ]]],
        expect: [
            {"id": "it-Lazio-Rome_AD12", "name": "Termini", "detail": "Roma · subway"},
            {"id": "it-trenitalia_08409:station", "name": "Roma Termini", "detail": "Roma · train, bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "it-Lazio-Rome_AD12",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": false, "displayName": "MEB1", "headsign": "JONIO (MB1)", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "MEA", "headsign": "ANAGNINA (MA)", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:24:00Z", "scheduledDeparture": "2026-12-04T23:24:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "MEB1", "headsign": "LAURENTINA (MB)", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:24:00Z", "scheduledDeparture": "2026-12-04T23:24:00Z"}}
        ] }]],
        expect: [
            {"line": "MEB1", "direction": "JONIO (MB1)", "mode": "subway", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""},
            {"line": "MEA", "direction": "ANAGNINA (MA)", "mode": "subway", "time": 1796426640000, "plannedTime": 1796426640000, "realtime": false, "platform": ""},
            {"line": "MEB1", "direction": "LAURENTINA (MB)", "mode": "subway", "time": 1796426640000, "plannedTime": 1796426640000, "realtime": false, "platform": ""}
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
