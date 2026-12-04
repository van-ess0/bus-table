.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Stefan cel Mare",
        replies: [[200, [
            {"type": "STOP", "id": "md-Chișinău_234", "name": "bd. Ștefan cel Mare și Sfânt", "lat": 47.016276999999995, "lon": 28.846248999999997, "modes": ["BUS"], "areas": [{"name": "Chișinău", "default": true}]},
            {"type": "STOP", "id": "md-Chișinău_101", "name": "bd. Ștefan cel Mare și Sfânt", "lat": 47.024353000000005, "lon": 28.834904000000005, "modes": ["BUS"], "areas": [{"name": "Chișinău", "default": true}]}
        ]]],
        expect: [
            {"id": "md-Chișinău_234", "name": "bd. Ștefan cel Mare și Sfânt", "detail": "Chișinău · bus"},
            {"id": "md-Chișinău_101", "name": "bd. Ștefan cel Mare și Sfânt", "detail": "Chișinău · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "md-Chișinău_234",
        now: "2026-12-05T03:42:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "9", "headsign": "Schinoasa", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:43:00Z", "scheduledDeparture": "2026-12-05T03:43:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "13", "headsign": "str. V.Dokuceaev", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:54:00Z", "scheduledDeparture": "2026-12-05T03:54:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "9", "headsign": "Schinoasa", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T04:05:00Z", "scheduledDeparture": "2026-12-05T04:05:00Z"}}
        ] }]],
        expect: [
            {"line": "9", "direction": "Schinoasa", "mode": "bus", "time": 1796442180000, "plannedTime": 1796442180000, "realtime": false, "platform": ""},
            {"line": "13", "direction": "str. V.Dokuceaev", "mode": "bus", "time": 1796442840000, "plannedTime": 1796442840000, "realtime": false, "platform": ""},
            {"line": "9", "direction": "Schinoasa", "mode": "bus", "time": 1796443500000, "plannedTime": 1796443500000, "realtime": false, "platform": ""}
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
