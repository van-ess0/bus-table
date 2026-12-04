.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Сердика",
        replies: [[200, [
            {"type": "STOP", "id": "bg-sofia_M7St", "name": "СЕРДИКА", "lat": 42.697796000000004, "lon": 23.321358000000004, "modes": ["SUBWAY"], "areas": [{"name": "София", "default": true}]},
            {"type": "STOP", "id": "bg-sofia_M208St", "name": "СЕРДИКА II", "lat": 42.69874600000001, "lon": 23.322079, "modes": ["SUBWAY"], "areas": [{"name": "София", "default": true}]}
        ]]],
        expect: [
            {"id": "bg-sofia_M7St", "name": "СЕРДИКА", "detail": "София · subway"},
            {"id": "bg-sofia_M208St", "name": "СЕРДИКА II", "detail": "София · subway"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "bg-sofia_M7St",
        now: "2026-12-05T03:09:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": false, "displayName": "M4", "headsign": "ЛЕТИЩЕ СОФИЯ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:10:00Z", "scheduledDeparture": "2026-12-05T03:10:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M1", "headsign": "БИЗНЕС ПАРК", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:18:00Z", "scheduledDeparture": "2026-12-05T03:18:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M4", "headsign": "ЛЕТИЩЕ СОФИЯ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:27:00Z", "scheduledDeparture": "2026-12-05T03:27:00Z"}}
        ] }]],
        expect: [
            {"line": "M4", "direction": "ЛЕТИЩЕ СОФИЯ", "mode": "subway", "time": 1796440200000, "plannedTime": 1796440200000, "realtime": false, "platform": ""},
            {"line": "M1", "direction": "БИЗНЕС ПАРК", "mode": "subway", "time": 1796440680000, "plannedTime": 1796440680000, "realtime": false, "platform": ""},
            {"line": "M4", "direction": "ЛЕТИЩЕ СОФИЯ", "mode": "subway", "time": 1796441220000, "plannedTime": 1796441220000, "realtime": false, "platform": ""}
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
