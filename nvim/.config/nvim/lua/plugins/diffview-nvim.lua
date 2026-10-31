return {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewFileHistory', 'DiffMain' },
    keys = {
        { '<leader>gd', '<cmd>DiffviewOpen<cr>', desc = 'Diff working set' },
        { '<leader>gm', '<cmd>DiffMain<cr>', desc = 'Diff against main' },
        { '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', desc = 'File history' },
        { '<leader>gq', '<cmd>DiffviewClose<cr>', desc = 'Close diffview' },
    },
    opts = {},
    config = function(_, opts)
        require('diffview').setup(opts)
        vim.api.nvim_create_user_command('DiffMain', function(o)
            local target = o.args ~= '' and o.args or 'main'
            local merge_base = vim.fn.systemlist({ 'git', 'merge-base', target, 'HEAD' })[1]
            if vim.v.shell_error ~= 0 then
                vim.notify('No merge-base with ' .. target, vim.log.levels.ERROR)
                return
            end
            vim.cmd('DiffviewOpen ' .. merge_base)
        end, { nargs = '?' })
    end,
}
