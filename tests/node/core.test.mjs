import assert from "node:assert/strict";
import { beforeEach, test } from "node:test";
import { network, run } from "./fake.mjs";
import { load, modules } from "./qml.mjs";

// An in-memory stand-in for the statements the store uses.
const tables = new Map();
modules["QtQuick.LocalStorage"].LocalStorage = {
    openDatabaseSync(name) {
        if (!tables.has(name)) tables.set(name, new Map());
        const table = tables.get(name);
        return {
            transaction(work) {
                work({
                    executeSql(sql, values) {
                        if (sql.startsWith("INSERT")) table.set(values[0], values[1]);
                        if (sql.startsWith("DELETE")) table.delete(values[0]);
                        const found = sql.startsWith("SELECT") && table.has(values[0]);
                        const rows = found ? [{ value: table.get(values[0]) }] : [];
                        return { rows: { length: rows.length, item: (i) => rows[i] } };
                    },
                });
            },
        };
    },
};

const transit = load("core/transit.js");
const protocol = load("core/protocol.js");
const registry = load("core/registry.js");
const store = load("core/store.js");
const util = load("core/util.js");
const http = load("core/http.js");

const account = { email: "a@example.org", password: "test" };
const loginReply = (token, expiry) => [
    200,
    { code: "01", data: [{ accessToken: token, tokenDteExpiration: expiry && { $date: expiry } }] },
];

beforeEach(() => {
    for (const key of Object.keys(transit.caches)) delete transit.caches[key];
    tables.clear();
});

test("unknown drivers and missing settings are configuration errors", () => {
    assert.equal(run((done) => transit.departures("nowhere", "1", {}, done)).error.kind, "config");
    assert.equal(run((done) => transit.searchStops("madrid", "x", {}, done)).error.kind, "config");
    assert.deepEqual(transit.missingSettings("nowhere", {}), []);
    assert.equal(transit.missingSettings("madrid", { email: "a" }).length, 1);
});

test("a driver without an account check passes it", () => {
    assert.equal(run((done) => transit.checkSettings("berlin", {}, done)).error, null);
});

test("a driver that throws, at once or on a reply, reports an error once", () => {
    const throwing = () => {
        throw new Error("boom");
    };
    const first = run((done) => transit.departures("berlin", "1", {}, done, { http: throwing }));
    assert.equal(first.error.kind, "server");
    const late = network([[200, { departures: 5 }]]);
    const second = run((done) => transit.departures("berlin", "1", {}, done, { http: late.http }));
    assert.equal(second.error.kind, "server");
});

test("requests to undeclared hosts or without HTTPS are refused", () => {
    const info = registry.get("berlin").info;
    assert.ok(protocol.allowedUrl(info, "https://v6.bvg.transport.rest:443/stops"));
    for (const url of [
        undefined,
        "http://v6.bvg.transport.rest/",
        "https://evil.example/",
        "https://v6.bvg.transport.rest.evil.example/",
        "https://v6.bvg.transport.rest@evil.example/",
    ])
        assert.equal(protocol.allowedUrl(info, url), false, String(url));

    const driver = registry.get("berlin");
    const original = driver.info.hosts;
    driver.info.hosts = ["other.example"];
    const net = network([]);
    const out = run((done) => transit.departures("berlin", "1", {}, done, { http: net.http }));
    driver.info.hosts = original;
    assert.equal(out.error.kind, "server");
    assert.equal(net.requests.length, 0);
});

test("text from a server cannot become rich text", () => {
    const stop = { id: "<1", name: "<img src=x>", detail: "a<b" };
    const [kept] = protocol.keepValid([stop], protocol.validateStop, "berlin");
    assert.deepEqual(kept, { id: "<1", name: "\u2039img src=x>", detail: "a\u2039b" });
    const net = network([[200, { code: "99", description: "<img src=x>" }]]);
    const out = run((done) => transit.checkSettings("madrid", account, done, { http: net.http }));
    assert.ok(!out.error.message.includes("<"));
});

test("incomplete declarations and results are described", () => {
    assert.deepEqual(protocol.validateDriver(null), ['no "info" object']);
    assert.ok(protocol.validateDriver({ info: {} }).length > 8);
    const info = { ...registry.get("berlin").info, configFields: [{}] };
    assert.ok(protocol.validateDriver({ info }).some((p) => p.includes("config field")));
    assert.equal(protocol.validateStop(null).length, 2);
    assert.equal(protocol.validateStop({ id: "1", name: "a" }).length, 1);
    assert.deepEqual(protocol.validateDeparture(null), ["not an object"]);
    assert.equal(protocol.validateDeparture({}).length, 9);
});

test("invalid results are dropped", () => {
    const net = network([[200, [{ type: "stop", id: "1", name: "Good" }, { type: "stop", id: "2" }]]]);
    const out = run((done) => transit.searchStops("berlin", "go", {}, done, { http: net.http }));
    assert.deepEqual(
        out.result.map((s) => s.name),
        ["Good"],
    );
});

