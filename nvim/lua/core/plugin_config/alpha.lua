local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

vim.api.nvim_set_hl(0, 'AlphaButtons',  { fg = '#D1C4E9' })
vim.api.nvim_set_hl(0, 'AlphaShortcut', { fg = '#8BC34A' })
vim.api.nvim_set_hl(0, 'AlphaFooter',   { fg = '#edd691' })

local logo_hex = {
  '#641220', '#6e1423', '#85182a', '#a11d33', '#a71e34',
  '#b21e35', '#bd1f36', '#c71f37', '#da1e37',
}
for i = 1, #logo_hex do
  vim.api.nvim_set_hl(0, 'NeovimDashboardLogo' .. i, { fg = logo_hex[i] })
end

-- Une couleur par paire de lignes (dégradé), tel que dans nixvim/alpha.nix
local line_colors = {
  1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9,
}

dashboard.section.header.val = {
  '           .*-.         ',
  '       -:   @+  .=      ',
  '     .*-    @=    #-    ',
  '    +@-     @=     %*.  ',
  '   =@%:     @=     *@*  ',
  '    .+@#.   @=   =@*:   ',
  '       =%*. @= -%*.     ',
  '         =%*@##+.       ',
  '          =@@@%-        ',
  '        +@#:@*=%#:      ',
  '     .+@%-  @+  =@#-    ',
  '   .+@%-    @+   .+@#:  ',
  '   =@@=     @+    :#@*  ',
  '     =%%-   @+  .*@*.   ',
  '       =%%- @+ +@#:     ',
  '         =%%@%@#:       ',
  '           -#*:         ',
}
local header_hl = {}
for i, color_idx in ipairs(line_colors) do
  header_hl[i] = { { 'NeovimDashboardLogo' .. color_idx, 0, -1 } }
end
dashboard.section.header.opts.hl = header_hl

dashboard.section.buttons.val = {
  dashboard.button("f", "  Find File", function() require('telescope.builtin').find_files() end),
  dashboard.button("r", "  Recent Files", function() require('telescope.builtin').oldfiles() end),
  dashboard.button("g", "  Live Grep", function() require('telescope.builtin').live_grep() end),
  dashboard.button("q", "  Quit", function() vim.cmd('qa') end),
}
for _, button in ipairs(dashboard.section.buttons.val) do
  button.opts.hl = "AlphaButtons"
  button.opts.hl_shortcut = "AlphaShortcut"
end

dashboard.section.footer.val = "Welcome to Neovim — Have a nice RUST (please) coding session!"
dashboard.section.footer.opts.hl = "AlphaFooter"

alpha.setup(dashboard.config)

-- Revenir au dashboard quand le dernier buffer est supprimé
vim.api.nvim_create_augroup("alpha_on_empty", {})
vim.api.nvim_create_autocmd("User", {
  pattern = "BDeletePre *",
  group = "alpha_on_empty",
  callback = function()
    local bufnr = vim.api.nvim_get_current_buf()
    local name = vim.api.nvim_buf_get_name(bufnr)
    if name == "" then
      vim.cmd([[:Alpha | bd#]])
    end
  end,
})
