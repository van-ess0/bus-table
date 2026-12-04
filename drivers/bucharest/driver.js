.pragma library

// Bucharest through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "bucharest",
    name: "Bucharest",
    city: "Bucharest",
    country: "RO",
    modes: ["bus", "tram", "subway"],
    center: [44.427, 26.103],
    box: [44.33, 25.95, 44.55, 26.25],
    searchHint: "Stop name, e.g. Unirii"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
