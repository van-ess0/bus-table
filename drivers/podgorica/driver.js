.pragma library

// Podgorica through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "podgorica",
    name: "Podgorica",
    city: "Podgorica",
    country: "ME",
    modes: ["bus"],
    center: [42.441, 19.263],
    box: [42.38, 19.18, 42.5, 19.35],
    searchHint: "Stop name, e.g. Bulevar"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