test("line names, filters and countdowns", () => {
    const list = ["27", "N1", "5", "5", "M4"].map((line) => ({ line }));
    assert.deepEqual(transit.lineNames(list), ["5", "27", "M4", "N1"]);
    assert.equal(transit.filterByLines(list, ["5"]).length, 2);
    assert.equal(transit.filterByLines(list, []).length, 5);
    assert.deepEqual(transit.filterChoices(list, ["100"], ["100"]), ["100", "5", "27", "M4", "N1"]);
    assert.deepEqual(transit.filterChoices(list, ["27"], []), ["5", "27", "M4", "N1"]);
    assert.equal(transit.modeColor("tram"), "#be1414");
    assert.equal(transit.modeColor("balloon"), transit.modeColor("bus"));
    assert.equal(transit.minutesUntil(120000, 0), 2);
    assert.equal(transit.minutesUntil(0, 120000), 0);
});

test("Berlin reports unknown stops and network failures", () => {
    const net = network([[404, {}], [500, {}], { error: util.error("network", "offline") }]);
    const call = (done) => transit.departures("berlin", "1", {}, done, { http: net.http });
    assert.equal(run(call).error.kind, "notfound");
    assert.equal(run(call).error.kind, "server");
    assert.equal(run(call).error.kind, "network");
});

test("Madrid reuses its token and stop list, and logs in again when refused", () => {
    const net = network([
        loginReply("old", 9e12),
        [200, { code: "00", data: [{ node: 1, name: "Atocha" }] }],
        [401, { code: "80" }],
        loginReply("new"),
        [200, { code: "00", data: [{ Arrive: [] }] }],
    ]);
    const options = { http: net.http, now: 1000 };
    const search = (done) => transit.searchStops("madrid", "atocha", account, done, options);
    assert.equal(run(search).result.length, 1);
    assert.equal(run(search).result.length, 1);
    assert.equal(net.requests.length, 2);
    run((done) => transit.departures("madrid", "1", account, done, options));
    assert.equal(net.requests.at(-1).headers.accessToken, "new");
});

test("Madrid explains failures", () => {
    const kind = (replies, query = "1") => {
        delete transit.caches.madrid;
        const net = network(replies);
        return run((done) => transit.departures("madrid", query, account, done, { http: net.http }))
            .error.kind;
    };
    assert.equal(kind([[200, { code: "98" }]]), "limit");
    assert.equal(kind([{ error: util.error("network", "offline") }]), "network");
    assert.equal(kind([loginReply("t"), [200, { code: "90" }]]), "notfound");
    assert.equal(kind([loginReply("t"), [200, { code: "77", description: "broken" }]]), "server");
    assert.equal(kind([loginReply("t"), { error: util.error("network", "offline") }]), "network");

    delete transit.caches.madrid;
    const unknown = network([loginReply("t"), [200, { code: "90" }]]);
    const found = run((done) =>
        transit.searchStops("madrid", "99999", account, done, { http: unknown.http }),
    );
    assert.equal(found.error, null);
    assert.deepEqual(found.result, []);
});

test("non JSON replies and aborted chains", () => {
    const reply = (status) => run((done) => util.getJson({ http: network([[status, "<"]]).http }, { url: "" }, done));
    assert.equal(reply(429).error.kind, "limit");
    assert.equal(reply(500).error.kind, "server");
    let aborted = 0;
    const handle = { abort: () => aborted++ };
    const chain = util.chain();
    chain.set(handle);
    chain.abort();
    chain.set(handle);
    assert.equal(aborted, 2);
    assert.equal(chain.aborted(), true);
});

test("the HTTP wrapper sends requests and reports their outcome", () => {
    let last;
    globalThis.XMLHttpRequest = class {
        headers = {};
        constructor() {
            last = this;
        }
        open(method, url) {
            Object.assign(this, { method, url });
        }
        setRequestHeader(name, value) {
            this.headers[name] = value;
        }
        send(body) {
            this.body = body;
        }
        abort() {
            this.stopped = true;
        }
        finish(status, text) {
            Object.assign(this, { readyState: 4, status, responseText: text });
            this.onreadystatechange();
        }
    };
    const results = [];
    const done = (...args) => results.push(args);

    http.request({ url: "u", method: "POST", body: { a: 1 }, headers: { k: "v" } }, done);
    assert.equal(last.body, '{"a":1}');
    assert.deepEqual(last.headers, { k: "v", "Content-Type": "application/json" });
    last.readyState = 2;
    last.onreadystatechange();
    last.finish(200, "ok");
    assert.deepEqual(results.pop(), [null, 200, "ok"]);

    http.request({ url: "https://api.example:8443/path?q=1" }, done);
    assert.deepEqual(last.headers, { "X-Bustable-Origin": "https://api.example:8443" });
    last.finish(200, "ok");
    results.pop();

    http.request({ url: "u" }, done);
    assert.equal(last.method, "GET");
    last.finish(0, "");
    assert.equal(results.pop()[0].kind, "network");

    http.request({ url: "u" }, done).abort();
    last.finish(0, "");
    assert.equal(last.stopped, true);
    assert.equal(results.length, 0);
});

