.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Bulevar",
        replies: [[200, [
            {"type": "STOP", "id": "me-podgorica_501", "name": "Bulevar 21. maj (B)", "lat": 42.416737, "lon": 19.207708, "modes": ["BUS"], "areas": [{"name": "Podgorica", "default": true}]},
            {"type": "STOP", "id": "me-podgorica_501", "name": "Bulevar 21. maj (A)", "lat": 42.416737, "lon": 19.207708, "modes": ["BUS"], "areas": [{"name": "Podgorica", "default": true}]}
        ]]],
        expect: [
            {"id": "me-podgorica_501", "name": "Bulevar 21. maj (B)", "detail": "Podgorica · bus"},
            {"id": "me-podgorica_501", "name": "Bulevar 21. maj (A)", "detail": "Podgorica · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "me-podgorica_501",
        now: "2026-12-05T05:05:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "20", "headsign": "Kokoti – Rogami", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:06:00Z", "scheduledDeparture": "2026-12-05T05:06:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "55", "headsign": "Grbavci – Trg Golootačkih žrtava", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:12:00Z", "scheduledDeparture": "2026-12-05T05:12:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "20", "headsign": "Rogami – Kokoti", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:27:00Z", "scheduledDeparture": "2026-12-05T05:27:00Z"}}
        ] }]],
        expect: [
            {"line": "20", "direction": "Kokoti – Rogami", "mode": "bus", "time": 1796447160000, "plannedTime": 1796447160000, "realtime": false, "platform": ""},
            {"line": "55", "direction": "Grbavci – Trg Golootačkih žrtava", "mode": "bus", "time": 1796447520000, "plannedTime": 1796447520000, "realtime": false, "platform": ""},
            {"line": "20", "direction": "Rogami – Kokoti", "mode": "bus", "time": 1796448420000, "plannedTime": 1796448420000, "realtime": false, "platform": ""}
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
