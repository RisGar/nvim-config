-- Buffer-local LaTeX setup. The plugin-wide knobs live in lua/plugins/latex.lua
-- (VimTeX) and lua/plugins/lsp.lua (texlab), and formatting in lua/plugins/formatting.lua.
-- Folding comes from lua/plugins/editor.lua (treesitter foldexpr for every filetype
-- with a parser, latex's folds.scm included).

-- texlab rebuilds the document on every write, so the global "write on every
-- change" autocmd (lua/autocmds.lua) would run latexmk while typing. Writes
-- happen on `:w`, and on leaving the buffer through 'autowriteall'.
vim.b.disable_auto_update = true

-- `\l` is the VimTeX group: VimTeX registers `\ll` compile, `\lv` view, `\lt`
-- ToC, `\le` errors, `\lc` clean, `\lk` stop, `\li` info itself.
vim.keymap.set({ "n", "v" }, "<LocalLeader>l", "<Nop>", { buffer = true, desc = "+LaTeX" })

-- fzf-lua over VimTeX's ToC parser: sections, labels, todos and \include'd
-- files in one picker (needs fzf >= 0.60.2, the wrapper ships 0.75).
vim.keymap.set("n", "<LocalLeader>lf", function()
  require("vimtex.fzf-lua").run()
end, { buffer = true, desc = "find in document" })

vim.keymap.set("n", "<LocalLeader>lw", "<cmd>VimtexCountWords<cr>", { buffer = true, desc = "word count" })

vim.keymap.set("n", "<leader>K", "<plug>(vimtex-doc-package)", { buffer = true, silent = true, desc = "package docs" })
