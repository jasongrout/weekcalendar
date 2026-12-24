-- gridlib.lua: Shared grid drawing library for LaTeX documents

local gridlib = {}

-- Convert big points (1/72 in — PostScript points, what pdfcrop and the PDF
-- page use) to inches. TeX's own pt is 1/72.27 in; see sp2in.
function gridlib.pt2in(pt)
  return pt / 72.0
end

-- Convert TeX scaled points to inches
-- TeX dimensions are stored in scaled points (sp), where 1pt = 65536sp
function gridlib.sp2in(sp)
  return sp / 65536 / 72.27
end

-- Vertical offset from cell bottom to text baseline (in inches)
local cell_content_baseline_offset = gridlib.pt2in(4)

-- Internal helper: parse the draw_grid options with defaults.
-- Every option is normalized here so draw_grid works from `opts` alone.
local function parse_grid_options(options)
  options = options or {}
  local opts = {
    top_labels = options.top_labels,
    left_labels = options.left_labels,
    -- Font sizes: \tiny \scriptsize \footnotesize \small \normalsize
    -- \large \Large \LARGE \huge \Huge
    label_font = options.label_font or [[\Huge\bfseries]],
    left_label_width = options.left_label_width or 1.0,
    header_height = options.header_height or 0.4,
    gap = options.gap or 0.06,
    line_width = options.line_width or 1.2,
    cell_content = options.cell_content,
    content_position = options.content_position or "bottom",  -- "bottom" or "top"
    top_positioned_labels = options.top_positioned_labels,  -- array of {pos, text}; pos in fractional column units
    divider_style = options.divider_style or "dotted",
    -- Row separator options
    row_separator_interval = options.row_separator_interval or 0,  -- 0 means disabled
    row_separator_start = options.row_separator_start or 1,  -- which row to start counting from
  }
  opts.row_separator_width = options.row_separator_width or opts.line_width
  -- Give dividers an explicit width unless the caller's style already sets one
  if not opts.divider_style:find("line width") then
    opts.divider_style = string.format("%s, line width=%.1fpt", opts.divider_style, opts.line_width)
  end

  -- Grid dimensions: explicit, or inferred from the label arrays
  opts.num_cols = options.num_cols or (opts.top_labels and #opts.top_labels)
  opts.num_rows = options.num_rows or (opts.left_labels and #opts.left_labels)
  assert(opts.num_cols, "draw_grid: num_cols or top_labels required")
  assert(opts.num_rows, "draw_grid: num_rows or left_labels required")
  -- Columns actually drawn in each row, at most num_cols
  opts.row_num_cols = options.row_num_cols or function() return opts.num_cols end

  -- Grid size: explicit, or the text area set by the geometry package
  -- minus a small buffer
  opts.width, opts.height = options.width, options.height
  if not (opts.width and opts.height) then
    local _, _, text_width, text_height = gridlib.get_page_dimensions()
    local buffer = gridlib.pt2in(2)
    opts.width = opts.width or (text_width - buffer)
    opts.height = opts.height or (text_height - buffer)
  end

  return opts
end

-- Internal helper: draw row labels on the left side, right-aligned with a
-- 1/3 em gap before the grid. The em is that of label_font, so the gap scales
-- with the label size but doesn't depend on how wide the font's digits are.
-- (A kern, because TikZ strips a trailing \hspace from node text.)
local function draw_row_labels(opts, cell_height, box_area_height)
  local left_labels = opts.left_labels
  if not left_labels or opts.left_label_width <= 0 then return end
  for row = 1, #left_labels do
    local y = box_area_height - (row - 1) * (cell_height + opts.gap) - cell_height / 2
    tex.print(string.format([=[\node[font=%s, anchor=east, inner sep=0pt] at (%.4f, %.4f) {%s\kern.3333em};]=],
      opts.label_font, opts.left_label_width, y, left_labels[row]))
  end
end

-- Fraction of the header height between the top-label baseline and the
-- bottom of the header area.
local top_label_baseline_fraction = 0.38

-- Distance (inches) from the top of the grid down to the baseline of the
-- first top-label row.
-- Exposed so callers can align elements outside the grid (e.g. a page title)
-- with the header labels.
function gridlib.top_label_baseline_drop(header_height)
  return header_height - top_label_baseline_fraction * header_height
end

-- Internal helper: draw labels along the top at the given x positions
-- labels: array of {x = <inches from the picture's left edge>, text = <string>}
-- row_top: y coordinate of the top of this label row
local function draw_top_labels(labels, opts, row_top)
  if opts.header_height <= 0 then return end
  -- Anchor on a shared baseline (rather than centering each node) so labels
  -- with descenders don't hang lower than the rest and crowd the grid.
  local y = row_top - opts.header_height + top_label_baseline_fraction * opts.header_height
  for i = 1, #labels do
    tex.print(string.format([=[\node[font=%s, anchor=base, inner sep=0pt] at (%.4f, %.4f) {%s};]=],
      opts.label_font, labels[i].x, y, labels[i].text))
  end
end

-- Internal helper: draw horizontal separator lines between row groups
-- Draws a line in the gap after every `interval` rows, starting from `start_row`,
-- as wide as the longer of the two rows it separates
local function draw_row_separators(opts, num_rows, cell_width, cell_height, box_area_height)
  if opts.row_separator_interval <= 0 then return end

  -- Draw separator after rows: start_row, start_row + interval, start_row + 2*interval, ...
  -- The separator is drawn in the gap between row N and row N+1
  for row = opts.row_separator_start, num_rows - 1, opts.row_separator_interval do
    -- Y position is in the middle of the gap after this row
    local row_bottom = box_area_height - row * (cell_height + opts.gap)
    local sep_y = row_bottom + opts.gap / 2
    local row_width = math.max(opts.row_num_cols(row), opts.row_num_cols(row + 1)) * cell_width

    tex.print(string.format([=[\draw[line width=%.1fpt, line cap=rect] (%.4f, %.4f) -- (%.4f, %.4f);]=],
      opts.row_separator_width, opts.left_label_width, sep_y, opts.left_label_width + row_width, sep_y))
  end
end

-- Internal helper: draw one cell's content node
local function draw_cell_content(opts, row, col, x, y, cell_height)
  if not opts.cell_content then return end
  local content = opts.cell_content(row, col)
  if not content or content == "" then return end
  local anchor, content_y
  if opts.content_position == "top" then
    anchor = "north west"
    content_y = y + cell_height
  else
    anchor = "base west"
    content_y = y + cell_content_baseline_offset
  end
  tex.print(string.format([=[\node[anchor=%s, inner sep=2pt] at (%.4f, %.4f) {%s};]=],
    anchor, x, content_y, content))
end

-- Read page dimensions from TeX (set by geometry package)
-- Returns paper_width, paper_height, text_width, text_height in inches
function gridlib.get_page_dimensions()
  local paper_width = gridlib.sp2in(tex.dimen.paperwidth)
  local paper_height = gridlib.sp2in(tex.dimen.paperheight)
  local text_width = gridlib.sp2in(tex.dimen.textwidth)
  local text_height = gridlib.sp2in(tex.dimen.textheight)
  return paper_width, paper_height, text_width, text_height
end

-- Draw a grid using TikZ with labels along the top and left side.
-- Each row is drawn as a single box with divider_style lines between columns.
-- All settings are passed in a single options table:
--   width, height: total grid size in inches
--     (default: the text area set by the geometry package, minus a 2pt buffer)
--   top_labels: array of strings for column headers, one centered over each column (optional)
--   left_labels: array of strings for row headers (optional)
--   num_cols: number of columns (default: #top_labels)
--   num_rows: number of rows (default: #left_labels)
--   row_num_cols: function(row) returning how many columns to draw in that row,
--     at most num_cols; a shorter row ends early, leaving the rest of the row
--     blank (default: num_cols for every row)
--   label_font: TeX font command for row/column labels (default: \Huge\bfseries)
--   left_label_width: width in inches of the left label column, inside the page
--     margin (default: 1.0); labels are right-aligned 1/3 em (of label_font)
--     from the grid, and wider ones extend past the column's left edge
--   header_height: height in inches of each top label row (default: 0.4);
--     no space is reserved when there are no top labels
--   gap: gap between rows in inches (default: 0.06)
--   line_width: box border thickness in points (default: 1.2)
--   divider_style: TikZ style for internal column dividers
--     (default: "dotted"; "line width=<line_width>pt" is appended unless
--     the style already sets a line width)
--   cell_content: function(row, col) returning TeX string for cell content (default: nil)
--   content_position: anchor cell content at the "bottom" or "top" of the cell (default: "bottom")
--   top_positioned_labels: array of {pos, text} drawn along the top, in their own
--     row above top_labels when both are given; pos is in fractional column units
--     from the left edge of column 1 (default: nil)
--   row_separator_interval: draw horizontal line every N rows (0 to disable, default: 0)
--   row_separator_start: row to start counting from for separators (default: 1)
--   row_separator_width: line width for separators in points (default: line_width)
function gridlib.draw_grid(options)
  local opts = parse_grid_options(options)
  local num_cols, num_rows = opts.num_cols, opts.num_rows
  local width, height = opts.width, opts.height

  -- Calculate cell dimensions
  local box_area_width = width - opts.left_label_width
  local num_header_rows = (opts.top_positioned_labels and 1 or 0) + (opts.top_labels and 1 or 0)
  local box_area_height = height - num_header_rows * opts.header_height

  local cell_width = box_area_width / num_cols
  local cell_height = (box_area_height - (num_rows - 1) * opts.gap) / num_rows

  texio.write_nl(string.format('TikZ grid - Total: %.3fin x %.3fin, Cell: %.3fin x %.3fin',
    width, height, cell_width, cell_height))

  -- Start TikZ picture
  tex.print([=[\noindent\begin{tikzpicture}[x=1in, y=1in]]=])

  -- Draw column labels (top): a row at explicit fractional-column positions,
  -- then a row centered over each column; either or both may be absent
  local row_top = height
  if opts.top_positioned_labels then
    local labels = {}
    for i, label in ipairs(opts.top_positioned_labels) do
      labels[i] = { x = opts.left_label_width + label.pos * cell_width, text = label.text }
    end
    draw_top_labels(labels, opts, row_top)
    row_top = row_top - opts.header_height
  end
  if opts.top_labels then
    local labels = {}
    for col = 1, #opts.top_labels do
      labels[col] = { x = opts.left_label_width + (col - 1) * cell_width + cell_width / 2, text = opts.top_labels[col] }
    end
    draw_top_labels(labels, opts, row_top)
  end

  -- Draw row labels (left)
  draw_row_labels(opts, cell_height, box_area_height)

  -- Draw the grid, one row at a time: one rectangle for the whole row,
  -- with internal column dividers
  for row = 1, num_rows do
    local row_cols = opts.row_num_cols(row)
    local row_y = box_area_height - (row - 1) * (cell_height + opts.gap) - cell_height

    tex.print(string.format([=[\draw[line width=%.1fpt] (%.4f, %.4f) rectangle (%.4f, %.4f);]=],
      opts.line_width, opts.left_label_width, row_y, opts.left_label_width + row_cols * cell_width, row_y + cell_height))

    for col = 2, row_cols do
      local divider_x = opts.left_label_width + (col - 1) * cell_width
      tex.print(string.format([=[\draw[%s] (%.4f, %.4f) -- (%.4f, %.4f);]=],
        opts.divider_style, divider_x, row_y, divider_x, row_y + cell_height))
    end

    for col = 1, row_cols do
      draw_cell_content(opts, row, col, opts.left_label_width + (col - 1) * cell_width, row_y, cell_height)
    end
  end

  -- Draw row separator lines
  draw_row_separators(opts, num_rows, cell_width, cell_height, box_area_height)

  -- Pin the bounding box to the nominal grid size so sub-point overshoot
  -- (glyph ascenders, line caps) can't grow the picture past the text area
  -- and spill onto a second page.
  tex.print(string.format([=[\pgfresetboundingbox\useasboundingbox (0, 0) rectangle (%.4f, %.4f);]=],
    width, height))
  tex.print([=[\end{tikzpicture}]=])

  return {
    cell_width = cell_width,
    cell_height = cell_height
  }
end

-- Print the command for extracting a test section from the PDF.
-- croptest.sh reads the page size from the PDF itself, so the command stays
-- correct if the paper size changes. Prints nothing when the page (per the
-- geometry package) already fits within the test size.
-- Parameters:
--   test_width, test_height: size of test section to extract (default: 8.5x11)
function gridlib.print_crop_command(test_width, test_height)
  local pdf_name = tex.jobname .. ".pdf"
  local paper_width, paper_height = gridlib.get_page_dimensions()
  test_width = test_width or 8.5
  test_height = test_height or 11
  if paper_width <= test_width and paper_height <= test_height then return end
  texio.write_nl(string.format('**********************************'))
  texio.write_nl(string.format('To print upper-left %gx%g test section, run:', test_width, test_height))
  texio.write_nl(string.format('./croptest.sh %s %g %g', pdf_name, test_width, test_height))
  texio.write_nl(string.format('**********************************'))
end

-- Helper to generate a range of numbers as string labels
function gridlib.number_range(start, count)
  local labels = {}
  for i = 0, count - 1 do
    labels[#labels + 1] = tostring(start + i)
  end
  return labels
end

return gridlib
