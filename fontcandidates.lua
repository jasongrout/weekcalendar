-- fontcandidates.lua: every font tried for the calendars, the notes on why,
-- and the pairing currently in use. This is the one place fonts are listed:
-- each calendar document defines its fonts with
--   \directlua{tex.print(require("fontcandidates").select(cfg.fonts))}
-- after its cfg block (fontspec must already be loaded), and
-- fontsampler.tex and datefontsampler.tex render the candidate lists.
--
-- Uncommented entries are both selectable and rendered by the samplers, so
-- commenting a font out retires it from the samplers and from selection
-- together. To try a commented-out font in a calendar, uncomment it here
-- and name it in `selected`. Every heading font is also a valid date font,
-- for a single-font calendar; date fonts are not valid heading fonts.
--
-- Entries with a `path` follow the NewFonts directory convention:
-- NewFonts/<path>/<stem>-Regular.ttf and <stem>-Bold.ttf (or <stem>-<bold>),
-- with stem defaulting to the name without spaces. Entries with a `file`
-- give the family name or filename and the fontspec options directly.
-- Entries with an `nfss` family are Type 1 fonts, which fontspec cannot load;
-- they are selected through LaTeX's own font tables in the T1 encoding, with
-- `shapes` listing any extra series to declare (see fontcandidates.define).
-- Names reach TeX verbatim, so "&" has to arrive escaped.

local fontcandidates = {}

-- The pairing the calendar documents use. A document can override either
-- role with cfg.fonts = {heading = "...", date = "..."} in its cfg table.
-- Names must match an uncommented entry below exactly (for the date role,
-- in either list); an unknown name stops the TeX run with the valid ones.
fontcandidates.selected = {
  heading = "MLModern",
  -- heading = "Source Sans 3 (ss04)",
  -- heading = "Noto Sans",
  date    = "MLModern",
  -- date    = "Source Sans 3 (ss04)",
}

-- === Measurements ===
--
-- Measured with TeX itself (\settoheight/\settowidth at 10pt) rather than from
-- the font tables, so CFF fonts like Futura and Optima are covered too.
-- x/cap is the ratio that predicts small-size legibility; digit/em matters
-- because the cells are almost all numerals, and a narrow digit buys column
-- width. "tabnum" means digits are uniform width without Numbers=Tabular.
--
--   date candidate                x/em  cap/em  x/cap  digit/em  n/em  tabnum
--   Bell Centennial Bold Listing 0.677   0.847  0.799     0.667  0.680   yes
--   Galvji                       0.558   0.726  0.769     0.658  0.640    no
--   DM Sans (opsz=9)             0.526   0.700  0.751     0.656  0.578    no
--   Tahoma                       0.545   0.727  0.750     0.546  0.558   yes
--   Verdana                      0.545   0.727  0.750     0.636  0.633   yes
--   PT Sans Caption              0.525   0.700  0.750     0.594  0.641   yes
--   SF Pro Text                  0.526   0.705  0.747     0.630  0.583    no
--   Bell Centennial Address      0.486   0.653  0.744     0.444  0.444   yes
--   Atkinson Hyperlegible Next   0.496   0.668  0.743     0.648  0.550    no
--   IBM Plex Sans                0.516   0.698  0.739     0.600  0.568   yes
--   IBM Plex Sans Condensed      0.516   0.698  0.739     0.540  0.513   yes
--   Lucida Grande                0.530   0.723  0.734     0.632  0.621   yes
--   Trebuchet MS                 0.523   0.715  0.731     0.524  0.546   yes
--   Helvetica                    0.523   0.717  0.729     0.556  0.556   yes
--   Bell Centennial Sub-Caption  0.486   0.667  0.729     0.500  0.500   yes
--   Bell Centennial Name & Num.  0.539   0.741  0.727     0.556  0.556   yes
--   SF Pro Display               0.508   0.705  0.721     0.606  0.527    no
--   Geneva                       0.545   0.758  0.720     0.667  0.583   yes
--   Museo Sans 500               0.506   0.706  0.717     0.625  0.603    no
--   PT Sans                      0.500   0.700  0.714     0.545  0.547   yes
--   DM Sans (opsz=40)            0.496   0.700  0.709     0.669  0.520    no
--   DM Sans 36pt static          0.496   0.700  0.709     0.675  0.533    no
--   Avenir Next Condensed        0.496   0.708  0.701     0.470  0.470   yes
--   Optima                       0.473   0.685  0.691     0.556  0.556   yes
--   Avenir Next                  0.468   0.708  0.661     0.580  0.581   yes
--   Futura Medium                0.476   0.754  0.631     0.617  0.548   yes
--
-- Avenir Next is near the bottom on x/cap: geometric, with fairly closed
-- apertures on c/e/s/a, which is what degrades first at 5-6pt.
--
-- Heading fonts, measured the same way. The grid labels are digits (years
-- and week numbers), so tabular figures are required; the ones marked "no"
-- get Numbers=Tabular from heading_features below. These are also listed
-- because a heading font may be worth using for the dates as well, for a
-- single-font calendar.
--
--   heading candidate             x/em  cap/em  x/cap  digit/em  n/em  tabnum
--   Noto Sans                    0.536   0.714  0.751     0.572  0.618   yes
--   Narnoor                      0.471   0.633  0.744     0.485  0.532   yes
--   Source Sans 3                0.486   0.656  0.741     0.497  0.547   yes
--   Noto Sans JP                 0.543   0.733  0.741     0.555  0.610   yes
--   Akatab                       0.500   0.677  0.738     0.509  0.561   yes
--   Overpass                     0.511   0.700  0.730     0.642  0.563    no
--   Figtree                      0.500   0.700  0.714     0.641  0.558    no
--   Libre Franklin               0.530   0.742  0.714     0.688  0.584    no
--   Quattrocento Sans            0.460   0.660  0.697     0.649  0.545    no
--   MLModern                     0.431   0.689  0.625     0.500  0.556   yes

