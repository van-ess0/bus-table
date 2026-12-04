.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Hlavná stanica",
        replies: [[200, [
            {"type": "STOP", "id": "sk-Bratislava_000000009300001", "name": "Hlavná stanica", "lat": 48.157543, "lon": 17.106771000000002, "modes": ["TRAM", "BUS"], "areas": [{"name": "okres Bratislava I", "default": true}]},
            {"type": "STOP", "id": "ch-opentransportdataswiss27_Parent5613206", "name": "Bratislava hlavna stanica", "lat": 48.158913000000005, "lon": 17.106464000000003, "modes": ["LONG_DISTANCE"], "areas": [{"name": "okres Bratislava I", "default": true}]}
        ]]],
        expect: [
            {"id": "sk-Bratislava_000000009300001", "name": "Hlavná stanica", "detail": "okres Bratislava I · tram, bus"},
            {"id": "ch-opentransportdataswiss27_Parent5613206", "name": "Bratislava hlavna stanica", "detail": "okres Bratislava I · train"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "sk-Bratislava_000000009300001",
        now: "2026-12-04T23:29:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "N21", "headsign": "Štefana Králika", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:30:00Z", "scheduledDeparture": "2026-12-04T23:30:00Z", "track": "D"}},
            {"mode": "BUS", "realTime": false, "displayName": "N29", "headsign": "Hrad Devín", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:30:00Z", "scheduledDeparture": "2026-12-04T23:30:00Z", "track": "D"}},
            {"mode": "BUS", "realTime": false, "displayName": "N31", "headsign": "Cintorín Slávičie", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:30:00Z", "scheduledDeparture": "2026-12-04T23:30:00Z", "track": "F"}}
        ] }]],
        expect: [
            {"line": "N21", "direction": "Štefana Králika", "mode": "bus", "time": 1796427000000, "plannedTime": 1796427000000, "realtime": false, "platform": "D"},
            {"line": "N29", "direction": "Hrad Devín", "mode": "bus", "time": 1796427000000, "plannedTime": 1796427000000, "realtime": false, "platform": "D"},
            {"line": "N31", "direction": "Cintorín Slávičie", "mode": "bus", "time": 1796427000000, "plannedTime": 1796427000000, "realtime": false, "platform": "F"}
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
