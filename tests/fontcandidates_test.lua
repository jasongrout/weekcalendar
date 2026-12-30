-- fontcandidates_test.lua: checks for the font catalog and the picker the
-- calendar documents use to define \headingfont and \datefont.
--
-- Fonts are selected by exact name, so these guard the things that would
-- otherwise only surface as a failed TeX run: duplicate or unknown names,
-- a stale `selected`, and the TeX code the picker emits.
--
-- Usage: texlua tests/fontcandidates_test.lua

local here = arg[0]:match("^(.*)[/\\]") or "."
package.path = here .. "/../?.lua;" .. package.path
local fc = require("fontcandidates")

local failures = 0
local function check(cond, msg)
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end

-- Call fn expecting an error whose message contains `needle`.
local function check_error(fn, needle, msg)
  local ok, err = pcall(fn)
  check(not ok, msg .. " (expected an error)")
  if not ok then
    check(tostring(err):find(needle, 1, true) ~= nil,
      msg .. ': error "' .. tostring(err) .. '" lacks "' .. needle .. '"')
  end
end

-- === The catalog ===

for _, role in ipairs({"heading", "date"}) do
  local seen = {}
  for _, f in ipairs(fc[role]) do
    check(type(f.name) == "string" and f.name ~= "", role .. " candidate without a name")
    check(not seen[f.name], role .. ' name "' .. tostring(f.name) .. '" is not unique')
    seen[f.name] = true
    check(f.file or f.path or f.nfss,
      role .. ' "' .. tostring(f.name) .. '" has no file, path or nfss family')
    -- "(current)" is added by label() from `selected`; a hand-written one goes stale.
    check(not f.name:find("(current)", 1, true),
      role .. ' "' .. f.name .. '" hard-codes "(current)"')
  end
end

-- A heading font can be picked for the dates, so a name shared by the two
-- lists would silently mean different fonts in the two roles.
local heading_names = {}
for _, f in ipairs(fc.heading) do heading_names[f.name] = true end
for _, f in ipairs(fc.date) do
  check(not heading_names[f.name], '"' .. f.name .. '" is in both the heading and date lists')
end

for _, role in ipairs({"heading", "date"}) do
  local ok, err = pcall(fc.find, role, fc.selected[role])
  check(ok, "selected " .. role .. " font does not resolve: " .. tostring(err))
end

-- === find ===

check(fc.find("heading", "Noto Sans").file == "NotoSans-Regular.ttf", "find returns the entry")
check_error(function() fc.find("heading", "Comic Sans") end,
  'no heading font named "Comic Sans"', "unknown name is rejected")
check_error(function() fc.find("heading", "Comic Sans") end,
  "Source Sans 3 (ss04)", "unknown-name error lists the valid names")
check_error(function() fc.find("heading", "PT Sans Caption") end,
  'no heading font named', "a date font is not a heading font")
check(fc.find("date", "Source Sans 3 (ss04)") == fc.find("heading", "Source Sans 3 (ss04)"),
  "a heading font is a valid date font")
check(fc.find("date", "PT Sans Caption").file == "PT Sans Caption", "date list is still searched")
check_error(function() fc.find("date", "Comic Sans") end,
  "Source Sans 3 (ss04)", "unknown date-name error lists heading fonts too")
check_error(function() fc.find("resolve", "Noto Sans") end,
  'unknown font role "resolve"', "roles are limited to heading and date")

-- === declare ===

-- The heading role appends heading_features; this is the exact definition
-- that used to be written out by hand for the current heading font.
check(fc.declare("heading", fc.find("heading", "Source Sans 3 (ss04)")) ==
  [=[\setfontfamily\headingfont{SourceSans3-Regular.otf}]=] ..
  [=[[BoldFont=SourceSans3-Bold.otf,RawFeature={+ss04},]=] ..
  [=[FontFace={mb}{n}{SourceSans3-Medium.otf},FontFace={sb}{n}{SourceSans3-Semibold.otf},Numbers=Tabular]]=] ..
  [=[\def\headingfontname{Source Sans 3 (ss04)}]=],
  "declare heading matches the hand-written definition")

