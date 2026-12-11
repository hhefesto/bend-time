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

# Zoned times (text-iso8601's parseUTCTime: aeson 2.2's UTCTime)
# --------------------------------------------------------------
#
# A time as text-iso8601 reads one (Data.Time.FromText.parseUTCTime, what
# aeson 2.2's FromJSON UTCTime runs, and what a Haskell backend accepts in
# a JSON body): a year of four digits or more, signed or not, "-MM-DD",
# "T" or a space, "HH:MM", optionally ":SS" and a fraction of 1 to 12
# digits, then "Z" or an offset "+HH", "+HHMM" or "+HH:MM" (or "-"); a
# leap second (":60") is one. When it is no such time, `tm.zt.read` fails
# with text-iso8601's own words for why, word for word (the first fault
# from the left, in its order of checks: the day is checked before what
# follows it, the time of day before the offset).
#
# `tm.zt.show` writes the time back in one form, its offset kept, so that
# PostgreSQL's timestamptz reads it as the instant the Haskell backend
# stores (the same rounding of the fraction to microseconds, the same leap
# second carried into the next minute).

# what was read: the year's sign and value, the month, the day, the hours,
# minutes and seconds, the fraction's digits ("" none), and the offset's
# direction (west: "-") and minutes
type tm.Zt is Data:
  tm.Zt{+neg: Bool, +y: Nat, +m: Nat, +d: Nat, +hh: Nat, +mi: Nat, +ss: Nat, +frac: String, +west: Bool, +off: Nat}

def tm.zt.R() -> Data:
  Result<&2, &2, String, tm.Zt>

def tm.if(-A: Data, b: Bool, t: Unit -> A, e: Unit -> A) -> A:
  match b:
    case True{}:
      t(Unit{})
    case False{}:
      e(Unit{})

def tm.isd(+c: U32) -> Bool:
  U32.is_ge(c, 48) && U32.is_le(c, 57)

def tm.dv(+c: U32) -> Nat:
  U32.to_nat((c - 48 : U32))

def tm.big(+c: U32) -> Bool:
  U32.is_ge(c, 128)

def tm.chr(+c: U32) -> String:
  SCon{Chr{c}, SNil{}}

def tm.eof(e: String) -> String:
  "Unexpected end-of-input, expecting " ++ e

def tm.unexp(+c: U32, e: String) -> String:
  "Unexpected '" ++ tm.chr(c) ++ "', expecting " ++ e

def tm.nonascii() -> String:
  "Non-ASCII character"

def tm.nth(xs: List<&2, String>, +n: Nat) -> String:
  match xs n:
    case Nil{} k:
      ""
    case Con{x, t} 0n:
      x
    case Con{x, t} 1n+p:
      tm.nth(t, p)

def tm.ctl() -> List<&2, String>:
  ["NUL", "SOH", "STX", "ETX", "EOT", "ENQ", "ACK", "a", "b", "t", "n", "v", "f", "r", "SO", "SI", "DLE", "DC1", "DC2", "DC3", "DC4", "NAK", "SYN", "ETB", "CAN", "EM", "SUB", "ESC", "FS", "GS", "RS", "US"]

# an ASCII character as Haskell's show writes a Char
def tm.show.c(+c: U32) -> String:
  "'" ++ tm.if(String, U32.is_lt(c, 32), u => "\\" ++ tm.nth(tm.ctl(), U32.to_nat(c)), u =>
    tm.if(String, U32.is_eq(c, 127), u => "\\DEL", u =>
    tm.if(String, U32.is_eq(c, 39), u => "\\'", u =>
    tm.if(String, U32.is_eq(c, 92), u => "\\\\", u => tm.chr(c))))) ++ "'"

# two digits (twoDigits), their value given to k with what follows
def tm.two.b(+c1: U32, s: String, k: Nat -> String -> tm.zt.R()) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{tm.eof("a digit")}
    case SCon{Chr{+c2}, +t}:
      tm.if(tm.zt.R(), tm.big(c2), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), tm.isd(c2), u => k(Nat.add(Nat.mul(tm.dv(c1), 10n), tm.dv(c2)), t), u =>
        Fail{tm.unexp(c2, "a digit")}))

def tm.two(s: String, k: Nat -> String -> tm.zt.R()) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{tm.eof("a digit")}
    case SCon{Chr{+c1}, +t}:
      tm.if(tm.zt.R(), tm.big(c1), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), tm.isd(c1), u => tm.two.b(c1, t, k), u =>
        Fail{tm.unexp(c1, "a digit")}))

# one character that must be `want` (skipDash, skipColon), `e` naming it
def tm.skip(s: String, +want: U32, +e: String, k: String -> tm.zt.R()) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{tm.eof(e)}
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, want), u => k(t), u =>
        Fail{tm.unexp(c, e)}))

# nothing more (expectingEOF: any character is unexpected, ASCII or not)
def tm.end(s: String, k: Unit -> tm.zt.R()) -> tm.zt.R():
  match s:
    case SNil{}:
      k(Unit{})
    case SCon{Chr{+c}, t}:
      Fail{tm.unexp(c, "end-of-input")}

