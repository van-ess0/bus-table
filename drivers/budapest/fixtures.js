.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Deák Ferenc tér",
        replies: [[200, [
            {"type": "STOP", "id": "hu-bkk_CSF00954", "name": "Deák Ferenc tér", "lat": 47.49769, "lon": 19.054462, "modes": ["SUBWAY", "TRAM", "BUS"], "areas": [{"name": "Budapest", "default": true}]},
            {"type": "STOP", "id": "hu-bkk_F00980", "name": "Hild tér (Deák Ferenc tér M)", "lat": 47.498646, "lon": 19.051535, "modes": ["BUS"], "areas": [{"name": "Budapest", "default": true}]}
        ]]],
        expect: [
            {"id": "hu-bkk_CSF00954", "name": "Deák Ferenc tér", "detail": "Budapest · subway, tram, bus"},
            {"id": "hu-bkk_F00980", "name": "Hild tér (Deák Ferenc tér M)", "detail": "Budapest · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "hu-bkk_CSF00954",
        now: "2026-12-04T23:21:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "100E", "headsign": "Liszt Ferenc Airport 2 [Elsőajtós]", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "Újpest-központ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "47", "headsign": "KOCSISZÍNBE  Budafok kocsiszín", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:24:00Z", "scheduledDeparture": "2026-12-04T23:24:00Z"}}
        ] }]],
        expect: [
            {"line": "100E", "direction": "Liszt Ferenc Airport 2 [Elsőajtós]", "mode": "bus", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": true, "platform": ""},
            {"line": "M3", "direction": "Újpest-központ", "mode": "subway", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""},
            {"line": "47", "direction": "KOCSISZÍNBE  Budafok kocsiszín", "mode": "tram", "time": 1796426640000, "plannedTime": 1796426640000, "realtime": false, "platform": ""}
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
