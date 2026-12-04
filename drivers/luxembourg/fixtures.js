.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Gare Centrale",
        replies: [[200, [
            {"type": "STOP", "id": "fr-horaires-sncf_FR::LMU:c24c10e0-fa0b-11e9-b755-b1228bd14244:", "name": "Luxembourg, Gare Centrale", "lat": 49.59972200000001, "lon": 6.134722, "modes": ["HIGHSPEED_RAIL", "COACH", "REGIONAL_RAIL", "BUS"], "areas": [{"name": "Luxembourg", "default": true}]},
            {"type": "STOP", "id": "fr-horaires-sncf_FR::LMU:c24c10e0-fa0b-11e9-b755-b1228bd14244:", "name": "Luxembourg Gare Centrale", "lat": 49.59972200000001, "lon": 6.134722, "modes": ["HIGHSPEED_RAIL", "COACH", "REGIONAL_RAIL", "BUS"], "areas": [{"name": "Luxembourg", "default": true}]}
        ]]],
        expect: [
            {"id": "fr-horaires-sncf_FR::LMU:c24c10e0-fa0b-11e9-b755-b1228bd14244:", "name": "Luxembourg, Gare Centrale", "detail": "Luxembourg · train, bus"},
            {"id": "fr-horaires-sncf_FR::LMU:c24c10e0-fa0b-11e9-b755-b1228bd14244:", "name": "Luxembourg Gare Centrale", "detail": "Luxembourg · train, bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "fr-horaires-sncf_FR::LMU:c24c10e0-fa0b-11e9-b755-b1228bd14244:",
        now: "2026-12-05T00:09:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "REGIONAL_RAIL", "realTime": false, "displayName": "RB", "headsign": "Troisvierges, Gare", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T00:10:00Z", "scheduledDeparture": "2026-12-05T00:10:00Z"}},
            {"mode": "REGIONAL_RAIL", "realTime": false, "displayName": "RB", "headsign": "Rodange, Gare", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T00:18:00Z", "scheduledDeparture": "2026-12-05T00:18:00Z"}},
            {"mode": "REGIONAL_RAIL", "realTime": false, "displayName": "RB", "headsign": "Rodange, Gare", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:18:00Z", "scheduledDeparture": "2026-12-05T02:18:00Z"}}
        ] }]],
        expect: [
            {"line": "RB", "direction": "Troisvierges, Gare", "mode": "train", "time": 1796429400000, "plannedTime": 1796429400000, "realtime": false, "platform": ""},
            {"line": "RB", "direction": "Rodange, Gare", "mode": "train", "time": 1796429880000, "plannedTime": 1796429880000, "realtime": false, "platform": ""},
            {"line": "RB", "direction": "Rodange, Gare", "mode": "train", "time": 1796437080000, "plannedTime": 1796437080000, "realtime": false, "platform": ""}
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
