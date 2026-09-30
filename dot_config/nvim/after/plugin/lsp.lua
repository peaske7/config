-- LSP keymaps (attached per-buffer)
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local buf = ev.buf
    local opts = function(desc) return { buffer = buf, remap = false, desc = desc } end

    -- nvim 0.12 defaults: gd, grr, gri, gO, K are built-in
    -- keep custom ones for code action and rename (format handled by conform.nvim)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts("[c]ode [a]ction"))
    vim.keymap.set("n", "<leader>rn", function()
      return ":IncRename " .. vim.fn.expand("<cword>")
    end, { buffer = buf, expr = true, remap = false, desc = "[r]ename [n]ode" })
  end,
})

-- Note: The default vim.lsp.config['*'] already includes foldingRange capabilities
-- so no override is needed here.

-- Mason installs the servers; mason-lspconfig v2 then vim.lsp.enable()s each
-- one (automatic_enable, on by default). Per-server config lives in lsp/*.lua,
-- merged over nvim-lspconfig's bundled defaults -- NOT here: the `handlers`
-- table this used to pass was a v1 API that v2 silently ignores.
require('mason').setup()
require('mason-lspconfig').setup({})

vim.diagnostic.config({
  virtual_text = true,
})

-- Completion is handled by blink.cmp (configured in init.lua plugin spec)
