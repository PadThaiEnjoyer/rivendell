require "config.lazy"

-- Use system clipboard
vim.opt.clipboard = "unnamedplus"

-- Aesthetic
vim.cmd [[colorscheme parchment]]
vim.opt.guicursor = ""
vim.opt.termguicolors = true
vim.o.winborder = "rounded"

-- Indent
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false
vim.opt.smartindent = true

-- Line info
vim.opt.cursorline = true
vim.opt.number = true
vim.opt.relativenumber = true

vim.api.nvim_create_autocmd("FileType", {
	callback = function()
		-- disable comment on new line
		vim.opt.formatoptions:remove { "c", "r", "o" }
	end,
})

-- Ignore case in search
vim.opt.ignorecase = true

-- Retain undo history
vim.opt.undofile = true

-- Keybinds
vim.g.mapleader = " "

