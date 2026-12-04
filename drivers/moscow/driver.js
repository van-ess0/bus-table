.pragma library

// Moscow through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "moscow",
    name: "Moscow",
    city: "Moscow",
    country: "RU",
    modes: ["bus", "tram"],
    center: [55.756, 37.617],
    box: [55.55, 37.3, 55.95, 37.9],
    searchHint: "Stop name, e.g. Киевский вокзал"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
