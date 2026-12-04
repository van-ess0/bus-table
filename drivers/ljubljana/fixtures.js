.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Bavarski dvor",
        replies: [[200, [
            {"type": "STOP", "id": "si-lpp_295616c0-387b-4f60-a337-7743cd6be04e", "name": "Bavarski dvor", "lat": 46.05621, "lon": 14.505406000000002, "modes": ["BUS"], "areas": [{"name": "Ljubljana", "default": true}]},
            {"type": "STOP", "id": "si-lpp_295616c0-387b-4f60-a337-7743cd6be04e", "name": "Bavarski dvor", "lat": 46.05621, "lon": 14.505406000000002, "modes": ["BUS"], "areas": [{"name": "Ljubljana", "default": true}]}
        ]]],
        expect: [
            {"id": "si-lpp_295616c0-387b-4f60-a337-7743cd6be04e", "name": "Bavarski dvor", "detail": "Ljubljana · bus"},
            {"id": "si-lpp_295616c0-387b-4f60-a337-7743cd6be04e", "name": "Bavarski dvor", "detail": "Ljubljana · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "si-lpp_295616c0-387b-4f60-a337-7743cd6be04e",
        now: "2026-12-05T03:14:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "11B", "headsign": "ZALOG - BEŽIGRAD (ŽELEZNA)", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:15:00Z", "scheduledDeparture": "2026-12-05T03:15:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "N3", "headsign": "BAVARSKI DVOR - RUDNIK", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:30:00Z", "scheduledDeparture": "2026-12-05T03:30:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "11B", "headsign": "BEŽIGRAD (ŽELEZNA) - ZALOG", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T03:30:00Z", "scheduledDeparture": "2026-12-05T03:30:00Z"}}
        ] }]],
        expect: [
            {"line": "11B", "direction": "ZALOG - BEŽIGRAD (ŽELEZNA)", "mode": "bus", "time": 1796440500000, "plannedTime": 1796440500000, "realtime": false, "platform": ""},
            {"line": "N3", "direction": "BAVARSKI DVOR - RUDNIK", "mode": "bus", "time": 1796441400000, "plannedTime": 1796441400000, "realtime": false, "platform": ""},
            {"line": "11B", "direction": "BEŽIGRAD (ŽELEZNA) - ZALOG", "mode": "bus", "time": 1796441400000, "plannedTime": 1796441400000, "realtime": false, "platform": ""}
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
