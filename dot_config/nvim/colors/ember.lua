vim.cmd.highlight("clear")
vim.g.colors_name = "ember"
vim.o.background = "dark"

local bg, surface, sel, faint = "#1c1b19", "#242320", "#3a3833", "#56544e"
local dim, comment, fg, bright = "#908a7e", "#706c61", "#d8d0c0", "#ece4d4"
local ember, green, yellow, orange = "#e08060", "#8a9868", "#c8b468", "#c09058"
local blue, red, cyan, mauve = "#7890a0", "#b07878", "#80a090", "#988090"

local groups = {
  Normal = { fg = fg, bg = bg },
  NormalFloat = { fg = fg, bg = surface },
  FloatBorder = { fg = faint, bg = surface },
  FloatTitle = { fg = ember, bg = surface },
  Cursor = { fg = bg, bg = ember },
  CursorLine = { bg = surface },
  CursorLineNr = { fg = fg },
  LineNr = { fg = faint },
  SignColumn = { bg = bg },
  Visual = { bg = sel },
  Search = { fg = bright, bg = faint },
  CurSearch = { fg = bg, bg = ember },
  IncSearch = { fg = bg, bg = ember },
  MatchParen = { fg = bright, bg = faint },
  StatusLine = { fg = fg, bg = surface },
  StatusLineNC = { fg = faint, bg = bg },
  WinBar = { bg = bg },
  WinBarNC = { bg = bg },
  TabLine = { fg = dim, bg = bg },
  TabLineSel = { fg = bright, bg = sel },
  TabLineFill = { bg = bg },
  WinSeparator = { fg = sel },
  EndOfBuffer = { fg = bg },
  NonText = { fg = faint },
  Directory = { fg = fg },
  Title = { fg = ember, bold = true },
  Question = { fg = ember },
  MoreMsg = { fg = ember },
  ErrorMsg = { fg = red },
  WarningMsg = { fg = orange },
  Pmenu = { fg = fg, bg = surface },
  PmenuSel = { fg = bright, bg = sel },
  PmenuThumb = { bg = faint },
  Added = { fg = green },
  Changed = { fg = yellow },
  Removed = { fg = red },
  DiffAdd = { bg = "#2a2e22" },
  DiffChange = { bg = "#2f2b20" },
  DiffDelete = { fg = red, bg = "#2f2322" },
  DiffText = { bg = sel },

  Comment = { fg = comment },
  Keyword = { fg = ember },
  Statement = { fg = ember },
  String = { fg = green },
  Constant = { fg = orange },
  Number = { fg = orange },
  Type = { fg = yellow },
  Function = { fg = yellow },
  Identifier = { fg = fg },
  PreProc = { fg = mauve },
  Operator = { fg = dim },
  Delimiter = { fg = dim },
  Special = { fg = cyan },
  Underlined = { fg = blue, underline = true },
  Error = { fg = red },
  Todo = { fg = orange, bold = true },
  ["@variable"] = { fg = fg },
  ["@property"] = { fg = orange },
  ["@variable.member"] = { fg = orange },
  ["@constructor"] = { fg = yellow },

  DiagnosticError = { fg = ember },
  DiagnosticWarn = { fg = yellow },
  DiagnosticInfo = { fg = blue },
  DiagnosticHint = { fg = blue },
  DiagnosticUnderlineError = { undercurl = true, sp = ember },
  DiagnosticUnderlineWarn = { undercurl = true, sp = yellow },
  DiagnosticUnderlineInfo = { undercurl = true, sp = blue },
  DiagnosticUnderlineHint = { undercurl = true, sp = blue },
  LspReferenceText = { bg = sel },
  LspReferenceRead = { bg = sel },
  LspReferenceWrite = { bg = sel },

  ["@markup.raw"] = { fg = orange },
  ["@markup.raw.block"] = { fg = fg },
  ["@markup.link"] = { fg = blue },
  ["@markup.link.url"] = { fg = blue, underline = true },
  ["@markup.list"] = { fg = ember },
  ["@markup.quote"] = { fg = dim, italic = true },
  RenderMarkdownCode = { bg = surface },
  RenderMarkdownCodeInline = { fg = orange, bg = surface },
  RenderMarkdownBullet = { fg = ember },
  RenderMarkdownQuote = { fg = dim },
  RenderMarkdownTableHead = { fg = faint },
  RenderMarkdownTableRow = { fg = faint },

  Spelling = { bg = "#47282a", sp = "#e05561", underline = true },
  Quote = { fg = "#ff8629" },
  CardHeading = { fg = mauve, bold = true },
  CardKey = { fg = red },
  CardBullet = { fg = cyan },
  CardColon = { fg = dim },
  CardMacro = { fg = mauve },
  CardTag = { fg = red },
  CardBold = { fg = orange, bold = true },
  CardItalic = { fg = yellow, italic = true },
  CardQuote = { fg = yellow },

  BufferLineFill = { bg = bg },
  BufferLineBackground = { fg = dim, bg = bg },
  BufferLineBufferVisible = { fg = fg, bg = sel },
  BufferLineBufferSelected = { fg = bright, bg = sel },
  BufferLineCloseButton = { fg = dim, bg = bg },
  BufferLineCloseButtonVisible = { fg = dim, bg = sel },
  BufferLineCloseButtonSelected = { fg = ember, bg = sel },
  BufferLineModified = { fg = dim, bg = bg },
  BufferLineModifiedVisible = { fg = dim, bg = sel },
  BufferLineModifiedSelected = { fg = fg, bg = sel },
  BufferLineSeparator = { fg = bg, bg = bg },
  BufferLineSeparatorVisible = { fg = bg, bg = bg },
  BufferLineIndicatorSelected = { fg = sel, bg = sel },
  BufferLineIndicatorVisible = { fg = sel, bg = sel },
  BufferLineDuplicate = { fg = faint, bg = bg },
  BufferLineDuplicateVisible = { fg = faint, bg = bg },
  BufferLineDuplicateSelected = { fg = dim, bg = sel },

  BlinkCmpMenuBorder = { fg = faint, bg = surface },
  BlinkCmpDocBorder = { fg = faint, bg = surface },

  WhichKey = { fg = ember },
  WhichKeySeparator = { fg = faint },
  WhichKeyDesc = { fg = fg },
  MiniFilesCursorLine = { bg = sel },
  SnacksPickerMatch = { fg = ember, bold = true },
  SnacksPickerDir = { fg = dim },
  SnacksPickerTree = { fg = sel },
  SnacksPickerGitStatusUntracked = { fg = green },
  SnacksPickerGitStatusModified = { fg = yellow },
  SnacksDashboardHeader = { fg = ember },
  SnacksDashboardKey = { fg = ember },
  SnacksDashboardDesc = { fg = fg },
  SnacksDashboardIcon = { fg = dim },
  SnacksDashboardFile = { fg = fg },
  SnacksDashboardDir = { fg = dim },
  SnacksDashboardFooter = { fg = faint },
}

for i, color in ipairs({ ember, yellow, green, blue, mauve, dim }) do
  groups["@markup.heading." .. i .. ".markdown"] = { fg = color, bold = true }
  groups["RenderMarkdownH" .. i] = { fg = color, bold = true }
  groups["RenderMarkdownH" .. i .. "Bg"] = {}
end

for name, style in pairs(groups) do
  vim.api.nvim_set_hl(0, name, style)
end

for i, color in ipairs({
  "#1c1b19", "#e08060", "#8a9868", "#c8b468", "#7890a0", "#b07878", "#80a090", "#d8d0c0",
  "#56544e", "#e8957a", "#9dab7b", "#d4c280", "#8ea4b3", "#bf8c8c", "#95b3a4", "#ece4d4",
}) do
  vim.g["terminal_color_" .. i - 1] = color
end
