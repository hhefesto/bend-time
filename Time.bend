import Base

# Time: civil dates and ISO 8601 (time's job in the Haskell backend: what
# Data.Time's showGregorian, fromGregorianValid, iso8601ParseM and
# iso8601Show do for UTC).
#
# What it means: a date (`tm.Date`) is a day of the proleptic Gregorian
# calendar, its year, month and day, any year from 0 (so dates before 1970,
# birth dates, too); its number (`tm.date.num`, `tm.date.of`) is the days
# since 0000-03-01 (Howard Hinnant's civil_from_days and days_from_civil),
# defined from 0000-03-01 on. A time is a number of seconds since
# 1970-01-01T00:00Z and nanoseconds after them (UTC, no leap seconds, as
# POSIX counts; Bend's Nat holds 2^48, so milliseconds are one Nat but
# nanoseconds two); `tm.ymd` and `tm.days` are days since 1970-01-01, for
# days from 1970 on. probe/Dates.bend checks every day from 0000-03-01 to
# 2400-12-31 there and back, probe/Time.bend the chat's times.
#
# Every def is prefixed `tm.` (a program's defs share one namespace).

def tm.pad2(+n: Nat) -> String:
  Bool.pick(String, Nat.is_lt(n, 10n), "0" ++ Nat.show(n), Nat.show(n))

def tm.civil.m(+mp: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(mp, 10n), Nat.add(mp, 3n), Nat.sub(mp, 9n))

def tm.cmp.then(a: Cmp, b: Cmp) -> Cmp:
  match a:
    case LT{}:
      LT{}
    case EQ{}:
      b
    case GT{}:
      GT{}

def tm.pad.go(+n: Nat, +s: String) -> String:
  Bool.pick(String, Nat.is_lt(String.length(s), n), String.repeat("0", Nat.sub(n, String.length(s))) ++ s, s)

