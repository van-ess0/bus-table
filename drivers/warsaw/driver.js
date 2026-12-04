.pragma library

// Warsaw through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "warsaw",
    name: "Warsaw",
    city: "Warsaw",
    country: "PL",
    modes: ["bus", "tram", "subway"],
    center: [52.23, 21.012],
    box: [52.1, 20.85, 52.37, 21.27],
    searchHint: "Stop name, e.g. Centrum"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
