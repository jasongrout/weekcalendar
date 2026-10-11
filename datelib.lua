-- datelib.lua: Shared date helpers for the calendar documents
--
-- All timestamps here come from os.time({year=..., month=..., day=...}),
-- which Lua places at noon (hour defaults to 12). That makes adding
-- multiples of DAY safe across DST transitions: a one-hour shift can
-- never move the result to a different date.

local datelib = {}

-- Seconds in a day
datelib.DAY = 24 * 60 * 60

-- Month names
datelib.month_names = {
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December"
}

-- Month name abbreviations
datelib.month_names_short = {
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
}

-- Day names, in ISO 8601 order (Monday first)
datelib.day_names = {
  "Monday", "Tuesday", "Wednesday", "Thursday",
  "Friday", "Saturday", "Sunday"
}

-- Day of week for a timestamp, as ISO 8601 numbering: Mon=1 .. Sun=7
function datelib.iso_weekday(t)
  local wday = os.date("*t", t).wday  -- 1=Sun, 2=Mon, ..., 7=Sat
  return (wday == 1) and 7 or (wday - 1)
end

-- Roll back to the Monday on or before the given timestamp
function datelib.monday_on_or_before(t)
  return t - (datelib.iso_weekday(t) - 1) * datelib.DAY
end

-- Timestamp of the Monday starting the given ISO 8601 week.
-- Week 1 is the week containing the first Thursday of the year
-- (equivalently, the week containing January 4th).
function datelib.iso_week_start(year, week)
  local jan4 = os.time({year = year, month = 1, day = 4})
  local week1_monday = datelib.monday_on_or_before(jan4)
  return week1_monday + (week - 1) * 7 * datelib.DAY
end

-- ISO year has 53 weeks iff Jan 1 is a Thursday,
-- or the year is a leap year and Jan 1 is a Wednesday.
function datelib.has_53_weeks(year)
  local jan1_weekday = datelib.iso_weekday(os.time({year = year, month = 1, day = 1}))
  local is_leap = (year % 4 == 0 and year % 100 ~= 0) or (year % 400 == 0)
  return jan1_weekday == 4 or (is_leap and jan1_weekday == 3)
end

-- Format a date range like "Jan 5–11" or "Jan 29–Feb 4"
-- (with an en dash, – (U+2013), not a hyphen). With show_year, the
-- end date's year is appended: "Dec 29–Jan 4, 2027"
function datelib.format_date_range(start_ts, end_ts, show_year)
  local s = os.date("*t", start_ts)
  local e = os.date("*t", end_ts)
  local text
  if s.month == e.month then
    text = string.format("%s %d–%d",
      datelib.month_names_short[s.month], s.day, e.day)
  else
    text = string.format("%s %d–%s %d",
      datelib.month_names_short[s.month], s.day,
      datelib.month_names_short[e.month], e.day)
  end
  if show_year then
    text = text .. ", " .. e.year
  end
  return text
end

-- Format the 7-day range starting at the given timestamp
-- (the weeks need not start on a Monday)
function datelib.format_week_range(week_start, show_year)
  return datelib.format_date_range(week_start, week_start + 6 * datelib.DAY, show_year)
end

-- Does the 7-day range starting at week_start begin a new year
-- (i.e., contain January 1)?
function datelib.week_starts_year(week_start)
  local before = os.date("*t", week_start - datelib.DAY)
  local last = os.date("*t", week_start + 6 * datelib.DAY)
  return before.year ~= last.year
end

return datelib
