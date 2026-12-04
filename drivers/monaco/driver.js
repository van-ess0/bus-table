.pragma library

// Monaco through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "monaco",
    name: "Monaco",
    city: "Monaco",
    country: "MC",
    modes: ["bus"],
    center: [43.738, 7.424],
    box: [43.724, 7.405, 43.753, 7.445],
    searchHint: "Stop name, e.g. Casino"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