def tm.digit.at(ok: Bool, +c: U32, +n: Nat, more: Nat -> Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match ok:
    case True{}:
      more(Nat.add(Nat.mul(n, 10n), U32.to_nat((c - 48 : U32))))
    case False{}:
      None{}

# a run of decimal digits' value (None: something else in it)
def tm.digits.go(s: String, +n: Nat) -> Maybe<&2, Nat>:
  match s:
    case SNil{}:
      Some{n}
    case SCon{Chr{+c}, t}:
      tm.digit.at(U32.is_ge(c, 48) && U32.is_le(c, 57), c, n, m => tm.digits.go(t, m))

def tm.num(+s: String) -> Maybe<&2, Nat>:
  Bool.pick(Maybe<&2, Nat>, String.is_empty(s), None{}, tm.digits.go(s, 0n))

# A day of the (proleptic) Gregorian calendar: its year, month (1..12) and
# day of the month; any year from 0, so dates before 1970 (birth dates)
# too. Data.Time's Day, as toGregorian and fromGregorian see it.
type tm.Date is Data:
  tm.Date{+y: Nat, +m: Nat, +d: Nat}

# Gregorian leap years: every fourth, but not every hundredth, but every
# four hundredth
def tm.leap(+y: Nat) -> Bool:
  Nat.is_eq(Nat.mod(y, 4n), 0n) && (Bool.not(Nat.is_eq(Nat.mod(y, 100n), 0n)) || Nat.is_eq(Nat.mod(y, 400n), 0n))

# the days of month m of year y (0 for a month that is none)
def tm.month.days(+y: Nat, +m: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_eq(m, 2n), Bool.pick(Nat, tm.leap(y), 29n, 28n),
    Bool.pick(Nat, Nat.is_eq(m, 4n) || (Nat.is_eq(m, 6n) || (Nat.is_eq(m, 9n) || Nat.is_eq(m, 11n))), 30n,
      Bool.pick(Nat, Nat.is_ge(m, 1n) && Nat.is_le(m, 12n), 31n, 0n)))

# whether a date is a day the calendar has (fromGregorianValid's Just)
def tm.valid(+x: tm.Date) -> Bool:
  match x:
    case tm.Date{+y, +m, +d}:
      Nat.is_ge(d, 1n) && Nat.is_le(d, tm.month.days(y, m))

# Day numbers
# -----------
#
# A day's number is the days since 0000-03-01, the epoch of Howard
# Hinnant's civil_from_days and days_from_civil (1970-01-01 is 719468):
# every date from 0000-03-01 on has one, so numbers order and subtract
# dates before 1970 as after it. tm.date.of and tm.date.num are inverse
# (probe/Dates.bend: every day from 0000-03-01 to 2400-12-31, there and
# back, each the day after the last).

def tm.civil.date(+y: Nat, +m: Nat, +d: Nat) -> tm.Date:
  tm.Date{Bool.pick(Nat, Nat.is_le(m, 2n), Nat.add(y, 1n), y), m, d}

def tm.civil.mp(+y: Nat, +doy: Nat, +mp: Nat) -> tm.Date:
  tm.civil.date(y, tm.civil.m(mp), Nat.add(Nat.sub(doy, Nat.div(Nat.add(Nat.mul(153n, mp), 2n), 5n)), 1n))

def tm.civil.doy(+y: Nat, +doy: Nat) -> tm.Date:
  tm.civil.mp(y, doy, Nat.div(Nat.add(Nat.mul(5n, doy), 2n), 153n))

def tm.civil.yoe(+era: Nat, +doe: Nat, +yoe: Nat) -> tm.Date:
  tm.civil.doy(Nat.add(yoe, Nat.mul(era, 400n)),
    Nat.sub(doe, Nat.sub(Nat.add(Nat.mul(365n, yoe), Nat.div(yoe, 4n)), Nat.div(yoe, 100n))))

def tm.civil.doe(+era: Nat, +doe: Nat) -> tm.Date:
  tm.civil.yoe(era, doe, Nat.div(Nat.sub(Nat.add(Nat.sub(doe, Nat.div(doe, 1460n)), Nat.div(doe, 36524n)), Nat.div(doe, 146096n)), 365n))

# the date of day number z (civil_from_days)
def tm.date.of(+z: Nat) -> tm.Date:
  tm.civil.doe(Nat.div(z, 146097n), Nat.sub(z, Nat.mul(Nat.div(z, 146097n), 146097n)))

def tm.num.yoe(+era: Nat, +yoe: Nat, +doy: Nat) -> Nat:
  Nat.add(Nat.mul(era, 146097n), Nat.add(Nat.sub(Nat.add(Nat.mul(yoe, 365n), Nat.div(yoe, 4n)), Nat.div(yoe, 100n)), doy))

def tm.num.y(+y: Nat, +doy: Nat) -> Nat:
  tm.num.yoe(Nat.div(y, 400n), Nat.sub(y, Nat.mul(Nat.div(y, 400n), 400n)), doy)

def tm.num.mp(+mp: Nat, +d: Nat) -> Nat:
  Nat.add(Nat.div(Nat.add(Nat.mul(153n, mp), 2n), 5n), Nat.sub(d, 1n))

# the day number of a date from 0000-03-01 on (days_from_civil)
def tm.date.num(+x: tm.Date) -> Nat:
  match x:
    case tm.Date{+y, +m, +d}:
      tm.num.y(Bool.pick(Nat, Nat.is_le(m, 2n), Nat.sub(y, 1n), y), tm.num.mp(Bool.pick(Nat, Nat.is_gt(m, 2n), Nat.sub(m, 3n), Nat.add(m, 9n)), d))

# Text
# ----

def tm.pad4(+n: Nat) -> String:
  tm.pad.go(4n, Nat.show(n))

# showGregorian: YYYY-MM-DD, the year to four digits at least
def tm.date.show(+x: tm.Date) -> String:
  match x:
    case tm.Date{+y, +m, +d}:
      tm.pad4(y) ++ "-" ++ tm.pad2(m) ++ "-" ++ tm.pad2(d)

def tm.date.got(y: Maybe<&2, Nat>, m: Maybe<&2, Nat>, d: Maybe<&2, Nat>) -> Maybe<&2, tm.Date>:
  match y m d:
    case Some{+yy} Some{+mm} Some{+dd}:
      Bool.pick(Maybe<&2, tm.Date>, tm.valid(tm.Date{yy, mm, dd}), Some{tm.Date{yy, mm, dd}}, None{})
    case a b c:
      None{}

def tm.date.split(+s: String, +n: Nat) -> Maybe<&2, tm.Date>:
  Bool.pick(Maybe<&2, tm.Date>, Nat.is_ge(n, 10n) && (String.eq(String.take(String.drop(s, Nat.sub(n, 6n)), 1n), "-")
      && String.eq(String.take(String.drop(s, Nat.sub(n, 3n)), 1n), "-")),
    tm.date.got(tm.num(String.take(s, Nat.sub(n, 6n))), tm.num(String.take(String.drop(s, Nat.sub(n, 5n)), 2n)), tm.num(String.drop(s, Nat.sub(n, 2n)))),
    None{})

# YYYY-MM-DD (the year four digits or more, the month and day two each) as
# a date, when it is a day the calendar has (iso8601ParseM's Day)
def tm.date.read(+s: String) -> Maybe<&2, tm.Date>:
  tm.date.split(s, String.length(s))

# a date's order against another's
def tm.date.cmp(+a: tm.Date, +b: tm.Date) -> Cmp:
  match a b:
    case tm.Date{+y1, +m1, +d1} tm.Date{+y2, +m2, +d2}:
      tm.cmp.then(Nat.cmp(y1, y2), tm.cmp.then(Nat.cmp(m1, m2), Nat.cmp(d1, d2)))

# Days since 1970
# ---------------

# a day (days since 1970-01-01) as YYYY-MM-DD
def tm.ymd(+days: Nat) -> String:
  tm.date.show(tm.date.of(Nat.add(days, 719468n)))

# YYYY-MM-DD as days since 1970-01-01 (a date from 1970 on)
def tm.days(+y: Nat, +m: Nat, +d: Nat) -> Nat:
  Nat.sub(tm.date.num(tm.Date{y, m, d}), 719468n)

# ISO 8601
# --------

# a fraction's digits as milliseconds (the first three)
def tm.frac(+s: String) -> Maybe<&2, Nat>:
  tm.num(String.take(s ++ "000", 3n))

def tm.part(+s: String, +at: Nat, +n: Nat) -> Maybe<&2, Nat>:
  tm.num(String.take(String.drop(s, at), n))

def tm.ns.of(y: Maybe<&2, Nat>, mo: Maybe<&2, Nat>, d: Maybe<&2, Nat>, h: Maybe<&2, Nat>, mi: Maybe<&2, Nat>, sec: Maybe<&2, Nat>, f: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match y mo d h mi sec f:
    case Some{+yy} Some{+mm} Some{+dd} Some{hh} Some{nn} Some{ss} Some{ff}:
      Some{Nat.add(Nat.mul(Nat.add(Nat.add(Nat.add(Nat.mul(tm.days(yy, mm, dd), 86400n), Nat.mul(hh, 3600n)), Nat.mul(nn, 60n)), ss), 1000n), ff)}
    case a b c e g k l:
      None{}

# the fraction after the seconds: none, or "." and digits, then "Z"
def tm.tail(+s: String) -> Maybe<&2, Nat>:
  Bool.pick(Maybe<&2, Nat>, String.eq(s, "Z"), Some{0n},
    Bool.pick(Maybe<&2, Nat>, String.starts_with(s, ".") && String.ends_with(s, "Z"),
      tm.frac(String.take(String.drop(s, 1n), Nat.sub(String.length(s), 2n))), None{}))

# "YYYY-MM-DDTHH:MM:SS[.f]Z" as milliseconds since 1970 (iso8601ParseM, UTC)
def tm.iso.read(+s: String) -> Maybe<&2, Nat>:
  tm.ns.of(tm.part(s, 0n, 4n), tm.part(s, 5n, 2n), tm.part(s, 8n, 2n), tm.part(s, 11n, 2n), tm.part(s, 14n, 2n), tm.part(s, 17n, 2n),
    tm.tail(String.drop(s, 19n)))

def tm.drop0.at(z: Bool, +c: U32, t: String, more: Unit -> String) -> String:
  match z:
    case True{}:
      more(Unit{})
    case False{}:
      SCon{Chr{c}, t}

def tm.drop0(s: String) -> String:
  match s:
    case SNil{}:
      ""
    case SCon{Chr{+c}, +t}:
      tm.drop0.at(U32.is_eq(c, 48), c, t, u => tm.drop0(t))

def tm.trim0(s: String) -> String:
  String.reverse(tm.drop0(String.reverse(s)))

def tm.fraction(+ns: Nat) -> String:
  Bool.pick(String, Nat.is_eq(ns, 0n), "", "." ++ tm.trim0(tm.pad.go(9n, Nat.show(ns))))

def tm.clock(+secs: Nat) -> String:
  tm.pad2(Nat.div(secs, 3600n)) ++ ":" ++ tm.pad2(Nat.mod(Nat.div(secs, 60n), 60n)) ++ ":" ++ tm.pad2(Nat.mod(secs, 60n))

# seconds since 1970 and nanoseconds after them, as iso8601Show writes a
# UTCTime (the fraction's trailing zeros dropped)
def tm.iso.ns(+secs: Nat, +ns: Nat) -> String:
  tm.ymd(Nat.div(secs, 86400n)) ++ "T" ++ tm.clock(Nat.mod(secs, 86400n)) ++ tm.fraction(ns) ++ "Z"

# milliseconds since 1970, so
def tm.iso(+ms: Nat) -> String:
  tm.iso.ns(Nat.div(ms, 1000n), Nat.mul(Nat.mod(ms, 1000n), 1000000n))
