.pragma library

// Dublin through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "dublin",
    name: "Dublin",
    city: "Dublin",
    country: "IE",
    modes: ["bus"],
    center: [53.344, -6.263],
    box: [53.22, -6.45, 53.45, -6.05],
    searchHint: "Stop name, e.g. Dame Street"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
