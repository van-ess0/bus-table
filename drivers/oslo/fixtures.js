.pragma library

// Replies of the real Entur services, trimmed. The cancelled trip is edited in.
function trip(line, mode, front, quay, aimed, expected, realtime, cancelled) {
    return {
        realtime: realtime, cancellation: cancelled,
        aimedDepartureTime: aimed, expectedDepartureTime: expected,
        quay: { publicCode: quay }, destinationDisplay: { frontText: front },
        serviceJourney: { line: { publicCode: line, name: "", transportMode: mode } }
    };
}

var cases = [
    {
        name: "search leaves out places that are not stops",
        call: "searchStops",
        query: "jernbanetorget",
        replies: [[200, { type: "FeatureCollection", features: [
            { properties: { id: "NSR:StopPlace:58366", name: "Jernbanetorget", locality: "Oslo",
                mode: [{ bus: null }, { tram: null }, { metro: null }, { bus: "localBus" }] } },
            { properties: { id: "NSR:GroupOfStopPlaces:1", name: "Oslo" } }
        ] }]],
        requests: ["text=jernbanetorget"],
        expect: [{ id: "NSR:StopPlace:58366", name: "Jernbanetorget", detail: "Oslo · bus, tram, subway" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "NSR:StopPlace:58366",
        now: "2026-12-05T00:02:00+01:00",
        replies: [[200, { data: { stopPlace: { estimatedCalls: [
            trip("30", "bus", "Nydalen", "N", "2026-12-05T00:03:00+01:00", "2026-12-05T00:03:10+01:00", true, false),
            trip("12", "tram", "Kjelsås", "C", "2026-12-04T23:58:00+01:00", "2026-12-05T00:05:00+01:00", true, false),
            trip("2", "metro", "Østerås", "2", "2026-12-05T00:08:00+01:00", "2026-12-05T00:08:00+01:00", false, true),
            trip("SK1", "air", "Bergen", "", "2026-12-05T00:10:00+01:00", "2026-12-05T00:10:00+01:00", false, false)
        ] } } }]],
        requests: ["/journey-planner/v3/graphql"],
        expect: [
            { line: "30", direction: "Nydalen", mode: "bus", platform: "N", realtime: true, delayMinutes: 0 },
            { line: "12", mode: "tram", delayMinutes: 7 },
            { line: "2", mode: "subway", realtime: false, cancelled: true }
        ]
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "NSR:StopPlace:999999999",
        replies: [[200, { data: { stopPlace: null } }]],
        expectError: "notfound"
    },
    {
        name: "service down",
        call: "departures",
        stopId: "NSR:StopPlace:58366",
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "search with missing fields",
        call: "searchStops",
        query: "x",
        replies: [[200, { features: [
            { properties: { id: "NSR:StopPlace:2", name: "Bare" } },
            { properties: { id: "NSR:StopPlace:3", name: "Quay", mode: [{ bus: null }, { coach: null }, { air: null }] } },
            {}
        ] }]],
        expect: [
            { id: "NSR:StopPlace:2", detail: "" },
            { id: "NSR:StopPlace:3", detail: "bus" }
        ]
    },
    {
        name: "search without a result list",
        call: "searchStops",
        query: "x",
        replies: [[200, {}]],
        expect: []
    },
    {
        name: "search fails",
        call: "searchStops",
        query: "x",
        replies: [[500, { message: "broken" }]],
        expectError: "server"
    },
    {
        name: "departures with missing fields",
        call: "departures",
        stopId: "NSR:StopPlace:2",
        now: "2026-12-05T00:00:00+01:00",
        replies: [[200, { data: { stopPlace: { estimatedCalls: [
            // No expected time, quay or destination; the line has a name only.
            { aimedDepartureTime: "2026-12-05T00:05:00+01:00",
              serviceJourney: { line: { name: "Flybussen", transportMode: "coach" } } },
            // No timetable time.
            { expectedDepartureTime: "2026-12-05T00:06:00+01:00", quay: {}, destinationDisplay: {},
              serviceJourney: { line: { publicCode: "B1", transportMode: "water" } } },
            // No time at all, and no line at all.
            { serviceJourney: { line: { publicCode: "1", transportMode: "bus" } } },
            { aimedDepartureTime: "2026-12-05T00:07:00+01:00" }
        ] } } }]],
        expect: [
            { line: "Flybussen", mode: "bus", direction: "", platform: "", realtime: false, delayMinutes: 0 },
            { line: "B1", mode: "ferry", delayMinutes: 0, plannedTime: 1796425560000 }
        ]
    },
    {
        name: "no calls",
        call: "departures",
        stopId: "NSR:StopPlace:2",
        replies: [[200, { data: { stopPlace: {} } }]],
        expect: []
    },
    {
        name: "query refused",
        call: "departures",
        stopId: "x",
        replies: [[200, { errors: [{ message: "bad query" }] }]],
        expectError: "server"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "NSR:StopPlace:2",
        replies: [[429, "Too Many Requests"]],
        expectError: "limit"
    }
];
