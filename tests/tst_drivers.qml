import QtQuick 2.6
import QtTest 1.1
import "../core/transit.js" as Transit
import "../core/registry.js" as Registry
import "../core/protocol.js" as Protocol
import "../drivers/index.js" as Index
import "fixtures_index.js" as Fixtures

// Conformance tests, run for every driver against its recorded replies.
TestCase {
    name: "Drivers"

    function test_declarations() {
        var seen = {}
        Index.drivers.forEach(function (driver) {
            compare(Protocol.validateDriver(driver), [], driver.info.id)
            verify(!seen[driver.info.id], "duplicate id " + driver.info.id)
            seen[driver.info.id] = true
        })
    }

    function test_coverage() {
        compare(Fixtures.fixtures.length, Index.drivers.length)
        Fixtures.fixtures.forEach(function (f) {
            ["searchStops", "departures"].forEach(function (call) {
                verify(f.cases.some(function (c) { return c.call === call && c.expect && c.expect.length > 0 }),
                       f.id + " needs a case for " + call + " that expects results")
            })
        })
    }

    function test_cases_data() {
        var rows = []
        Fixtures.fixtures.forEach(function (f) {
            f.cases.forEach(function (c) { rows.push({ tag: f.id + ": " + c.name, driver: f.id, spec: c }) })
        })
        return rows
    }

    function test_cases(row) {
        var spec = row.spec
        delete Transit.caches[row.driver]
        var replies = spec.replies.slice()
        var urls = []
        var overrides = {
            now: spec.now ? Date.parse(spec.now) : Date.parse("2026-01-01T12:00:00Z"),
            http: function (request, done) {
                urls.push(request.url)
                verify(Protocol.allowedUrl(Registry.get(row.driver).info, request.url), "undeclared host: " + request.url)
                verify(replies.length > 0, "more requests than recorded replies")
                var reply = replies.shift()
                done(null, reply[0], typeof reply[1] === "string" ? reply[1] : JSON.stringify(reply[1]))
                return { abort: function () {} }
            }
        }
        var settings = spec.settings || {}
        var calls = 0, error = null, result = []
        function done(e, r) { calls++; error = e; result = r }

        // Raw output first: invalid items must not go unnoticed by being filtered out.
        // qmllint disable missing-property
        var keep = Protocol.keepValid
        var dropped = []
        Protocol.keepValid = function (list, validate, id) {
            list.forEach(function (item) { dropped = dropped.concat(validate(item)) })
            return keep(list, validate, id)
        }
        if (spec.call === "searchStops")
            Transit.searchStops(row.driver, spec.query, settings, done, overrides)
        else if (spec.call === "departures")
            Transit.departures(row.driver, spec.stopId, settings, done, overrides)
        else if (spec.call === "checkSettings")
            Transit.checkSettings(row.driver, settings, done, overrides)
        else
            fail("unknown call " + spec.call)
        Protocol.keepValid = keep
        // qmllint enable missing-property

        compare(calls, 1, "done must be called exactly once")
        compare(dropped, [], "the driver returned items that break the protocol")
        if (spec.expectError) {
            verify(error !== null, "expected an error")
            compare(error.kind, spec.expectError)
        } else {
            compare(error, null)
        }
        if (spec.expect) {
            compare(result.length, spec.expect.length)
            spec.expect.forEach(function (expected, i) {
                Object.keys(expected).forEach(function (key) {
                    compare(result[i][key], expected[key], "item " + i + " " + key)
                })
            })
        }
        (spec.requests || []).forEach(function (part, i) {
            verify(urls[i] && urls[i].indexOf(part) !== -1, "request " + i + " should contain " + part)
        })
        compare(replies.length, 0, "unused recorded replies")
    }
}
