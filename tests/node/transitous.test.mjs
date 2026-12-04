// The shared Transitous module; the cities that use it have their own fixtures.
import assert from "node:assert/strict";
import { test } from "node:test";
import { network, run } from "./fake.mjs";
import { load } from "./qml.mjs";

const { city } = load("core/transitous.js");

const service = city({
    id: "testtown", name: "Testtown", city: "Testtown", country: "XX", modes: ["bus"],
    center: [50, 10], box: [49, 9, 51, 11], searchHint: "Stop",
});

function ask(name, argument, replies) {
    const net = network(replies);
    const answer = run((done) => service[name](argument, { http: net.http }, done));
    return { ...answer, requests: net.requests };
}

const stop = (extra) => ({ type: "STOP", id: "a", name: "Main", lat: 50, lon: 10, ...extra });

test("search is limited to the city's area", () => {
    const { result, requests } = ask("searchStops", "Main St", [[200, [
        stop({ modes: ["TRAM", "BUS", "COACH", "AIRPLANE"] }),
        stop({ id: "far", lat: 48 }),
        stop({ id: "east", lon: 12 }),
        stop({ id: "address", type: "ADDRESS" }),
        stop({ id: "", name: "no id" }),
        null,
    ]]]);
    assert.deepEqual(result, [{ id: "a", name: "Main", detail: "tram, bus" }]);
    assert.match(requests[0].url, /text=Main%20St&place=50,10&min=49,9&max=51,11$/);
});

test("departures are translated, unusable ones dropped", () => {
    const at = "2026-01-01T12:00:00Z";
    const { result } = ask("departures", "a b", [[200, { stopTimes: [
        { mode: "FUNICULAR", routeShortName: "F", tripTo: { name: "Top" }, cancelled: false, tripCancelled: true,
          place: { departure: "2026-01-01T12:03:00Z", scheduledDeparture: at, track: "2" } },
        { mode: "BUS", routeLongName: "Long", realTime: true, place: { departure: at } },
        { mode: "METRO", displayName: "S1", place: { scheduledDeparture: at, cancelled: true } },
        { mode: "AIRPLANE", displayName: "X", place: { departure: at } },
        { mode: "BUS", place: { departure: at } },
        { mode: "BUS", displayName: "no time" },
    ] }]]);
    assert.deepEqual(result.map((d) => [d.line, d.mode, d.direction, d.delayMinutes, d.cancelled, d.platform]), [
        ["F", "train", "Top", 3, true, "2"],
        ["Long", "bus", "", 0, false, ""],
        ["S1", "suburban", "", 0, true, ""],
    ]);
});

test("failures are explained", () => {
    assert.equal(ask("departures", "a", [[429, {}]]).error.kind, "limit");
    assert.equal(ask("departures", "a", [[404, "gone"]]).error.kind, "notfound");
    assert.equal(ask("departures", "a", [[500, {}]]).error.kind, "server");
    assert.equal(ask("searchStops", "a", [[200, "<html>"]]).error.kind, "server");
    assert.deepEqual(ask("searchStops", "a", [[200, null]]).error.kind, "server");
    assert.deepEqual(ask("departures", "a", [[200, {}]]).result, []);
});
