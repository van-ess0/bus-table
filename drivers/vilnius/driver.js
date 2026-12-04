.pragma library

// Vilnius through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "vilnius",
    name: "Vilnius",
    city: "Vilnius",
    country: "LT",
    modes: ["bus"],
    center: [54.687, 25.28],
    box: [54.6, 25.1, 54.8, 25.45],
    searchHint: "Stop name, e.g. Stotis"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
