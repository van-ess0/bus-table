.pragma library

// Brussels through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "brussels",
    name: "Brussels",
    city: "Brussels",
    country: "BE",
    modes: ["bus", "tram", "subway"],
    center: [50.847, 4.352],
    box: [50.76, 4.24, 50.92, 4.49],
    searchHint: "Stop name, e.g. De Brouckère"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
