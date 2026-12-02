.pragma library

// Recorded replies, replayed by tests/tst_drivers.qml. See docs/drivers.md.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "alex",
        replies: [[200, [
            { type: "stop", id: "900100003", name: "Alexanderplatz", products: { subway: true, bus: false } },
            { type: "location", id: "x" }
        ]]],
        requests: ["query=alex"],
        expect: [{ id: "900100003", name: "Alexanderplatz", detail: "subway" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "900100003",
        now: "2026-12-02T23:00:00+01:00",
        replies: [[200, { departures: [
            { when: "2026-12-02T23:09:00+01:00", plannedWhen: "2026-12-02T23:09:00+01:00", delay: null,
              direction: "B", line: { name: "M4", product: "tram" } },
            { when: null, plannedWhen: "2026-12-02T23:07:00+01:00", cancelled: true,
              direction: "C", line: { name: "U2", product: "subway" } },
            { when: "2026-12-02T23:06:00+01:00", plannedWhen: "2026-12-02T23:05:00+01:00", delay: 60,
              platform: "3", direction: "A", line: { name: "S7", product: "suburban" } },
            { when: "2026-12-02T22:50:00+01:00", plannedWhen: "2026-12-02T22:50:00+01:00",
              direction: "gone", line: { name: "S5", product: "suburban" } }
        ] }]],
        expect: [
            { line: "S7", delayMinutes: 1, platform: "3", realtime: true },
            { line: "U2", cancelled: true },
            { line: "M4", realtime: false }
        ]
    },
    {
        name: "service down",
        call: "departures",
        stopId: "1",
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "1",
        replies: [[429, { message: "slow down" }]],
        expectError: "limit"
    }
];
