-- VimTeX: compiling, viewing, cleaning, ToC, word counts and LaTeX motions/text
-- objects. Language features (completion, goto, diagnostics, formatting) come
-- from texlab instead - configured in lua/plugins/lsp.lua, including the rebuild on
-- write. Buffer-local LaTeX settings live in ftplugin/tex.lua.
--
-- These globals must be set before a `tex` buffer is opened, since VimTeX reads
-- them during its own FileType initialisation.

-- `K` is LSP hover here, so drop VimTeX's keyword lookup on it.
vim.g.vimtex_mappings_disable = { ["n"] = { "K" } }

-- Highlighting comes from nvim-treesitter's latex parser. VimTeX's own syntax
-- would be shadowed by it and VimTeX logs "Syntax highlighting is controlled by
-- Treesitter!" a second after opening a file. Conceal is disabled with it:
-- latex's treesitter queries ship no `conceal` metadata.
vim.g.vimtex_syntax_enabled = 0

vim.g.vimtex_compiler_method = "latexmk"
vim.g.vimtex_compiler_latexmk = {
  -- texlab rebuilds on write, so `\ll` is a single shot; a watch process here
  -- would race it for the same .aux/.pdf files
  continuous = 0,
  -- aux/log/pdf/synctex go to build/ (latexmk creates it); texlab is pointed at
  -- the same directory in lua/plugins/lsp.lua, so both compilers share the artifacts
  aux_dir = "build",
  out_dir = "build",
  options = {
    "-interaction=nonstopmode",
    "-file-line-error", -- required by the latexlog quickfix parser below
    "-synctex=1", -- forward/inverse search with sioyek
    "-shell-escape", -- minted, svg, tikz externalize, ...
  },
}

-- engine flags belong in the engines map, not in `options`
vim.g.vimtex_compiler_latexmk_engines = { ["_"] = "-lualatex" }

vim.g.vimtex_view_method = "sioyek"
-- keep one sioyek window per document instead of a new one per `\lv`
vim.g.vimtex_view_sioyek_options = "--reuse-window"

-- `pplatex` (the previous setting) was removed from nixpkgs, and `pulp` is not
-- packaged, so parse latexmk's own log.
vim.g.vimtex_quickfix_method = "latexlog"
vim.g.vimtex_quickfix_ignore_filters = {
  "Underfull",
  "Overfull",
  "Font shape",
  "LaTeX Font Warning",
  "Rerun to get cross-references right",
  "Package caption Warning",
  "Package biblatex Warning",
  "Package hyperref Warning: Token not allowed in a PDF string",
}

vim.g.vimtex_toc_config = {
  hide_line_numbers = 1,
  hotkeys_enabled = 1,
}
