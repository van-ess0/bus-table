.pragma library

// Replies recorded from api.tfl.gov.uk in December 2026 and trimmed. See docs/drivers.md.
var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "liverpool street",
        settings: { appKey: "test-key" },
        replies: [[200, { total: 3, matches: [
            { id: "HUBLST", name: "Liverpool Street", modes: ["national-rail", "overground", "bus", "tube", "elizabeth-line"] },
            { id: "490000138E", name: "Liverpool Street Station", modes: ["bus"], towards: "Dalston" },
            { id: "490G000693", name: "Oxford Circus Station  / Margaret Street", modes: ["bus"] }
        ] }]],
        requests: ["query=liverpool%20street"],
        expect: [
            { id: "HUBLST", name: "Liverpool Street", detail: "overground, tube, Elizabeth line" },
            { id: "490000138E", detail: "bus, towards Dalston" },
            { id: "490G000693", name: "Oxford Circus Station / Margaret Street", detail: "bus, all directions" }
        ]
    },
    {
        name: "departures of a bus stop",
        call: "departures",
        stopId: "490000093PB",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:03:30Z",
        replies: [[200, [
            { naptanId: "490000093PB", lineName: "10", platformName: "J", destinationName: "Newington Green",
              expectedArrival: "2026-12-04T23:11:51Z", modeName: "bus" },
            { naptanId: "490000093PB", lineName: "N19", platformName: "null", destinationName: "Finsbury Park",
              expectedArrival: "2026-12-04T23:05:00Z", modeName: "bus" }
        ]]],
        requests: ["/StopPoint/490000093PB/Arrivals?app_key=test-key"],
        expect: [
            { line: "N19", direction: "Finsbury Park", platform: "", realtime: true },
            { line: "10", direction: "Newington Green", platform: "J", mode: "bus", time: 1796425911000 }
        ]
    },
    {
        name: "departures of a station",
        call: "departures",
        stopId: "910GHACKNYC",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [
            [200, { id: "HUBHKC", stopType: "TransportInterchange", children: [
                { id: "910GHACKNYC", stopType: "NaptanRailStation",
                  lineModeGroups: [
                      { modeName: "national-rail", lineIdentifier: ["greater-anglia"] },
                      { modeName: "overground", lineIdentifier: ["mildmay"] }
                  ],
                  lines: [{ id: "mildmay", name: "Mildmay" }] }
            ] }],
            [200, [
                { naptanId: "910GHACKNYC", platformName: "Platform 2", destinationNaptanId: "910GSTFD",
                  destinationName: "Stratford (London) Rail Station", estimatedTimeOfDeparture: "2026-12-04T23:12:00Z",
                  scheduledTimeOfDeparture: "2026-12-04T23:05:00Z", departureStatus: "Delayed" },
                { naptanId: "910GHACKNYC", platformName: "Platform 1", destinationNaptanId: "910GRICHMND",
                  destinationName: "Richmond (London) Rail Station",
                  scheduledTimeOfDeparture: "2026-12-04T23:09:00Z", departureStatus: "Cancelled" },
                { naptanId: "910GHACKNYC", platformName: "Platform Unknown", destinationNaptanId: "910GHACKNYC",
                  destinationName: "Hackney Central Rail Station",
                  estimatedTimeOfArrival: "2026-12-04T23:20:00Z", departureStatus: "OnTime" }
            ]]
        ],
        requests: ["/StopPoint/910GHACKNYC?", "/StopPoint/910GHACKNYC/ArrivalDepartures?lineIds=mildmay"],
        expect: [
            { line: "Mildmay", direction: "Richmond (London)", cancelled: true, realtime: false, platform: "1" },
            { line: "Mildmay", direction: "Stratford (London)", delayMinutes: 7, platform: "2", mode: "suburban" }
        ]
    },
    {
        name: "departures of a hub",
        call: "departures",
        stopId: "HUBTEST",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [
            [200, { id: "HUBTEST", stopType: "TransportInterchange", children: [
                { id: "940GZZLULVT", stopType: "NaptanMetroStation" },
                { id: "490000138N1", stopType: "NaptanPublicBusCoachTram" }
            ] }],
            [200, [
                { naptanId: "940GZZLULVT", lineName: "Central", platformName: "Westbound - Platform 5",
                  destinationName: "North Acton Underground Station", expectedArrival: "2026-12-04T23:06:06Z",
                  modeName: "tube" },
                { naptanId: "940GZZLULVT", lineName: "Central", platformName: "Eastbound - Platform 4",
                  destinationNaptanId: "940GZZLULVT", destinationName: "Liverpool Street Underground Station",
                  expectedArrival: "2026-12-04T23:07:00Z", modeName: "tube" }
            ]]
        ],
        requests: ["/StopPoint/HUBTEST?", "/StopPoint/940GZZLULVT/Arrivals"],
        expect: [{ line: "Central", direction: "North Acton", mode: "subway", platform: "5" }]
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "NOPE",
        settings: { appKey: "test-key" },
        replies: [[404, { httpStatusCode: 404, message: "The following stop point is not recognised: NOPE" }]],
        expectError: "notfound"
    },
    {
        name: "wrong key",
        call: "checkSettings",
        settings: { appKey: "wrong" },
        replies: [[429, "Invalid app_key is provided."]],
        expectError: "auth"
    },
    {
        name: "rate limit",
        call: "departures",
        stopId: "490000093PB",
        settings: { appKey: "test-key" },
        replies: [[429, { message: "Rate limit is exceeded." }]],
        expectError: "limit"
    },
    {
        name: "search with sparse matches",
        call: "searchStops",
        query: "pier",
        settings: { appKey: "test-key" },
        replies: [[200, { matches: [
            { id: "930GWSM", name: "Westminster Pier", modes: ["river-bus"] },
            { id: "940GZZDLCAN", name: "Canning Town DLR Station", modes: ["dlr"] },
            { id: "490000173RD", name: "Margaret Street", modes: ["bus"], stopLetter: "RD" },
            { id: "HUBBUS", name: "Bus Hub", modes: ["national-rail", "bus"] },
            { id: "490000000X", name: "Bare Stop" }
        ] }]],
        expect: [
            { id: "930GWSM", detail: "river bus" },
            { name: "Canning Town", detail: "dlr" },
            { detail: "bus, stop RD" },
            { detail: "bus" },
            { name: "Bare Stop", detail: "" }
        ]
    },
    {
        name: "search without matches",
        call: "searchStops",
        query: "zzzz",
        settings: { appKey: "test-key" },
        replies: [[200, { total: 0 }]],
        expect: []
    },
    {
        name: "empty search asks nothing",
        call: "searchStops",
        query: "  ",
        settings: { appKey: "test-key" },
        replies: [],
        expect: []
    },
    {
        name: "search refused",
        call: "searchStops",
        query: "bank",
        settings: { appKey: "test-key" },
        replies: [[403, "Forbidden"]],
        expectError: "auth"
    },
    {
        name: "key accepted",
        call: "checkSettings",
        settings: { appKey: "test-key" },
        replies: [[200, [{ id: "victoria" }]]],
        requests: ["/Line/victoria?app_key=test-key"]
    },
    {
        name: "key unauthorized",
        call: "checkSettings",
        settings: { appKey: "test-key" },
        replies: [[401, ""]],
        expectError: "auth"
    },
    {
        name: "server error",
        call: "departures",
        stopId: "490000093PB",
        settings: { appKey: "test-key" },
        replies: [[500, { message: "boom" }]],
        expectError: "server"
    },
    {
        name: "reply that is not JSON",
        call: "departures",
        stopId: "490000093PB",
        settings: { appKey: "test-key" },
        replies: [[200, "<html>maintenance</html>"]],
        expectError: "server"
    },
    {
        name: "incomplete predictions",
        call: "departures",
        stopId: "940GZZCRECR",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [[200, [
            { lineName: "Tram", towards: "Wimbledon", platformName: "N/A", expectedArrival: "2026-12-04T23:01:00Z",
              modeName: "tram" },
            { lineName: "X1", platformName: "Platform Unknown", expectedArrival: "2026-12-04T23:02:00Z" },
            { lineName: "X2", expectedArrival: "2026-12-04T23:03:00Z", modeName: "hovercraft" },
            { lineName: "no time" },
            { expectedArrival: "2026-12-04T23:04:00Z" }
        ]]],
        expect: [
            { line: "Tram", direction: "Wimbledon", mode: "tram", platform: "" },
            { line: "X1", direction: "", mode: "bus", platform: "" },
            { line: "X2", mode: "bus", platform: "" }
        ]
    },
    {
        name: "no predictions",
        call: "departures",
        stopId: "490000093PB",
        settings: { appKey: "test-key" },
        replies: [[200, []]],
        expect: []
    },
    {
        name: "bus stop pair",
        call: "departures",
        stopId: "490G000693",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [
            [200, { naptanId: "490G000693", stopType: "NaptanOnstreetBusCoachStopPair", children: [
                { id: "490000173N", stopType: "NaptanPublicBusCoachTram" },
                { id: "490000173RD", stopType: "NaptanPublicBusCoachTram" }
            ] }],
            [200, [{ lineName: "22", platformName: "RE", expectedArrival: "2026-12-04T23:09:00Z", modeName: "bus" }]],
            [200, [{ lineName: "139", platformName: "RD", expectedArrival: "2026-12-04T23:04:00Z", modeName: "bus" }]]
        ],
        requests: ["/StopPoint/490G000693?", "/StopPoint/490000173N/Arrivals", "/StopPoint/490000173RD/Arrivals"],
        expect: [{ line: "139", platform: "RD" }, { line: "22", platform: "RE" }]
    },
    {
        name: "hub whose railway station has no TfL trains",
        call: "departures",
        stopId: "HUBBUS",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [
            [200, { id: "HUBBUS", stopType: "TransportInterchange", children: [
                { id: "910GNR", stopType: "NaptanRailStation",
                  lineModeGroups: [{ modeName: "national-rail", lineIdentifier: ["southern"] }] },
                { id: "490000001A", stopType: "NaptanPublicBusCoachTram" }
            ] }],
            [200, [{ lineName: "5", expectedArrival: "2026-12-04T23:05:00Z", modeName: "bus" }]]
        ],
        requests: ["/StopPoint/HUBBUS?", "/StopPoint/490000001A/Arrivals"],
        expect: [{ line: "5" }]
    },
    {
        name: "one train reported by two stations",
        call: "departures",
        stopId: "HUBLST",
        settings: { appKey: "test-key" },
        now: "2026-12-04T23:00:00Z",
        replies: [
            [200, { id: "HUBLST", stopType: "TransportInterchange", children: [
                { id: "910GLIVST", stopType: "NaptanRailStation",
                  lineModeGroups: [{ modeName: "overground", lineIdentifier: ["weaver"] }] },
                { id: "910GLIVSTLL", stopType: "NaptanRailStation",
                  lineModeGroups: [{ modeName: "elizabeth-line", lineIdentifier: ["elizabeth"] }],
                  lines: [{ id: "other", name: "Other" }] },
                { id: "910GEMPTY", stopType: "NaptanRailStation" },
                { id: "910GCOPY", stopType: "NaptanRailStation",
                  lineModeGroups: [{ modeName: "elizabeth-line", lineIdentifier: ["elizabeth"] },
                                   { modeName: "overground" }] }
            ] }],
            [200, [
                { destinationName: "Chingford Rail Station", platformName: "Platform Unknown",
                  estimatedTimeOfDeparture: "2026-12-04T23:16:00Z" },
                { destinationName: "Cheshunt Rail Station",
                  scheduledTimeOfDeparture: "2026-12-04T23:20:00Z", departureStatus: "Delayed" },
                { naptanId: "910GLIVST", destinationNaptanId: "910GLIVST",
                  estimatedTimeOfDeparture: "2026-12-04T23:21:00Z" },
                { destinationName: "Enfield Town", estimatedTimeOfDeparture: "2026-12-04T23:30:00Z",
                  departureStatus: "Cancelled" }
            ]],
            [200, [{ destinationName: "Abbey Wood", platformName: "Platform A",
                     scheduledTimeOfDeparture: "2026-12-04T23:08:00Z",
                     estimatedTimeOfDeparture: "2026-12-04T23:08:00Z" }]],
            [200, [{ destinationName: "Abbey Wood", platformName: "Platform A",
                     scheduledTimeOfDeparture: "2026-12-04T23:08:00Z",
                     estimatedTimeOfDeparture: "2026-12-04T23:08:00Z" }]]
        ],
        expect: [
            { line: "Elizabeth line", direction: "Abbey Wood", platform: "A" },
            { line: "Weaver", direction: "Chingford", realtime: true, delayMinutes: 0, platform: "" },
            { line: "Weaver", direction: "Cheshunt", realtime: false, time: 1796426400000 },
            { line: "Weaver", direction: "Enfield Town", cancelled: true, realtime: false }
        ]
    },
    {
        name: "station without any request to make",
        call: "departures",
        stopId: "910GNR",
        settings: { appKey: "test-key" },
        replies: [[200, { id: "HUBX", children: [] }]],
        expect: []
    },
    {
        name: "group lookup fails",
        call: "departures",
        stopId: "HUBNONE",
        settings: { appKey: "test-key" },
        replies: [[404, { httpStatusCode: 404 }]],
        expectError: "notfound"
    },
    {
        name: "second request of a group fails",
        call: "departures",
        stopId: "490G000693",
        settings: { appKey: "test-key" },
        replies: [
            [200, { id: "490G000693", children: [{ id: "490000173N", stopType: "NaptanPublicBusCoachTram" }] }],
            [502, "Bad gateway"]
        ],
        expectError: "server"
    }
];
