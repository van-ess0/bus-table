.pragma library

// Budapest through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "budapest",
    name: "Budapest",
    city: "Budapest",
    country: "HU",
    modes: ["bus", "tram", "subway", "train"],
    center: [47.497, 19.054],
    box: [47.35, 18.9, 47.62, 19.34],
    searchHint: "Stop name, e.g. Deák Ferenc tér"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
