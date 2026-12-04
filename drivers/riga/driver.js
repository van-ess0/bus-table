.pragma library

// Riga through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "riga",
    name: "Riga",
    city: "Riga",
    country: "LV",
    modes: ["bus", "tram", "train"],
    center: [56.949, 24.106],
    box: [56.85, 23.93, 57.09, 24.33],
    searchHint: "Stop name, e.g. Centrālā stacija"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
