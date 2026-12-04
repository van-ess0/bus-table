.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Solomou",
        replies: [[200, [
            {"type": "STOP", "id": "cy-NPT_2833", "name": "Dimokratias - Solomou", "lat": 35.10261500000001, "lon": 33.289210000000004, "modes": ["BUS"], "areas": [{"name": "Συνοικισμός Ανθούπολης", "default": true}]},
            {"type": "STOP", "id": "cy-NPT_3138", "name": "Larnakos - Dionysiou Solomou", "lat": 35.16078, "lon": 33.38721999999999, "modes": ["BUS"], "areas": [{"name": "Αγλαντζιά", "default": true}]}
        ]]],
        expect: [
            {"id": "cy-NPT_2833", "name": "Dimokratias - Solomou", "detail": "Συνοικισμός Ανθούπολης · bus"},
            {"id": "cy-NPT_3138", "name": "Larnakos - Dionysiou Solomou", "detail": "Αγλαντζιά · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "cy-NPT_2833",
        now: "2026-12-05T03:29:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "17", "headsign": "Tassos Papadopoul", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:30:00Z", "scheduledDeparture": "2026-12-05T03:30:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "17", "headsign": "Tassos Papadopoul", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T04:30:00Z", "scheduledDeparture": "2026-12-05T04:30:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "17", "headsign": "Tassos Papadopoul", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T05:30:00Z", "scheduledDeparture": "2026-12-05T05:30:00Z"}}
        ] }]],
        expect: [
            {"line": "17", "direction": "Tassos Papadopoul", "mode": "bus", "time": 1796441400000, "plannedTime": 1796441400000, "realtime": false, "platform": ""},
            {"line": "17", "direction": "Tassos Papadopoul", "mode": "bus", "time": 1796445000000, "plannedTime": 1796445000000, "realtime": false, "platform": ""},
            {"line": "17", "direction": "Tassos Papadopoul", "mode": "bus", "time": 1796448600000, "plannedTime": 1796448600000, "realtime": false, "platform": ""}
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
