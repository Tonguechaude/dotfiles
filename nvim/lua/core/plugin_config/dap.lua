local dap = require("dap")
local dapui = require("dapui")

-- Adaptateurs de debug installés via mason (rustaceanvim détecte codelldb
-- automatiquement : mason ajoute ses binaires au PATH)
local mr = require("mason-registry")
mr.refresh(function()
  for _, name in ipairs({ "codelldb" }) do
    local ok, pkg = pcall(mr.get_package, name)
    if ok and not pkg:is_installed() then
      vim.notify("mason: installation de " .. name)
      pkg:install()
    end
  end
end)

dapui.setup()
require("nvim-dap-virtual-text").setup()

-- Ouvrir/fermer dapui automatiquement
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

-- Signes
vim.fn.sign_define("DapBreakpoint",          { text = "●", texthl = "DapBreakpoint" })
vim.fn.sign_define("DapBreakpointCondition", { text = "●", texthl = "DapBreakpointCondition" })
vim.fn.sign_define("DapLogPoint",            { text = "◆", texthl = "DapLogPoint" })

-- Keymaps
vim.keymap.set("n", "<leader>dB", function() dap.set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, { silent = true, desc = "Breakpoint condition" })
vim.keymap.set("n", "<leader>db", ":DapToggleBreakpoint<cr>", { silent = true, desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dc", ":DapContinue<cr>", { silent = true, desc = "Continue" })
vim.keymap.set("n", "<leader>dC", function() dap.run_to_cursor() end, { silent = true, desc = "Run to cursor" })
vim.keymap.set("n", "<leader>di", ":DapStepInto<cr>", { silent = true, desc = "Step into" })
vim.keymap.set("n", "<leader>do", ":DapStepOut<cr>", { silent = true, desc = "Step out" })
vim.keymap.set("n", "<leader>dO", ":DapStepOver<cr>", { silent = true, desc = "Step over" })
vim.keymap.set("n", "<leader>dr", ":DapToggleRepl<cr>", { silent = true, desc = "Toggle REPL" })
vim.keymap.set("n", "<leader>dt", ":DapTerminate<cr>", { silent = true, desc = "Terminate" })
vim.keymap.set("n", "<leader>du", function() dapui.toggle() end, { silent = true, desc = "DAP UI toggle" })
vim.keymap.set({ "n", "v" }, "<leader>de", function() dapui.eval() end, { silent = true, desc = "DAP eval" })
vim.keymap.set("n", "<leader>dw", function() require("dap.ui.widgets").hover() end, { silent = true, desc = "DAP widgets" })
vim.keymap.set("n", "<leader>da", function()
  dap.continue({ before = function(config)
    config.args = vim.split(vim.fn.input("Args: "), " ")
    return config
  end })
end, { silent = true, desc = "Run with args" })
vim.keymap.set("n", "<leader>dg", function() dap.goto_() end, { silent = true, desc = "Go to line (no execute)" })
vim.keymap.set("n", "<leader>dj", function() dap.down() end, { silent = true, desc = "Down stack frame" })
vim.keymap.set("n", "<leader>dk", function() dap.up() end, { silent = true, desc = "Up stack frame" })
vim.keymap.set("n", "<leader>dl", function() dap.run_last() end, { silent = true, desc = "Run last" })
vim.keymap.set("n", "<leader>dp", function() dap.pause() end, { silent = true, desc = "Pause" })
vim.keymap.set("n", "<leader>ds", function() print(vim.inspect(dap.session())) end, { silent = true, desc = "Show session info" })
