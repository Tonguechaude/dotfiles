require('nvim-treesitter').install({
  'bash', 'c', 'css', 'devicetree', 'html', 'java', 'javascript', 'json',
  'kconfig', 'lua', 'markdown', 'markdown_inline', 'nix', 'python', 'query',
  'regex', 'rust', 'toml', 'tsx', 'typescript', 'vim', 'vimdoc', 'yaml', 'zig', 'puppet', 'ruby',
})

-- Highlight + indent (remplace l'ancien highlight.enable/indent.enable)
local ts_indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    pcall(vim.treesitter.start)
    if not vim.b.disable_ts_indent then
      pcall(function() vim.bo.indentexpr = ts_indentexpr end)
    end
  end,
})

-- Toggle indentation treesitter <-> indentation normale de Vim (buffer courant)
vim.keymap.set("n", "<leader>ci", function()
  vim.b.disable_ts_indent = not vim.b.disable_ts_indent
  if vim.b.disable_ts_indent then
    vim.bo.indentexpr = ""
  else
    pcall(function() vim.bo.indentexpr = ts_indentexpr end)
  end
  vim.notify("Indent treesitter: " .. (vim.b.disable_ts_indent and "désactivé" or "activé"))
end, { silent = true, desc = "Toggle indent treesitter (buffer)" })

-- Extension de type de fichier
vim.filetype.add({
  extension = {
    overlay = "devicetree",
  },
})

-- ts-autotag
require("nvim-ts-autotag").setup()

-- ts-context-commentstring
require("ts_context_commentstring").setup({
  enable_autocmd = false,
})

-- Textobjects (nouvelle API : plus de configs.setup, requêtes + keymaps explicites)
require("nvim-treesitter-textobjects").setup({
  select = {
    lookahead = true,
    selection_modes = {
      ['@parameter.outer'] = 'v',
      ['@function.outer'] = 'V',
      ['@class.outer'] = 'V',
    },
  },
  move = { set_jumps = true },
})

local select_obj = require("nvim-treesitter-textobjects.select").select_textobject
local goto_next_start = require("nvim-treesitter-textobjects.move").goto_next_start
local goto_next_end = require("nvim-treesitter-textobjects.move").goto_next_end
local goto_prev_start = require("nvim-treesitter-textobjects.move").goto_previous_start
local goto_prev_end = require("nvim-treesitter-textobjects.move").goto_previous_end
local swap_next = require("nvim-treesitter-textobjects.swap").swap_next
local swap_previous = require("nvim-treesitter-textobjects.swap").swap_previous

local function map_select(key, capture)
  vim.keymap.set({ "x", "o" }, key, function() select_obj(capture, "textobjects") end)
end
map_select("aa", "@parameter.outer")
map_select("ia", "@parameter.inner")
map_select("af", "@function.outer")
map_select("if", "@function.inner")
map_select("ac", "@class.outer")
map_select("ic", "@class.inner")
map_select("ii", "@conditional.inner")
map_select("ai", "@conditional.outer")
map_select("il", "@loop.inner")
map_select("al", "@loop.outer")
map_select("at", "@comment.outer")

vim.keymap.set({ "n", "x", "o" }, "]m", function() goto_next_start("@function.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "]]", function() goto_next_start("@class.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "]M", function() goto_next_end("@function.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "][", function() goto_next_end("@class.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "[m", function() goto_prev_start("@function.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "[[", function() goto_prev_start("@class.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "[M", function() goto_prev_end("@function.outer", "textobjects") end)
vim.keymap.set({ "n", "x", "o" }, "[]", function() goto_prev_end("@class.outer", "textobjects") end)

vim.keymap.set("n", "<leader>a", function() swap_next("@parameter.inner") end)
vim.keymap.set("n", "<leader>A", function() swap_previous("@parameter.outer") end)
