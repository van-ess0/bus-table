.pragma library

// Real replies of Wiener Linien, trimmed. See docs/drivers.md.
var STOPS = "DIVA;PlatformText;Municipality;MunicipalityID;Longitude;Latitude\n" +
    "60201040;Praterstern;Wien;49000001;16.3916039;48.2182083\n" +
    "60201320;Stephansplatz;Wien;49000001;16.3716344;48.2081338\n" +
    "60201468;Westbahnhof;Wien;49000001;16.3376511;48.1966562\n" +
    "60201566;Westbahnhof, Gerstnerstraße;Wien;49000001;16.3378218;48.1953089\n";

function monitor(lines) {
    return { data: { monitors: [{ locationStop: { properties: { name: "60201040" } }, lines: lines }] },
             message: { value: "OK", messageCode: 1 } };
}

var cases = [
    {
        name: "search",
        call: "searchStops",
        query: "gerstnerstrasse west",
        replies: [[200, STOPS]],
        requests: ["wienerlinien-ogd-haltestellen.csv"],
        expect: [{ id: "60201566", name: "Westbahnhof, Gerstnerstraße", detail: "Wien" }]
    },
    {
        name: "departures",
        call: "departures",
        stopId: "60201040",
        now: "2026-12-05T00:03:00+01:00",
        replies: [[200, monitor([
            { name: "O", towards: "Bruno-Marek-Allee", platform: "1", realtimeSupported: true, type: "ptTram",
              departures: { departure: [
                  { departureTime: { timePlanned: "2026-12-04T23:55:00.000+0100",
                                     timeReal: "2026-12-05T00:07:34.000+0100", countdown: 4 } }
              ] } },
            { name: "U1", towards: "Leopoldau   ", platform: "1", type: "ptMetro",
              departures: { departure: [
                  { departureTime: { timePlanned: "2026-12-05T00:05:00.000+0100", countdown: 2 } },
                  { departureTime: { countdown: 9 },
                    vehicle: { name: "U1", towards: "Kagran", platform: "2", type: "ptMetro" } }
              ] } }
        ])]],
        requests: ["monitor?diva=60201040"],
        expect: [
            { line: "U1", direction: "Leopoldau", mode: "subway", time: 1796425500000, realtime: false, platform: "1" },
            { line: "O", mode: "tram", time: 1796425654000, plannedTime: 1796424900000, delayMinutes: 13,
              realtime: true },
            { line: "U1", direction: "Kagran", time: 1796425920000, platform: "2" }
        ]
    },
    {
        name: "unknown stop",
        call: "departures",
        stopId: "99999999",
        replies: [[200, { message: { value: "Haltepunkt existiert nicht!", messageCode: 312 } }]],
        expectError: "notfound"
    },
    {
        name: "request limit",
        call: "departures",
        stopId: "60201040",
        replies: [[200, { message: { value: "Abfragelimit erreicht", messageCode: 316 } }]],
        expectError: "limit"
    },
    {
        name: "stop list down",
        call: "searchStops",
        query: "west",
        replies: [[503, "<html>"]],
        expectError: "server"
    },
    {
        name: "search ranks Viennese stops and name beginnings first",
        call: "searchStops",
        query: "baden",
        replies: [[200, "﻿DIVA;PlatformText;Municipality\r\n" +
                        "1;Wiener Neudorf Badener Bahn;Wr. Neudorf\r\n" +
                        "2;Baden Josefsplatz;Baden\r\n" +
                        "3;Badgasse;Wien\r\n" +
                        "4;Badener Straße;Wien\r\n" +
                        "5;Am Badeteich Baden;\r\n" +
                        ";Baden without id;Wien\r\n" +
                        "7;;Wien\r\n"]],
        expect: [
            { id: "4" }, { id: "2" }, { id: "1" }, { id: "5", detail: "" }
        ]
    },
    {
        name: "unexpected stop list",
        call: "searchStops",
        query: "west",
        replies: [[200, "<html>moved</html>"]],
        expectError: "server"
    },
    {
        name: "stop list rate limit",
        call: "searchStops",
        query: "west",
        replies: [[429, ""]],
        expectError: "limit"
    },
    {
        name: "service down",
        call: "departures",
        stopId: "60201040",
        replies: [[503, {}]],
        expectError: "server"
    },
    {
        name: "unreadable reply",
        call: "departures",
        stopId: "60201040",
        replies: [[200, "<html>"]],
        expectError: "server"
    },
    {
        name: "no data",
        call: "departures",
        stopId: "60201040",
        replies: [[200, { message: { value: "keine Daten", messageCode: 322 } }]],
        expect: []
    },
    {
        name: "database unavailable",
        call: "departures",
        stopId: "60201040",
        replies: [[200, { message: { value: "DB nicht verfügbar", messageCode: 311 } }]],
        expectError: "server"
    },
    {
        name: "reply without anything",
        call: "departures",
        stopId: "60201040",
        replies: [[200, { data: {} }]],
        expectError: "server"
    },
    {
        name: "sparse and unusual entries",
        call: "departures",
        stopId: "60201040",
        now: "2026-12-05T00:00:00+01:00",
        replies: [[200, { data: { monitors: [
            {},
            { lines: [
                { name: "empty" },
                { name: "none", departures: {} },
                { name: "WLB", type: "ptTramWLB", departures: { departure: [
                    { departureTime: { timeReal: "2026-12-04T23:05:00Z" } },
                    { departureTime: { timePlanned: "2026-12-04T18:06:00.000-05:00" } },
                    { departureTime: {} },
                    {}
                ] } },
                { departures: { departure: [{ departureTime: { countdown: 3 } }] } },
                { name: "N25", type: "ptSomethingNew", departures: { departure: [
                    { departureTime: { timePlanned: "not a time", countdown: 7 } }
                ] } }
            ] }
        ] } }]],
        expect: [
            { line: "WLB", mode: "tram", direction: "", platform: "", time: 1796425500000,
              plannedTime: 1796425500000, realtime: true },
            { line: "WLB", time: 1796425560000, realtime: false },
            { line: "N25", mode: "bus", time: 1796425620000 }
        ]
    }
];
