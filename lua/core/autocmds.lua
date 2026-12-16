vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspBufConfig", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    local map = function(modes, lhs, rhs, desc)
      vim.keymap.set(modes, lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    if client:supports_method(vim.lsp.protocol.Methods.textDocument_completion) then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      map("i", "<c-space>", function()
        vim.lsp.completion.get()
      end, "completion")
    end

    if client:supports_method(vim.lsp.protocol.Methods.textDocument_codeLens) then
      map("n", "<leader>lC", function()
        vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
      end, "toggle codelens")
    end

    if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
      map("n", "<leader>lh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
      end, "toggle hints")
    end

    -- if not client:supports_method("textDocument/willSaveWaitUntil") and client:supports_method("textDocument/formatting") then
    --   vim.api.nvim_create_autocmd("BufWritePre", {
    --     group = vim.api.nvim_create_augroup("LspFormat", { clear = true }),
    --     callback = function()
    --       vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, async = false, timeout_ms = 1000 })
    --     end,
    --   })
    -- end

    -- keymaps
    --   prefix <leader>l instead of default gr
    map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "code action")
    map("n", "<leader>li", function()
      MiniExtra.pickers.lsp({ scope = "implementation" })
    end, "implementation")
    map("n", "<leader>ln", vim.lsp.buf.rename, "rename")
    map("n", "<leader>lr", function()
      MiniExtra.pickers.lsp({ scope = "references" })
    end, "references")
    map("n", "<leader>lt", vim.lsp.buf.type_definition, "type definition")

    map("n", "<leader>ld", vim.lsp.buf.definition, "definition")
    map("n", "<leader>ls", function()
      MiniExtra.pickers.lsp({ scope = "document_symbol" })
    end, "symbols")

    -- map({ "n", "x" }, "<leader>lf", vim.lsp.buf.format, "format")
    -- other pickers
    map("n", "<leader>dd", function()
      MiniExtra.pickers.diagnostic({ scope = "all" })
    end, "diagnostics")
  end,
})
