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
    },
    {
        name: "search offers platforms combined",
        call: "searchStops",
        query: "kamppi",
        settings: account,
        replies: [[200, { data: { stops: [
            // Two platforms of one station, far enough apart to need it.
            { gtfsId: "HSL:1", name: "Kamppi", platformCode: "21", vehicleMode: "BUS",
              lat: 60.1690, lon: 24.9320, parentStation: { gtfsId: "HSL:100" } },
            // A stop of the same name in another town, without coordinates nearby.
            { gtfsId: "HSL:9", name: "Kamppi", code: "E9", vehicleMode: "BUS", lat: 60.2500, lon: 24.6500 },
            { gtfsId: "HSL:2", name: "Kamppi", platformCode: "22", vehicleMode: "BUS",
              lat: 60.1750, lon: 24.9320, parentStation: { gtfsId: "HSL:100" } },
            // Street stops without a station, next to a platform.
            { gtfsId: "HSL:4", name: "Kamppi", code: "H4", vehicleMode: "TRAM", lat: 60.1658, lon: 24.9320 },
            // Links the street stop above with the first platform.
            { gtfsId: "HSL:3", name: "Kamppi", code: "H3", vehicleMode: "TRAM", lat: 60.1674, lon: 24.9320 },
            // Another name, so it stays alone.
            { gtfsId: "HSL:5", name: "Kampintori", vehicleMode: "BUS", lat: 60.1690, lon: 24.9320 }
        ] } }]],
        expect: [
            { id: "HSL:1,HSL:2,HSL:4,HSL:3", name: "Kamppi", detail: "All 4 platforms and stops · bus, tram" },
            { id: "HSL:1", detail: "platform 21 · bus" },
            { id: "HSL:2" },
            { id: "HSL:4" },
            { id: "HSL:3" },
            { id: "HSL:9", detail: "E9 · bus" },
            { id: "HSL:5" }
        ]
    },
    {
        name: "combined platforms without a known mode",
        call: "searchStops",
        query: "x",
        settings: account,
        replies: [[200, { data: { stops: [
            { gtfsId: "HSL:1", name: "A", parentStation: { gtfsId: "HSL:100" } },
            { gtfsId: "HSL:2", name: "B", parentStation: { gtfsId: "HSL:100" } }
        ] } }]],
        expect: [{ id: "HSL:1,HSL:2", detail: "All 2 platforms and stops" }, { id: "HSL:1" }, { id: "HSL:2" }]
    },
    {
        name: "combined departures",
        call: "departures",
        stopId: "HSL:1,HSL:2,HSL:3",
        settings: account,
        now: "2026-12-05T00:00:00+02:00",
        replies: [[200, { data: { stops: [
            { stoptimesWithoutPatterns: [time("23", "BUS", "Maununneva", 300, 420, true, "UPDATED")] },
            null,
            { stoptimesWithoutPatterns: [time("9", "TRAM", "Pasila", 600, 600, false, "SCHEDULED")] }
        ] } }]],
        expect: [{ line: "23" }, { line: "9" }]
    },
    {
        name: "combined stops all unknown",
        call: "departures",
        stopId: "HSL:0,HSL:00",
        settings: account,
        replies: [[200, { data: { stops: [null, null] } }]],
        expectError: "notfound"
    },
    {
        name: "combined reply without stops",
        call: "departures",
        stopId: "HSL:1,HSL:2",
        settings: account,
        replies: [[200, { data: {} }]],
        expectError: "notfound"
    }
];
