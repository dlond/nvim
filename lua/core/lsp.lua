vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
})

-- Notes:
--   rust is handled by lua/plugins/rustaceanvim.lua
--   keymaps are defined in lua/core/autocmds.lua:LspAttach

-- Lua
vim.lsp.config("lua_ls", {
  on_init = function(client)
    client.server_capabilities.documentFormattingProvider = false

    if client.workspace_folders and client.workspace_folders[1] then
      local path = client.workspace_folders[1].name
      if path ~= vim.fn.expand("~/dev/projects/nvim") and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc")) then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
      runtime = {
        version = "LuaJIT",
        path = { "lua/?.lua", "lua/?/init.lua" },
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
          vim.api.nvim_get_runtime_file("lua/lspconfig", false)[1],
          "${3rd}/luv/library",
          "${3rd}/busted/library",
        },
      },
    })
  end,
  settings = {
    Lua = {
      format = { enable = false },
    },
  },
})
vim.lsp.enable("lua_ls")
vim.lsp.enable("stylua")

-- Python
local py_base = {
  capabilities = {
    offsetEncoding = { "utf-16" },
    general = {
      positionEncodings = { "utf-16" },
    },
  },
}

vim.lsp.config(
  "basedpyright",
  vim.tbl_deep_extend("force", py_base, {
    settings = {
      basedpyright = {
        disableOrganizeImports = true,
        analysis = {
          typeCheckingMode = "standard",
          diagnosticSeverityOverrides = {
            reportUnusedImport = "none",
            reportUnusedVariable = "none",
            reportUndefinedVariable = "none",
          },
        },
      },
    },
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
  })
)

vim.lsp.config(
  "ruff",
  vim.tbl_deep_extend("force", py_base, {
    on_init = function(client)
      client.server_capabilities.hoverProvider = false
      client.server_capabilities.renameProvider = false
      client.server_capabilities.referencesProvider = false
      client.server_capabilities.documentSymbolProvider = false
      client.server_capabilities.definitionProvider = false
    end,
  })
)
vim.lsp.enable("basedpyright")
vim.lsp.enable("ruff")

-- C/C++
vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--clang-tidy", "--query-driver=/nix/store/*/bin/clang++", "--log=verbose" },
})
vim.lsp.enable("clangd")
vim.lsp.enable("cmake")

-- Nix
local flake_dir = "/Users/dlond/dev/projects/system-flakes/"
local flake_expr = string.format('(builtins.getFlake "path:%s" )', flake_dir)

vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      formatting = {
        command = { "alejandra" },
      },
      nixpkgs = {
        expr = string.format("import %s.inputs.nixpkgs { }", flake_expr),
      },
      options = {
        nixos = {
          expr = string.format("%s.nixosConfigurations.mbp.options", flake_expr),
        },
        home_manager = {
          expr = string.format('%s.homeConfigurations."dlond@mbp".options', flake_expr),
        },
        darwin = {
          expr = string.format("%s.darwinConfigurations.mbp.options", flake_expr),
        },
      },
    },
  },
})
vim.lsp.enable("nixd")

-- LaTeX
vim.lsp.config("texlab", {
  settings = {
    texlab = {
      build = {
        executable = "latexmk",
        args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
        onSave = true,
      },
      forwardSearch = {
        executable = "displayline",
        args = { "%l", "%p", "%f" },
      },
      chktex = {
        onOpenAndSave = true,
        onEdit = false,
      },
    },
  },
})
vim.lsp.enable("texlab")

vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = {
    current_line = true,
  },
  severity_sort = true,
})
