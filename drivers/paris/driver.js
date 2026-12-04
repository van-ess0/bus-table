.pragma library

// Paris through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "paris",
    name: "Paris",
    city: "Paris",
    country: "FR",
    modes: ["bus", "subway", "train"],
    center: [48.857, 2.347],
    box: [48.8, 2.22, 48.91, 2.47],
    searchHint: "Stop name, e.g. Châtelet"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
