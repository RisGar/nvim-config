-- conform.nvim
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

require("conform").setup({
  formatters_by_ft = {
    astro = { "oxfmt" },
    css = { "oxfmt" },
    dune = { "format-dune-file" },
    fish = { "fish_indent", lsp_format = "prefer" },
    graphql = { "oxfmt" },
    handlebars = { "oxfmt" },
    html = { "oxfmt" },
    javascript = { "oxfmt" },
    javascriptreact = { "oxfmt" },
    json = { "oxfmt" },
    json5 = { "oxfmt" },
    jsonc = { "oxfmt" },
    less = { "oxfmt" },
    lua = { "stylua", lsp_format = "first" }, -- format no-stylua blocks with lsp_format
    markdown = { "oxfmt", "markdownlint-cli2" },
    ["markdown.mdx"] = { "oxfmt", "markdownlint-cli2" },
    nix = { "nixfmt" },
    scss = { "oxfmt" },
    svelte = { "oxfmt" },
    toml = { "oxfmt" },
    typescript = { "oxfmt" },
    typescriptreact = { "oxfmt" },
    vue = { "oxfmt" },
    yaml = { "oxfmt" },
  },

  default_format_opts = {
    lsp_format = "fallback",
  },

  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    -- tex compiles through texlab, which spawns latexindent (perl) per format;
    -- 500ms truncates that LSP request on anything but a small file
    return { timeout_ms = vim.bo[bufnr].filetype == "tex" and 5000 or 500 }
  end,
})

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
  require("conform").format({ async = true })
end, { desc = "Format Buffer" })
