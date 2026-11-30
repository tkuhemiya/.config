-- Leaders
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.swapfile = false

-- Reload file when changed externally.
vim.o.autoread = true
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  callback = function()
    vim.notify("File changed on disk. Buffer reloaded.")
  end,
})

vim.opt.mouse = "a"
vim.opt.wrap = false          -- code stays one line; Markdown enables wrapping below
vim.opt.linebreak = true      -- wrap at word boundaries when wrapping is enabled
vim.opt.breakindent = true    -- preserve indent on wrapped lines
vim.opt.scrolloff = 10
vim.opt.undofile = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.clipboard = "unnamed,unnamedplus"

-- Indentation
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Appearance / UI
vim.opt.number = true
vim.opt.showmode = false     -- statusline does this
vim.opt.cursorcolumn = false -- fix jumps
vim.opt.signcolumn = "yes"   -- gutter never shifts
vim.opt.termguicolors = false -- use the terminal's 16-color palette so colors follow the Rex theme
vim.opt.showtabline = 0      -- lualine handles tabs in statusline
vim.opt.laststatus = 3       -- global statusline shared across splits
vim.opt.winborder = "rounded"

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Hide bottom cmdline area when idle
vim.opt.cmdheight = 0

-- Completion popup menu
vim.opt.pumheight = 10       -- max 10 items at a time
vim.opt.pummaxwidth = 80
vim.opt.pumborder = "rounded"
vim.opt.completeopt = { "menuone", "noinsert" }

-- Folding is configured after Treesitter starts in lua/plugins/treesitter.lua.
vim.opt.foldcolumn = "auto:1"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.foldmethod = "indent"

-- Wrap prose, but keep source code compact.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
  end,
})

-- LSP / syntax highlights
vim.cmd([[hi @lsp.type.number gui=bold]])
