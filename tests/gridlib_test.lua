-- gridlib_test.lua: regression test for the TikZ code gridlib emits.
--
-- Captures everything draw_grid prints for a set of scenarios covering the
-- option combinations the calendars use, and compares it byte-for-byte
-- against the committed baseline. Run this before and after touching
-- gridlib.lua; a diff means the drawn output changed.
--
-- Usage:
--   texlua tests/gridlib_test.lua           compare against the baseline
--   texlua tests/gridlib_test.lua update    regenerate the baseline

local here = arg[0]:match("^(.*)[/\\]") or "."
package.path = here .. "/../?.lua;" .. package.path
local baseline_path = here .. "/gridlib_baseline.txt"

-- Stub the TeX interfaces: collect tex.print output, silence the log
local out = {}
tex = {
  print = function(s) out[#out + 1] = s end,
  dimen = {},
}
texio = { write_nl = function() end }

local gridlib = require("gridlib")
local datelib = require("datelib")

local lines = {}
local function emit(name, ret)
  lines[#lines + 1] = "=== " .. name
  for _, line in ipairs(out) do lines[#lines + 1] = line end
  out = {}
  lines[#lines + 1] = string.format("returns: cw=%.6f ch=%.6f", ret.cell_width, ret.cell_height)
end

-- Deterministic cell content exercising the string / empty / nil paths
local function content_fn(row, col)
  if (row + col) % 7 == 0 then return "" end
  if col % 5 == 0 then return nil end
  return string.format("{r%dc%d}", row, col)
end

-- Approximate month label positions like weekcalendar.tex
local month_positions = {}
do
  local month_days = {31, 28.2425, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
  local cum = 0
  for m = 1, 12 do
    month_positions[m] = { pos = (cum + month_days[m] / 2) / 7, text = datelib.month_names[m] }
    cum = cum + month_days[m]
  end
end

emit("A defaults", gridlib.draw_grid{
  width = 10, height = 8,
  top_labels = {"A", "B", "C"},
  left_labels = {"1", "2"},
})

emit("B full options, content at top", gridlib.draw_grid{
  width = 20, height = 15,
  top_labels = gridlib.number_range(1, 5),
  left_labels = gridlib.number_range(2000, 4),
  cell_content = content_fn,
  content_position = "top",
  row_separator_interval = 2,
  row_separator_start = 1,
  gap = 0.1,
  line_width = 0.8,
  label_font = [[\small]],
})

emit("C positioned top labels", gridlib.draw_grid{
  width = 12, height = 9,
  num_cols = 4,
  left_labels = {"1", "2", "3"},
  top_positioned_labels = {{pos = 0.5, text = "X"}, {pos = 2.25, text = "Y"}},
  row_separator_interval = 2,
})

emit("D weekcalendar-like", gridlib.draw_grid{
  width = 58.372, height = 34.372,
  num_cols = 52,
  left_labels = gridlib.number_range(2025, 25),
  cell_content = content_fn,
  label_font = [[\Huge\bfseries\headingfont]],
  row_separator_interval = 5,
  row_separator_start = 5,
  top_positioned_labels = month_positions,
})

emit("E monthcalendar-like", gridlib.draw_grid{
  width = 22.372, height = 34.372,
  top_labels = datelib.month_names_short,
  left_labels = gridlib.number_range(1974, 26),
  label_font = [[\Huge\bfseries\headingfont]],
  row_separator_interval = 5,
  row_separator_start = 1,
})

emit("F daycalendar-like", gridlib.draw_grid{
  width = 7.472, height = 9.972,
  top_labels = datelib.day_names,
  num_rows = 15,
  cell_content = content_fn,
  label_font = [[\bfseries]],
  left_label_width = 0,
  content_position = "top",
  line_width = 0.4,
  gap = 0.02,
  divider_style = "dotted, line width=0.8pt",
})

emit("G weekcalendar-6-like (no labels)", gridlib.draw_grid{
  width = 9.972, height = 7.472,
  num_cols = 6,
  num_rows = 13,
  cell_content = content_fn,
  left_label_width = 0,
  header_height = 0,
})

emit("H positioned labels above column labels", gridlib.draw_grid{
  width = 12, height = 9,
  top_labels = {"A", "B", "C", "D"},
  left_labels = {"1", "2", "3"},
  top_positioned_labels = {{pos = 0.5, text = "X"}, {pos = 2.25, text = "Y"}},
})

emit("I no top labels, default header height", gridlib.draw_grid{
  width = 12, height = 9,
  num_cols = 4,
  left_labels = {"1", "2", "3"},
})

-- Separators fall after rows 1 (short/long), 2 (long/short), 3 (short/short)
emit("J rows of differing lengths", gridlib.draw_grid{
  width = 12, height = 9,
  top_labels = {"A", "B", "C", "D"},
  left_labels = {"1", "2", "3", "4"},
  row_num_cols = function(row) return row == 2 and 4 or 3 end,
  cell_content = content_fn,
  row_separator_interval = 1,
})

local got = table.concat(lines, "\n") .. "\n"

if arg[1] == "update" then
  local f = assert(io.open(baseline_path, "w"))
  f:write(got)
  f:close()
  print("baseline updated: " .. baseline_path)
  return
end

local f = io.open(baseline_path, "r")
if not f then
  print("FAIL: no baseline at " .. baseline_path .. " (run with 'update' to create it)")
  os.exit(1)
end
local want = f:read("*a")
f:close()

if got == want then
  print("PASS: gridlib output matches the baseline")
else
  local got_lines, want_lines = {}, {}
  for line in got:gmatch("[^\n]*") do got_lines[#got_lines + 1] = line end
  for line in want:gmatch("[^\n]*") do want_lines[#want_lines + 1] = line end
  for i = 1, math.max(#got_lines, #want_lines) do
    if got_lines[i] ~= want_lines[i] then
      print("FAIL: first difference at line " .. i)
      print("  baseline: " .. (want_lines[i] or "<eof>"))
      print("  got:      " .. (got_lines[i] or "<eof>"))
      break
    end
  end
  os.exit(1)
end
