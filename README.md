# time: dates and ISO 8601 (time)

A day is a number of days since 1970-01-01; a time a number of milliseconds
since 1970-01-01T00:00Z (UTC, no leap seconds), or seconds and nanoseconds
(Bend's Nat holds 2^48). `tm.ymd`/`tm.days` (civil from days and back),
`tm.iso.read` (iso8601ParseM), `tm.iso`/`tm.iso.ns` (iso8601Show).
`probe/Time.bend`: every day 1970..2100 there and back, and the chat's
dates: "time ok".

## This repository

Written for mugen-app (mugen's chat in a browser) as part of its Bend
backend, which replaced a Haskell one: a mention above of `backend/`,
`server/` or `server/test/compare.sh` is that app's. The libraries written
with it: [bend-wire](https://github.com/hhefesto/bend-wire), [bend-route](https://github.com/hhefesto/bend-route), [bend-json](https://github.com/hhefesto/bend-json), [bend-files](https://github.com/hhefesto/bend-files), [bend-md](https://github.com/hhefesto/bend-md), [bend-sha2](https://github.com/hhefesto/bend-sha2), [bend-radix](https://github.com/hhefesto/bend-radix), [bend-text](https://github.com/hhefesto/bend-text), [bend-entropy](https://github.com/hhefesto/bend-entropy), [bend-bcrypt](https://github.com/hhefesto/bend-bcrypt), [bend-bucket](https://github.com/hhefesto/bend-bucket).

**Using it.** Bend imports by path: clone this repository as `bend-time/`
beside your code,
and import it: `import ../bend-time/Time.bend as X`. In a Nix build, copy the flake's
source (or its `packages.default`) there.

**Checks** (`nix flake check`, with the pinned Bend 2.0.39):
`bend FILE.bend --check-only` on each module.

**License**: MIT (`LICENSE`).
