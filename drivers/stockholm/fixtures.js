.pragma library

// Replies of the real service, trimmed. The cancelled trip is edited in.
function trip(line, mode, destination, platform, scheduled, expected, state, journey, prediction) {
    return {
        destination: destination, state: state, scheduled: scheduled, expected: expected,
        journey: { state: journey, prediction_state: prediction },
        stop_point: { designation: platform },
        line: { designation: line, transport_mode: mode }
    };
}

var cases = [
    {
        name: "search ignores accents and puts exact names first",
        call: "searchStops",
        query: "slussen",
        replies: [[200, [
            { id: 9194, name: "Slussen/Stadsgården" },
            { id: 9208, name: "Slussen", note: "ersättningstrafik" },
            { id: 102, name: "Styrsvik", note: "Runmarö" },
            { id: 9192, name: "Slussen" }
        ]]],
        requests: ["/sites?expand=false"],
        expect: [
            { id: "9192", name: "Slussen", detail: "" },
            { id: "9208", detail: "ersättningstrafik" },
            { id: "9194", name: "Slussen/Stadsgården" }
        ]
    },
    {
        name: "departures in winter time",
        call: "departures",
        stopId: "9192",
        now: "2026-12-05T00:02:00+01:00",
        replies: [[200, { departures: [
            trip("3", "BUS", "Södersjukhuset", "D", "2026-12-05T00:03:00", "2026-12-05T00:03:00",
                 "EXPECTED", "NORMALPROGRESS", "NORMAL"),
            trip("2", "BUS", "Sofia", "F", "2026-12-04T23:58:00", "2026-12-05T00:04:03",
                 "EXPECTED", "NORMALPROGRESS", "NORMAL"),
            trip("14", "METRO", "Frugängen", "3", "2026-12-05T00:05:00", "2026-12-05T00:05:00",
                 "EXPECTED", "EXPECTED"),
            trip("444", "BUS", "Västra Orminge", "E", "2026-12-05T00:06:00", "2026-12-05T00:06:00",
                 "CANCELLED", "CANCELLED")
        ], stop_deviations: [] }]],
        requests: ["/sites/9192/departures"],
        expect: [
            { line: "3", mode: "bus", platform: "D", realtime: true, time: 1796425380000 },
            { line: "2", delayMinutes: 6, time: 1796425443000, plannedTime: 1796425080000 },
            { line: "14", mode: "subway", realtime: false },
            { line: "444", cancelled: true }
        ]
    },
    {
        // 2026-10-25 03:00 CEST becomes 02:00 CET.
        name: "the repeated hour when summer time ends",
        call: "departures",
        stopId: "9192",
        now: "2026-10-25T02:50:00+02:00",
        replies: [[200, { departures: [
            trip("1", "TRAM", "A", "", "2026-10-25T02:55:00", "2026-10-25T02:55:00", "EXPECTED", "EXPECTED"),
            trip("2", "SHIP", "B", "", "2026-10-25T03:10:00", "2026-10-25T03:10:00", "EXPECTED", "EXPECTED")
        ] }]],
        expect: [
            { line: "1", mode: "tram", time: 1792889700000 },
            { line: "2", mode: "ferry", time: 1792894200000 }
        ]
    },
    {
        name: "departures in summer time",
        call: "departures",
        stopId: "9192",
        now: "2026-07-01T12:00:00+02:00",
        replies: [[200, { departures: [
            trip("43", "TRAIN", "Bålsta", "1", "2026-07-01T12:05:00", "2026-07-01T12:05:00", "EXPECTED", "EXPECTED")
        ] }]],
        expect: [{ line: "43", mode: "suburban", time: 1782900300000 }]
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "9192",
        replies: [[429, ""]],
        expectError: "limit"
    },
    {
        name: "service down",
        call: "departures",
        stopId: "9192",
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "search finds aliases and notes",
        call: "searchStops",
        query: "oregrund",
        replies: [[200, [
            { id: 705, name: "Östhammar busstation", alias: ["Öregrund"] },
            { id: 700, name: "Smedjegatan", note: "Öregrund" },
            { id: 701, name: "Öregrund hamn" },
            { id: 702, name: "Slussen" }
        ]]],
        expect: [{ id: "701" }, { id: "700", detail: "Öregrund" }, { id: "705", detail: "" }]
    },
    {
        name: "equal names are ordered by id",
        call: "searchStops",
        query: "torget",
        replies: [[200, [{ id: 2, name: "Torget" }, { id: 1, name: "Torget" }]]],
        expect: [{ id: "1" }, { id: "2" }]
    },
    {
        name: "empty site list",
        call: "searchStops",
        query: "x",
        replies: [[200, []]],
        expectError: "server"
    },
    {
        name: "search fails",
        call: "searchStops",
        query: "x",
        replies: [[500, "<html>"]],
        expectError: "server"
    },
    {
        name: "departures with missing fields",
        call: "departures",
        stopId: "9192",
        now: "2026-12-05T00:00:00+01:00",
        replies: [[200, { departures: [
            // No expected time, journey, stop point, destination or designation.
            { scheduled: "2026-12-05T00:05", direction: "Norr", line: { id: 7 } },
            // No timetable time.
            { expected: "2026-12-05T00:06:00", journey: { state: "NOTRUN" }, stop_point: {},
              line: { designation: "8", transport_mode: "TAXI" } },
            { scheduled: "2026-12-05T00:07:00", state: "NOTCALLED", line: { designation: "9" } },
            // Left out: already gone, and without any time.
            { scheduled: "2026-12-05T00:08:00", state: "DEPARTED", line: { designation: "10" } },
            { line: { designation: "11" } }
        ] }]],
        expect: [
            { line: "7", direction: "Norr", mode: "bus", platform: "", realtime: false, cancelled: false },
            { line: "8", direction: "", mode: "bus", cancelled: true, plannedTime: 1796425560000 },
            { line: "9", cancelled: true }
        ]
    },
    {
        // The second 02:10 of 2026-10-25: the first one is long past.
        name: "the second pass of the repeated hour",
        call: "departures",
        stopId: "9192",
        now: "2026-10-25T02:05:00+01:00",
        replies: [[200, { departures: [
            trip("1", "TRAM", "A", "", "2026-10-25T02:10:00", "2026-10-25T02:10:00", "EXPECTED", "EXPECTED")
        ] }]],
        expect: [{ line: "1", time: 1792890600000 }]
    },
    {
        name: "reply without departures",
        call: "departures",
        stopId: "9192",
        replies: [[200, {}]],
        expectError: "server"
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "x",
        replies: [[404, "Not Found"]],
        expectError: "notfound"
    },
    {
        name: "bad request",
        call: "departures",
        stopId: "x",
        replies: [[400, { message: "bad" }]],
        expectError: "server"
    }
];
