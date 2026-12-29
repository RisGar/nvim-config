require("options")
require("keymaps")
require("autocmds")

vim.cmd.packadd("nvim.difftool")
vim.cmd.packadd("nvim.tohtml")
vim.cmd.packadd("nvim.undotree")

-- load orders:
-- editor < util
-- completion & languages < lsp
for _, mod in ipairs({
  "ui",
  "editor",
  "coding",
  "completion",
  "files",
  "formatting",
  "linting",
  "languages",
  "latex",
  "lsp",
  "debug",
  "util",
}) do
  require("plugins." .. mod)
end
