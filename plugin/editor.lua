-- nvim-treesitter
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("nvim_treesitter", { clear = true }),
  callback = function(ev)
    local parser = vim.treesitter.get_parser(ev.buf, nil, { error = false })
    if parser == nil then
      return
    end

    vim.treesitter.start(ev.buf)
    vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    -- only take over indenting when the language actually has an `indents` query:
    -- latex ships folds/highlights/injections but no indents, and overwriting
    -- indentexpr there throws away VimTeX's indenting for a no-op (`==` and `o`
    -- would leave the line at column 0)
    if vim.treesitter.query.get(parser:lang(), "indents", { error = false }) then
      vim.opt_local.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- nvim-treesitter-context
require("treesitter-context").setup({ max_lines = 3 })

-- which-key.nvim
local wk = require("which-key")
wk.setup({
  preset = "helix",
})
wk.add({
  { "<leader>a", group = "ai", icon = { icon = " ", color = "orange" } },
  { "<leader>c", group = "code" },
  { "<leader>f", group = "find" },
  { "<leader>g", group = "git" },
  { "<leader>p", group = "plugins", icon = { icon = " ", color = "cyan" } },
  { "<leader>s", group = "search" },
  { "<leader>u", group = "ui" },
  { "<leader>x", group = "diagnostics", icon = { icon = "󱖫 ", color = "green" } },
  { "g", group = "goto" },
  { "[", group = "prev" },
  { "]", group = "next" },
  { "gs", group = "surround" },
  { "z", group = "fold" },
})
vim.keymap.set({ "n", "v", "x" }, "<leader>?", function()
  require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps (which-key)" })

-- gitsigns.nvim
-- require("gitsigns").setup({})

require("nvim-highlight-colors").setup({
  render = "virtual",
  enable_tailwind = true,
})

require("Comment").setup({})
local ft = require("Comment.ft")
ft.astro = { "<!--%s-->", "<!--%s-->" }

require("hunk").setup({})

require("jjsigns").setup()
