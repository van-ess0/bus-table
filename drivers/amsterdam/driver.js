.pragma library

// Amsterdam through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "amsterdam",
    name: "Amsterdam",
    city: "Amsterdam",
    country: "NL",
    modes: ["bus", "tram", "subway", "train", "ferry"],
    center: [52.373, 4.893],
    box: [52.27, 4.72, 52.44, 5.02],
    searchHint: "Stop name, e.g. Centraal Station"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
