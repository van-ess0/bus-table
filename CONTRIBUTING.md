# Contributing

Contributions are accepted under the [MIT License](LICENSE).

## A new city

Read [docs/drivers.md](docs/drivers.md), then:

```sh
tools/drivers.py new <id>
tools/check.sh
```

Try it in the app against the real service too: recorded replies cannot show that
the API accepts your requests.

## Reviewing a driver

- Does `info.hosts` list only the service's own hosts?
- Are credentials sent only where the service's documentation says?
- Is anything secret logged, or left in `fixtures.js`?
- Do the API's terms allow it, and is the attribution right?
