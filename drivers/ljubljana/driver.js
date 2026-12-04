.pragma library

// Ljubljana through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "ljubljana",
    name: "Ljubljana",
    city: "Ljubljana",
    country: "SI",
    modes: ["bus"],
    center: [46.056, 14.506],
    box: [45.99, 14.4, 46.13, 14.65],
    searchHint: "Stop name, e.g. Bavarski dvor"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
