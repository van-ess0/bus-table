.pragma library

// Rome through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "rome",
    name: "Rome",
    city: "Rome",
    country: "IT",
    modes: ["bus", "tram", "subway", "train"],
    center: [41.901, 12.5],
    box: [41.78, 12.35, 42.0, 12.65],
    searchHint: "Stop name, e.g. Termini"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
