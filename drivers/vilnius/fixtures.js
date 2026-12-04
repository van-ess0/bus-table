.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Stotis",
        replies: [[200, [
            {"type": "STOP", "id": "lt-vilnius_16581", "name": "Stotis", "lat": 54.671910000000004, "lon": 25.283379999999998, "modes": ["BUS"], "areas": [{"name": "Vilnius", "default": true}]},
            {"type": "STOP", "id": "lt-visimarsrutai_53_0530p", "name": "Stotis (P)", "lat": 54.6712, "lon": 25.285189999999997, "modes": ["BUS"], "areas": [{"name": "Vilnius", "default": true}]}
        ]]],
        expect: [
            {"id": "lt-vilnius_16581", "name": "Stotis", "detail": "Vilnius · bus"},
            {"id": "lt-visimarsrutai_53_0530p", "name": "Stotis (P)", "detail": "Vilnius · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "lt-vilnius_16581",
        now: "2026-12-04T23:36:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "N8", "headsign": "Oro uostas", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:37:00Z", "scheduledDeparture": "2026-12-04T23:37:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "N8", "headsign": "Centras", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:39:00Z", "scheduledDeparture": "2026-12-04T23:39:00Z", "track": "A"}},
            {"mode": "BUS", "realTime": true, "displayName": "N8", "headsign": "Oro uostas", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T00:07:00Z", "scheduledDeparture": "2026-12-05T00:07:00Z"}}
        ] }]],
        expect: [
            {"line": "N8", "direction": "Oro uostas", "mode": "bus", "time": 1796427420000, "plannedTime": 1796427420000, "realtime": true, "platform": ""},
            {"line": "N8", "direction": "Centras", "mode": "bus", "time": 1796427540000, "plannedTime": 1796427540000, "realtime": true, "platform": "A"},
            {"line": "N8", "direction": "Oro uostas", "mode": "bus", "time": 1796429220000, "plannedTime": 1796429220000, "realtime": true, "platform": ""}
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
