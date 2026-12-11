vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- providers inutilisés (évite les warnings :checkhealth)
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.opt.backspace = '2'
vim.opt.showcmd = true
vim.opt.laststatus = 2
vim.opt.autowrite = true
vim.opt.cursorline = true
vim.opt.autoread = true

-- use spaces for tabs and whatnot
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.shiftround = true
vim.opt.expandtab = true

-- case insensitive search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- show line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- scroll before reaching edge of screen
vim.opt.scrolloff = 8

-- langue du correcteur (bascule fr/en : <leader>mf, cf. core/lang.lua)
vim.opt.spelllang = "en"

-- colonne de signes fixe (évite le "tremblement" horizontal quand
-- gitsigns/diagnostics apparaissent/disparaissent ligne par ligne)
vim.opt.signcolumn = "yes"

-- Color the colum to the right of the limit
vim.opt.colorcolumn = "+1"

-- Add borders to floats by default
vim.o.winborder = 'rounded'

vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
  pattern = {"*.md", "*.mdx", "*.rst", "*/COMMIT_EDITMSG"},
  callback = function()
    vim.opt.spell = true
  end
})

-- Folding (for nvim-ufo)
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.updatetime = 50

-- show trailing whitespace
vim.opt.list = true
vim.opt.listchars = { tab = '╞ ',
                      trail = '●',
                      extends = '…',
                      precedes = '…' }
