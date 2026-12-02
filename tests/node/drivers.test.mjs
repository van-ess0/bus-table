// The recorded replies of every driver, replayed for coverage.
// tests/tst_drivers.qml checks the same cases, more strictly, on the real QML engine.
import assert from "node:assert/strict";
import { test } from "node:test";
import { network, run } from "./fake.mjs";
import { load } from "./qml.mjs";

const transit = load("core/transit.js");
const { fixtures } = load("tests/fixtures_index.js");

for (const { id, cases } of fixtures) {
    for (const spec of cases) {
        test(`${id}: ${spec.name}`, () => {
            delete transit.caches[id];
            const replies = [...spec.replies];
            const options = {
                http: network(replies).http,
                now: Date.parse(spec.now ?? "2026-01-01T12:00:00Z"),
            };
            const settings = spec.settings ?? {};
            const { error, result } = run((done) => {
                if (spec.call === "searchStops")
                    transit.searchStops(id, spec.query, settings, done, options);
                else if (spec.call === "departures")
                    transit.departures(id, spec.stopId, settings, done, options);
                else transit.checkSettings(id, settings, done, options);
            });
            assert.equal(error?.kind, spec.expectError);
            if (spec.expect) {
                assert.equal(result.length, spec.expect.length);
                spec.expect.forEach((expected, i) => {
                    for (const [key, value] of Object.entries(expected))
                        assert.equal(result[i][key], value, `item ${i} ${key}`);
                });
            }
            assert.equal(replies.length, 0, "unused recorded replies");
        });
    }
}
