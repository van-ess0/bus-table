.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Marquês de Pombal",
        replies: [[200, [
            {"type": "STOP", "id": "pt-Metro-Lisboa_MP", "name": "Marquês de Pombal", "lat": 38.72488, "lon": -9.150807, "modes": ["SUBWAY", "BUS"], "areas": [{"name": "Santo António", "default": true}]},
            {"type": "STOP", "id": "pt-Carris-Metropolitana_360033", "name": "Marquês de Pombal (Metro) P6", "lat": 38.725880000000004, "lon": -9.151314999999999, "modes": ["BUS"], "areas": [{"name": "Avenidas Novas", "default": true}]}
        ]]],
        expect: [
            {"id": "pt-Metro-Lisboa_MP", "name": "Marquês de Pombal", "detail": "Santo António · subway, bus"},
            {"id": "pt-Carris-Metropolitana_360033", "name": "Marquês de Pombal (Metro) P6", "detail": "Avenidas Novas · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "pt-Metro-Lisboa_MP",
        now: "2026-12-04T23:22:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": true, "displayName": "748", "headsign": "Marquês Pombal", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "BUS", "realTime": true, "displayName": "746", "headsign": "Marquês Pombal", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:28:00Z", "scheduledDeparture": "2026-12-04T23:24:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "Az", "headsign": "Santa Apolónia", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:29:00Z", "scheduledDeparture": "2026-12-04T23:29:00Z"}}
        ] }]],
        expect: [
            {"line": "748", "direction": "Marquês Pombal", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": true, "platform": ""},
            {"line": "746", "direction": "Marquês Pombal", "mode": "bus", "time": 1796426880000, "plannedTime": 1796426640000, "realtime": true, "platform": ""},
            {"line": "Az", "direction": "Santa Apolónia", "mode": "subway", "time": 1796426940000, "plannedTime": 1796426940000, "realtime": false, "platform": ""}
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
