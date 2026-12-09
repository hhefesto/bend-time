# bend-time on the Bend hub, so that an import of
# hhefesto-time@VERSION/Time.bend finds it: Time.bend (dates of the
# proleptic Gregorian calendar, any year from 0, and their day numbers both
# ways; times as milliseconds since 1970, read and written as ISO 8601 the
# way Haskell's time library does).
#
# The README, tests and probes: https://github.com/hhefesto/bend-time.
# Checked with Bend 2.0.39 and 2.0.40.
import Base
import ./Time.bend as Time
