.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Дарницький",
        replies: [[200, [
            {"type": "STOP", "id": "ua-kyiv_1_446", "name": "Дарницький вокзал", "lat": 50.43047, "lon": 30.647076000000002, "modes": ["TRAM", "BUS"], "areas": [{"name": "Київ", "default": true}]},
            {"type": "STOP", "id": "ua-kyiv_2_238", "name": "Залізн вокзал", "lat": 50.440864999999995, "lon": 30.490128, "modes": ["BUS"], "areas": [{"name": "Київ", "default": true}]}
        ]]],
        expect: [
            {"id": "ua-kyiv_1_446", "name": "Дарницький вокзал", "detail": "Київ · tram, bus"},
            {"id": "ua-kyiv_2_238", "name": "Залізн вокзал", "detail": "Київ · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ua-kyiv_1_446",
        now: "2026-12-04T23:49:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "134Н", "headsign": "Тичини", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:50:00Z", "scheduledDeparture": "2026-12-04T23:50:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "134Н", "headsign": "Тичини", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T00:50:00Z", "scheduledDeparture": "2026-12-05T00:50:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "134Н", "headsign": "Тичини", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T01:50:00Z", "scheduledDeparture": "2026-12-05T01:50:00Z"}}
        ] }]],
        expect: [
            {"line": "134Н", "direction": "Тичини", "mode": "bus", "time": 1796428200000, "plannedTime": 1796428200000, "realtime": false, "platform": ""},
            {"line": "134Н", "direction": "Тичини", "mode": "bus", "time": 1796431800000, "plannedTime": 1796431800000, "realtime": false, "platform": ""},
            {"line": "134Н", "direction": "Тичини", "mode": "bus", "time": 1796435400000, "plannedTime": 1796435400000, "realtime": false, "platform": ""}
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
