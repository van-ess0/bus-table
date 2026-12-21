import QtQuick 2.6
import QtTest 1.1
import "../core/transit.js" as Transit
import "../core/store.js" as Store
import "../core/registry.js" as Registry
import "../core/protocol.js" as Protocol
import "../drivers/index.js" as Index

// Offline tests: every HTTP request is answered by a fake.
TestCase {
    name: "Core"

    property var requests: []

    // replies: list of [status, jsonBody], consumed in order.
    function fakeHttp(replies) {
        requests = []
        return function (options, done) {
            requests.push(options)
            var reply = replies.shift()
            done(null, reply[0], typeof reply[1] === "string" ? reply[1] : JSON.stringify(reply[1]))
            return { abort: function () {} }
        }
    }

    function run(call) {
        var out = null
        call(function (error, result) { out = { error: error, result: result } })
        verify(out !== null, "callback was not called")
        return out
    }

    readonly property var account: ({ email: "a@example.org", password: "test" })
    function loginReply(token) { return [200, { code: "01", data: [{ accessToken: token }] }] }

    function init() {
        // Driver caches outlive a test.
        Object.keys(Transit.caches).forEach(function (key) { delete Transit.caches[key] })
    }

    function test_registry() {
        // Must not list the drivers: adding a city may not require editing tests.
        verify(Registry.get("berlin") !== null)
        compare(Registry.all().length, Index.drivers.length)
        compare(Registry.get("nowhere"), null)
    }

    // The driver is untrusted: these run it against a misbehaving one.
    function test_undeclaredHostsAreRefused() {
        var info = Registry.get("berlin").info
        verify(Protocol.allowedUrl(info, "https://v6.bvg.transport.rest/stops"))
        verify(!Protocol.allowedUrl(info, "http://v6.bvg.transport.rest/stops"))
        verify(!Protocol.allowedUrl(info, "https://evil.example/"))
        verify(!Protocol.allowedUrl(info, "https://v6.bvg.transport.rest.evil.example/"))
        verify(!Protocol.allowedUrl(info, "https://v6.bvg.transport.rest@evil.example/"))
    }

    function test_driverExceptionBecomesAnError() {
        // A reply of the wrong shape makes the driver throw while handling it.
        var http = fakeHttp([[200, { departures: 5 }]])
        var out = run(function (done) { Transit.departures("berlin", "1", {}, done, { http: http }) })
        compare(out.error.kind, "server")
        compare(out.result, [])
    }

    function test_invalidItemsAreDropped() {
        var http = fakeHttp([[200, [{ type: "stop", id: "1", name: "Good" }, { type: "stop", id: "2" }]]])
        var out = run(function (done) { Transit.searchStops("berlin", "go", {}, done, { http: http }) })
        compare(out.result.map(function (s) { return s.name }), ["Good"])
    }

    function test_madridNeedsSetup() {
        var out = run(function (done) { Transit.departures("madrid", "72", {}, done) })
        compare(out.error.kind, "config")
    }

    function test_madridArrivalsAndTokenReuse() {
        var arrivals = [200, { code: "00", data: [{ Arrive: [
            { line: "27", destination: "ATOCHA", estimateArrive: 600 },
            { line: "5", destination: "SOL", estimateArrive: 90 },
            { line: "5", destination: "SOL", estimateArrive: 999999 },
            { line: "N14", destination: "CIBELES", estimateArrive: 888888 }
        ] }] }]
        var http = fakeHttp([loginReply("t1"), arrivals, arrivals])
        var call = function (done) { Transit.departures("madrid", "72", account, done, { http: http, now: 1000000 }) }
        var out = run(call)
        compare(out.result.map(function (d) { return d.line }), ["5", "27"])
        compare(out.result[0].time, 1090000)
        run(call)
        compare(requests.length, 3)
        compare(requests[2].headers.accessToken, "t1")
    }

    function test_madridRefreshesRefusedToken() {
        var http = fakeHttp([loginReply("old"), [401, { code: "80" }], loginReply("new"),
                             [200, { code: "00", data: [{ Arrive: [] }] }]])
        var out = run(function (done) { Transit.departures("madrid", "72", account, done, { http: http }) })
        compare(out.error, null)
        compare(requests[3].headers.accessToken, "new")
    }

    function test_madridCheckSettings() {
        var http = fakeHttp([loginReply("t"), [200, { code: "89" }]])
        var errors = []
        var call = function () { Transit.checkSettings("madrid", account, function (e) { errors.push(e) }, { http: http }) }
        call()
        call() // logs in again despite the cached token
        compare(errors[0], null)
        compare(errors[1].kind, "auth")
        compare(requests.length, 2)
    }

    function test_madridSearchByName() {
        var http = fakeHttp([loginReply("t"), [200, { code: "00", data: [
            { node: 72, name: "Cibeles" }, { node: 80, name: "Atocha - Estación" }] }]])
        var call = function (done) { Transit.searchStops("madrid", "estacion", account, done, { http: http }) }
        compare(run(call).result[0].id, "80")
        run(call)
        compare(requests.length, 2) // the stop list is cached
        compare(requests[1].body, undefined)
    }

    function test_madridSearchByWordsAndFailure() {
        var http = fakeHttp([loginReply("t"), [200, { code: "90", description: "Error in lines" }],
                             [200, { code: "00", data: [{ node: 1, name: "Puerta de Atocha" }] }]])
        var call = function (done) { Transit.searchStops("madrid", "atocha puerta", account, done, { http: http }) }
        compare(run(call).error.kind, "server") // not "unknown stop"
        compare(run(call).result.length, 1)
    }

    function test_lines() {
        var list = [{ line: "27" }, { line: "5" }, { line: "N1" }, { line: "5" }]
        compare(Transit.lineNames(list), ["5", "27", "N1"])
        compare(Transit.filterByLines(list, ["5"]).length, 2)
        compare(Transit.filterByLines(list, []).length, 4)
    }

    function test_filterChoices() {
        var list = [{ line: "27" }, { line: "5" }, { line: "N1" }]
        compare(Transit.filterChoices(list, [], []), ["5", "27", "N1"])
        // A saved line comes first, even without trips.
        compare(Transit.filterChoices(list, ["100"], ["100"]), ["100", "5", "27", "N1"])
        // Lines selected later keep their sorted place.
        compare(Transit.filterChoices(list, ["27"], []), ["5", "27", "N1"])
    }

    function test_store() {
        Store.databaseName = "bustable-test"
        Store.write("stops", [])
        Store.saveStop({ provider: "berlin", id: "1", name: "A", lines: [] })
        Store.saveStop({ provider: "berlin", id: "1", name: "A", lines: ["S7"] })
        compare(Store.stops().length, 1)
        compare(Store.stops()[0].lines, ["S7"])
        Store.removeStop("berlin", "1")
        compare(Store.stops().length, 0)
        Store.saveStop({ provider: "berlin", id: "2", name: "B", lines: [] })
        Store.restoreStop({ provider: "berlin", id: "1", name: "A", lines: [] }, 0)
        compare(Store.stops()[0].id, "1")
        Store.removeStop("berlin", "1")
        Store.removeStop("berlin", "2")

        Store.write("favorites", [])
        Store.setFavorite("oslo", true)
        compare(Store.offeredCities([{ id: "bern" }, { id: "oslo" }]).length, 1)
        compare(Store.favoritesFirst([{ id: "bern" }, { id: "oslo" }])[0].id, "oslo")
        Store.setFavorite("oslo", false)
        compare(Store.offeredCities([{ id: "bern" }, { id: "oslo" }]).length, 2)
    }

    QtObject {
        id: vault
        property var saved: ({})
        function read(name) { return saved[name] || "" }
        function write(name, text) { saved[name] = text; return true }
    }

    function test_accountsMoveIntoTheVault() {
        Store.databaseName = "bustable-test"
        Store.useVault(null)
        Store.saveSettings("madrid", account)
        Store.useVault(vault)
        compare(Store.settings("madrid"), account)
        compare(Store.read("settings:madrid", null), null)
        Store.useVault(vault)
        compare(Store.settings("madrid"), account)
        Store.useVault(null)
        compare(Store.settings("madrid"), {})
    }
}
