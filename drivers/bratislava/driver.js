.pragma library

// Bratislava through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "bratislava",
    name: "Bratislava",
    city: "Bratislava",
    country: "SK",
    modes: ["bus", "tram", "train"],
    center: [48.145, 17.107],
    box: [48.05, 16.95, 48.27, 17.28],
    searchHint: "Stop name, e.g. Hlavná stanica"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
