return {
	"m00qek/baleia.nvim",
	lazy = false,
	config = function()
		local baleia
		local function colorize()
			-- setup reads terminal_color_*, which the colorscheme sets after plugins load
			baleia = baleia or require("baleia").setup({})
			baleia.once(vim.api.nvim_get_current_buf())
		end
		vim.api.nvim_create_user_command("BaleiaColorize", colorize, {})
		vim.api.nvim_create_autocmd("BufReadPost", { pattern = "*.dump", callback = colorize })
	end,
}