check(fc.declare("date", fc.find("date", "PT Sans Caption")) ==
  [=[\setfontfamily\datefont{PT Sans Caption}[BoldFont={PT Sans Caption Bold}]]=] ..
  [=[\def\datefontname{PT Sans Caption}]=],
  "declare date adds no heading features")

check(fc.declare("heading", fc.find("heading", "Figtree")) ==
  [=[\setfontfamily\headingfont{Figtree-Regular.ttf}]=] ..
  [=[[Path=./NewFonts/Figtree/static/,BoldFont=Figtree-Bold.ttf,Numbers=Tabular]]=] ..
  [=[\def\headingfontname{Figtree}]=],
  "declare expands the NewFonts path convention")

check(fc.declare("date", fc.find("date", "PT Sans"), "Label"):find([[\def\datefontname{Label}]], 1, true),
  "declare honors an explicit label")

-- A heading font in the date role is declared by role: \datefont, and no
-- heading_features.
check(fc.declare("date", fc.find("date", "Source Sans 3 (ss04)")) ==
  [=[\setfontfamily\datefont{SourceSans3-Regular.otf}]=] ..
  [=[[BoldFont=SourceSans3-Bold.otf,RawFeature={+ss04},]=] ..
  [=[FontFace={mb}{n}{SourceSans3-Medium.otf},FontFace={sb}{n}{SourceSans3-Semibold.otf}]]=] ..
  [=[\def\datefontname{Source Sans 3 (ss04)}]=],
  "a heading font declared as the date font")

-- A Type 1 font goes through NFSS instead of fontspec: load the family, add
-- the extra series in a fixed order, make the en dash work in T1, and define
-- the command. The heading role's fontspec features do not apply.
local mlmodern_setup =
  [[{\fontseries{m}\fontencoding{T1}\fontfamily{mlmr}\selectfont}]] ..
  [[\DeclareFontShape{T1}{mlmr}{b}{n}{<->ssub*mlmr/bx/n}{}]] ..
  [[\DeclareFontShape{T1}{mlmr}{mb}{n}{<->ssub*mlmr/m/n}{}]] ..
  [[\DeclareFontShape{T1}{mlmr}{sb}{n}{<->ec-mlmb10}{}]] ..
  [[\catcode"2013=13 \protected\def–{\textendash}]]
for _, role in ipairs({"heading", "date"}) do
  check(fc.declare(role, fc.find(role, "MLModern")) == mlmodern_setup ..
    [[\protected\def\]] .. role .. [[font{\fontencoding{T1}\fontfamily{mlmr}\selectfont}]] ..
    [[\def\]] .. role .. [[fontname{MLModern}]],
    "declare " .. role .. " selects a Type 1 font through NFSS")
end

-- === select ===

local default = fc.select()
check(default == fc.declare("heading", fc.find("heading", fc.selected.heading)) ..
                 fc.declare("date", fc.find("date", fc.selected.date)),
  "select() emits the selected pairing, heading first")
check(fc.select(nil) == default and fc.select({}) == default, "nil and {} mean no overrides")

check(fc.select({date = "Noto Sans"}):find([[\setfontfamily\datefont{NotoSans-Regular.ttf}]], 1, true),
  "select accepts a heading font for the date role")

local mixed = fc.select({date = "Avenir Next"})
check(mixed:find([[\def\headingfontname{]] .. fc.selected.heading .. "}", 1, true),
  "overriding date keeps the selected heading")
check(mixed:find([[\setfontfamily\datefont{Avenir Next}]], 1, true), "date override applies")

check_error(function() fc.select({heading = "Nope"}) end,
  'no heading font named "Nope"', "bad override name is rejected")
check_error(function() fc.select({headings = "Noto Sans"}) end,
  'cfg.fonts has unknown key "headings"', "misspelled override key is rejected")

-- === label ===

check(fc.label("heading", fc.find("heading", fc.selected.heading)) ==
  fc.selected.heading .. " (current)", "label marks the selected font")
check(fc.label("heading", fc.find("heading", "Noto Sans")) == "Noto Sans",
  "label leaves other fonts alone")

if failures == 0 then
  print("PASS: all fontcandidates checks passed")
else
  print(failures .. " FAILURES")
  os.exit(1)
end
