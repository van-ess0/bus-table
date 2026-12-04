.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Trg bana",
        replies: [[200, [
            {"type": "STOP", "id": "hr-zet_106", "name": "Trg bana J. Jelačića", "lat": 45.81296, "lon": 15.976898, "modes": ["TRAM", "BUS"], "areas": [{"name": "Zagreb", "default": true}]},
            {"type": "STOP", "id": "hr-zet_106", "name": "Trg bana J. Jelačića", "lat": 45.81296, "lon": 15.976898, "modes": ["TRAM", "BUS"], "areas": [{"name": "Zagreb", "default": true}]}
        ]]],
        expect: [
            {"id": "hr-zet_106", "name": "Trg bana J. Jelačića", "detail": "Zagreb · tram, bus"},
            {"id": "hr-zet_106", "name": "Trg bana J. Jelačića", "detail": "Zagreb · tram, bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "hr-zet_106",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "TRAM", "realTime": false, "displayName": "31", "headsign": "Savski most", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "TRAM", "realTime": true, "displayName": "11", "headsign": "Spr. Trešnj.", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:26:00Z", "scheduledDeparture": "2026-12-04T23:28:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "6", "headsign": "Spr.Dubrava", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:27:00Z", "scheduledDeparture": "2026-12-04T23:27:00Z"}}
        ] }]],
        expect: [
            {"line": "31", "direction": "Savski most", "mode": "tram", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""},
            {"line": "11", "direction": "Spr. Trešnj.", "mode": "tram", "time": 1796426760000, "plannedTime": 1796426880000, "realtime": true, "platform": ""},
            {"line": "6", "direction": "Spr.Dubrava", "mode": "tram", "time": 1796426820000, "plannedTime": 1796426820000, "realtime": false, "platform": ""}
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
