# Prague (PID)

- Departures: Golemio API, <https://api.golemio.cz/pid/docs/openapi/>. Each user
  needs a free API key from <https://api.golemio.cz/api-keys> and accepts the
  terms shown there. A key allows 20 requests per 8 seconds.
- Stop names: PID open data, <https://pid.cz/o-systemu/opendata/>, licensed
  CC BY 4.0. The API only finds stops by their exact name, so the app downloads
  the list of platforms (about 9 MB, 0.6 MB compressed) once per run, on the
  first search, and keeps one entry per stop.
- Stop ids are ASW node numbers, which cover all platforms of a stop.
- The funicular is shown as a train.
- **Not verified against the live departure service**, which needs a key: the
  departure fixtures follow the official documentation. The stop search was
  verified in December 2026.
