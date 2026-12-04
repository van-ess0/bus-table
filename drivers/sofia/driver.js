.pragma library

// Sofia through Transitous; the work is done in core/transitous.js.
.import "../../core/transitous.js" as Transitous

var service = Transitous.city({
    id: "sofia",
    name: "Sofia",
    city: "Sofia",
    country: "BG",
    modes: ["bus", "subway"],
    center: [42.698, 23.322],
    box: [42.62, 23.22, 42.76, 23.45],
    searchHint: "Stop name, e.g. Сердика"
});

var info = service.info;
var searchStops = service.searchStops;
var departures = service.departures;
