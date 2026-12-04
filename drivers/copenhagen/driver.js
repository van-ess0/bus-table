.pragma library

// Copenhagen through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "copenhagen",
    name: "Copenhagen",
    city: "Copenhagen",
    country: "DK",
    modes: ["bus", "subway"],
    center: [55.676, 12.569],
    box: [55.6, 12.45, 55.74, 12.66],
    searchHint: "Stop name, e.g. Rådhuspladsen"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
