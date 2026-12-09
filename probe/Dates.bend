import Base
import ../Time.bend as T

# Dates before 1970 and after (tm.Date, tm.date.of, tm.date.num,
# tm.date.show, tm.date.read): every day from 0000-03-01 (number 0) to
# 2400-12-31, its date is a day the calendar has, its number is the day's,
# the next number is the next day (worked out by hand: the next day of the
# month, else the first of the next month, else of the next year), its text
# reads back as it, and it comes before the next; and dates worked out by
# hand around 1900 and 1970. Prints "dates ok".

def pd.next(+x: T.tm.Date) -> T.tm.Date:
  match x:
    case T.tm.Date{+y, +m, +d}:
      Bool.pick(T.tm.Date, Nat.is_lt(d, T.tm.month.days(y, m)), T.tm.Date{y, m, Nat.add(d, 1n)},
        Bool.pick(T.tm.Date, Nat.is_lt(m, 12n), T.tm.Date{y, Nat.add(m, 1n), 1n}, T.tm.Date{Nat.add(y, 1n), 1n, 1n}))

def pd.same(+a: T.tm.Date, +b: T.tm.Date) -> Bool:
  Cmp.is_eq(T.tm.date.cmp(a, b))

def pd.reads(+x: T.tm.Date, m: Maybe<&2, T.tm.Date>) -> Bool:
  match m:
    case Some{+y}:
      pd.same(x, y)
    case None{}:
      False{}

def pd.day(+z: Nat) -> Bool:
  T.tm.valid(T.tm.date.of(z)) && (Nat.is_eq(T.tm.date.num(T.tm.date.of(z)), z)
    && (pd.same(T.tm.date.of(Nat.add(z, 1n)), pd.next(T.tm.date.of(z)))
    && (pd.reads(T.tm.date.of(z), T.tm.date.read(T.tm.date.show(T.tm.date.of(z))))
    && Cmp.is_lt(T.tm.date.cmp(T.tm.date.of(z), T.tm.date.of(Nat.add(z, 1n)))))))

# every day from z on, n of them (a loop: the bad days counted)
def pd.days(n: Nat, +z: Nat, +bad: Nat) -> Nat:
  match n:
    case 0n:
      bad
    case 1n+p:
      pd.days(p, Nat.add(z, 1n), Bool.pick(Nat, pd.day(z), bad, Nat.add(bad, 1n)))

def pd.is(+s: String, m: Maybe<&2, T.tm.Date>) -> Bool:
  match m:
    case Some{+x}:
      String.eq(T.tm.date.show(x), s)
    case None{}:
      False{}

def pd.none(m: Maybe<&2, T.tm.Date>) -> Bool:
  Maybe.is_none(&2, T.tm.Date, m)

def pd.values() -> Bool:
  Nat.is_eq(T.tm.date.num(T.tm.Date{0n, 3n, 1n}), 0n)
  && (Nat.is_eq(T.tm.date.num(T.tm.Date{1970n, 1n, 1n}), 719468n)
  && (Nat.is_eq(T.tm.date.num(T.tm.Date{1969n, 12n, 31n}), 719467n)
  && (Nat.is_eq(T.tm.date.num(T.tm.Date{1900n, 1n, 1n}), 693901n)
  && (Nat.is_eq(T.tm.date.num(T.tm.Date{1955n, 7n, 15n}), 714184n)
  && (pd.is("1900-01-01", Some{T.tm.date.of(693901n)})
  && (pd.is("1955-07-15", T.tm.date.read("1955-07-15"))
  && (pd.is("0001-01-01", T.tm.date.read("0001-01-01"))
  && (pd.is("2000-02-29", T.tm.date.read("2000-02-29"))
  && (pd.none(T.tm.date.read("1900-02-29"))
  && (pd.none(T.tm.date.read("1955-7-15"))
  && (pd.none(T.tm.date.read("1955-07-32"))
  && (pd.none(T.tm.date.read("1955-13-01"))
  && (pd.none(T.tm.date.read("55-07-15"))
  && (pd.none(T.tm.date.read("1955/07/15"))
  && (String.eq(T.tm.ymd(0n), "1970-01-01")
  && (Nat.is_eq(T.tm.days(2026n, 12n, 8n), 20795n)
  && Cmp.is_lt(T.tm.date.cmp(T.tm.Date{1899n, 12n, 31n}, T.tm.Date{1900n, 1n, 1n}))))))))))))))))))

def main() -> IO(Unit):
  do IO<Unit>:
    +bad : Nat = pd.days(Nat.add(T.tm.date.num(T.tm.Date{2400n, 12n, 31n}), 1n), 0n, 0n)
    IO.print(Bool.pick(String, Nat.is_eq(bad, 0n) && pd.values(), "dates ok", "dates WRONG: " ++ Nat.show(bad) ++ " days"))
