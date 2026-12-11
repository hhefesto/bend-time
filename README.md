# time: dates and ISO 8601 (time)

A date (`tm.Date{y, m, d}`) is a day of the proleptic Gregorian calendar,
any year from 0, so dates before 1970 (a patient's birth date) as well as
after: `tm.valid` (fromGregorianValid), `tm.leap`, `tm.month.days`,
`tm.date.show` and `tm.date.read` (showGregorian, and iso8601ParseM's Day:
YYYY-MM-DD), `tm.date.cmp`, and the day's number, `tm.date.num` and
`tm.date.of` (Howard Hinnant's days_from_civil and civil_from_days: days
since 0000-03-01, defined from that day on; 1970-01-01 is 719468), with
which dates subtract. A time is milliseconds since 1970-01-01T00:00Z (UTC,
no leap seconds), or seconds and nanoseconds (Bend's Nat holds 2^48):
`tm.ymd`/`tm.days` (days since 1970, from 1970 on), `tm.iso.read`
(iso8601ParseM), `tm.iso`/`tm.iso.ns` (iso8601Show).

Zoned times as a Haskell backend takes them in JSON (aeson 2.2's
`FromJSON UTCTime`, text-iso8601's `parseUTCTime`): `tm.zt.read` reads
`[+-]YYYY-MM-DD`, `T` or a space, `HH:MM[:SS[.f]]` (1 to 12 decimals, a
leap second allowed) and `Z` or an offset (`+HH`, `+HHMM`, `+HH:MM`), or
fails with text-iso8601's own words, word for word; `tm.zt.show` writes
it back in one form, its offset kept, which PostgreSQL's `timestamptz`
reads as the instant the Haskell side stores.
`probe/Zoned.bend`: 79 times, each as the Haskell backend read it or the
words it refused it with: "zoned ok".

`probe/Dates.bend`: every day from 0000-03-01 to 2400-12-31 (877,000 of
them) is a day the calendar has, its number is the day's, the next number
is the next day (worked out by hand), its text reads back as it, and dates
around 1900 and 1970 have the numbers `date` gives them: "dates ok".
`probe/Time.bend`: every day 1970..2100 there and back as ISO 8601, and the
chat's times: "time ok".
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
`probe/Dates.bend` and `probe/Time.bend`, compiled and run;
`bend FILE.bend --check-only` on each module.

**License**: MIT (`LICENSE`).

## From the Bend hub

Published as `hhefesto-time@1.2.0.0` (`0x5373b51232bd779207e26f1299a4339a`, public and permanent, MIT; 2026-12-11, with `tm.zt.read`/`tm.zt.show`), the package
`nix build .#hub` makes (`checks.hub` checks it alone, under --verdict):

```python
import hhefesto-time@1.2.0.0/Time.bend as M
```

Every module is in it at the path it has here (`hub/Package.bend`, its
entry, imports them all). Version 1.1.0.0 (`0xdf99b6556f6a200b682107b9456be3b6`) has no zoned times; 1.0.0.0 (2026-11-22) no dates before 1970. Fetched from the hub into an empty
`BEND_LIB`, it checks and runs under Bend 2.0.39 and 2.0.40 (2026-12-09).
To publish a new version, in a writable copy of `nix build .#hub`:
`bend Package.bend --publish hhefesto-time@VERSION` (after `bend login`).
