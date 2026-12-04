.pragma library

// Replies of transport.opendata.ch, trimmed; delays, platforms and the
// cancellation partly altered to cover them. See docs/drivers.md.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "vaduz",
        replies: [[200, { stations: [
            { id: "8509985", name: "Vaduz, Post", icon: "bus" },
            { id: null, name: "not a stop" }
        ] }]],
        requests: ["locations?type=station&query="],
        expect: [{ id: "8509985", name: "Vaduz, Post", detail: "bus" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "8509985",
        now: "2026-12-05T00:03:00+01:00",
        replies: [[200, { station: { id: "8509985" }, stationboard: [
            { category: "B", categoryCode: 6, number: "21", to: "Vaduz, St\u00e4dtle", cancelled: false,
              stop: { departureTimestamp: 1796425860, delay: null, platform: null, prognosis: { platform: null } } },
            { category: "B", categoryCode: 6, number: "11", to: "Feldkirch, Bahnhof", cancelled: false,
              stop: { departureTimestamp: 1796426280, delay: 1, platform: null, prognosis: { platform: null } } },
            { category: "BN", categoryCode: 6, number: "N2", to: "Feldkirch, Busplatz", cancelled: false,
              stop: { departureTimestamp: 1796432340, delay: null, platform: null, prognosis: { platform: null } } }
        ] }]],
        requests: ["id=8509985"],
        expect: [
            { line: "21", direction: "Vaduz, St\u00e4dtle", mode: "bus", time: 1796425860000, realtime: false },
            { line: "11", time: 1796426340000, plannedTime: 1796426280000, delayMinutes: 1, realtime: true },
            { line: "N2", mode: "bus", platform: "" }
        ]
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "99999999",
        replies: [[200, { station: null, stationboard: [] }]],
        expectError: "notfound"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "8509985",
        replies: [[429, "Too Many Requests"]],
        expectError: "limit"
    },
    {
        name: "service down",
        call: "searchStops",
        query: "vaduz",
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "search without matches",
        call: "searchStops",
        query: "qqqq",
        replies: [[200, {}]],
        expect: []
    },
    {
        name: "search skips unnamed entries",
        call: "searchStops",
        query: "marzili",
        replies: [[200, { stations: [{ id: "1", name: "" }, { id: "8530258", name: "Bern Marzili" }] }]],
        expect: [{ id: "8530258", name: "Bern Marzili", detail: "" }]
    },
    {
        name: "other kinds of journey",
        call: "departures",
        stopId: "8507000",
        now: "2026-12-05T00:03:00+01:00",
        replies: [[200, { station: { id: "8507000" }, stationboard: [
            { category: "BAT", categoryCode: 4, number: "3310", to: "Thun", stop: { departureTimestamp: 1796425500 } },
            { category: "M", categoryCode: 9, number: "2", stop: { departureTimestamp: 1796425560 } },
            { category: "FUN", categoryCode: 7, number: "", to: "Marzili", stop: { departureTimestamp: 1796425620 } },
            { category: "SN", categoryCode: 5, number: "SN1", to: "Thun", stop: { departureTimestamp: 1796425680 } },
            { category: "ICE", categoryCode: 0, number: "275", to: "Interlaken", stop: { departureTimestamp: 1796425740 } },
            { category: "IC", categoryCode: 1, number: "8", to: "Brig", stop: { departureTimestamp: 1796425800 } },
            { category: "RE", categoryCode: 3, number: "1", to: "Zürich", stop: { departureTimestamp: 1796425860 } },
            { category: "EXT", categoryCode: 8, to: "Basel", stop: { departureTimestamp: 1796425920 } },
            { number: "40", to: "Allmendingen", stop: { departureTimestamp: 1796425980, delay: -1 } },
            { categoryCode: 6, to: "without a line", stop: { departureTimestamp: 1796426040 } },
            { category: "B", number: "10", to: "without a time", stop: {} },
            { category: "B", number: "12", to: "without a stop" }
        ] }]],
        expect: [
            { line: "BAT", mode: "ferry", platform: "", realtime: false, cancelled: false },
            { line: "2", mode: "subway", direction: "" },
            { line: "FUN", mode: "train" },
            { line: "SN1", mode: "suburban" },
            { line: "ICE275", mode: "train" },
            { line: "IC8", mode: "train" },
            { line: "RE1", mode: "train" },
            { line: "EXT", mode: "train" },
            { line: "40", mode: "bus", delayMinutes: -1, time: 1796425920000 }
        ]
    },
    {
        name: "empty station board",
        call: "departures",
        stopId: "8507000",
        replies: [[200, { station: { id: "8507000" } }]],
        expect: []
    },
    {
        name: "failing board",
        call: "departures",
        stopId: "8507000",
        replies: [[500, { errors: [] }]],
        expectError: "server"
    },
    {
        name: "unreadable reply",
        call: "departures",
        stopId: "8507000",
        replies: [[200, "<html>"]],
        expectError: "server"
    }
];
