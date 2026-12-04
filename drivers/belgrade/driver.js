.pragma library

// Belgrade through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "belgrade",
    name: "Belgrade",
    city: "Belgrade",
    country: "RS",
    modes: ["bus"],
    center: [44.816, 20.46],
    box: [44.68, 20.25, 44.92, 20.65],
    searchHint: "Stop name, e.g. Trg Republike"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
