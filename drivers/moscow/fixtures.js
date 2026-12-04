.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Киевский вокзал",
        replies: [[200, [
            {"type": "STOP", "id": "ru-Московский-транспорт---Moscow-Transport_1002227", "name": "Киевский вокзал", "lat": 55.743843, "lon": 37.56815000000001, "modes": ["BUS"], "areas": [{"name": "район Дорогомилово", "default": true}]},
            {"type": "STOP", "id": "ru-Московский-транспорт---Moscow-Transport_1001795", "name": "Белорусский вокзал", "lat": 55.77635000000001, "lon": 37.583435, "modes": ["TRAM", "BUS"], "areas": [{"name": "Тверской район", "default": true}]}
        ]]],
        expect: [
            {"id": "ru-Московский-транспорт---Moscow-Transport_1002227", "name": "Киевский вокзал", "detail": "район Дорогомилово · bus"},
            {"id": "ru-Московский-транспорт---Moscow-Transport_1001795", "name": "Белорусский вокзал", "detail": "Тверской район · tram, bus"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "ru-Московский-транспорт---Moscow-Transport_1002227",
        now: "2026-12-05T02:13:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "BUS", "realTime": false, "displayName": "119", "headsign": "Метро «Нагорная»", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:14:00Z", "scheduledDeparture": "2026-12-05T02:14:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "474", "headsign": "Матвеевское", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:31:00Z", "scheduledDeparture": "2026-12-05T02:31:00Z"}},
            {"mode": "BUS", "realTime": false, "displayName": "474", "headsign": "Матвеевское", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-05T02:32:00Z", "scheduledDeparture": "2026-12-05T02:32:00Z"}}
        ] }]],
        expect: [
            {"line": "119", "direction": "Метро «Нагорная»", "mode": "bus", "time": 1796436840000, "plannedTime": 1796436840000, "realtime": false, "platform": ""},
            {"line": "474", "direction": "Матвеевское", "mode": "bus", "time": 1796437860000, "plannedTime": 1796437860000, "realtime": false, "platform": ""},
            {"line": "474", "direction": "Матвеевское", "mode": "bus", "time": 1796437920000, "plannedTime": 1796437920000, "realtime": false, "platform": ""}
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
