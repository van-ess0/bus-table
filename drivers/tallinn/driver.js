.pragma library

// Tallinn through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "tallinn",
    name: "Tallinn",
    city: "Tallinn",
    country: "EE",
    modes: ["bus", "tram"],
    center: [59.437, 24.754],
    box: [59.35, 24.55, 59.5, 24.95],
    searchHint: "Stop name, e.g. Viru"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
