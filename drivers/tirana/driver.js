.pragma library

// Tirana through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "tirana",
    name: "Tirana",
    city: "Tirana",
    country: "AL",
    modes: ["bus"],
    center: [41.327, 19.819],
    box: [41.28, 19.75, 41.37, 19.89],
    searchHint: "Stop name, e.g. Skënderbej"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
