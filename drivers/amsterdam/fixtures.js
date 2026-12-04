.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Centraal Station",
        replies: [[200, [
            {"type": "STOP", "id": "de-DELFI_000008400058", "name": "Amsterdam, Centraal Station", "lat": 52.37919, "lon": 4.899431, "modes": ["HIGHSPEED_RAIL", "LONG_DISTANCE", "NIGHT_RAIL", "REGIONAL_RAIL", "SUBWAY", "TRAM", "BUS"], "areas": [{"name": "Amsterdam", "default": true}]},
            {"type": "STOP", "id": "eu-flixbus_dcbc54e2-9603-11e6-9066-549f350fcb0c", "name": "Amsterdam, Centraal Station", "lat": 52.379337, "lon": 4.901522000000001, "modes": ["COACH", "FERRY"], "areas": [{"name": "Amsterdam", "default": true}]}
        ]]],
        expect: [
            {"id": "de-DELFI_000008400058", "name": "Amsterdam, Centraal Station", "detail": "Amsterdam · train, subway, tram, bus"},
            {"id": "eu-flixbus_dcbc54e2-9603-11e6-9066-549f350fcb0c", "name": "Amsterdam, Centraal Station", "detail": "Amsterdam · bus, ferry"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "de-DELFI_000008400058",
        now: "2026-12-04T23:21:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": true, "displayName": "52", "headsign": "Zuid", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "TRAM", "realTime": true, "displayName": "17", "headsign": "Osdorp Dijkgraafplein", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z", "track": "B2"}},
            {"mode": "BUS", "realTime": false, "displayName": "22", "headsign": "Station Sloterdijk", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z", "track": "J"}}
        ] }]],
        expect: [
            {"line": "52", "direction": "Zuid", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": true, "platform": ""},
            {"line": "17", "direction": "Osdorp Dijkgraafplein", "mode": "tram", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": true, "platform": "B2"},
            {"line": "22", "direction": "Station Sloterdijk", "mode": "bus", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": "J"}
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
