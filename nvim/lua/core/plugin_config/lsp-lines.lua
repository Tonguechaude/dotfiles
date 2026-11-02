-- Diagnostics sur plusieurs lignes, nativement depuis nvim 0.11
-- ('virtual_lines'). lsp_lines.nvim écrasait vim.diagnostic.handlers.virtual_lines
-- avec une implémentation qui ne rend plus rien sur cette version de nvim :
-- le plugin a été retiré de plugins.lua.
--
-- Désactivé par défaut, activer avec <leader>ll

vim.diagnostic.config({ virtual_lines = false })

vim.keymap.set("n", "<leader>ll", function()
  -- virtual_lines peut valoir false ou une table d'options : on bascule sur
  -- "est-ce que c'est actif", pas sur la valeur brute
  local active = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = not active and { current_line = false } or false })
  vim.notify("lsp-lines : " .. (not active and "on" or "off"), vim.log.levels.INFO)
end, { desc = "Toggle lsp-lines" })
