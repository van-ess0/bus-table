.pragma library

// Recorded replies, replayed by tests/tst_drivers.qml. See docs/drivers.md.
var account = { email: "a@example.org", password: "test" };
var login = [200, { code: "01", data: [{ accessToken: "token" }] }];

var cases = [
    {
        name: "search by name",
        call: "searchStops",
        query: "estacion",
        settings: account,
        replies: [login, [200, { code: "00", data: [
            { node: 72, name: "Cibeles" }, { node: 80, name: "Atocha - Estación" }
        ] }]],
        requests: ["/user/login/", "/stops/list/"],
        expect: [{ id: "80", name: "Atocha - Estación" }]
    },
    {
        name: "search by number",
        call: "searchStops",
        query: "72",
        settings: account,
        replies: [login, [200, { code: "00", data: [{ stops: [
            { name: "Cibeles", dataLine: [{ label: "27" }, { label: "5" }] }
        ] }] }]],
        expect: [{ id: "72", name: "Cibeles", detail: "Lines 27, 5" }]
    },
    {
        name: "arrivals without an estimate are left out",
        call: "departures",
        stopId: "72",
        settings: account,
        now: "2026-12-02T23:00:00+01:00",
        replies: [login, [200, { code: "00", data: [{ Arrive: [
            { line: "27", destination: "ATOCHA", estimateArrive: 600 },
            { line: "5", destination: "SOL", estimateArrive: 90 },
            { line: "5", destination: "SOL", estimateArrive: 999999 },
            { line: "N14", destination: "CIBELES", estimateArrive: 888888 }
        ] }] }]],
        expect: [{ line: "5", direction: "SOL" }, { line: "27", direction: "ATOCHA" }]
    },
    {
        name: "wrong password",
        call: "checkSettings",
        settings: account,
        replies: [[200, { code: "89" }]],
        expectError: "auth"
    }
];
