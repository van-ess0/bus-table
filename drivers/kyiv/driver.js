.pragma library

// Kyiv through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "kyiv",
    name: "Kyiv",
    city: "Kyiv",
    country: "UA",
    modes: ["bus", "tram"],
    center: [50.447, 30.522],
    box: [50.33, 30.25, 50.6, 30.85],
    searchHint: "Stop name, e.g. Дарницький"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
