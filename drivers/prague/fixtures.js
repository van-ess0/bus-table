.pragma library

// The stop list is a trimmed real reply. The departure boards follow the example
// of the Golemio API documentation: they were not recorded from the live service.
var STOPS = { type: "FeatureCollection", features: [
    { properties: { stop_id: "U1040Z1", stop_name: "Anděl", asw_node_id: "1040", routes_names: "4,7,9" } },
    { properties: { stop_id: "U1040Z101", stop_name: "Anděl", asw_node_id: "1040", routes_names: "B" } },
    { properties: { stop_id: "U1000Z1", stop_name: "Letňany", asw_node_id: "1000", routes_names: "195,158" } }
] };

function departure(line, type, headsign, scheduled, predicted, available, canceled) {
    return {
        departure_timestamp: { scheduled: scheduled, predicted: predicted },
        delay: { is_available: available, minutes: available ? 2 : null },
        route: { short_name: line, type: type },
        stop: { id: "U1040Z1P", platform_code: "A" },
        trip: { headsign: headsign, is_canceled: canceled }
    };
}

var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "andel",
        settings: { apiKey: "test-key" },
        replies: [[200, STOPS]],
        requests: ["data.pid.cz/geodata/Zastavky_WGS84.json"],
        expect: [{ id: "1040", name: "Anděl", detail: "Lines B, 4, 7, 9" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        now: "2026-12-05T00:00:00+01:00",
        replies: [[200, { stops: [], infotexts: [], departures: [
            departure("9", 0, "Spojovací", "2026-12-05T00:04:00+01:00", "2026-12-05T00:06:00+01:00", true, false),
            departure("B", 1, "Zličín", "2026-12-05T00:05:00+01:00", "2026-12-05T00:05:00+01:00", false, false),
            departure("S7", 2, "Beroun", "2026-12-05T00:10:00+01:00", "2026-12-05T00:10:00+01:00", false, true)
        ] }]],
        requests: ["departureboards?aswIds%5B%5D=1040"],
        expect: [
            { line: "B", direction: "Zličín", mode: "subway", realtime: false, platform: "A" },
            { line: "9", mode: "tram", time: 1796425560000, plannedTime: 1796425440000, delayMinutes: 2,
              realtime: true },
            { line: "S7", mode: "suburban", cancelled: true }
        ]
    },
    {
        name: "bad key",
        call: "checkSettings",
        settings: { apiKey: "wrong" },
        replies: [[401, { error_message: "Unauthorized. Failed to authenticate user.", error_status: 401 }]],
        expectError: "auth"
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "999999",
        settings: { apiKey: "test-key" },
        replies: [[404, { error_message: "Not Found", error_status: 404 }]],
        expectError: "notfound"
    },
    {
        name: "search ranks exact names, then name beginnings, then busier stops",
        call: "searchStops",
        query: "Mír",
        settings: { apiKey: "test-key" },
        replies: [[200, { features: [
            { properties: { stop_name: "Náměstí Míru", asw_node_id: "1", routes_names: "1,2,3,4,5,6,7,8,9" } },
            { properties: { stop_name: "Mírová", asw_node_id: "2", routes_names: "-" } },
            { properties: { stop_name: "Mírová kolonie", asw_node_id: "3", routes_names: "10,10" } },
            { properties: { stop_name: "Mír", asw_node_id: "4" } },
            { properties: { stop_name: "U Míru", asw_node_id: "6", routes_names: "B,A" } },
            { properties: { stop_name: "U Míru", asw_node_id: "7", routes_names: "A,B" } },
            { properties: { stop_name: "Bez uzlu Mír" } },
            { properties: { asw_node_id: "5" } },
            {}
        ] }]],
        expect: [
            { id: "4", detail: "" },
            { id: "3", detail: "Lines 10" },
            { id: "2", detail: "" },
            { id: "1", detail: "Lines 1, 2, 3, 4, 5, 6, 7, 8, …" },
            { id: "6", detail: "Lines A, B" },
            { id: "7" }
        ]
    },
    {
        name: "search for punctuation only",
        call: "searchStops",
        query: ",.",
        settings: { apiKey: "test-key" },
        replies: [[200, STOPS]],
        expect: []
    },
    {
        name: "stop list down",
        call: "searchStops",
        query: "andel",
        settings: { apiKey: "test-key" },
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "unreadable stop list",
        call: "searchStops",
        query: "andel",
        settings: { apiKey: "test-key" },
        replies: [[200, "<html>"]],
        expectError: "server"
    },
    {
        name: "unexpected stop list",
        call: "searchStops",
        query: "andel",
        settings: { apiKey: "test-key" },
        replies: [[200, { stopGroups: [] }]],
        expectError: "server"
    },
    {
        name: "accepted key",
        call: "checkSettings",
        settings: { apiKey: "test-key" },
        replies: [[200, { departures: [] }]],
        requests: ["limit=1"]
    },
    {
        name: "forbidden key",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        replies: [[403, ""]],
        expectError: "auth"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        replies: [[429, "Too Many Requests"]],
        expectError: "limit"
    },
    {
        name: "service down",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        replies: [[500, {}]],
        expectError: "server"
    },
    {
        name: "unreadable board",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        replies: [[200, "<html>"]],
        expectError: "server"
    },
    {
        name: "empty board",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        replies: [[200, {}]],
        expect: []
    },
    {
        name: "sparse departures",
        call: "departures",
        stopId: "1040",
        settings: { apiKey: "test-key" },
        now: "2026-12-05T00:00:00+01:00",
        replies: [[200, { departures: [
            { departure_timestamp: { predicted: "2026-12-05T00:01:00+01:00" }, delay: { is_available: true },
              route: { short_name: "LD", type: 7 } },
            { departure_timestamp: { scheduled: "2026-12-05T00:02:00+01:00" }, delay: { is_available: true },
              route: { short_name: "58", type: 11 }, stop: {} },
            { departure_timestamp: { scheduled: "2026-12-05T00:03:00+01:00" },
              route: { short_name: "R5", type: 2 } },
            { departure_timestamp: { scheduled: "2026-12-05T00:04:00+01:00" }, route: { short_name: "X", type: 99 } },
            { departure_timestamp: { scheduled: "2026-12-05T00:05:00+01:00" }, route: {} },
            { departure_timestamp: {}, route: { short_name: "9" } },
            {}
        ] }]],
        expect: [
            { line: "LD", mode: "train", realtime: true, delayMinutes: 0, direction: "", platform: "" },
            { line: "58", mode: "bus", realtime: false },
            { line: "R5", mode: "train" },
            { line: "X", mode: "bus" }
        ]
    }
];