-- === Heading fonts for the grid labels (years, week numbers, month names) ===
fontcandidates.heading = {
  -- TeX Live and system fonts, tried before the NewFonts batch.
  -- {name = "DejaVu Sans", file = "DejaVuSans.ttf", options = "BoldFont=DejaVuSans-Bold.ttf"},
  -- {name = "XCharter", file = "XCharter-Roman.otf", options = "BoldFont=XCharter-Bold.otf"},
  -- {name = "Fira Sans", file = "Fira Sans", options = "BoldFont={Fira Sans Bold}"},
  -- {name = "Inter", file = "Inter", options = "BoldFont={Inter Bold}"},
  -- Grid labels set at \Huge = 24.88pt, so the 24pt static is the matching
  -- optical cut (18pt, 24pt and 36pt statics are installed).
  -- {name = "DM Sans (24pt)", file = "DMSans_24pt-Regular.ttf", options = "BoldFont=DMSans_24pt-Bold.ttf"},
  -- {name = "TeX Gyre Heros", file = "TeX Gyre Heros", options = "BoldFont={TeX Gyre Heros Bold}"},
  -- {name = "Libertinus Sans", file = "LibertinusSans-Regular.otf", options = "BoldFont=LibertinusSans-Bold.otf"},
  -- {name = "Lato", file = "Lato-Regular.ttf", options = "BoldFont=Lato-bold.ttf"},
  -- Charter-pairing sans serifs from macOS. Avenir Next comes in Medium,
  -- Demi Bold, Bold and Heavy.
  -- {name = "Avenir Next Medium", file = "Avenir Next", options = "BoldFont={Avenir Next Demi Bold}"},
  -- {name = "Helvetica Neue", file = "Helvetica Neue", options = "BoldFont={Helvetica Neue Bold}"},
  -- Installed variable font: upright default is wght=400; add wdth=90 etc. to taste.
  -- {name = "Noto Sans Display (wght 650)", file = "Noto Sans Display",
  --  options = "BoldFont={Noto Sans Display},BoldFeatures={RawFeature={axis={wght=650}}}"},

  {name = "Noto Sans",
   file = "NotoSans-Regular.ttf", options = "BoldFont=NotoSans-Bold.ttf,"
     .. "FontFace={mb}{n}{NotoSans-Medium.ttf},"
     .. "FontFace={sb}{n}{NotoSans-SemiBold.ttf}"},
  -- {name = "Akatab", path = "Akatab", bold = "Black"}, (based on Source Sans, so use that instead)
  {name = "Figtree", path = "Figtree/static", stem = "Figtree"},
  -- {name = "Google Sans", path = "Google_Sans/static", stem = "GoogleSans"},
  -- {name = "Google Sans Code", path = "Google_Sans_Code/static", stem = "GoogleSansCode"},
  -- {name = "Google Sans Code Proportional",
  --  path = "Google_Sans_Code/static", stem = "GoogleSansCode_Proportional"},
  -- Google Sans Flex ships 9pt, 24pt, 36pt, 72pt and 120pt optical cuts in the
  -- same directory; 24pt is the one that matches \Huge labels.
  -- {name = "Google Sans Flex (24pt)",
  --  path = "Google_Sans_Flex/static", stem = "GoogleSansFlex_24pt"},
  {name = "Libre Franklin", path = "Libre_Franklin/static", stem = "LibreFranklin"},
  -- {name = "Narnoor", path = "Narnoor"}, based on Source Sans, so use that instead
  {name = "Noto Sans JP", path = "Noto_Sans_JP/static", stem = "NotoSansJP"},
  -- {name = "Noto Sans KR", path = "Noto_Sans_KR/static", stem = "NotoSansKR"},
  -- {name = "Noto Sans Nag Mundari",
  --  path = "Noto_Sans_Nag_Mundari/static", stem = "NotoSansNagMundari"},
  -- {name = "Noto Sans SC", path = "Noto_Sans_SC/static", stem = "NotoSansSC"},
  -- {name = "Overpass", path = "Overpass/static"}, weird g, bad 6
  -- {name = "Public Sans", path = "Public_Sans/static", stem = "PublicSans"},
  {name = "Quattrocento Sans", path = "Quattrocento_Sans", stem = "QuattrocentoSans"},
  -- {name = "Source Code Pro", path = "Source_Code_Pro/static", stem = "SourceCodePro"},
  {name = "Source Sans 3", path = "Source_Sans_3/static", stem = "SourceSans3"}, -- no fancy g
  -- {name = "Source Sans 3 (TeX Live OTF)", file = "SourceSans3-Regular.otf",
  --  options = "BoldFont=SourceSans3-Bold.otf"},
  -- Source Sans 3 letterform alternates, off the TeX Live OTF so the feature
  -- strings apply. Its default g is the double-storey form; the single-storey
  -- g lives in the alternate glyph g.a. On the specimen sheet "Aug" shows the
  -- g and Jan/Mar/Apr/May/Aug show the a.
  --   ss04 = single-storey g on its own (cv03 is the same substitution)
  --   salt = single-storey g (g.a), plus a -> a.b (still double-storey, but
  --          with the tail clipped) and cap-height figures (.c), same as case
  --   ss02, ss03 = single-storey g AND single-storey a (a.a)
  -- Numbers=Tabular (from heading_features) is a no-op for Source Sans 3: it
  -- has no tnum, and its figures are already uniform-width, proportional
  -- being opt-in via pnum. sourcesanssampler.tex renders all 54 features.
  -- The mb (Medium, 500) and sb (Semibold, 600) faces sit between Regular
  -- and Bold: select one with \datefont\fontseries{sb}\selectfont.
  {name = "Source Sans 3 (ss04)", file = "SourceSans3-Regular.otf",
   options = "BoldFont=SourceSans3-Bold.otf,RawFeature={+ss04},"
     .. "FontFace={mb}{n}{SourceSans3-Medium.otf},"
     .. "FontFace={sb}{n}{SourceSans3-Semibold.otf}"},
  -- {name = "Source Sans 3 (salt)", file = "SourceSans3-Regular.otf",
  --  options = "BoldFont=SourceSans3-Bold.otf,RawFeature={+salt}"}, takes the
  -- a and the figures along with the g
  -- {name = "Source Sans 3 (ss02)", file = "SourceSans3-Regular.otf",
  --  options = "BoldFont=SourceSans3-Bold.otf,RawFeature={+ss02}"}, single-story a is too close to "o"
  -- {name = "Source Sans 3 (ss03)", file = "SourceSans3-Regular.otf",
  --  options = "BoldFont=SourceSans3-Bold.otf,RawFeature={+ss03}"}, no fancy g
  -- Spinnaker ships only a Regular, so bold headings fall back to the same weight.
  -- {name = "Spinnaker", path = "Spinnaker", bold = "Regular"},
  -- MLModern: Latin Modern (Computer Modern) with heavier strokes, so the
  -- hairlines hold up in print. TeX Live has it only as Type 1 fonts, with
  -- optical sizes from 5 to 17pt that the family picks by itself. Its figures
  -- are lining and tabular. The series are mapped to match the calendars'
  -- font settings: mb (used for the dates) is the regular weight, since there
  -- is no medium; sb is the non-extended demi; and b is bold extended, the
  -- same bold that mlmodern.sty uses. For the sans, use family mlmss.
  {name = "MLModern", nfss = "mlmr", shapes = {
     mb = "<->ssub*mlmr/m/n",
     sb = "<->ec-mlmb10",
     b  = "<->ssub*mlmr/bx/n",
  }},
  -- {name = "Ubuntu Sans Mono", path = "Ubuntu_Sans_Mono/static", stem = "UbuntuSansMono"}, -- just slightly playful, though has a good 2, 6, 7
}

