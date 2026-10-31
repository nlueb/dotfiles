vim.cmd.highlight 'clear'
vim.o.background = 'dark'
vim.g.colors_name = 'dobri-next'

local c = {
    bg = '#000000',
    g1 = '#08090b',
    g2 = '#0e1014',
    g3 = '#161a20',
    g4 = '#22272f',
    g5 = '#3a404b',
    g6 = '#5c6370',
    g7 = '#8a92a3',
    g8 = '#9aa2b2',
    fg = '#B4BCCB',

    purple = '#B267E6',
    yellow = '#FFCC00',
    blue = '#61AFEF',
    light_blue = '#97A7C8',
    green = '#C3E88D',
    bright_green = '#A6E22E',
    orange = '#F78C6C',
    light_orange = '#FFCB6B',
    magenta = '#FB467B',
    cyan = '#56D6D6',
    red = '#F78787',
    bright_red = '#F44747',

    dark_blue = '#14344B',
    brown = '#523D14',
    light_brown = '#E0C285',
}

local gutter = c.bg

local hl = {
    -- Editor
    Normal = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.g2 },
    FloatBorder = { fg = c.g4, bg = c.g2 },
    FloatTitle = { fg = c.g8, bg = c.g2, bold = true },
    Pmenu = { fg = c.g8, bg = c.g2 },
    PmenuSel = { fg = c.yellow, bg = c.g3 },
    PmenuSbar = { bg = c.g2 },
    PmenuThumb = { bg = c.g4 },
    PmenuExtra = { fg = c.g6, bg = c.g2 },
    Cursor = { fg = c.bg, bg = c.yellow },
    lCursor = { link = 'Cursor' },
    CursorIM = { link = 'Cursor' },
    TermCursor = { link = 'Cursor' },
    CursorLine = { bg = c.g1 },
    CursorColumn = { bg = c.g1 },
    ColorColumn = { bg = c.g1 },
    LineNr = { fg = c.g5, bg = gutter },
    CursorLineNr = { fg = c.g7, bg = gutter, bold = true },
    SignColumn = { fg = c.g7, bg = gutter },
    FoldColumn = { fg = c.g6, bg = gutter },
    Folded = { fg = c.g6 },
    WinSeparator = { fg = c.g4 },
    StatusLine = { fg = c.fg, bg = c.g3 },
    StatusLineNC = { fg = c.g6, bg = c.g2 },
    TabLine = { fg = c.g6, bg = c.g2 },
    TabLineFill = { bg = c.g1 },
    TabLineSel = { fg = c.fg, bg = c.bg, bold = true },
    WinBar = { fg = c.g8, bold = true },
    WinBarNC = { fg = c.g6 },
    Visual = { bg = c.dark_blue },
    Search = { bg = c.brown },
    CurSearch = { fg = c.bg, bg = c.light_brown },
    IncSearch = { link = 'CurSearch' },
    Substitute = { bg = c.brown },
    MatchParen = { fg = c.bright_red, bold = true },
    NonText = { fg = c.g5 },
    EndOfBuffer = { fg = c.g3 },
    Whitespace = { fg = c.g5 },
    SpecialKey = { fg = c.g5 },
    Conceal = { fg = c.g6 },
    Directory = { fg = c.blue },
    Title = { fg = c.light_orange, bold = true },
    ErrorMsg = { fg = c.red },
    WarningMsg = { fg = c.light_orange },
    MoreMsg = { fg = c.green },
    ModeMsg = { fg = c.g7, bold = true },
    Question = { fg = c.blue },
    QuickFixLine = { bg = c.g3, bold = true },
    SpellBad = { undercurl = true, sp = c.red },
    SpellCap = { undercurl = true, sp = c.light_orange },
    SpellLocal = { undercurl = true, sp = c.light_blue },
    SpellRare = { undercurl = true, sp = c.purple },

    -- Diff
    DiffAdd = { bg = '#1f2a23' },
    DiffDelete = { bg = '#2d1f1d', fg = '#57575f' },
    DiffChange = { bg = '#262320' },
    DiffText = { bg = '#3d3229' },
    Added = { fg = c.bright_green },
    Changed = { fg = c.yellow },
    Removed = { fg = c.magenta },

    -- Syntax
    Comment = { fg = c.g4, italic = true },
    Constant = { fg = c.cyan },
    String = { fg = c.green },
    Character = { fg = c.green },
    Number = { fg = c.orange },
    Float = { fg = c.orange },
    Boolean = { fg = c.magenta, italic = true },
    Identifier = { fg = c.fg },
    Function = { fg = c.yellow },
    Statement = { fg = c.purple },
    Conditional = { fg = c.purple },
    Repeat = { fg = c.purple },
    Label = { fg = c.purple },
    Keyword = { fg = c.purple },
    Exception = { fg = c.purple },
    Operator = { fg = c.g7 },
    PreProc = { fg = c.cyan },
    Include = { fg = c.purple },
    Define = { fg = c.cyan },
    Macro = { fg = c.cyan },
    PreCondit = { fg = c.cyan },
    Type = { fg = c.blue },
    StorageClass = { fg = c.purple },
    Structure = { fg = c.purple },
    Typedef = { fg = c.blue },
    Special = { fg = c.blue },
    SpecialChar = { fg = c.cyan },
    Tag = { fg = c.purple },
    Delimiter = { fg = c.g7 },
    SpecialComment = { fg = c.g6 },
    Debug = { fg = c.orange },
    Underlined = { underline = true },
    Error = { fg = c.red },
    Todo = { fg = c.yellow, bold = true },

    -- Treesitter
    ['@variable'] = { fg = c.fg },
    ['@variable.builtin'] = { fg = c.purple, italic = true },
    ['@variable.parameter'] = { fg = c.light_orange },
    ['@variable.member'] = { fg = c.g8 },
    ['@property'] = { fg = c.g8 },
    ['@module'] = { fg = c.g8, italic = true },
    ['@type.builtin'] = { fg = c.blue },
    ['@function.builtin'] = { fg = c.cyan },
    ['@constant.builtin'] = { fg = c.magenta },

    ['@markup.heading'] = { fg = c.light_orange, bold = true },
    ['@markup.strong'] = { fg = c.green, bold = true },
    ['@markup.italic'] = { fg = c.green, italic = true },
    ['@markup.strikethrough'] = { fg = c.g6, strikethrough = true },
    ['@markup.underline'] = { underline = true },
    ['@markup.quote'] = { fg = c.g7, italic = true },
    ['@markup.list'] = { fg = c.g7 },
    ['@markup.raw'] = { fg = c.cyan },
    ['@markup.link.label'] = { fg = c.blue },
    ['@markup.link.url'] = { fg = c.cyan, underline = true },
    ['@punctuation.special.markdown'] = { fg = c.light_brown },

    -- LSP
    ['@lsp.type.variable'] = {},
    ['@lsp.type.unresolvedReference'] = { undercurl = true, sp = c.red },
    ['@lsp.typemod.function.defaultLibrary'] = { link = '@function.builtin' },
    LspInlayHint = { fg = c.g5 },
    LspReferenceText = { bg = c.g3 },
    LspReferenceRead = { bg = c.g3 },
    LspReferenceWrite = { bg = c.g3 },
    LspSignatureActiveParameter = { fg = c.light_orange, bold = true, underline = true },

    DiagnosticError = { fg = c.red },
    DiagnosticWarn = { fg = c.light_orange },
    DiagnosticInfo = { fg = c.green },
    DiagnosticHint = { fg = c.light_blue },
    DiagnosticOk = { fg = c.bright_green },
    DiagnosticUnderlineError = { undercurl = true, sp = c.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.light_orange },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.green },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.light_blue },

    -- Plugins
    GitSignsAdd = { link = 'Added' },
    GitSignsChange = { link = 'Changed' },
    GitSignsDelete = { link = 'Removed' },
    IblIndent = { fg = c.g2 },
    IblScope = { fg = c.g5 },
    BlinkCmpLabelMatch = { fg = c.cyan, bold = true },

    -- Used by lua/setup/autocmds.lua
    CommentHeading1 = { fg = '#a3b06a', bold = true },
    CommentHeading1Number = { fg = '#181818', bg = '#a3b06a', bold = true },
    CommentHeading2 = { fg = '#77814e', bold = true },
    CommentHeading2Number = { fg = '#181818', bg = '#77814e', bold = true },
}

for i = 1, 6 do
    hl['@markup.heading.' .. i .. '.marker'] = { fg = c.light_brown }
end

for name, def in pairs(hl) do
    vim.api.nvim_set_hl(0, name, def)
end

local terminal_colors = {
    c.g4, c.red, c.green, c.light_brown, '#6796E6', c.purple, c.cyan, c.g8,
    c.g5, c.bright_red, c.bright_green, c.yellow, c.blue, '#CB6CFE', '#97E6E6', c.fg,
}
for i, color in ipairs(terminal_colors) do
    vim.g['terminal_color_' .. (i - 1)] = color
end
