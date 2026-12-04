.pragma library

// Nicosia through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "nicosia",
    name: "Nicosia",
    city: "Nicosia",
    country: "CY",
    modes: ["bus"],
    center: [35.169, 33.36],
    box: [35.08, 33.27, 35.23, 33.45],
    searchHint: "Stop name, e.g. Solomou"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
