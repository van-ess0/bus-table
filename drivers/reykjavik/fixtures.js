.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Lækjartorg",
        replies: [[200, [
            {"type": "STOP", "id": "is-straeto_90000055", "name": "Lækjartorg A", "lat": 64.14747, "lon": -21.936231999999997, "modes": ["BUS"], "areas": [{"name": "Reykjavíkurborg", "default": true}]},
            {"type": "STOP", "id": "is-straeto_14001561", "name": "Lækjargata", "lat": 64.06729000000001, "lon": -21.947193, "modes": ["BUS"], "areas": [{"name": "Hafnarfjarðarkaupstaður", "default": true}]}
        ]]],
        expect: [
            {"id": "is-straeto_90000055", "name": "Lækjartorg A", "detail": "Reykjavíkurborg · bus"},
            {"id": "is-straeto_14001561", "name": "Lækjargata", "detail": "Hafnarfjarðarkaupstaður · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "is-straeto_90000055",
        now: "2026-12-04T23:25:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "13", "headsign": "Eiðisgrandi", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:26:00Z", "scheduledDeparture": "2026-12-04T23:26:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "12", "headsign": "Mjódd/Ártún", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:27:00Z", "scheduledDeparture": "2026-12-04T23:27:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "3", "headsign": "Sel/Fell", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:28:00Z", "scheduledDeparture": "2026-12-04T23:28:00Z"}}
        ] }]],
        expect: [
            {"line": "13", "direction": "Eiðisgrandi", "mode": "bus", "time": 1796426760000, "plannedTime": 1796426760000, "realtime": true, "platform": ""},
            {"line": "12", "direction": "Mjódd/Ártún", "mode": "bus", "time": 1796426820000, "plannedTime": 1796426820000, "realtime": true, "platform": ""},
            {"line": "3", "direction": "Sel/Fell", "mode": "bus", "time": 1796426880000, "plannedTime": 1796426880000, "realtime": true, "platform": ""}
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
