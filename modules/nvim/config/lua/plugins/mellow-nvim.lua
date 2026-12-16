return {
    {
        'mellow-theme/mellow.nvim',
        priority = 1000,
        config = function()
            vim.g.mellow_highlight_overrides = {
                ['IblIndent'] = { fg = '#1f1f1f' },
                ['IblScope'] = { fg = '#57575f' },
                ['LineNr'] = { fg = '#57575f', bg = '#181818' },
                ['CursorLineNr'] = { fg = '#9998a8', bg = '#181818', bold = true },
                ['SignColumn'] = { fg = '#9998a8', bg = '#181818' },
                ['Comment'] = { fg = '#2a2a2d', italic = true },
                ['LspInlayHint'] = { fg = '#57575f' },
                ['DiffAdd'] = { bg = '#1f2a23' },
                ['DiffDelete'] = { bg = '#2d1f1d', fg = '#57575f' },
                ['DiffChange'] = { bg = '#262320' },
                ['DiffText'] = { bg = '#3d3229' },
                ['CommentHeading1'] = { fg = '#a3b06a', bold = true },
                ['CommentHeading1Number'] = { fg = '#181818', bg = '#a3b06a', bold = true },
                ['CommentHeading2'] = { fg = '#77814e', bold = true },
                ['CommentHeading2Number'] = { fg = '#181818', bg = '#77814e', bold = true },
            }
            -- vim.cmd.colorscheme 'mellow'
        end,
    },
}
