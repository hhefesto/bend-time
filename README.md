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
