vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local opt = vim.opt

-- General
opt.undofile = true
opt.swapfile = false

-- UI
opt.relativenumber = true
opt.number = true
opt.showmode = false
opt.splitright = true
opt.splitbelow = true
opt.cursorline = true -- show line below cursor
opt.termguicolors = true
opt.background = "dark"
opt.signcolumn = "yes"
vim.o.winbar = " "
vim.o.winborder = "rounded"

-- Editing
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.formatoptions = "rqnl1j"
opt.spelloptions = "camel"

-- Search
opt.ignorecase = true
opt.smartcase = true

opt.backspace = "indent,eol,start"

opt.clipboard:append("unnamedplus") -- use system clipboard as default register

if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
	local osc52 = require("vim.ui.clipboard.osc52")
	local paste = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end
	vim.g.clipboard = {
		name = "OSC 52",
		copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
		paste = { ["+"] = paste, ["*"] = paste },
	}
end

require("vim._core.ui2").enable({})
