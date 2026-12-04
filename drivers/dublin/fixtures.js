.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Dame Street",
        replies: [[200, [
            {"type": "STOP", "id": "ie-transport-for-ireland_8220DB001934", "name": "Dame Street", "lat": 53.344116, "lon": -6.265524999999999, "modes": ["BUS"], "areas": [{"name": "Dublin", "default": true}]},
            {"type": "STOP", "id": "ie-transport-for-ireland_8220DB001941", "name": "James's Street", "lat": 53.343346, "lon": -6.289181, "modes": ["BUS"], "areas": [{"name": "Dublin", "default": true}]}
        ]]],
        expect: [
            {"id": "ie-transport-for-ireland_8220DB001934", "name": "Dame Street", "detail": "Dublin · bus"},
            {"id": "ie-transport-for-ireland_8220DB001941", "name": "James's Street", "detail": "Dublin · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ie-transport-for-ireland_8220DB001934",
        now: "2026-12-04T23:35:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "150", "headsign": "Limekiln Avenue", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:36:00Z", "scheduledDeparture": "2026-12-04T23:36:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "77A", "headsign": "Citywest", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:36:00Z", "scheduledDeparture": "2026-12-04T23:36:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "151", "headsign": "Foxborough", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:37:00Z", "scheduledDeparture": "2026-12-04T23:37:00Z"}}
        ] }]],
        expect: [
            {"line": "150", "direction": "Limekiln Avenue", "mode": "bus", "time": 1796427360000, "plannedTime": 1796427360000, "realtime": true, "platform": ""},
            {"line": "77A", "direction": "Citywest", "mode": "bus", "time": 1796427360000, "plannedTime": 1796427360000, "realtime": true, "platform": ""},
            {"line": "151", "direction": "Foxborough", "mode": "bus", "time": 1796427420000, "plannedTime": 1796427420000, "realtime": true, "platform": ""}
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
