.pragma library

// Persistent configuration, kept in Qt's LocalStorage (available on all target platforms).
.import QtQuick.LocalStorage 2.0 as Sql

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
}

function removeStop(provider, id) {
    var list = stops();
    var i = indexOfStop(list, provider, id);
    if (i !== -1) {
        list.splice(i, 1);
        write("stops", list);
    }
}

function settings(provider) {
    return read("settings:" + provider, {});
}

function saveSettings(provider, values) {
    write("settings:" + provider, values);
}