# a year's value as show writes the Integer
def tm.zt.ys(+neg: Bool, +y: Nat) -> String:
  Bool.pick(String, neg && Nat.is_gt(y, 0n), "-", "") ++ Nat.show(y)

# the seconds as show writes a Pico: twelve decimals
def tm.zt.secs(+ss: Nat, +frac: String) -> String:
  Nat.show(ss) ++ "." ++ String.take(frac ++ "000000000000", 12n)

# the offset (withResult): hours below 24 and minutes below 60
def tm.zt.off(+z: tm.Zt, +west: Bool, +h: Nat, +m: Nat) -> tm.zt.R():
  match z:
    case tm.Zt{+neg, +y, +mo, +d, +hh, +mi, +ss, +frac, w, o}:
      tm.if(tm.zt.R(), Nat.is_lt(h, 24n) && Nat.is_lt(m, 60n),
        u => Done{tm.Zt{neg, y, mo, d, hh, mi, ss, frac, west && Nat.is_gt(Nat.add(Nat.mul(h, 60n), m), 0n), Nat.add(Nat.mul(h, 60n), m)}},
        u => Fail{"Invalid TimeZone:(" ++ Nat.show(h) ++ "," ++ Nat.show(m) ++ ")"})

# after the offset's hours: nothing, ":MM", or "MM"
def tm.zt.mm(+z: tm.Zt, +west: Bool, +h: Nat, s: String) -> tm.zt.R():
  match s:
    case SNil{}:
      tm.zt.off(z, west, h, 0n)
    case SCon{Chr{+c1}, +t}:
      tm.if(tm.zt.R(), tm.big(c1), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c1, 58), u => tm.two(t, m => t2 => tm.end(t2, v => tm.zt.off(z, west, h, m))), u =>
      tm.if(tm.zt.R(), tm.isd(c1), u => tm.two.b(c1, t, m => t2 => tm.end(t2, v => tm.zt.off(z, west, h, m))), u =>
        Fail{tm.unexp(c1, "colon or a digit")})))

# the time of day (makeTimeOfDay): hours below 24, minutes below 60, seconds
# below 61
def tm.zt.tod(+z: tm.Zt, k: Unit -> tm.zt.R()) -> tm.zt.R():
  match z:
    case tm.Zt{neg, y, m, d, +hh, +mi, +ss, +frac, w, o}:
      tm.if(tm.zt.R(), Nat.is_lt(hh, 24n) && (Nat.is_lt(mi, 60n) && Nat.is_lt(ss, 61n)), k, u =>
        Fail{"Invalid time of day:(" ++ Nat.show(hh) ++ "," ++ Nat.show(mi) ++ "," ++ tm.zt.secs(ss, frac) ++ ")"})

# the zone (parseTimeZone__), its first character c read
def tm.zt.tz(+z: tm.Zt, +c: U32, +t: String) -> tm.zt.R():
  tm.zt.tod(z, u =>
    tm.if(tm.zt.R(), U32.is_eq(c, 45), v => tm.two(t, h => t2 => tm.zt.mm(z, True{}, h, t2)), v =>
    tm.if(tm.zt.R(), U32.is_eq(c, 43), v => tm.two(t, h => t2 => tm.zt.mm(z, False{}, h, t2)), v =>
    tm.if(tm.zt.R(), U32.is_eq(c, 90), v => tm.end(t, w => Done{z}), v =>
      Fail{tm.unexp(c, "timezone: Z, +HH:MM or -HH:MM")}))))

# the time ended before its zone
def tm.zt.nozone(+z: tm.Zt) -> tm.zt.R():
  tm.zt.tod(z, u => Fail{tm.eof("timezone")})

def tm.zt.with(+z: tm.Zt, +ss: Nat, +frac: String) -> tm.Zt:
  match z:
    case tm.Zt{+neg, +y, +m, +d, +hh, +mi, s, f, +w, +o}:
      tm.Zt{neg, y, m, d, hh, mi, ss, frac, w, o}

# the fraction's digits (munchDigits, makeSeconds), reversed in acc
def tm.zt.frac(+z: tm.Zt, +ss: Nat, s: String, +acc: String, +n: Nat) -> tm.zt.R():
  match s:
    case SNil{}:
      tm.if(tm.zt.R(), Nat.is_eq(n, 0n), u => Fail{"Expecting at least one decimal after a dot"}, u =>
      tm.if(tm.zt.R(), Nat.is_gt(n, 12n), u => Fail{"Unexpectedly over twelve decimals"}, u =>
        tm.zt.nozone(tm.zt.with(z, ss, String.reverse(acc)))))
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), tm.isd(c), u => tm.zt.frac(z, ss, t, SCon{Chr{c}, acc}, Nat.add(n, 1n)), u =>
      tm.if(tm.zt.R(), Nat.is_eq(n, 0n), u => Fail{"Expecting at least one decimal after a dot"}, u =>
      tm.if(tm.zt.R(), Nat.is_gt(n, 12n), u => Fail{"Unexpectedly over twelve decimals"}, u =>
        tm.zt.tz(tm.zt.with(z, ss, String.reverse(acc)), c, t)))))