-- Features required of every heading font. The grid labels are digits --
-- years down the left, week numbers across the top -- so the figures must be
-- tabular or the columns will not line up. Several candidates (Overpass,
-- Public Sans, Figtree, Libre Franklin, Quattrocento Sans) ship proportional
-- figures by default, so this is requested for the role rather than left to
-- each font. Fonts that are already tabular are unaffected.
fontcandidates.heading_features = "Numbers=Tabular"

-- === Date fonts for the numerals in each cell ===
-- Picked for small-size legibility; see the measurements above.
fontcandidates.date = {
  -- Tried before the measurements were taken.
  -- {name = "XCharter", file = "XCharter-Roman.otf", options = "BoldFont=XCharter-Bold.otf"},
  -- Inter has a closed 6 that reads as an 8 at small sizes.
  -- {name = "Inter", file = "Inter-Regular.otf", options = "BoldFont=Inter-Bold.otf"},

  {name = "Avenir Next", file = "Avenir Next",
   options = "BoldFont={Avenir Next Demi Bold}"},

  -- Optical-size cuts drawn for small text; the strongest options.
  -- PT Sans Caption: bigger x-height, opened counters and looser spacing than
  -- PT Sans text. Free-licensed (ParaType), so no embedding question.
  -- flat top 3...
  {name = "PT Sans Caption", file = "PT Sans Caption",
   options = "BoldFont={PT Sans Caption Bold}"},

   -- DM Sans via its opsz axis. The 9pt end is a real optical cut: x/cap 0.751
  -- vs 0.709 at the display end, so pin opsz=9 rather than using the 36pt
  -- static file.
  -- {name = "DM Sans (opsz 9)", file = "DM Sans",
  --  options = "RawFeature={axis={opsz=9,wght=400}},BoldFont={DM Sans}," ..
  --            "BoldFeatures={RawFeature={axis={opsz=9,wght=700}}}"},
  -- -- {name = "DM Sans (opsz 40, for contrast)", file = "DM Sans",
  --  options = "RawFeature={axis={opsz=40,wght=400}},BoldFont={DM Sans}," ..
  --            "BoldFeatures={RawFeature={axis={opsz=40,wght=700}}}"},

  -- Bell Centennial: cut for phone-book listings, the canonical tiny-numeral
  -- face. All four cuts were drawn for different jobs in the phone book
  -- rather than as one weighted family, so they do NOT pair as regular/bold:
  -- Bold Listing is both much larger on the body (cap 0.847 vs Address's
  -- 0.653) and draws lowercase as small capitals, so using it as the bold of
  -- another cut makes bold text jump in size and lose lowercase. Each cut is
  -- therefore its own bold: no synthesized weight, so bold text simply
  -- renders at the same weight as regular.

  -- Address is the narrowest digit measured by a wide margin (0.444 em) while
  -- still ranking 7th on x/cap -- the standout if the grid is width-limited.
  -- {name = "Bell Centennial Address", file = "BellCentennialStd-Address.otf",
  --  options = "Path=./NewFonts/Bell/,BoldFont=BellCentennialStd-Address.otf"}, Too small

  -- {name = "Bell Centennial Sub-Caption", file = "BellCentennialStd-SubCapt.otf",
  --  options = "Path=./NewFonts/Bell/,BoldFont=BellCentennialStd-SubCapt.otf"}, too small
  {name = "Bell Centennial Name \\& Number", file = "BellCentennialStd-NameNum.otf",
   options = "Path=./NewFonts/Bell/,BoldFont=BellCentennialStd-NameNum.otf"},
  -- Bold Listing: highest x/cap of anything measured (0.799), but it is a
  -- bold face on a larger body and sets lowercase as small caps.
  -- {name = "Bell Centennial Bold Listing", file = "BellCentennialStd-BdListing.otf",
  --  options = "Path=./NewFonts/Bell/,BoldFont=BellCentennialStd-BdListing.otf"}, too big

  -- Legibility-first designs.
  {name = "Atkinson Hyperlegible Next", file = "AtkinsonHyperlegibleNext-Regular.otf",
   options = "BoldFont=AtkinsonHyperlegibleNext-Bold.otf"},

  -- TeX Live text sans. The condensed cut has the same x/cap as the regular
  -- (0.739) but a 0.540 em digit, second only to Bell Centennial Address
  -- among the narrow options.
  -- {name = "IBM Plex Sans", file = "IBMPlexSans-Regular.otf",
  --  options = "BoldFont=IBMPlexSans-Bold.otf"},
  -- {name = "IBM Plex Sans Condensed", file = "IBMPlexSansCondensed-Regular.otf",
  --  options = "BoldFont=IBMPlexSansCondensed-Bold.otf"}, too odd, stands out...

  -- macOS-bundled.
  -- Tahoma: Carter's small-size design with Verdana's openness minus its width.
  -- {name = "Tahoma", file = "Tahoma", options = "BoldFont={Tahoma Bold}"}, too big
  -- Lucida Grande: open apertures, hinted and spaced for small rendering;
  -- wider than Tahoma.
  -- {name = "Lucida Grande", file = "Lucida Grande", options = "BoldFont={Lucida Grande Bold}"}, too big
  -- Verdana: most legible per point size here, but the widest digits.
  -- {name = "Verdana", file = "Verdana", options = "BoldFont={Verdana Bold}"}, too wide
  -- Galvji tops the x/cap table, but its digits are not tabular; add
  -- Numbers=Tabular to its options if it comes back.
  -- {name = "Galvji", file = "Galvji", options = "BoldFont={Galvji Bold}"},
  -- Avenir Next Condensed keeps the Avenir voice but buys roughly 20% column width.
  {name = "Avenir Next Condensed", file = "Avenir Next Condensed",
   options = "BoldFont={Avenir Next Condensed Demi Bold}"},
  {name = "PT Sans", file = "PT Sans", options = "BoldFont={PT Sans Bold}"},
  -- {name = "Trebuchet MS", file = "Trebuchet MS",
  --  options = "BoldFont={Trebuchet MS Bold}"}, weird g, not a great 6
  -- {name = "Helvetica", file = "Helvetica", options = "BoldFont={Helvetica Bold}"}, 6 is not open enough
  -- Geneva ships Regular only, so bold dates either fall back to the same
  -- weight or have to be synthesized.
  -- {name = "Geneva", file = "Geneva", options = "BoldFont={Geneva}"},
  -- {name = "Geneva (fake bold)", file = "Geneva", options = "AutoFakeBold=1.5"}, not kerned very well, old font

  -- Measured but not recommended for the date cells.
  -- Museo Sans: only the 500 and 700 weights are installed, so "regular" is
  -- already a medium -- counters tend to clog at 5-6pt.
  {name = "Museo Sans 500", file = "Museo Sans 500",
   options = "BoldFont={Museo Sans 700}"},
  -- Optima is a flared humanist with real stroke modulation; the thin strokes
  -- are what break up first in small print.
  -- {name = "Optima", file = "Optima", options = "BoldFont={Optima Bold}"},
  -- Futura is last on x/cap (0.631): small x-height under tall caps, closed
  -- geometric apertures. macOS ships it only in Medium and Bold, so it always
  -- sets heavy. Handsome, but the wrong tool for 5-6pt numerals.
  -- {name = "Futura", file = "Futura",
  --  options = "UprightFont={Futura Medium},BoldFont={Futura Bold}"},
  -- SF Pro Text is the small-size cut of SF Pro (x/cap 0.747 vs 0.721 for
  -- Display), installed from Apple's developer download. Its license covers
  -- mock-ups of UI for Apple platforms, which a printed calendar is not --
  -- included for comparison, not as a recommendation.
  -- {name = "SF Pro Text", file = "SF-Pro-Text-Regular.otf",
  --  options = "Path=/Library/Fonts/,BoldFont=SF-Pro-Text-Bold.otf"},
}

