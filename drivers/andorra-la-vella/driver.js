.pragma library

// Andorra la Vella through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "andorra-la-vella",
    name: "Andorra la Vella",
    city: "Andorra la Vella",
    country: "AD",
    modes: ["bus"],
    center: [42.506, 1.521],
    box: [42.43, 1.4, 42.66, 1.8],
    searchHint: "Stop name, e.g. Andorra"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
