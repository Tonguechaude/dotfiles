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
			if server_name == "rust_analyzer" then
				return
			end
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

-- Ruby : solargraph ne s'occupe que de la complétion / navigation.
-- Il embarque son propre rubocop qui ne voit pas les gems du projet
-- (ex. `inherit_gem: voxpupuli-test`) : il plante et ses threads meurent.
-- Diagnostics et formatage sont laissés au LSP rubocop.
vim.lsp.config("solargraph", {
	settings = { solargraph = { diagnostics = false, formatting = false } },
	init_options = { formatting = false },
})

-- rubocop via `bundle exec` si le projet a un Gemfile.lock, pour charger
-- les gems du projet (configs héritées, plugins rubocop-*)
vim.lsp.config("rubocop", {
	cmd = function(dispatchers, config)
		local root = config.root_dir
		local cmd = { "rubocop", "--lsp" }
		if root and vim.uv.fs_stat(root .. "/Gemfile.lock") then
			cmd = { "bundle", "exec", "rubocop", "--lsp" }
		end
		return vim.lsp.rpc.start(cmd, dispatchers, { cwd = root })
	end,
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
		vim.keymap.set("n", "gr", require("telescope.builtin").lsp_references, opts)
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

vim.lsp.enable("puppet", false)
-- Si le workspace est un module aussi présent dans /opt/puppetmodules, le
-- sidecar le charge deux fois et plante ("Attempt to redefine loader").
-- On passe alors un modulepath fait de liens vers /opt/puppetmodules, sans ce module.
local function openvox_modulepath(root)
	local base = "/opt/puppetmodules"
	local f = root and io.open(root .. "/metadata.json")
	if not f then
		return base
	end
	local ok, md = pcall(vim.json.decode, f:read("*a"))
	f:close()
	local name = ok and type(md) == "table" and type(md.name) == "string" and md.name:match("[-/](.+)$")
	if not name or not vim.uv.fs_stat(base .. "/" .. name) then
		return base
	end
	local dir = vim.fn.stdpath("cache") .. "/openvox-modulepath/" .. name
	vim.fn.delete(dir, "rf")
	vim.fn.mkdir(dir, "p")
	for entry in vim.fs.dir(base) do
		if entry ~= name then
			vim.uv.fs_symlink(base .. "/" .. entry, dir .. "/" .. entry)
		end
	end
	return dir
end

vim.lsp.config["openvox_ls"] = {
	cmd = function(dispatchers, config)
		return vim.lsp.rpc.start({
			"bundle",
			"exec",
			"openvox-languageserver",
			"--stdio",
			"--puppet-settings=--basemodulepath," .. openvox_modulepath(config.root_dir),
			"--debug=/tmp/openvox-ls.log",
		}, dispatchers, {
			cwd = config.root_dir,
			env = { BUNDLE_GEMFILE = "/opt/openvox-editor-services/Gemfile" },
		})
	end,
	filetypes = { "puppet" },
	root_markers = { { "Puppetfile", "metadata.json" }, ".git" },
}
vim.lsp.enable("openvox_ls")
