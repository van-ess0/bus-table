.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Andorra",
        replies: [[200, [
            {"type": "STOP", "id": "ad-Andorra-Bus_19832", "name": "Ràdio Andorra - 241", "lat": 42.52930500000001, "lon": 1.571243, "modes": ["BUS"], "areas": [{"name": "Encamp", "default": true}]}
        ]]],
        expect: [
            {"id": "ad-Andorra-Bus_19832", "name": "Ràdio Andorra - 241", "detail": "Encamp · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ad-Andorra-Bus_19832",
        now: "2026-12-05T06:07:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "L3", "headsign": "Soldeu", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T06:08:00Z", "scheduledDeparture": "2026-12-05T06:08:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "L3", "headsign": "Andorra La Vella", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T06:16:00Z", "scheduledDeparture": "2026-12-05T06:16:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "L3", "headsign": "Soldeu", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T06:28:00Z", "scheduledDeparture": "2026-12-05T06:28:00Z"}}
        ] }]],
        expect: [
            {"line": "L3", "direction": "Soldeu", "mode": "bus", "time": 1796450880000, "plannedTime": 1796450880000, "realtime": false, "platform": ""},
            {"line": "L3", "direction": "Andorra La Vella", "mode": "bus", "time": 1796451360000, "plannedTime": 1796451360000, "realtime": false, "platform": ""},
            {"line": "L3", "direction": "Soldeu", "mode": "bus", "time": 1796452080000, "plannedTime": 1796452080000, "realtime": false, "platform": ""}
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
