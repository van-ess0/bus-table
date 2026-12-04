.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Châtelet",
        replies: [[200, [
            {"type": "STOP", "id": "fr-reseau-urbain-et-interurbain-dile-de-france-mobilites_IDFM:71264", "name": "Châtelet", "lat": 48.858353, "lon": 2.348491, "modes": ["SUBWAY", "BUS"], "areas": [{"name": "Paris", "default": true}]},
            {"type": "STOP", "id": "fr-reseau-urbain-et-interurbain-dile-de-france-mobilites_IDFM:474151", "name": "Châtelet - Les Halles", "lat": 48.861743999999995, "lon": 2.3469765, "modes": ["REGIONAL_RAIL"], "areas": [{"name": "Paris", "default": true}]}
        ]]],
        expect: [
            {"id": "fr-reseau-urbain-et-interurbain-dile-de-france-mobilites_IDFM:71264", "name": "Châtelet", "detail": "Paris · subway, bus"},
            {"id": "fr-reseau-urbain-et-interurbain-dile-de-france-mobilites_IDFM:474151", "name": "Châtelet - Les Halles", "detail": "Paris · train"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "fr-reseau-urbain-et-interurbain-dile-de-france-mobilites_IDFM:71264",
        now: "2026-12-04T23:21:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": true, "displayName": "11", "headsign": "Rosny-Bois-Perrier", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "SUBWAY", "realTime": true, "displayName": "14", "headsign": "Saint-Denis - Pleyel", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "21", "headsign": "Stade Charléty - Porte de Gentilly", "cancelled": true, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}}
        ] }]],
        expect: [
            {"line": "11", "direction": "Rosny-Bois-Perrier", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": true, "platform": ""},
            {"line": "14", "direction": "Saint-Denis - Pleyel", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": true, "platform": ""},
            {"line": "21", "direction": "Stade Charléty - Porte de Gentilly", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""}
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
