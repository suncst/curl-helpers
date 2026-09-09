# curl-helpers

`httpget` is a small wrapper around curl for checking a handful of local
services without retyping the same flags every time. It reads endpoint URLs
from `config/httpget.json`, prints the status code and wall-clock timing, and
returns a verdict you can branch on in scripts.

## What it does

- Looks up the endpoint by name in the JSON config.
- Calls curl with `--output /dev/null` and a configurable `--max-time`.
- Prints `name status seconds verdict` on one line, or JSON with `--format json`.
- Exits 0 when the status is 2xx or 3xx, 1 when it is 4xx or 5xx, and 3 for
  an endpoint name that is not in the config.

## Usage

```sh
bin/httpget health
bin/httpget --timeout 3 --format json gateway
```

```text
health     200    0.012s ok
{"endpoint":"gateway","status":502,"seconds":0.041,"verdict":"fail"}
```

## Edge cases and caveats

- A refused connection or a DNS failure is reported as `request failed` and
  exits 4, so it never looks like a plain 5xx response.
- The config file is optional in spirit only: when it is missing every lookup
  falls back to defaults and no endpoint name resolves.
- Timings come straight from curl's `%{time_total}` and are not averaged.
- Bash is required, because the helpers use `BASH_SOURCE` and bash regex.

## Tests

```sh
bash tests/test_httpget.sh
```

The tests run offline: they check config parsing, formatting and exit codes
without touching the network.
