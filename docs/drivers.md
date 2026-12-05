# City drivers

Every city or transit service is a **driver**: a folder that plugs into the app
through the protocol below. Adding a city is a pull request that adds one folder.

```
drivers/<id>/driver.js     the driver
drivers/<id>/fixtures.js   recorded replies used to test it
drivers/<id>/README.md     optional: how to get an account, quirks of the API
```

`<id>` is lower case words joined by `-`: the city, or `city-operator` when a
city has several services. It is permanent, because users' saved stops refer to it.

## Adding a driver

```sh
tools/drivers.py new paris-ratp    # copies drivers/_template
# edit driver.js and fixtures.js
tools/drivers.py index             # only needed if you add or rename folders by hand
tools/check.sh
```

Commit your folder and the two regenerated lists (`drivers/index.js`,
`tests/fixtures_index.js`). If those conflict with another pull request, run
`tools/drivers.py index` again. Add your city to the [list of cities](cities.md).

## Protocol, version 1

### Declaration

| `info` field | meaning |
|---|---|
| `protocol` | `1` |
| `id` | same as the folder name |
| `name` | shown in the city list, e.g. `Madrid (EMT buses)` |
| `city`, `country` | city name and ISO 3166 two-letter code |
| `modes` | what the service covers: `bus`, `tram`, `subway`, `suburban`, `train`, `ferry` |
| `hosts` | every host name the driver requests; others are refused |
| `website` | the service or its developer portal |
| `attribution` | shown with search results and timetables, in the wording the data licence asks for |
| `attributionUrl` | optional HTTPS page the attribution links to |
| `searchHint` | placeholder of the search field |
| `help` | optional, shown on the account screen. For a driver with `configFields`, numbered setup steps separated by `\n`; the screen offers to open `website` below them, so make that the registration page |
| `configFields` | account settings: `{ key, label, secret, required }`, or `[]` |

### Functions

| function | `done` receives |
|---|---|
| `searchStops(query, ctx, done)` | `(error, [Stop])` |
| `departures(stopId, ctx, done)` | `(error, [Departure])` |
| `checkSettings(ctx, done)` (optional) | `(error)`: is the account accepted? |

Call `done` exactly once; pass `null` as the error on success. Return a handle
with `abort()`, or nothing if no request is in flight.

### Context

| field | meaning |
|---|---|
| `ctx.http(request, reply)` | the only way to reach the network. `request`: `url` (HTTPS, declared host), `method`, `headers`, `body` (sent as JSON). `reply(error, status, text)` |
| `ctx.settings` | the user's values of `configFields` |
| `ctx.cache` | an object of your own, kept while the app runs (tokens, stop lists) |
| `ctx.now` | current time, ms since the epoch. Use it instead of `Date.now()` |

[core/util.js](../core/util.js) provides
`getJson(ctx, request, done)`, `error(kind, message)` and `chain()` for calls
that need several requests.

### Data

```js
Stop      = { id: "string", name: "string", detail: "string, may be empty" }
Departure = { line: "string", direction: "string",
              mode: "bus",              // one of the modes above
              time: 0,                  // expected, ms since the epoch
              plannedTime: 0,           // timetable time, or time if unknown
              realtime: true,           // false if only the timetable is known
              delayMinutes: 0,
              platform: "",
              cancelled: false }
Error     = { kind: "...", message: "shown to the user" }
```

Error kinds: `network`, `auth`, `config`, `notfound`, `limit`, `server`.
The app sorts departures, hides past ones and filters by line. Items that break
these shapes are dropped.

### Cities on Transitous

A city whose timetables [Transitous](https://transitous.org) offers needs no code
of its own: its driver imports [core/transitous.js](../core/transitous.js) and
declares the city's name, modes, centre and bounding box; see
[drivers/dublin](../drivers/dublin/driver.js). Check that the live service
returns stops and departures for it, and record fixtures. Prefer a direct driver
where the operator's own API fits the protocol.

Apart from `core/util.js` and `core/transitous.js`, a driver may import nothing.

## Rules

- One file of ES5 starting with `.pragma library`: Sailfish OS runs Qt 5.6.
- No `XMLHttpRequest`, storage, `Qt.*` or generated code. `tools/drivers.py check`
  looks for these.
- Never log or hard-code credentials, tokens or API keys. Keys come from the user
  through `configFields` with `secret: true`.
- Use an API whose terms allow this use.

The checks and the host list catch mistakes; they are **not a sandbox**. Drivers
are compiled into the app and handle users' passwords, so every driver pull
request needs a human code review.

## Fixtures

`fixtures.js` defines `var cases = [...]`. Each case calls the driver once, and
HTTP requests are answered from `replies` in order.

| field | meaning |
|---|---|
| `name`, `call` | `call` is `searchStops`, `departures` or `checkSettings` |
| `query` / `stopId` | argument of the call |
| `settings`, `now` | optional; `now` is an ISO 8601 string |
| `replies` | list of `[httpStatus, body]` |
| `expect` | expected results, in order; only the listed fields are compared |
| `expectError` | expected error kind |
| `requests` | optional substrings of the requested URLs, in order |

At least one `searchStops` and one `departures` case must expect results. Record
real replies, trimmed and with every credential and token replaced.
