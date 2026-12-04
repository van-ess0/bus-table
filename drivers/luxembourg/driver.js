.pragma library

// Luxembourg City through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "luxembourg",
    name: "Luxembourg City",
    city: "Luxembourg City",
    country: "LU",
    modes: ["bus", "train"],
    center: [49.6, 6.133],
    box: [49.56, 6.06, 49.66, 6.21],
    searchHint: "Stop name, e.g. Gare Centrale"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
