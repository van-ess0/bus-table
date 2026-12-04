.pragma library

// Replies of api.transitous.org recorded in December 2026, trimmed. They are
// short excerpts of transit data under the terms of its providers.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "Σύνταγμα",
        replies: [[200, [
            {"type": "STOP", "id": "gr-Athens-Rail_Navitia:233", "name": "ΣΥΝΤΑΓΜΑ", "lat": 37.975098, "lon": 23.735738999999995, "modes": ["SUBWAY", "BUS"], "areas": [{"name": "Δήμος Αθηναίων", "default": true}]},
            {"type": "STOP", "id": "gr-Athens-Rail_Navitia:239", "name": "Σύνταγμα (Κέντρο)", "lat": 37.97451, "lon": 23.735288999999998, "modes": ["TRAM"], "areas": [{"name": "Δήμος Αθηναίων", "default": true}]}
        ]]],
        expect: [
            {"id": "gr-Athens-Rail_Navitia:233", "name": "ΣΥΝΤΑΓΜΑ", "detail": "Δήμος Αθηναίων · subway, bus"},
            {"id": "gr-Athens-Rail_Navitia:239", "name": "Σύνταγμα (Κέντρο)", "detail": "Δήμος Αθηναίων · tram"}
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "gr-Athens-Rail_Navitia:233",
        now: "2026-12-04T23:24:00Z",
        replies: [[200, { stopTimes: [
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "Δ. ΠΛΑΚΕΝΤΙΑΣ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:25:00Z", "scheduledDeparture": "2026-12-04T23:25:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "ΔΗΜΟΤΙΚΟ ΘΕΑΤΡΟ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:25:00Z", "scheduledDeparture": "2026-12-04T23:25:00Z"}},
            {"mode": "SUBWAY", "realTime": false, "displayName": "M3", "headsign": "ΔΗΜΟΤΙΚΟ ΘΕΑΤΡΟ", "cancelled": false, "tripCancelled": false, "place": {"departure": "2026-12-04T23:27:00Z", "scheduledDeparture": "2026-12-04T23:27:00Z"}}
        ] }]],
        expect: [
            {"line": "M3", "direction": "Δ. ΠΛΑΚΕΝΤΙΑΣ", "mode": "subway", "time": 1796426700000, "plannedTime": 1796426700000, "realtime": false, "platform": ""},
            {"line": "M3", "direction": "ΔΗΜΟΤΙΚΟ ΘΕΑΤΡΟ", "mode": "subway", "time": 1796426700000, "plannedTime": 1796426700000, "realtime": false, "platform": ""},
            {"line": "M3", "direction": "ΔΗΜΟΤΙΚΟ ΘΕΑΤΡΟ", "mode": "subway", "time": 1796426820000, "plannedTime": 1796426820000, "realtime": false, "platform": ""}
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
