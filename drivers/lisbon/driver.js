.pragma library

// Lisbon through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "lisbon",
    name: "Lisbon",
    city: "Lisbon",
    country: "PT",
    modes: ["bus", "subway"],
    center: [38.725, -9.15],
    box: [38.68, -9.25, 38.8, -9.08],
    searchHint: "Stop name, e.g. Marquês de Pombal"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