-- Every OpenType feature Source Sans 3 exposes, one per row, for the
-- sourcesanssampler.tex specimen sheet. The `note` records what each tag
-- actually substitutes in that sheet's sample string, which is the only way
-- to tell cv07..cv16 apart -- those tags carry no names in the font, and
-- several turn out to do nothing to digits or month abbreviations.
--
-- Regenerate (Regular and Bold expose identical feature sets):
--   otfinfo -f "$(kpsewhich SourceSans3-Bold.otf)"          # the tag list
--   hb-shape --features=+TAG "$(kpsewhich SourceSans3-Bold.otf)" "Aug 16"
-- Glyph-name suffixes: .a/.b are letterform alternates, .c cap-height
-- figures, .0 slashed zero, .s small caps, .t oldstyle, .p proportional.
local sourcesans_tags = {
  {tag = "aalt", note = "figures .c, space>space.frac, J>J.s, u>U.s, etc"},
  {tag = "c2sc", note = "figures .s, J>J.s, endash>endash.s, A>A.s, etc"},
  {tag = "case", note = "figures .c"},
  {tag = "ccmp", note = "no effect on this sample"},
  {tag = "cv01", note = "no effect on this sample"},
  {tag = "cv02", note = "a>a.a"},
  {tag = "cv03", note = "g>g.a"},
  {tag = "cv04", note = "l>l.a"},
  {tag = "cv05", note = "a>a.b"},
  {tag = "cv06", note = "no effect on this sample"},
  {tag = "cv07", note = "no effect on this sample"},
  {tag = "cv08", note = "no effect on this sample"},
  {tag = "cv09", note = "no effect on this sample"},
  {tag = "cv10", note = "no effect on this sample"},
  {tag = "cv11", note = "no effect on this sample"},
  {tag = "cv12", note = "no effect on this sample"},
  {tag = "cv13", note = "no effect on this sample"},
  {tag = "cv14", note = "no effect on this sample"},
  {tag = "cv15", note = "no effect on this sample"},
  {tag = "cv16", note = "no effect on this sample"},
  {tag = "cv17", note = "figures .c"},
  {tag = "cv18", note = "figures .0"},
  {tag = "cv19", note = "figures .0s"},
  {tag = "dlig", note = "no effect on this sample"},
  {tag = "dnom", note = "figures .d"},
  {tag = "frac", note = "figures .n, space>space.frac"},
  {tag = "hlig", note = "no effect on this sample"},
  {tag = "kern", note = "no effect on this sample"},
  {tag = "liga", note = "no effect on this sample"},
  {tag = "locl", note = "no effect on this sample"},
  {tag = "mark", note = "no effect on this sample"},
  {tag = "mkmk", note = "no effect on this sample"},
  {tag = "numr", note = "figures .n"},
  {tag = "onum", note = "figures .t/.tm"},
  {tag = "ordn", note = "u>u.u, l>l.u, g>g.u, etc"},
  {tag = "pnum", note = "figures .p"},
  {tag = "salt", note = "figures .c, l>l.a, g>g.a, a>a.b"},
  {tag = "sinf", note = "figures .b"},
  {tag = "size", note = "no effect on this sample"},
  {tag = "smcp", note = "figures .s, u>U.s, l>L.s, g>G.s, etc"},
  {tag = "ss01", note = "no effect on this sample"},
  {tag = "ss02", note = "l>l.a, g>g.a, a>a.a"},
  {tag = "ss03", note = "a>a.a"},
  {tag = "ss04", note = "g>g.a"},
  {tag = "ss05", note = "l>l.a"},
  {tag = "ss06", note = "a>a.b"},
  {tag = "ss07", note = "no effect on this sample"},
  {tag = "ss08", note = "no effect on this sample"},
  {tag = "ss09", note = "figures .c"},
  {tag = "ss10", note = "figures .0"},
  {tag = "subs", note = "figures .b"},
  {tag = "sups", note = "figures .u, J>J.u, u>u.u, l>l.u, etc"},
  {tag = "titl", note = "figures .c"},
  {tag = "zero", note = "figures .0s"},
}

