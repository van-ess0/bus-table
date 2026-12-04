.pragma library

// Sarajevo through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "sarajevo",
    name: "Sarajevo",
    city: "Sarajevo",
    country: "BA",
    modes: ["bus", "tram"],
    center: [43.859, 18.431],
    box: [43.8, 18.25, 43.9, 18.5],
    searchHint: "Stop name, e.g. Baščaršija"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
