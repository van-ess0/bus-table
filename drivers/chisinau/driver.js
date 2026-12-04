.pragma library

// Chișinău through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "chisinau",
    name: "Chișinău",
    city: "Chișinău",
    country: "MD",
    modes: ["bus"],
    center: [47.025, 28.83],
    box: [46.94, 28.7, 47.09, 28.95],
    searchHint: "Stop name, e.g. Stefan cel Mare"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