-- Built into candidate entries so fontcandidates.resolve handles them like
-- any other font. The TeX Live OTF is used rather than the NewFonts static,
-- since the feature strings only apply to the OpenType build.
fontcandidates.sourcesans_variants = {}
for _, v in ipairs(sourcesans_tags) do
  table.insert(fontcandidates.sourcesans_variants, {
    name    = string.format([[\texttt{%s} %s]], v.tag, v.note),
    file    = "SourceSans3-Regular.otf",
    options = "BoldFont=SourceSans3-Bold.otf,RawFeature={+" .. v.tag .. "}",
  })
end

-- Feature combinations. Features stack when they target different glyphs;
-- when two target the same glyph the font's internal lookup order decides
-- and the order you write them in has no effect (see the cv02/cv05 pair).
fontcandidates.sourcesans_combos = {
  {name = "(none) -- baseline",              feature = ""},
  {name = "+ss04 -- single-storey g",        feature = "+ss04"},
  {name = "+zero -- slashed zero",           feature = "+zero"},
  {name = "+ss04,+zero -- both apply",       feature = "+ss04,+zero"},
  {name = "+ss03,+ss04,+ss05 -- a, g and l", feature = "+ss03,+ss04,+ss05"},
  {name = "+cv02 -- a.a",                    feature = "+cv02"},
  {name = "+cv05 -- a.b",                    feature = "+cv05"},
  {name = "+cv02,+cv05 -- clash, a.b wins",  feature = "+cv02,+cv05"},
  {name = "+cv05,+cv02 -- same, order n/a",  feature = "+cv05,+cv02"},
  {name = "+salt,+ss03 -- salt wins on a",   feature = "+salt,+ss03"},
  {name = "+ss04 with Numbers=Tabular",      feature = "+ss04", extra = "Numbers=Tabular"},
}

