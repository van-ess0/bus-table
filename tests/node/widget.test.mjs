import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import vm from "node:vm";
import { load } from "./qml.mjs";

const widget = load("core/widget.js");
const now = Date.parse("2026-12-05T12:00:00+01:00");
const departure = (line, minutes) => ({
    when: new Date(now + minutes * 60000).toISOString(),
    plannedWhen: new Date(now + minutes * 60000).toISOString(),
    line: { name: line, product: "tram" },
    direction: "Hackescher Markt",
});
const stop = { provider: "berlin", id: "900100003", name: "Alexanderplatz", lines: ["M4"] };

// A host like the native ones: it answers each request with the next reply.
function host(engine, replies) {
    const state = { requests: [], result: undefined };
    state.send = (number, request) => {
        state.requests.push(JSON.parse(request));
        const [status, body] = replies.shift();
        engine.reply(number, status, JSON.stringify(body));
        // A second answer to the same request is ignored.
        engine.reply(number, status, "");
    };
    state.finished = (json) => (state.result = JSON.parse(json));
    return state;
}

function check(engine) {
    const answering = host(engine, [[200, { departures: [departure("M4", 3), departure("M5", 4)] }]]);
    engine.load({ stop, settings: {}, now }, answering);
    assert.match(answering.requests[0].url, /^https:\/\/v6\.bvg\.transport\.rest\/stops\/900100003\//);
    assert.equal(answering.requests[0].method, "GET");
    assert.equal(answering.result.error, "");
    assert.match(answering.result.attribution, /BVG/);
    assert.deepEqual(
        answering.result.departures.map((d) => [d.line, d.time, d.color]),
        [["M4", now + 180000, "#be1414"]],
    );
}

test("a widget loads the departures of a stop through its host", () => {
    check(widget);
});

test("a widget may choose its own lines", () => {
    const both = [[200, { departures: [departure("M4", 3), departure("M5", 4)] }]];
    const shown = (lines) => {
        const answering = host(widget, [...both]);
        widget.load({ stop, settings: {}, now, lines }, answering);
        // Every line found is offered, whatever is shown.
        assert.deepEqual(answering.result.lines, ["M4", "M5"]);
        return answering.result.departures.map((d) => d.line);
    };
    assert.deepEqual(shown(["M5"]), ["M5"]);
    assert.deepEqual(shown([]), ["M4", "M5"]);
    assert.deepEqual(shown(undefined), ["M4"]);
});

test("a widget reports errors", () => {
    const offline = host(widget, [[0, null]]);
    widget.load({ stop, now }, offline);
    assert.equal(offline.result.error, "No connection to the server");
    assert.deepEqual(offline.result.departures, []);

    const gone = host(widget, []);
    widget.load({ stop: { ...stop, provider: "nowhere" }, now }, gone);
    assert.equal(gone.result.attribution, "");
    assert.match(gone.result.error, /No driver/);
});

test("requests with a body and abandoned requests", () => {
    const sent = [];
    const send = widget.transport({ send: (number, request) => sent.push([number, JSON.parse(request)]) });
    let answered = false;
    const handle = send({ url: "https://example.org", method: "POST", body: { a: 1 } }, () => (answered = true));
    handle.abort();
    widget.reply(sent[0][0], 200, "");
    assert.equal(answered, false);
    assert.equal(sent[0][1].body, '{"a":1}');
});

test("the bundle works in a plain JavaScript engine", () => {
    const directory = mkdtempSync(join(tmpdir(), "bustable-"));
    try {
        const output = join(directory, "widget.js");
        execFileSync("python3", [fileURLToPath(new URL("../../tools/bundle.py", import.meta.url)), output]);
        const context = vm.createContext({ console });
        vm.runInContext(readFileSync(output, "utf8"), context);
        // Values have to be copied out of the other context to compare them.
        check({
            load: (job, h) => context.Widget.load(job, h),
            reply: (...answer) => context.Widget.reply(...answer),
        });
    } finally {
        rmSync(directory, { recursive: true, force: true });
    }
});
