.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "De Brouckère",
        replies: [[200, [
            {"type": "STOP", "id": "be-stib_6", "name": "De Brouckère", "lat": 50.849819999999994, "lon": 4.352485999999999, "modes": ["SUBWAY", "TRAM", "BUS"], "areas": [{"name": "Bruxelles - Brussel", "default": true}]},
            {"type": "STOP", "id": "be-delijn_delijn:s-brusseldebrouckre", "name": "Brussel De Brouckère", "lat": 50.852036, "lon": 4.351025, "modes": ["BUS"], "areas": [{"name": "Bruxelles - Brussel", "default": true}]}
        ]]],
        expect: [
            {"id": "be-stib_6", "name": "De Brouckère", "detail": "Bruxelles - Brussel · subway, tram, bus"},
            {"id": "be-delijn_delijn:s-brusseldebrouckre", "name": "Brussel De Brouckère", "detail": "Bruxelles - Brussel · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "be-stib_6",
        now: "2026-12-04T23:21:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": false, "displayName": "5", "headsign": "HERRMANN-DEBROUX", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "TRAM", "realTime": false, "displayName": "4", "headsign": "GARE DU MIDI", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:23:00Z", "scheduledDeparture": "2026-12-04T23:23:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "1", "headsign": "ERASME", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:24:00Z", "scheduledDeparture": "2026-12-04T23:24:00Z"}}
        ] }]],
        expect: [
            {"line": "5", "direction": "HERRMANN-DEBROUX", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": false, "platform": ""},
            {"line": "4", "direction": "GARE DU MIDI", "mode": "tram", "time": 1796426580000, "plannedTime": 1796426580000, "realtime": false, "platform": ""},
            {"line": "1", "direction": "ERASME", "mode": "subway", "time": 1796426640000, "plannedTime": 1796426640000, "realtime": false, "platform": ""}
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
