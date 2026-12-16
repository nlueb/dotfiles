vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

vim.api.nvim_create_autocmd('FileType', {
    desc = 'Start treesitter highlighting where a parser exists',
    group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
    callback = function(args)
        pcall(vim.treesitter.start, args.buf)
    end,
})

local comment_heading_ns = vim.api.nvim_create_namespace('CommentHeadings')
local comment_heading_icon = '\u{e0b0}'
local comment_heading_rule = string.rep('\u{2500}', 512)

local function MarkCommentHeadings(buf)
    vim.api.nvim_buf_clear_namespace(buf, comment_heading_ns, 0, -1)
    for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        local indent, marker = line:match('^(%s*)//(>>?) ')
        if marker then
            local hl = 'CommentHeading' .. #marker
            vim.api.nvim_buf_set_extmark(buf, comment_heading_ns, row - 1, #indent, {
                end_col = #line,
                hl_group = hl,
                line_hl_group = hl,
                number_hl_group = hl .. 'Number',
                virt_text = { { comment_heading_rule, hl } },
                priority = 200,
            })
            vim.api.nvim_buf_set_extmark(buf, comment_heading_ns, row - 1, #indent, {
                end_col = #indent + 2 + #marker,
                conceal = comment_heading_icon,
                hl_group = hl,
                priority = 201,
            })
        end
    end
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'TextChanged', 'TextChangedI' }, {
    desc = 'Full-width highlight for //> section headings',
    group = vim.api.nvim_create_augroup('CommentHeadings', { clear = true }),
    pattern = { '*.c', '*.h', '*.cpp', '*.hpp' },
    callback = function(args)
        vim.wo.conceallevel = 2
        MarkCommentHeadings(args.buf)
    end,
})

local cFoldsInitialized = {}

vim.api.nvim_create_autocmd('BufWinEnter', {
    desc = 'C/C++ start with all folds closed, once per window and buffer',
    group = vim.api.nvim_create_augroup('CFolds', { clear = true }),
    pattern = { '*.c', '*.h', '*.cpp', '*.hpp' },
    callback = function(args)
        local key = vim.api.nvim_get_current_win() .. ':' .. args.buf
        if cFoldsInitialized[key] then return end
        cFoldsInitialized[key] = true
        vim.opt_local.foldlevel = 0
    end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
    desc = 'q quits zellij scrollback dumps',
    group = vim.api.nvim_create_augroup('ScrollbackQuit', { clear = true }),
    pattern = '*.dump',
    callback = function(args)
        vim.keymap.set('n', 'q', '<cmd>q!<cr>', { buffer = args.buf })
    end,
})
