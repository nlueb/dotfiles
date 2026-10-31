local vim = vim

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.have_nerd_font = true

function _G.IsWSL()
	local ok, version = pcall(vim.fn.readfile, "/proc/version", "", 1)
	if not ok then
		return false
	end
	if vim.tbl_isempty(version) then
		return false
	end
	return string.find(version[1], "microsoft")
end

-- require("vim._core.ui2").enable()

require("setup.lazy")
vim.cmd.colorscheme("dobri-next")

require("setup.settings")
if vim.env.NVIM_DIFFVIEW then
	vim.keymap.set("n", "q", "<cmd>qa<cr>")
	vim.keymap.set("n", "<Esc>", "<cmd>qa<cr>")
else
	require("setup.mappings")
end
require("setup.autocmds")

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")
