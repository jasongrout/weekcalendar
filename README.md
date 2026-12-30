# Calendar

Print a large calendar of each month or ISO 8601 week for a number of years.
Sometimes this sort of thing is called a Memento Mori calendar or life calendar.
I wanted a calendar with boxes big enough to write in.

This repo is also largely an experiment in coding with Claude Code.

## Requirements

Install [TeX Live](https://tug.org/texlive/) with LuaLaTeX support.

## Week Calendar

Generate a calendar with one row per year, showing weeks as columns with date ranges in each cell.

Since a year is actually a little more than 52 seven-day weeks, some years
(such as 2026) have a 53rd ISO 8601 week. A year has a 53rd week when the last
day of week 52 is Dec 26 or Dec 27. The `show_week_53` setting chooses how those
years are drawn:

- `true`: the rows of 53-week years extend one square past the others. Space for
  the 53rd column is always reserved, so every square is about 2% narrower.
- `false`: every row has 52 squares, and week 52 of a 53-week year is marked with
  a `*`. Enjoy the extra week not on the calendar every few years.

```
lualatex weekcalendar.tex
```

### Configuration

Edit the `cfg` table at the top of `weekcalendar.tex`:

```lua
cfg = {
  paper_width = 60,        -- inches
  paper_height = 36,       -- inches
  margin = .8,             -- inches
  print_dates = true,      -- show date ranges in every square
  start_year = 2000,       -- year of first row
  num_years = 25,          -- how many years (rows)
  month_labels = true,     -- header row of month names
  week_labels = true,      -- header row of week numbers
  show_week_53 = false,    -- draw a 53rd square in years with 53 ISO weeks
  preview_shift = 0,       -- shift weeks per row so a top-left test crop cycles months
  date_font = [[\small\bfseries\datefont]],          -- font for dates in each box
  label_font = [[\Huge\bfseries\headingfont]],       -- font for year and header labels
}
```

`month_labels` and `week_labels` each turn a header row on or off
independently; with both on, the months are above the week numbers. Each
header row takes 0.4 inches of height from the grid.

Each month name is centered over the weeks that make up that month. The
positions are approximate: a month's middle day of year, converted to weeks.
Actual ISO week boundaries shift by a day or two from year to year, so a
single header row can only ever be roughly aligned for all rows.

## Week Calendar (several weeks per row)

`weekcalendar-6.tex` is a letter-size variant: a plain grid of consecutive
weeks with no labels, `weeks_per_row` weeks per row, and the date range in
each cell. The start date (any weekday — weeks run 7 days from it) and the
number of rows are set in the `cfg` table; `make_calendar` returns the next
start date for chaining a second page.

```
lualatex weekcalendar-6.tex
```

## Month Calendar

Generate a simpler grid with one row per year and 12 columns for months.

```
lualatex monthcalendar.tex
```

### Configuration

Edit the `cfg` table at the top of `monthcalendar.tex`:

```lua
cfg = {
  paper_width = 24,        -- inches
  paper_height = 36,       -- inches
  margin = 0.8,            -- inches
  start_year = 2000,       -- first year row
  num_years = 26,          -- how many years (rows)
  label_font = [[\Huge\bfseries\headingfont]],   -- font for year and month labels
}
```

## Day Calendar

Generate a letter-size calendar with one row per week and a column for each day
of the week (Monday first). Day numbers are printed in each cell, with the
month abbreviation shown on month boundaries, and the year (or year range) as a
title at the top.

```
lualatex daycalendar.tex
```

### Configuration

Edit the `cfg` table at the top of `daycalendar.tex`:

```lua
cfg = {
  paper_width = 8.5,         -- inches
  paper_height = 11,         -- inches
  margin = .5,               -- inches
  print_dates = true,        -- print day numbers in every square
  num_rows = 15,             -- weeks (rows) to show

  -- Starting Monday of the first row (rolls back to Monday if not one)
  start_year = 2026,
  start_month = 5,
  start_day = 18,
}
```

## Grid Library Options

The calendars use `gridlib.lua`, which provides one grid drawing function, `draw_grid` (date logic — ISO weeks, date ranges, month names — lives in `datelib.lua`). Each row is drawn as a single box with dotted internal column dividers. Everything is passed in a single options table:

| Option | Default | Description |
|--------|---------|-------------|
| `width`, `height` | text area − 2pt | Total grid size in inches |
| `top_labels` | nil | Array of strings for column headers |
| `left_labels` | nil | Array of strings for row headers |
| `num_cols`, `num_rows` | `#top_labels`, `#left_labels` | Grid dimensions (needed only without the corresponding labels) |
| `row_num_cols` | `num_cols` for every row | Function `(row)` returning how many columns to draw in that row, at most `num_cols`; shorter rows end early |
| `label_font` | `\Huge\bfseries` | Font for row and column labels |
| `left_label_width` | 1.0 | Width in inches of the left label column, inside the page margin; labels are right-aligned 1/3 em (of `label_font`) from the grid, and wider ones extend past the column's left edge |
| `header_height` | 0.4 | Height in inches of each top label row (no space is reserved without top labels) |
| `gap` | 0.06 | Gap between rows in inches |
| `line_width` | 1.2 | Box border thickness in points |
| `divider_style` | `dotted` | TikZ style for internal column dividers |
| `cell_content` | nil | Function `(row, col)` returning TeX string for cell content |
| `top_positioned_labels` | nil | Array of `{pos, text}` drawn along the top, in their own row above `top_labels` when both are given; `pos` is in fractional column units from the left edge of column 1 |
| `row_separator_interval` | 0 | Draw heavy line every N rows (0 to disable) |
| `row_separator_start` | 1 | Row after which the first separator appears (the year calendars calculate this to align with years divisible by 5) |
| `row_separator_width` | line_width | Line width for separators in points |

## Tests

Two regression tests run with `texlua` alone (no LaTeX build needed):

```
texlua tests/gridlib_test.lua    # drawn TikZ output vs the committed baseline
texlua tests/datelib_test.lua    # date helpers vs reference implementations
```

`gridlib_test.lua` captures everything `draw_grid` emits for scenarios
covering each calendar's options and compares it byte-for-byte against
`tests/gridlib_baseline.txt`. After an *intentional* change to the drawn
output, regenerate the baseline with `texlua tests/gridlib_test.lua update`
and review the baseline diff.

## Tips

- Uncomment `showframe` in the geometry package options to visualize margins while adjusting layout.
- After generating, run the printed `croptest.sh` command to extract an 8.5x11 test section for printing before committing to a large format print.


# Font selection

The calendars' `date_font` and `label_font` use the `\datefont` and
`\headingfont` families, which each document defines from the catalog in
`fontcandidates.lua`, right after its `cfg` table:

```latex
\directlua{tex.print(require("fontcandidates").select(cfg.fonts))}
```

The catalog lists every font tried, with notes and
measurements, and names the pairing in use:

```lua
fontcandidates.selected = {
  heading = "MLModern",
  date    = "MLModern",
}
```

Change a name there to switch every calendar at once, or override either
role for one document in its `cfg` table:

```lua
  fonts = {heading = "Noto Sans"},
```

Names must match an uncommented candidate exactly; a misspelled name stops
the run and lists the valid ones. Any heading font can also be named for the
dates, for a single-font calendar. Uncommented candidates are also what the
samplers render, so to try a retired font, uncomment it first. The
commented-out eso-pic block in `weekcalendar.tex` overlays the active font
names on the page, for labeling test prints.

[MLModern](https://ctan.org/pkg/mlmodern) is distributed only as Type 1 fonts,
which `fontspec` cannot load, so its entry names a LaTeX font family (`nfss`)
rather than a font file. It is in TeX Live's `collection-fontsextra`; on a
smaller installation, run `tlmgr install mlmodern`.

To compare candidates, `datefontsampler.tex` sets one specimen line per font
on a letter-size page, and `fontsampler.tex` renders a full calendar page per
font. Both mark the selected fonts "(current)". `texlua
tests/fontcandidates_test.lua` checks that every name is unique and the
selection resolves.

For small sizes, it is helpful to select a font that:

1. Has consistent baseline for numbers for a clean look (no old-style numbers)
2. Has an open 6 (so not Inter, for example) - otherwise the 6 looks too much like an 8.
3. Has a large x-height

Some of the best free fonts for small text I've found are:

- Bitstream Charter (or XCharter)
- Avenir Next
- IBM Plex Sans

Apparently some commercial fonts good for very small sizes:

- [Retina MicroPlus](https://frerejones.com/families/retina)
- [Bell Centennial](https://fonts.adobe.com/fonts/bell-centennial-std) (see [history](https://ananthpai.com/bell-centennial/))
