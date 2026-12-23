vim.pack.add({
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    version = "main",
  },
})

require("nvim-treesitter").setup()

-- Install parsers for the languages this config uses (async, fire-and-forget;
-- highlighting starts once the parser lands via the FileType autocmd below)
require("nvim-treesitter").install({
  "bash",
  "c",
  "cmake",
  "cpp",
  "lua",
  "nix",
  "python",
  "query",
  "rust",
  "vim",
  "vimdoc",
})

-- Start treesitter highlighting for any buffer whose parser is installed.
-- vim.treesitter.start() is a no-op error for missing parsers, so guard it.
vim.api.nvim_create_autocmd("FileType", {
  desc = "Start treesitter highlighting",
  group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Handle nvim-tresitter updates",
  group = vim.api.nvim_create_augroup("nvim-tresitter-pack-changed", { clear = true }),
  callback = function(ev)
    if ev.data.kind == "update" and ev.data.spec.name == "nvim-treesitter" then
      vim.notify("nvim-treesitter updated, running TSUpdate", vim.log.levels.INFO)
      local ok = pcall(vim.cmd, "TSUpdate")
      if ok then
        vim.notify("TSUpdate completed successfully", vim.log.levels.INFO)
      else
        vim.notify("TSUpdate failed, skipping", vim.log.levels.WARN)
      end
    end
  end,
})
