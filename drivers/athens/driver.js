.pragma library

// Athens through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "athens",
    name: "Athens",
    city: "Athens",
    country: "GR",
    modes: ["bus", "tram", "subway"],
    center: [37.975, 23.735],
    box: [37.85, 23.55, 38.12, 23.95],
    searchHint: "Stop name, e.g. Σύνταγμα"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
