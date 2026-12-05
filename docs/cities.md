# Cities

On the app's Cities page you can mark favorites, so that only they are listed
when you add a stop.

Every city is a [driver](drivers.md). Where a city has its own folder with a
README, it has the details on keys, licence and quirks. Transit data belongs to
its providers and is subject to their terms.

## Included with a direct source

| City | Covers | Source | Your own account | Checked against the live service |
|---|---|---|---|---|
| Berlin and Brandenburg | bus, tram, U-Bahn, S-Bahn, trains, ferries | [v6.bvg.transport.rest](https://v6.bvg.transport.rest/) (community) | no | yes |
| [Bern](../drivers/bern/README.md) | bus, tram, S-Bahn, trains | [transport.opendata.ch](https://transport.opendata.ch/docs.html) (community) | no | yes |
| [Helsinki region](../drivers/helsinki/README.md) | bus, tram, metro, commuter trains, ferries | Digitransit (HSL) | key | **no**, written from the documentation |
| [London](../drivers/london/README.md) | bus, tram, Underground, DLR, Overground, Elizabeth line, river buses | Transport for London | key | without a key only |
| Madrid | EMT buses | EMT MobilityLabs | account | yes |
| [Oslo and Akershus](../drivers/oslo/README.md) | bus, tram, metro, trains, ferries | Entur | no | yes |
| [Prague](../drivers/prague/README.md) | bus, tram, metro, trains, ferries | Golemio, PID open data | key | stop search only |
| [Stockholm](../drivers/stockholm/README.md) | bus, tram, metro, commuter trains, ferries | SL Transport | no | yes |
| [Vaduz](../drivers/vaduz/README.md) | bus, trains | [transport.opendata.ch](https://transport.opendata.ch/docs.html) (community) | no | yes |
| [Vienna](../drivers/vienna/README.md) | bus, tram, U-Bahn, S-Bahn | Wiener Linien open data | no | yes |

### Berlin

The service is run by volunteers, not by BVG. It limits request rates and may
change or disappear.

### Madrid

Needs a free account at <https://mobilitylabs.emtmadrid.es>, entered under
Cities. Account details are kept encrypted (see [SECURITY](../SECURITY.md)). Data:
[Powered by EMT de Madrid](https://www.emtmadrid.es).

## Included through Transitous

[Transitous](https://transitous.org) is a community-run service that offers many
published timetables as one JSON API. It runs on a best effort basis. These
cities need no account and share [core/transitous.js](../core/transitous.js).

Each was checked once against the live service, at night in December 2026: stop
search and departures answered. Times were **not** compared with official
departure boards, and the modes listed are those seen in that check (plus buses
in Athens). "Live data" is the share of departures that carried it then;
the others are timetable times.

| City | Covers | Live data | Notes |
|---|---|---|---|
| Amsterdam | bus, tram, metro, trains, ferries | some |  |
| Andorra la Vella | bus | none | source licensed for non-commercial use |
| Athens | bus, tram, metro | none |  |
| Belgrade | bus | none |  |
| Bratislava | bus, tram, trains | none |  |
| Brussels | bus, tram, metro | none |  |
| Bucharest | bus, tram, metro | some |  |
| Budapest | bus, tram, metro, trains | some |  |
| Chișinău | bus | none |  |
| Copenhagen | bus, metro | none |  |
| Dublin | bus | some |  |
| Kyiv | bus, tram | none |  |
| Lisbon | bus, metro | some |  |
| Ljubljana | bus | none |  |
| Luxembourg City | bus, trains | none | also lists long-distance coaches and trains |
| Monaco | bus | none |  |
| Moscow | bus, tram | none | timetable from a third-party site, no licence listed; freshness unverified |
| Nicosia | bus | none |  |
| Paris | bus, metro, trains | most | community-processed feed |
| Podgorica | bus | none |  |
| Reykjavík | bus | some | live data from a third party |
| Riga | bus, tram, trains | none |  |
| Rome | bus, tram, metro, trains | none |  |
| Sarajevo | bus, tram | none |  |
| Sofia | bus, metro | none |  |
| Tallinn | bus, tram | none |  |
| Tirana | bus | none |  |
| Vilnius | bus | some |  |
| Warsaw | bus, tram, metro | most |  |
| Zagreb | bus, tram | some |  |

The data belongs to the sources listed at <https://transitous.org/sources/>,
each under its own licence. Map and stop information is
[© OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
Transitous accepts only open source, non-commercial apps that are light on the
service ([usage policy](https://transitous.org/api/)), so a commercial fork has
to remove these cities. The app identifies itself to Transitous with its name,
version and this repository's address. Stop ids come from the feeds and may
change when a feed does; remove and add the stop again if that happens. If you
use these cities, consider [donating](https://transitous.org/) to the service.

## Not included yet

State of December 2026.

| City | Why |
|---|---|
| Minsk, Saint Petersburg, Valletta | the test searches on Transitous found no stop in the city, and no direct source is known to work |
| Pristina | Transitous returned only a few trains |
| San Marino | the test search found only a stop on the Italian side of the border |
| Skopje | the test searches found only a few intercity coaches or nothing |

Some included cities could get a direct driver later: Lisbon's suburban buses
have a Carris Metropolitana API that fits protocol 1, the Lisbon metro API needs
a form encoded token request, and Copenhagen's Rejseplanen API has terms that
could not be read yet. Bratislava, Dublin, Moscow, Reykjavik and Zagreb publish
timetable files that protocol 1 cannot unpack and store by itself.
