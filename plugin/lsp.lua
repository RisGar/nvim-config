vim.lsp.inlay_hint.enable(true, nil)
vim.diagnostic.config({ virtual_text = true })

vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "line diagnostics" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "code action" })
    vim.keymap.set({ "n", "v" }, "<leader>cc", vim.lsp.codelens.run, { buffer = ev.buf, desc = "run codelens" })
    vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, { buffer = ev.buf, desc = "rename" })
  end,
})

-- TODO: lsp foldexprs vs ts foldexprs

vim.lsp.enable({
  "astro",
  "bashls",
  "clangd",
  "cssls",
  "docker_language_server",
  "eslint",
  "fish_lsp",
  "gleam",
  "html",
  "jsonls",
  "julials",
  "lua_ls",
  "nixd",
  "ocamllsp",
  "oxlint",
  "ruff",
  "statix",
  "svelte",
  "tailwindcss",
  "taplo",
  "texlab",
  "tinymist",
  "ty",
  "tsc", -- TODO: wait for nvim-lspconfig to update in nixpkgs
  "yamlls",

  -- activated through seperate plugin:
  -- "jdtls",
  -- "rust_analyzer",
})

vim.lsp.config("tsc", {
  init_options = {
    plugins = {
      {
        name = "@astrojs/ts-plugin",
        location = vim.g.astro_ts_plugin_path,
        enableForWorkspaceTypeScriptVersions = true,
      },
      {
        name = "typescript-plugin",
        location = vim.g.svelte_ts_plugin_path,
        enableForWorkspaceTypeScriptVersions = true,
      },
    },
  },
})

-- typst: typstyle with 80 columns and reflowed prose
vim.lsp.config("tinymist", {
  settings = {
    formatterMode = "typstyle",
    -- tinymist <= 0.15.x takes a boolean; newer versions accept "fill" / "sentence"
    formatterProseWrap = true,
    formatterPrintWidth = 80,
    formatterIndentSize = 2,
  },
})

-- LaTeX: texlab does completion, cross-references, chktex diagnostics and
-- formatting; VimTeX (plugin/latex.lua) keeps the viewer, ToC and clean commands.
vim.lsp.config("texlab", {
  settings = {
    texlab = {
      -- rebuild on write, so the PDF follows the source; lualatex, with every
      -- artifact in build/ (latexmk creates it) - the *Directory keys only tell
      -- texlab where to read the log/aux and where to find the PDF again
      build = {
        executable = "latexmk",
        args = {
          "-lualatex",
          "-interaction=nonstopmode",
          "-file-line-error",
          "-synctex=1",
          "-shell-escape", -- minted, svg, tikz externalize, ...
          "-auxdir=build",
          "-outdir=build",
          "%f",
        },
        onSave = true,
        forwardSearchAfter = false,
        auxDirectory = "build",
        logDirectory = "build",
        pdfDirectory = "build",
      },
      chktex = {
        onOpenAndSave = true,
        onEdit = false, -- linting on every edit is far too noisy
      },
      -- makes `:LspTexlabForward` and `build.forwardSearchAfter` work; `\lv`
      -- from VimTeX launches sioyek the same way
      forwardSearch = {
        executable = "sioyek",
        args = { "--reuse-window", "--forward-search-file", "%f", "--forward-search-line", "%l", "%p" },
      },
      latexFormatter = "latexindent",
      latexindent = {
        modifyLineBreaks = true, -- latexindent -m: rewrap/split lines
      },
    },
  },
})

-- fidget.nvim
require("fidget").setup({ notification = { window = { winblend = 0 } } })

-- blink.cmp capabilities
vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

-- Codelens
vim.lsp.codelens.enable(true)
