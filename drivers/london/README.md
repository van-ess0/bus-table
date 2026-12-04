# London (TfL)

Source: the [Transport for London Unified API](https://api.tfl.gov.uk).

## Key and licence

Register at <https://api-portal.tfl.gov.uk> and enter the app key. The
[licence](https://tfl.gov.uk/corporate/terms-and-conditions/transport-data-service)
is based on the Open Government Licence 2.0, applies from registration, limits
traffic to 500 calls per minute per feed and asks for the attribution the driver
shows.

## Coverage

Buses, Underground, DLR, Overground, Elizabeth line, trams and river buses.
National Rail services are not part of this API, and the cable car is left out.

## Quirks

- A hub (`HUB...`) gives the departures of its stations and piers (of its bus stops
  only if no station there has TfL services); otherwise its bus stops
  are separate search results. A hub or bus stop pair (`490G...`) takes one
  request per stop, at most 8.
- Overground and Elizabeth line stations use `ArrivalDepartures`, which has
  planned times and cancellations. Elsewhere there are only predictions, so the
  planned time equals the expected one.
- A wrong key is answered with HTTP 429 and a plain text body.

## Verification

Search and departures were run against the live service without a key (anonymous
requests are accepted at a lower limit). A valid key was not tried.
