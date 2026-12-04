.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Rådhuspladsen",
        replies: [[200, [
            {"type": "STOP", "id": "dk-rejseplanen_000008603331", "name": "Rådhuspladsen St. (Metro)", "lat": 55.67631000000001, "lon": 12.568785, "modes": ["SUBWAY"], "areas": [{"name": "Københavns Kommune", "default": true}]},
            {"type": "STOP", "id": "dk-rejseplanen_000000000718", "name": "Rådhuspladsen St. (Vesterbrogade)", "lat": 55.675484, "lon": 12.56686, "modes": ["BUS"], "areas": [{"name": "Københavns Kommune", "default": true}]}
        ]]],
        expect: [
            {"id": "dk-rejseplanen_000008603331", "name": "Rådhuspladsen St. (Metro)", "detail": "Københavns Kommune · subway"},
            {"id": "dk-rejseplanen_000000000718", "name": "Rådhuspladsen St. (Vesterbrogade)", "detail": "Københavns Kommune · bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "dk-rejseplanen_000008603331",
        now: "2026-12-04T23:21:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "via København H", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M4", "headsign": "Orientkaj St. (Metro)", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:22:00Z", "scheduledDeparture": "2026-12-04T23:22:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "via Kongens Nytorv", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:25:00Z", "scheduledDeparture": "2026-12-04T23:25:00Z"}}
        ] }]],
        expect: [
            {"line": "M3", "direction": "via København H", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": false, "platform": ""},
            {"line": "M4", "direction": "Orientkaj St. (Metro)", "mode": "subway", "time": 1796426520000, "plannedTime": 1796426520000, "realtime": false, "platform": ""},
            {"line": "M3", "direction": "via Kongens Nytorv", "mode": "subway", "time": 1796426700000, "plannedTime": 1796426700000, "realtime": false, "platform": ""}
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
