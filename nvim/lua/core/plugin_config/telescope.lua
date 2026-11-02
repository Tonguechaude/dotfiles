local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>fp', builtin.builtin, {})
vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
vim.keymap.set('n', '<leader>fs', builtin.lsp_document_symbols, {})
vim.keymap.set('n', '<leader>fw', builtin.grep_string, {})
vim.keymap.set('n', '<leader>fj', builtin.jumplist, {})
vim.keymap.set('n', '<leader>fS', builtin.spell_suggest, { desc = "Spell suggest" })
vim.keymap.set('n', '<leader>fr', builtin.oldfiles, { desc = "Recent files" })
vim.keymap.set('n', '<leader>gf', builtin.git_files, { desc = "Git files" })
vim.keymap.set('n', '<leader>fc', builtin.command_history, { desc = "Command history" })
vim.keymap.set('n', '<leader>fz', builtin.current_buffer_fuzzy_find, { desc = "Fuzzy find in current buffer" })
vim.keymap.set('n', '<leader>fC', builtin.commands, { desc = "Commands" })
vim.keymap.set('n', '<leader>fD', builtin.diagnostics, { desc = "Diagnostics" })
vim.keymap.set('n', '<leader>fH', builtin.highlights, { desc = "Highlights" })
vim.keymap.set('n', '<leader>fk', builtin.keymaps, { desc = "Keymaps" })
vim.keymap.set('n', '<leader>fM', builtin.man_pages, { desc = "Man pages" })
vim.keymap.set('n', '<leader>fm', builtin.marks, { desc = "Marks" })
vim.keymap.set('n', '<leader>fo', builtin.vim_options, { desc = "Vim options" })
vim.keymap.set('n', '<leader>fR', builtin.resume, { desc = "Resume last picker" })
vim.keymap.set('n', '<leader>fa', builtin.autocommands, { desc = "Autocommands" })
vim.keymap.set('n', '<leader>fP', function() require('telescope').extensions.projects.projects() end, { desc = "Projects" })

local actions = require "telescope.actions"
require("telescope").setup {
  pickers = {
    buffers = {
      mappings = {
        n = {
          ["<C-d>"] = actions.delete_buffer + actions.move_to_top,
        }
      }
    },
  },
  defaults = {
    initial_mode = "insert",
    layout_config = { prompt_position = "top" },
    sorting_strategy = "ascending"
  }
}
