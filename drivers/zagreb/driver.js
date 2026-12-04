.pragma library

// Zagreb through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "zagreb",
    name: "Zagreb",
    city: "Zagreb",
    country: "HR",
    modes: ["bus", "tram"],
    center: [45.813, 15.977],
    box: [45.74, 15.84, 45.87, 16.12],
    searchHint: "Stop name, e.g. Trg bana"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
