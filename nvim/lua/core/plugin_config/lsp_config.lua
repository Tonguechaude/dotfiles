require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = {
    "bashls",
    "clangd",
    "cmake",
    "cssls",
    "dockerls",
    "html",
    "jsonls",
    "lua_ls",
    "marksman",
    "pyright",
    "ruff",
    "ts_ls",
    "typos_lsp",
    "yamlls",
    "zls",
    "arduino_language_server",
    "tombi",
    "jdtls",
    -- rust_analyzer est géré par rustaceanvim, NE PAS l'ajouter ici
    -- puppet-editor-services est géré manuellement ci-dessous
  },
  handlers = {
    function(server_name)
      -- rustaceanvim gère rust_analyzer
      if server_name == "rust_analyzer" then return end
      vim.lsp.enable(server_name)
    end,
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
})

vim.lsp.config("typos_lsp", {
  init_options = {
    diagnosticSeverity = "Hint",
  },
  -- typos_lsp n'a pas de dictionnaire français : en mode fr (<leader>mf) on
  -- jette ses diagnostics à l'arrivée. Il faut les sortir du cache, pas
  -- seulement masquer l'affichage, sinon `ge` et `gl` les lisent encore.
  -- Le client reste attaché pour garder les mappings LSP du buffer.
  handlers = {
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result and require("core.lang").suppress_typos() then
        result.diagnostics = {}
      end
      return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
    end,
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

    local opts = { buffer = ev.buf }
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", function()
      vim.lsp.buf.hover({ border = "rounded" })
      vim.api.nvim_command("hi clear Error")
    end, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, opts)
    vim.keymap.set("n", "gr", require("telescope.builtin").lsp_references, {})
    vim.keymap.set("n", "gl", require("telescope.builtin").diagnostics, opts)
    vim.keymap.set("n", "ge", vim.diagnostic.open_float, opts)
    vim.keymap.set("n", "<space>k", vim.lsp.buf.signature_help, opts)
    vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
    vim.keymap.set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
    vim.keymap.set("n", "<space>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set({ "n", "v" }, "<space>ga", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "<space>f", function()
      vim.lsp.buf.format({ async = true })
    end, opts)
  end,
})

-- Configuration Puppet LSP (openvox-editor-services)
-- Lancé via bundle depuis le dépôt cloné : les gems sont installées dans le
-- projet (.bundle/config -> BUNDLE_PATH=vendor/bundle), donc `bundle exec` doit
-- tourner AVEC le cwd du projet. Neovim lance le cmd avec le cwd du fichier
-- édité, on force donc un `cd` dans le projet avant l'exec.
-- => si tu clones le dépôt ailleurs, change UNIQUEMENT la ligne ci-dessous.
local openvox_editor_services = "/opt/openvox-editor-services"

-- Modulepath : où le serveur va chercher TOUS les modules (stdlib, apache, ...).
-- On surcharge $basemodulepath de Puppet vers les modules déployés par onceover.
-- Comme le environment.conf du control-repo interpole `$basemodulepath`
-- (modulepath = modules:$basemodulepath), tous les modules deviennent visibles
-- même en éditant depuis la racine du control-repo. Sur un module isolé (sans
-- environment.conf), le modulepath par défaut = $basemodulepath -> ça marche aussi.
-- => change ce chemin si tu redéploies ailleurs.
local basemodulepath =
  "/home/tongue/Dev/Puppet/controlrepo/.onceover/etc/puppetlabs/code/environments/production/modules"

vim.lsp.config.puppet = {
  cmd = {
    "sh",
    "-c",
    "cd " .. openvox_editor_services .. " && exec bundle exec ruby ./openvox-languageserver --stdio"
      .. " --puppet-settings=--basemodulepath," .. basemodulepath,
  },
  filetypes = { "puppet" },
  root_markers = { "metadata.json", ".fixtures.yml", "Puppetfile", "manifests", ".git" },
  settings = {
    puppet = {
      validate = true,
      lint = {
        no_80chars_check = false,
        no_documentation_check = false,
      },
    },
  },
}

vim.lsp.enable("puppet")
