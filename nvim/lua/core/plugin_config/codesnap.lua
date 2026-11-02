local ok, codesnap = pcall(require, "codesnap")
if not ok then return end

codesnap.setup({
  show_workspace = true,
  show_line_number = true,
  snapshot_config = {
    theme = "candy",
    window = {
      mac_window_bar = true,
      margin = { x = 60, y = 60 },
    },
    code_config = {
      font_family = "Hack",
      breadcrumbs = { enable = true, separator = "/", font_family = "Hack" },
    },
    watermark = { content = "" },
    background = {
      start = { x = 0, y = 0 },
      ["end"] = { x = "max", y = 0 },
      stops = {
        { position = 0, color = "#1e1e2e" },
        { position = 1, color = "#585b70" },
      },
    },
  },
})

-- `:CodeSnapSave` exige un chemin en argument (l'option `save_path` du setup
-- n'existe plus en v2), donc on en génère un horodaté dans ~/Images/codesnap
local save_dir = vim.fn.expand("~/Images/codesnap")

local function save_with(command)
  return function()
    vim.fn.mkdir(save_dir, "p")
    -- le plugin valide l'extension avec `%.(.+)$`, qui capture depuis le
    -- *premier* point du chemin : le nom ne doit donc contenir aucun point
    local name = vim.fn.expand("%:t:r"):gsub("%.", "-"):gsub("^-+", "")
    if name == "" then name = "snippet" end
    vim.cmd(command .. " " .. save_dir .. "/" .. name .. "-" .. os.date("%Y%m%d-%H%M%S") .. ".png")
  end
end

vim.keymap.set("v", "<leader>cc", "<CMD>CodeSnap<CR>", { desc = "Copy snapshot into clipboard" })
vim.keymap.set("v", "<leader>cS", save_with("CodeSnapSave"), { desc = "Save snapshot in ~/Images/codesnap" })
vim.keymap.set("v", "<leader>ch", "<CMD>CodeSnapHighlight<CR>", { desc = "Highlight-copy snapshot into clipboard" })
vim.keymap.set("v", "<leader>cH", save_with("CodeSnapHighlightSave"), { desc = "Highlight-save snapshot to disk" })
vim.keymap.set("v", "<leader>cA", "<CMD>CodeSnapASCII<CR>", { desc = "Copy ASCII code snapshot into clipboard" })