test("saved stops and settings", () => {
    const stop = { provider: "berlin", id: "1", name: "A", lines: [] };
    store.saveStop(stop);
    store.saveStop({ ...stop, lines: ["S7"] });
    assert.deepEqual(store.stops(), [{ ...stop, lines: ["S7"] }]);
    store.removeStop("berlin", "2");
    const other = { provider: "berlin", id: "2", name: "B", lines: [] };
    store.saveStop(other);
    store.removeStop("berlin", "1");
    assert.deepEqual(store.stops(), [other]);
    // Undo: back in front, not twice, and at the end if the list got shorter.
    store.restoreStop({ ...stop, lines: ["S7"] }, 0);
    store.restoreStop({ ...stop, lines: ["S7"] }, 0);
    assert.deepEqual(store.stops().map((s) => s.id), ["1", "2"]);
    store.removeStop("berlin", "2");
    store.restoreStop(other, 9);
    assert.deepEqual(store.stops().map((s) => s.id), ["1", "2"]);
    store.removeStop("berlin", "1");
    store.removeStop("berlin", "2");
    assert.deepEqual(store.stops(), []);
    const cities = [{ id: "bern" }, { id: "oslo" }, { id: "riga" }];
    const ids = (list) => list.map((city) => city.id);
    assert.deepEqual(ids(store.offeredCities(cities)), ["bern", "oslo", "riga"]);
    store.setFavorite("riga", true);
    store.setFavorite("oslo", true);
    store.setFavorite("oslo", true);
    store.setFavorite("gone", true);
    assert.deepEqual(store.favorites(), ["riga", "oslo", "gone"]);
    assert.deepEqual(ids(store.offeredCities(cities)), ["oslo", "riga"]);
    assert.deepEqual(ids(store.favoritesFirst(cities)), ["oslo", "riga", "bern"]);
    store.setFavorite("riga", false);
    store.setFavorite("oslo", false);
    assert.deepEqual(ids(store.offeredCities(cities)), ["bern", "oslo", "riga"]);
    store.saveSettings("madrid", account);
    assert.deepEqual(store.settings("madrid"), account);
    assert.deepEqual(store.settings("berlin"), {});
});

test("accounts move into the encrypted store", () => {
    const saved = new Map();
    let reads = 0;
    let broken = true;
    const vault = {
        read(name) {
            reads += 1;
            return broken ? "" : (saved.get(name) ?? "");
        },
        write(name, text) {
            if (!broken) saved.set(name, text);
            return !broken;
        },
    };
    store.useVault(null);
    assert.equal(store.encrypted(), false);
    assert.equal(store.saveSettings("prague", account), true);

    store.useVault(vault);
    assert.equal(store.encrypted(), true);
    // The store fails: the account stays where it was and keeps working.
    assert.deepEqual(store.settings("prague"), account);
    assert.deepEqual(store.read("settings:prague", null), account);
    assert.equal(store.saveSettings("prague", { apiKey: "new" }), false);
    assert.deepEqual(store.settings("prague"), account);

    broken = false;
    assert.deepEqual(store.settings("prague"), account);
    assert.equal(store.read("settings:prague", null), null);
    assert.deepEqual(JSON.parse(saved.get("prague")), account);

    // A new start: read from the store once, unreadable accounts are not remembered.
    store.useVault(vault);
    reads = 0;
    broken = true;
    assert.deepEqual(store.settings("prague"), {});
    broken = false;
    assert.deepEqual(store.settings("prague"), account);
    assert.deepEqual(store.settings("prague"), account);
    assert.equal(reads, 2);
    // Cities without an account do not reach the store.
    assert.deepEqual(store.settings("oslo"), {});
    assert.equal(reads, 2);
    assert.equal(store.saveSettings("prague", { apiKey: "new" }), true);
    assert.deepEqual(store.settings("prague"), { apiKey: "new" });
    store.useVault(null);
});

test("stops are shared with widgets", () => {
    const saved = new Map();
    store.write("stops", []);
    store.saveSettings("prague", account);
    store.useVault({ read: (name) => saved.get(name) ?? "", write: (name, text) => !!saved.set(name, text) });
    store.shareWithWidgets();
    assert.equal(saved.get("widget:stops"), "[]");
    const stop = { provider: "prague", id: "1", name: "A", lines: ["9"] };
    store.saveStop(stop);
    store.saveStop({ provider: "gone", id: "2", name: "B", lines: [] });
    const shared = JSON.parse(saved.get("widget:stops"));
    assert.deepEqual(shared[0], { ...stop, city: registry.get("prague").info.name });
    assert.equal(shared[1].city, "gone");
    // The widget finds the account next to the list.
    assert.deepEqual(JSON.parse(saved.get("prague")), account);
    store.removeStop("gone", "2");
    store.removeStop("prague", "1");
    assert.equal(saved.get("widget:stops"), "[]");
    store.useVault(null);
});