for _, c in ipairs(fontcandidates.sourcesans_combos) do
  c.file = "SourceSans3-Regular.otf"
  c.options = "BoldFont=SourceSans3-Bold.otf"
  if c.feature ~= "" then
    c.options = c.options .. ",RawFeature={" .. c.feature .. "}"
  end
  if c.extra then c.options = c.options .. "," .. c.extra end
end

-- Turn a candidate into the (file, options) pair that \setfontfamily wants.
-- Entries with an explicit `file` pass through; entries with a `path` get
-- the NewFonts naming convention filled in. `extra`, if given, is appended
-- to the options (used for heading_features above).
function fontcandidates.resolve(f, extra)
  local file, options
  if f.path then
    local stem = f.stem or f.name:gsub(" ", "")
    file = stem .. "-Regular.ttf"
    options = string.format("Path=./NewFonts/%s/,BoldFont=%s-%s.ttf",
      f.path, stem, f.bold or "Bold")
  else
    file, options = f.file, f.options
  end
  if extra and extra ~= "" then
    options = (options and options ~= "") and (options .. "," .. extra) or extra
  end
  return file, options
end

-- TeX code that (re)defines the font command \<macro> to select candidate f,
-- with `extra` fontspec options as in resolve (Type 1 fonts have none).
--
-- For an `nfss` entry, selecting the font once in a group loads its .fd file,
-- which has to happen before more shapes can be declared. The T1 encoding has
-- no character at U+2013, so the en dash in the date ranges is also made an
-- active character for \textendash, which works in every encoding.
function fontcandidates.define(macro, f, extra)
  if not f.nfss then
    local file, options = fontcandidates.resolve(f, extra)
    return string.format([=[\setfontfamily\%s{%s}[%s]]=], macro, file, options or "")
  end
  local switch = string.format([[\fontencoding{T1}\fontfamily{%s}\selectfont]], f.nfss)
  local code = {string.format([[{\fontseries{m}%s}]], switch)}
  local series = {}
  for s in pairs(f.shapes or {}) do series[#series + 1] = s end
  table.sort(series)
  for _, s in ipairs(series) do
    code[#code + 1] = string.format([[\DeclareFontShape{T1}{%s}{%s}{n}{%s}{}]],
      f.nfss, s, f.shapes[s])
  end
  code[#code + 1] = [[\catcode"2013=13 \protected\def–{\textendash}]]
  code[#code + 1] = string.format([[\protected\def\%s{%s}]], macro, switch)
  return table.concat(code)
end

local ROLES = {"heading", "date"}

-- Which lists each role may pick from, in search order. Any heading font
-- can set the dates too; a date font cannot set the headings.
local SEARCH = {
  heading = {"heading"},
  date    = {"date", "heading"},
}

-- The uncommented candidate called `name` that `role` may use. Selection is
-- by exact name, so an unknown one is an error that lists the valid choices.
function fontcandidates.find(role, name)
  local lists = SEARCH[role]
  if not lists then
    error(string.format('unknown font role "%s" (expected heading or date)', tostring(role)), 2)
  end
  local names = {}
  for _, list in ipairs(lists) do
    for _, f in ipairs(fontcandidates[list]) do
      if f.name == name then return f end
      names[#names + 1] = f.name
    end
  end
  error(string.format('no %s font named "%s"; the valid %s fonts are: %s',
    role, tostring(name), role, table.concat(names, "; ")), 2)
end

-- TeX code that (re)defines \<role>font and \<role>fontname from candidate f.
-- The heading role gets heading_features. `label` sets \<role>fontname,
-- defaulting to the candidate's name.
function fontcandidates.declare(role, f, label)
  return fontcandidates.define(role .. "font", f,
      role == "heading" and fontcandidates.heading_features or nil)
    .. string.format([[\def\%sfontname{%s}]], role, label or f.name)
end

-- TeX code defining both calendar fonts: the `selected` pairing, with any
-- role named in `overrides` (a document's cfg.fonts) taking precedence.
function fontcandidates.select(overrides)
  overrides = overrides or {}
  for key in pairs(overrides) do
    if key ~= "heading" and key ~= "date" then
      error(string.format('cfg.fonts has unknown key "%s" (expected heading or date)', tostring(key)), 2)
    end
  end
  local code = {}
  for _, role in ipairs(ROLES) do
    local name = overrides[role] or fontcandidates.selected[role]
    code[#code + 1] = fontcandidates.declare(role, fontcandidates.find(role, name))
  end
  return table.concat(code)
end

-- A candidate's name for the samplers, marked when it is the selected font
-- for that role, so the "current" label can never go stale.
function fontcandidates.label(role, f)
  if f.name == fontcandidates.selected[role] then
    return f.name .. " (current)"
  end
  return f.name
end

return fontcandidates
