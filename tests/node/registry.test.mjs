// Runs in its own process: it breaks a driver before the registry first reads the list.
import assert from "node:assert/strict";
import { test } from "node:test";
import { load } from "./qml.mjs";

test("a driver that breaks the protocol is skipped", () => {
    const index = load("drivers/index.js");
    const registry = load("core/registry.js");
    const total = index.drivers.length;
    index.drivers.push({ info: { id: "broken" } });
    assert.equal(registry.get("broken"), null);
    assert.equal(registry.all().length, total);
});
