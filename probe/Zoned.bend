import Base
import ../Time.bend as T

# tm.zt.read against what the Haskell backend (aeson 2.2, text-iso8601
# 0.1.1) answered for each of these times in a JSON body, on 2026-12-11:
# "ok " and the time as tm.zt.show writes it when it read, else its words
# (after "could not parse date: "). A line for each that differs, then
# "zoned ok" when none does.

type pz.C is Data:
  pz.C{+inp: String, +want: String}

def pz.got(r: Result<&2, &2, String, T.tm.Zt>) -> String:
  match r:
    case Done{z}:
      "ok " ++ T.tm.zt.show(z)
    case Fail{e}:
      e

def pz.c1(+c: U32) -> String:
  SCon{Chr{c}, SNil{}}

def pz.cases() -> List<&2, pz.C>:
  [ pz.C{"2026-01-02T03:04:05Z", "ok 2026-01-02T03:04:05Z"}
  , pz.C{"2026-01-02T03:04:05.123456789123Z", "ok 2026-01-02T03:04:05.123456789123Z"}
  , pz.C{"2026-01-02 03:04:05Z", "ok 2026-01-02T03:04:05Z"}
  , pz.C{"2026-01-02T03:04Z", "ok 2026-01-02T03:04:00Z"}
  , pz.C{"2026-01-02T03:04:05", "Unexpected end-of-input, expecting timezone"}
  , pz.C{"2026-01-02T03:04:05+01:00", "ok 2026-01-02T03:04:05+01:00"}
  , pz.C{"2026-01-02T03:04:05+0100", "ok 2026-01-02T03:04:05+01:00"}
  , pz.C{"2026-01-02T03:04:05+01", "ok 2026-01-02T03:04:05+01:00"}
  , pz.C{"2026-01-02T03:04:05-00:30", "ok 2026-01-02T03:04:05-00:30"}
  , pz.C{"2026-01-02T03:04:05-00:00", "ok 2026-01-02T03:04:05Z"}
  , pz.C{"2026-01-02", "Unexpected end-of-input, expecting a day separator, T or space"}
  , pz.C{"2026-13-02T03:04:05Z", "invalid day:(2026,13,2)"}
  , pz.C{"2026-02-30T03:04:05Z", "invalid day:(2026,2,30)"}
  , pz.C{"2026-01-02T24:00:00Z", "Invalid time of day:(24,0,0.000000000000)"}
  , pz.C{"2026-01-02T23:59:60Z", "ok 2026-01-02T23:59:60Z"}
  , pz.C{"2026-01-02T23:59:61Z", "Invalid time of day:(23,59,61.000000000000)"}
  , pz.C{"0999-01-02T03:04:05Z", "ok 0999-01-02T03:04:05Z"}
  , pz.C{"12026-01-02T03:04:05Z", "ok 12026-01-02T03:04:05Z"}
  , pz.C{"-0001-01-02T03:04:05Z", "ok -0001-01-02T03:04:05Z"}
  , pz.C{"2026-01-02t03:04:05z", "Unexpected 't', expecting a day separator, T or space"}
  , pz.C{"2026-1-2T03:04:05Z", "Unexpected '-', expecting a digit"}
  , pz.C{"2026-01-02T03:04:05.Z", "Expecting at least one decimal after a dot"}
  , pz.C{"2026-01-02T03:04:05,5Z", "Unexpected ',', expecting timezone: Z, +HH:MM or -HH:MM"}
  , pz.C{"x", "Unexpected ''x', expecting -, +, or a digit"}
  , pz.C{"2026-01-02T03:04:05Z ", "Unexpected ' ', expecting end-of-input"}
  , pz.C{"+2026-01-02T03:04Z", "ok 2026-01-02T03:04:00Z"}
  , pz.C{"2026-01-02T03:04:05.1234567890123Z", "Unexpectedly over twelve decimals"}
  , pz.C{"2026-01-02T03:04:05+24:00", "Invalid TimeZone:(24,0)"}
  , pz.C{"2026-01-02T03:04:05+01:60", "Invalid TimeZone:(1,60)"}
  , pz.C{"2026-01-02T03:04:05+1", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04:05+01:0", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04:05+01x", "Unexpected 'x', expecting colon or a digit"}
  , pz.C{"2026-01-02T03:04:05+010", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04:05+01:00x", "Unexpected 'x', expecting end-of-input"}
  , pz.C{"2026-01-02T03:04:05Zx", "Unexpected 'x', expecting end-of-input"}
  , pz.C{"2026-01-02T03:04:05Z" ++ pz.c1(233), "Unexpected '" ++ pz.c1(233) ++ "', expecting end-of-input"}
  , pz.C{pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"202", "expected year with at least 4 digits"}
  , pz.C{"2026", "Unexpected end-of-input, expecting a dash after a year part"}
  , pz.C{"2026-", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01", "Unexpected end-of-input, expecting a dash, -"}
  , pz.C{"2026-01-0", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03", "Unexpected end-of-input, expecting a colon, :"}
  , pz.C{"2026-01-02T03:", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04:", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04:5Z", "Unexpected 'Z', expecting a digit"}
  , pz.C{"2026-01-02T03:04:05.5", "Unexpected end-of-input, expecting timezone"}
  , pz.C{pz.c1(1), "Unexpected ''\\SOH', expecting -, +, or a digit"}
  , pz.C{"'", "Unexpected ''\\'', expecting -, +, or a digit"}
  , pz.C{"\\", "Unexpected ''\\\\', expecting -, +, or a digit"}
  , pz.C{"2026-01-02T03:04:05x", "Unexpected 'x', expecting timezone: Z, +HH:MM or -HH:MM"}
  , pz.C{"2024-02-29T00:00Z", "ok 2024-02-29T00:00:00Z"}
  , pz.C{"2026-02-29T00:00Z", "invalid day:(2026,2,29)"}
  , pz.C{"2026-01-02T25:61:05.5Z", "Invalid time of day:(25,61,5.500000000000)"}
  , pz.C{"2026-01-02T03:04:61.25Z", "Invalid time of day:(3,4,61.250000000000)"}
  , pz.C{"2026-01-02T03:04x", "Unexpected 'x', expecting timezone: Z, +HH:MM or -HH:MM"}
  , pz.C{"2026-01-02T03:04" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026-01-02T03:04:05.12" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026x01", "Unexpected 'x', expecting a dash after a year part"}
  , pz.C{"-202-01-02T03:04Z", "expected year with at least 4 digits"}
  , pz.C{"-0000-02-29T03:04Z", "ok 0000-02-29T03:04:00Z"}
  , pz.C{"-0001-02-29T03:04Z", "invalid day:(-1,2,29)"}
  , pz.C{"0000-02-29T03:04Z", "ok 0000-02-29T03:04:00Z"}
  , pz.C{"1900-02-29T03:04Z", "invalid day:(1900,2,29)"}
  , pz.C{"2026-00-02T03:04Z", "invalid day:(2026,0,2)"}
  , pz.C{"2026-01-00T03:04Z", "invalid day:(2026,1,0)"}
  , pz.C{" 2026-01-02T03:04Z", "Unexpected '' ', expecting -, +, or a digit"}
  , pz.C{"2026-01-02T03:04+0", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04-", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04+01:", "Unexpected end-of-input, expecting a digit"}
  , pz.C{"2026-01-02T03:04+01:" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026-01-02T03:04+0" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026-01-02T03:04+" ++ pz.c1(233), "Non-ASCII character"}
  , pz.C{"2026-01-02T23:59:60.999Z", "ok 2026-01-02T23:59:60.999Z"}
  , pz.C{"2026-01-02 03:04:05.000001-08:00", "ok 2026-01-02T03:04:05.000001-08:00"}
  , pz.C{"2026-01-02T03:04:05.000000500001Z", "ok 2026-01-02T03:04:05.000000500001Z"}
  , pz.C{"", "Unexpected end-of-input, expecting -, +, or a digit"}
  ]

def pz.bad(cs: List<&2, pz.C>) -> List<&2, String>:
  match cs:
    case Nil{}:
      []
    case Con{pz.C{+inp, +want}, t}:
      List.append(&2, String, Bool.pick(List<&2, String>, String.eq(pz.got(T.tm.zt.read(inp)), want), [],
        ["DIFFERS " ++ inp ++ ": got " ++ pz.got(T.tm.zt.read(inp)) ++ ", want " ++ want]), pz.bad(t))

def main() -> IO(Unit):
  IO.print(Bool.pick(String, List.is_empty(&2, String, pz.bad(pz.cases())), "zoned ok", String.join(pz.bad(pz.cases()), "\n")))