# after the seconds' two digits: the zone, or a fraction
def tm.zt.sec(+z: tm.Zt, +ss: Nat, s: String) -> tm.zt.R():
  match s:
    case SNil{}:
      tm.zt.nozone(tm.zt.with(z, ss, ""))
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 46), u => tm.zt.frac(z, ss, t, "", 0n), u =>
        tm.zt.tz(tm.zt.with(z, ss, ""), c, t)))

# after the minutes: the zone, or ":" and the seconds
def tm.zt.min(+z: tm.Zt, s: String) -> tm.zt.R():
  match s:
    case SNil{}:
      tm.zt.nozone(z)
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 58), u => tm.two(t, ss => t2 => tm.zt.sec(z, ss, t2)), u =>
        tm.zt.tz(z, c, t)))

# after the day: "T" or a space, then HH:MM
def tm.zt.sep(+neg: Bool, +y: Nat, +m: Nat, +d: Nat, s: String) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{tm.eof("a day separator, T or space")}
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 84) || U32.is_eq(c, 32),
        u => tm.two(t, hh => t2 => tm.skip(t2, 58, "a colon, :", t3 => tm.two(t3, mi => t4 =>
          tm.zt.min(tm.Zt{neg, y, m, d, hh, mi, 0n, "", False{}, 0n}, t4)))),
        u => Fail{tm.unexp(c, "a day separator, T or space")}))

# the day (fromGregorianValid), then what follows it
def tm.zt.day(+neg: Bool, +y: Nat, +m: Nat, +d: Nat, s: String) -> tm.zt.R():
  tm.if(tm.zt.R(), tm.valid(tm.Date{y, m, d}), u => tm.zt.sep(neg, y, m, d, s), u =>
    Fail{"invalid day:(" ++ tm.zt.ys(neg, y) ++ "," ++ Nat.show(m) ++ "," ++ Nat.show(d) ++ ")"})

# the year's digits (four or more), then "-"
def tm.zt.year(+neg: Bool, s: String, +n: Nat, +len: Nat) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{Bool.pick(String, Nat.is_ge(len, 4n), tm.eof("a dash after a year part"), "expected year with at least 4 digits")}
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), tm.isd(c), u => tm.zt.year(neg, t, Nat.add(Nat.mul(n, 10n), tm.dv(c)), Nat.add(len, 1n)), u =>
      tm.if(tm.zt.R(), Nat.is_lt(len, 4n), u => Fail{"expected year with at least 4 digits"}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 45),
        u => tm.two(t, m => t2 => tm.skip(t2, 45, "a dash, -", t3 => tm.two(t3, d => t4 => tm.zt.day(neg, n, m, d, t4)))),
        u => Fail{tm.unexp(c, "a dash after a year part")}))))

# a time as text-iso8601 reads it, or its words for why it is none
def tm.zt.read(s: String) -> tm.zt.R():
  match s:
    case SNil{}:
      Fail{tm.eof("-, +, or a digit")}
    case SCon{Chr{+c}, +t}:
      tm.if(tm.zt.R(), tm.big(c), u => Fail{tm.nonascii()}, u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 45), u => tm.zt.year(True{}, t, 0n, 0n), u =>
      tm.if(tm.zt.R(), U32.is_eq(c, 43), u => tm.zt.year(False{}, t, 0n, 0n), u =>
      tm.if(tm.zt.R(), tm.isd(c), u => tm.zt.year(False{}, SCon{Chr{c}, t}, 0n, 0n), u =>
        Fail{"Unexpected '" ++ tm.show.c(c) ++ ", expecting -, +, or a digit"}))))

# a zoned time as ISO 8601, its offset kept: [-]YYYY-MM-DDTHH:MM:SS[.f]
# then Z or +HH:MM / -HH:MM (an offset of zero is Z)
def tm.zt.show(+z: tm.Zt) -> String:
  match z:
    case tm.Zt{+neg, +y, +m, +d, +hh, +mi, +ss, +frac, +west, +off}:
      Bool.pick(String, neg && Nat.is_gt(y, 0n), "-", "") ++ tm.pad4(y) ++ "-" ++ tm.pad2(m) ++ "-" ++ tm.pad2(d)
        ++ "T" ++ tm.pad2(hh) ++ ":" ++ tm.pad2(mi) ++ ":" ++ tm.pad2(ss)
        ++ Bool.pick(String, String.is_empty(frac), "", "." ++ frac)
        ++ Bool.pick(String, Nat.is_eq(off, 0n), "Z", Bool.pick(String, west, "-", "+") ++ tm.pad2(Nat.div(off, 60n)) ++ ":" ++ tm.pad2(Nat.mod(off, 60n)))
