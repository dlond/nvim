vim.pack.add({ "https://github.com/lervag/vimtex" })

-- Build with latexmk, view with Skim (see lua/core/lsp.lua for the texlab
-- LSP config that covers completion and diagnostics)
vim.g.vimtex_view_method = "skim"
vim.g.vimtex_view_skim_async = 1
vim.g.vimtex_view_skim_activate = 1
vim.g.vimtex_compiler_method = "latexmk"
vim.g.vimtex_quickfix_ignore_filters = {
  "Underfull \\hbox",
  "Overfull \\hbox",
}
