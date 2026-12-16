vim.o.relativenumber = true
vim.o.number = true
vim.o.clipboard = "unnamedplus"
vim.o.wrap = false
vim.o.mouse = "a"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.showmode = false
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.smartindent = true
vim.o.showtabline = 2
vim.o.scrolloff = 8
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.hlsearch = false
vim.o.whichwrap = "bs<>[]hl"
vim.o.numberwidth = 4
vim.o.swapfile = false
vim.o.backspace = "indent,eol,start"
vim.o.pumheight = 10
vim.o.breakindent = true
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.backup = false
vim.o.writebackup = false
vim.o.undofile = true
vim.o.completeopt = "menuone,noselect"
vim.o.signcolumn = "yes"
vim.o.termguicolors = true
vim.o.winborder = "rounded" -- native float borders (0.11+)
vim.opt.shortmess:append("c")
vim.opt.iskeyword:append("-")
vim.opt.formatoptions:remove({ "c", "r", "o" })
