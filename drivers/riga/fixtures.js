.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Centrālā stacija",
        replies: [[200, [
            {"type": "STOP", "id": "lv-pieturas_rs-0077", "name": "Centrālā stacija", "lat": 56.948130000000006, "lon": 24.1213, "modes": ["BUS"], "areas": [{"name": "Rīga", "default": true}]},
            {"type": "STOP", "id": "lt-LTG-Link_Ryga", "name": "Rīgas Centrālā stacija", "lat": 56.9464, "lon": 24.122911000000002, "modes": ["LONG_DISTANCE", "REGIONAL_RAIL"], "areas": [{"name": "Rīga", "default": true}]}
        ]]],
        expect: [
            {"id": "lv-pieturas_rs-0077", "name": "Centrālā stacija", "detail": "Rīga · bus"},
            {"id": "lt-LTG-Link_Ryga", "name": "Rīgas Centrālā stacija", "detail": "Rīga · train"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "lv-pieturas_rs-0077",
        now: "2026-12-05T02:45:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "18", "headsign": "Mežciems", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:46:00Z", "scheduledDeparture": "2026-12-05T02:46:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "22", "headsign": "Lidosta", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:48:00Z", "scheduledDeparture": "2026-12-05T02:48:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "22", "headsign": "Lidosta", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:18:00Z", "scheduledDeparture": "2026-12-05T03:18:00Z"}}
        ] }]],
        expect: [
            {"line": "18", "direction": "Mežciems", "mode": "bus", "time": 1796438760000, "plannedTime": 1796438760000, "realtime": false, "platform": ""},
            {"line": "22", "direction": "Lidosta", "mode": "bus", "time": 1796438880000, "plannedTime": 1796438880000, "realtime": false, "platform": ""},
            {"line": "22", "direction": "Lidosta", "mode": "bus", "time": 1796440680000, "plannedTime": 1796440680000, "realtime": false, "platform": ""}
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
