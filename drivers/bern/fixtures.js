.pragma library

// Replies of transport.opendata.ch, trimmed; delays, platforms and the
// cancellation partly altered to cover them. See docs/drivers.md.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "zytglogge",
        replies: [[200, { stations: [
            { id: "8507110", name: "Bern, Zytglogge", icon: "tram" },
            { id: null, name: "not a stop" }
        ] }]],
        requests: ["locations?type=station&query="],
        expect: [{ id: "8507110", name: "Bern, Zytglogge", detail: "tram" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "8507000",
        now: "2026-12-05T00:03:00+01:00",
        replies: [[200, { station: { id: "8507000" }, stationboard: [
            { category: "IR", categoryCode: 2, number: "17", to: "Olten", cancelled: false,
              stop: { departureTimestamp: 1796425620, delay: 0, platform: "1A-D", prognosis: { platform: null } } },
            { category: "S", categoryCode: 5, number: "5", to: "Neuch\u00e2tel", cancelled: false,
              stop: { departureTimestamp: 1796425680, delay: 2, platform: "13D-F", prognosis: { platform: "12" } } },
            { category: "T", categoryCode: 9, number: "7", to: "Bern, Ostring", cancelled: false,
              stop: { departureTimestamp: 1796425740, delay: null, platform: "A", prognosis: { platform: null } } },
            { category: "IR", categoryCode: 2, number: "002155", to: "Z\u00fcrich Flughafen", cancelled: true,
              stop: { departureTimestamp: 1796440680, delay: null, platform: "7", prognosis: { platform: null } } }
        ] }]],
        requests: ["id=8507000"],
        expect: [
            { line: "IR17", mode: "train", time: 1796425620000, realtime: true, platform: "1A-D" },
            { line: "7", direction: "Bern, Ostring", mode: "tram", realtime: false },
            { line: "S5", mode: "suburban", time: 1796425800000, plannedTime: 1796425680000, delayMinutes: 2,
              platform: "12" },
            { line: "IR", cancelled: true }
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
        stopId: "8507000",
        replies: [[429, "Too Many Requests"]],
        expectError: "limit"
    },
    {
        name: "service down",
        call: "searchStops",
        query: "zytglogge",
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
