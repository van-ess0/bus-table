.pragma library

// Reykjavík through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "reykjavik",
    name: "Reykjavík",
    city: "Reykjavík",
    country: "IS",
    modes: ["bus"],
    center: [64.147, -21.935],
    box: [64.05, -22.1, 64.2, -21.7],
    searchHint: "Stop name, e.g. Lækjartorg"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
