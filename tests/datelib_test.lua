-- datelib_test.lua: checks for the shared date helpers.
--
-- Compares datelib against independent reference implementations (the
-- originals that lived inline in the documents before datelib was
-- extracted) across a wide range of dates, plus spot checks against
-- known ISO 8601 facts.
--
-- Usage: texlua tests/datelib_test.lua

local here = arg[0]:match("^(.*)[/\\]") or "."
package.path = here .. "/../?.lua;" .. package.path
local datelib = require("datelib")

local month_names_short = datelib.month_names_short
local DAY = 24 * 60 * 60

-- === Reference implementations (pre-datelib originals) ===

local function ref_has_53_weeks(year)
  local jan1_wday = os.date("*t", os.time({year=year, month=1, day=1})).wday
  local weekday = (jan1_wday == 1) and 7 or (jan1_wday - 1)  -- Mon=1..Sun=7
  local is_leap = (year % 4 == 0 and year % 100 ~= 0) or (year % 400 == 0)
  return weekday == 4 or (is_leap and weekday == 3)
end

local function ref_week_dates(year, week)
  local jan4 = os.time({year=year, month=1, day=4})
  local jan4_wday = os.date("*t", jan4).wday
  local jan4_weekday = (jan4_wday == 1) and 7 or (jan4_wday - 1)
  local week1_monday = jan4 - ((jan4_weekday - 1) * DAY)
  local week_start = week1_monday + ((week - 1) * 7 * DAY)
  local week_end = week_start + (6 * DAY)
  local s = os.date("*t", week_start)
  local e = os.date("*t", week_end)
  if s.month == e.month then
    return string.format("%s %d–%d", month_names_short[s.month], s.day, e.day)
  end
  return string.format("%s %d–%s %d",
    month_names_short[s.month], s.day, month_names_short[e.month], e.day)
end

local function ref_monday_on_or_before(t)
  local wday = os.date("*t", t).wday  -- 1=Sun, 2=Mon, ..., 7=Sat
  local mon_offset = (wday == 1) and 6 or (wday - 2)
  return t - mon_offset * DAY
end

-- === Comparison ===

local failures = 0
local function check(cond, msg)
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end

for year = 1900, 2136 do
  check(ref_has_53_weeks(year) == datelib.has_53_weeks(year),
    string.format("has_53_weeks(%d)", year))
  for week = 1, 53 do
    local want = ref_week_dates(year, week)
    local got = datelib.format_week_range(datelib.iso_week_start(year, week))
    check(want == got,
      string.format("week range %d/%d: %s vs %s", year, week, want, got))
  end
end

-- Every day of several decades (covers DST transitions)
local t = os.time({year = 1990, month = 1, day = 1})
local stop = os.time({year = 2060, month = 12, day = 31})
while t <= stop do
  check(ref_monday_on_or_before(t) == datelib.monday_on_or_before(t),
    "monday_on_or_before at " .. os.date("%Y-%m-%d", t))
  t = t + DAY
end

-- Spot checks against known ISO 8601 facts
check(os.date("%Y-%m-%d", datelib.iso_week_start(2025, 1)) == "2024-12-30", "2025 W1 starts Dec 30 2024")
check(os.date("%Y-%m-%d", datelib.iso_week_start(2026, 1)) == "2025-12-29", "2026 W1 starts Dec 29 2025")
check(os.date("%Y-%m-%d", datelib.iso_week_start(2015, 53)) == "2015-12-28", "2015 W53 starts Dec 28 2015")
for _, y in ipairs({2004, 2009, 2015, 2020, 2026, 2032}) do
  check(datelib.has_53_weeks(y), y .. " has 53 weeks")
end
for _, y in ipairs({2023, 2024, 2025, 2027}) do
  check(not datelib.has_53_weeks(y), y .. " has 52 weeks")
end
check(datelib.format_date_range(os.time({year=2026, month=1, day=26}),
                                os.time({year=2026, month=2, day=1})) == "Jan 26–Feb 1",
  "cross-month range formatting")
check(datelib.format_week_range(os.time({year=2026, month=12, day=29}), true) == "Dec 29–Jan 4, 2027",
  "cross-year range with year")
check(datelib.format_week_range(os.time({year=2026, month=6, day=22}), true) == "Jun 22–28, 2026",
  "same-month range with year")
check(datelib.week_starts_year(os.time({year=2026, month=12, day=29})), "Dec 29 week contains Jan 1")
check(datelib.week_starts_year(os.time({year=2027, month=1, day=1})), "Jan 1 week starts the year")
check(datelib.week_starts_year(os.time({year=2026, month=12, day=26})), "Dec 26 week ends on Jan 1")
check(not datelib.week_starts_year(os.time({year=2026, month=12, day=25})), "Dec 25 week stays in 2026")
check(not datelib.week_starts_year(os.time({year=2027, month=1, day=2})), "Jan 2 week stays in 2027")

if failures == 0 then
  print("PASS: all datelib checks passed")
else
  print(failures .. " FAILURES")
  os.exit(1)
end
