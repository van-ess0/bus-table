.pragma library

// Not recorded from the live service: built from the documented GraphQL schema
// and the queries of https://digitransit.fi/en/developers/apis/1-routing-api/stops/
var account = { apiKey: "test" };

// 2026-12-05T00:00:00+02:00
var day = 1796421600;

function time(line, mode, headsign, scheduled, expected, realtime, state) {
    return {
        serviceDay: day, scheduledDeparture: scheduled, realtimeDeparture: expected,
        realtime: realtime, realtimeState: state, headsign: headsign,
        stop: { platformCode: "7" }, trip: { route: { shortName: line, mode: mode } }
    };
}

var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "rautatientori",
        settings: account,
        replies: [[200, { data: { stops: [
            { gtfsId: "HSL:1020444", name: "Rautatientori", code: "H0301", platformCode: "7", vehicleMode: "BUS" },
            { gtfsId: "HSL:1020601", name: "Rautatientori", code: null, platformCode: null, vehicleMode: null }
        ] } }]],
        requests: ["/routing/v2/hsl/gtfs/v1"],
        expect: [
            { id: "HSL:1020444", name: "Rautatientori", detail: "H0301 · platform 7 · bus" },
            { id: "HSL:1020601", detail: "" }
        ]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "HSL:1020444",
        settings: account,
        now: "2026-12-05T00:00:00+02:00",
        replies: [[200, { data: { stop: { stoptimesWithoutPatterns: [
            time("23", "BUS", "Maununneva", 300, 420, true, "UPDATED"),
            time("M1", "SUBWAY", "Kivenlahti", 600, 600, false, "SCHEDULED"),
            time("P", "RAIL", "Lentoasema", 900, 900, true, "CANCELED"),
            // A trip of the previous service day, after midnight.
            { serviceDay: day - 86400, scheduledDeparture: 86400 + 1200, realtimeDeparture: 86400 + 1200,
              realtime: false, realtimeState: "SCHEDULED", headsign: "Pasila", stop: { platformCode: null },
              trip: { route: { shortName: "9", mode: "TRAM" } } }
        ] } } }]],
        expect: [
            { line: "23", mode: "bus", time: 1796422020000, plannedTime: 1796421900000, delayMinutes: 2, realtime: true, platform: "7" },
            { line: "M1", mode: "subway", realtime: false },
            { line: "P", mode: "suburban", cancelled: true },
            { line: "9", mode: "tram", time: 1796422800000, platform: "" }
        ]
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "HSL:0",
        settings: account,
        replies: [[200, { data: { stop: null } }]],
        expectError: "notfound"
    },
    {
        name: "wrong key",
        call: "checkSettings",
        settings: account,
        replies: [[401, { statusCode: 401, message: "Access denied due to invalid subscription key." }]],
        expectError: "auth"
    },
    {
        name: "service down",
        call: "departures",
        stopId: "HSL:1020444",
        settings: account,
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "accepted key",
        call: "checkSettings",
        settings: account,
        replies: [[200, { data: { feeds: [{ feedId: "HSL" }] } }]]
    },
    {
        name: "search skips broken entries",
        call: "searchStops",
        query: "x",
        settings: account,
        replies: [[200, { data: { stops: [null, { name: "no id" }, { gtfsId: "HSL:1", name: "A" }] } }]],
        expect: [{ id: "HSL:1" }]
    },
    {
        name: "search without a result list",
        call: "searchStops",
        query: "x",
        settings: account,
        replies: [[200, { data: {} }]],
        expect: []
    },
    {
        name: "search fails",
        call: "searchStops",
        query: "x",
        settings: account,
        replies: [[200, { errors: [{ message: "Validation error" }] }]],
        expectError: "server"
    },
    {
        name: "departures with missing fields",
        call: "departures",
        stopId: "HSL:1",
        settings: account,
        now: "2026-12-05T00:00:00+02:00",
        replies: [[200, { data: { stop: { stoptimesWithoutPatterns: [
            // Real-time flag without a prediction; no headsign, stop or known mode.
            { serviceDay: day, scheduledDeparture: 60, realtime: true, trip: { route: { shortName: "X" } } },
            // Left out: no service day, no scheduled time, no trip, no route name.
            { scheduledDeparture: 60, trip: { route: { shortName: "1" } } },
            { serviceDay: day, trip: { route: { shortName: "2" } } },
            { serviceDay: day, scheduledDeparture: 60 },
            { serviceDay: day, scheduledDeparture: 60, trip: { route: {} } }
        ] } } }]],
        expect: [{ line: "X", mode: "bus", direction: "", platform: "", realtime: false, time: 1796421660000 }]
    },
    {
        name: "no stop times",
        call: "departures",
        stopId: "HSL:1",
        settings: account,
        replies: [[200, { data: { stop: {} } }]],
        expect: []
    },
    {
        name: "quota exceeded",
        call: "departures",
        stopId: "HSL:1",
        settings: account,
        replies: [[403, "Quota exceeded"]],
        expectError: "limit"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "HSL:1",
        settings: account,
        replies: [[429, ""]],
        expectError: "limit"
    },
    {
        name: "error without a message",
        call: "departures",
        stopId: "HSL:1",
        settings: account,
        replies: [[500, {}]],
        expectError: "server"
    }
];
