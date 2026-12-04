.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Trg Republike",
        replies: [[200, [
            {"type": "STOP", "id": "rs-Beograd_20193", "name": "Trg Republike", "lat": 44.81702399999999, "lon": 20.45983, "modes": ["BUS"], "areas": [{"name": "Градска општина Стари град", "default": true}]},
            {"type": "STOP", "id": "rs-Beograd_20193", "name": "Trg Republike", "lat": 44.81702399999999, "lon": 20.45983, "modes": ["BUS"], "areas": [{"name": "Градска општина Стари град", "default": true}]}
        ]]],
        expect: [
            {"id": "rs-Beograd_20193", "name": "Trg Republike", "detail": "Градска општина Стари град · bus"},
            {"id": "rs-Beograd_20193", "name": "Trg Republike", "detail": "Градска општина Стари град · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "rs-Beograd_20193",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "28", "headsign": "Studentski trg", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "29", "headsign": "Studentski trg", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:28:00Z", "scheduledDeparture": "2026-12-04T23:28:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "31", "headsign": "Studentski trg", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:28:00Z", "scheduledDeparture": "2026-12-04T23:28:00Z"}}
        ] }]],
        expect: [
            {"line": "28", "direction": "Studentski trg", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""},
            {"line": "29", "direction": "Studentski trg", "mode": "bus", "time": 1796426880000, "plannedTime": 1796426880000, "realtime": false, "platform": ""},
            {"line": "31", "direction": "Studentski trg", "mode": "bus", "time": 1796426880000, "plannedTime": 1796426880000, "realtime": false, "platform": ""}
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
