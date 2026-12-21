.pragma library

// Persistent configuration, kept in Qt's LocalStorage (available on all target platforms).
.import QtQuick.LocalStorage 2.0 as Sql
.import "registry.js" as Registry

var databaseName = "bustable";

function database() {
    var db = Sql.LocalStorage.openDatabaseSync(databaseName, "", "Bus Table configuration", 100000);
    db.transaction(function (tx) {
        tx.executeSql("CREATE TABLE IF NOT EXISTS kv (key TEXT PRIMARY KEY, value TEXT)");
    });
    return db;
}

function read(key, fallback) {
    var result = fallback;
    database().transaction(function (tx) {
        var rows = tx.executeSql("SELECT value FROM kv WHERE key = ?", [key]).rows;
        if (rows.length > 0)
            result = JSON.parse(rows.item(0).value);
    });
    return result;
}

function write(key, value) {
    database().transaction(function (tx) {
        tx.executeSql("INSERT OR REPLACE INTO kv (key, value) VALUES (?, ?)", [key, JSON.stringify(value)]);
    });
}

// Saved stop: { provider, id, name, lines: [selected line names] }
function stops() {
    return read("stops", []);
}

function indexOfStop(list, provider, id) {
    for (var i = 0; i < list.length; i++) {
        if (list[i].provider === provider && list[i].id === id)
            return i;
    }
    return -1;
}

// Adds a stop, or replaces the saved one with the same provider and id.
function saveStop(stop) {
    var list = stops();
    var i = indexOfStop(list, stop.provider, stop.id);
    if (i === -1)
        list.push(stop);
    else
        list[i] = stop;
    write("stops", list);
    publish();
}

function removeStop(provider, id) {
    var list = stops();
    var i = indexOfStop(list, provider, id);
    if (i !== -1) {
        list.splice(i, 1);
        write("stops", list);
        publish();
    }
}

// Puts a removed stop back at its place in the list, for Undo.
function restoreStop(stop, index) {
    var list = stops();
    if (indexOfStop(list, stop.provider, stop.id) !== -1)
        return;
    list.splice(Math.min(index, list.length), 0, stop);
    write("stops", list);
    publish();
}

function remove(key) {
    database().transaction(function (tx) {
        // Overwrites the removed text in the database file.
        tx.executeSql("PRAGMA secure_delete = ON");
        tx.executeSql("DELETE FROM kv WHERE key = ?", [key]);
    });
}

// City accounts hold passwords and API keys. Where the platform has an
// encrypted store, the user interface hands it in here: an object with
// read(name) -> text ("" if it cannot be read) and write(name, text) -> bool.
// Without one (a desktop build) accounts stay in the database as they are.
var vault = null;
// Accounts already read from the vault, which is not free to ask.
var opened = {};

function useVault(object) {
    vault = object || null;
    opened = {};
}

function encrypted() {
    return vault !== null;
}

// Home screen widgets run without the app's database. Where there are widgets,
// the list of stops is copied into the vault, which they can read, as are the
// accounts. Ids of drivers cannot contain ":".
var WIDGET_STOPS = "widget:stops";
var sharing = false;

function shareWithWidgets() {
    sharing = true;
    publish();
}

function publish() {
    if (!sharing || vault === null)
        return;
    vault.write(WIDGET_STOPS, JSON.stringify(stops().map(function (stop) {
        // Moves an account that is still in the database to where widgets look.
        settings(stop.provider);
        var driver = Registry.get(stop.provider);
        return {
            provider: stop.provider, id: stop.id, name: stop.name, lines: stop.lines,
            city: driver ? driver.info.name : stop.provider
        };
    })));
}

function settings(provider) {
    var plain = read("settings:" + provider, null);
    if (vault === null)
        return plain || {};
    if (plain !== null) {
        // Saved by a version without encryption: move it, or try again later.
        saveSettings(provider, plain);
        return plain;
    }
    // Only accounts that were saved are asked for.
    if (!read("vault:" + provider, false))
        return {};
    if (!opened.hasOwnProperty(provider)) {
        var text = vault.read(provider);
        if (!text)
            return {};
        opened[provider] = text;
    }
    return JSON.parse(opened[provider]);
}

// Returns false if the account could not be stored; the saved one is then kept.
function saveSettings(provider, values) {
    if (vault === null) {
        write("settings:" + provider, values);
        return true;
    }
    var text = JSON.stringify(values);
    if (!vault.write(provider, text))
        return false;
    opened[provider] = text;
    write("vault:" + provider, true);
    remove("settings:" + provider);
    return true;
}

// The ids of the cities the user marked as favorites.
function favorites() {
    return read("favorites", []);
}

function setFavorite(id, wanted) {
    var list = favorites().filter(function (other) { return other !== id; });
    if (wanted)
        list.push(id);
    write("favorites", list);
}

// The cities offered when adding a stop: the favorites, or all while there are
// none. Keeps the order of "cities", a list of driver infos.
function offeredCities(cities) {
    var chosen = favorites();
    var offered = cities.filter(function (city) { return chosen.indexOf(city.id) !== -1; });
    return offered.length ? offered : cities;
}

// All cities, the favorites first.
function favoritesFirst(cities) {
    var chosen = favorites();
    function isChosen(city) { return chosen.indexOf(city.id) !== -1; }
    return cities.filter(isChosen).concat(cities.filter(function (city) { return !isChosen(city); }));
}
