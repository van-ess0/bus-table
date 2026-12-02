.pragma library

// Recorded replies of the real service, replayed by tests/tst_drivers.qml.
// Never put real credentials or tokens here.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "main",
        replies: [[200, { stops: [{ id: 1, name: "Main Square" }] }]],
        expect: [{ id: "1", name: "Main Square" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "1",
        replies: [[200, { departures: [{ line: "7", destination: "Harbour", seconds: 120 }] }]],
        expect: [{ line: "7", direction: "Harbour" }]
    },
    {
        name: "service down",
        call: "departures",
        stopId: "1",
        replies: [[503, {}]],
        expectError: "server"
    }
];
