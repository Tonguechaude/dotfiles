-- Bascule anglais <-> français pour la vérification orthographique.
--
-- Deux choses reprennent les mots français :
--   - 'spell' / 'spelllang', resté sur "en" (cf. core/options.lua)
--   - typos_lsp, qui propose la graphie anglaise ("exemple" -> "example")
-- Ce module les commute ensemble.
--
-- Pour typos_lsp, le client reste attaché (sinon les mappings posés sur
-- LspAttach -- ge, gd, K... -- disparaissent du buffer, typos étant souvent
-- le seul serveur sur un markdown). Ses diagnostics sont jetés à l'arrivée
-- par le handler déclaré dans plugin_config/lsp_config.lua, qui interroge
-- M.suppress_typos().

local M = {}

local langs = {
  en = { spelllang = "en", label = "anglais" },
  fr = { spelllang = "fr", label = "français" },
}

M.current = "en"

function M.suppress_typos()
  return M.current ~= "en"
end

-- 'spelllang' est local au buffer
function M.apply(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  vim.api.nvim_set_option_value("spelllang", langs[M.current].spelllang, { buf = buf })
end

-- Le handler ne filtre que les publications à venir : il faut vider le cache
-- (passage en fr) ou forcer une republication (retour en anglais). Un
-- detach/attach refait le didClose/didOpen, donc le serveur renvoie tout.
local function refresh_typos()
  for _, client in ipairs(vim.lsp.get_clients({ name = "typos_lsp" })) do
    local ns = vim.lsp.diagnostic.get_namespace(client.id)
    if M.suppress_typos() then
      vim.diagnostic.reset(ns)
    else
      for buf in pairs(client.attached_buffers) do
        if vim.api.nvim_buf_is_loaded(buf) then
          vim.lsp.buf_detach_client(buf, client.id)
          vim.lsp.buf_attach_client(buf, client.id)
        end
      end
    end
  end
end

function M.set(lang)
  if not langs[lang] then return end
  M.current = lang
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then M.apply(buf) end
  end
  refresh_typos()
  vim.notify("Correcteur : " .. langs[lang].label, vim.log.levels.INFO)
end

function M.toggle()
  M.set(M.current == "fr" and "en" or "fr")
end

-- les buffers ouverts plus tard suivent la langue courante
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("UserSpellLang", {}),
  callback = function(ev)
    M.apply(ev.buf)
  end,
})

vim.api.nvim_create_user_command("SpellLang", function(opts)
  if opts.args == "" then
    print("Correcteur : " .. langs[M.current].label)
  else
    M.set(opts.args)
  end
end, {
  nargs = "?",
  complete = function() return { "en", "fr" } end,
  desc = "Langue du correcteur (en|fr)",
})

return M
