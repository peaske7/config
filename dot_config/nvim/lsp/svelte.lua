return {
  -- The Svelte server resolves types out of sibling .ts/.js files but does not
  -- watch them, so it only sees edits to those files if we tell it.
  on_attach = function(client)
    vim.api.nvim_create_autocmd("BufWritePost", {
      -- Keyed on client id and cleared on re-attach, so attaching a second
      -- Svelte buffer replaces this autocmd instead of stacking another.
      group = vim.api.nvim_create_augroup("svelte_ts_notify_" .. client.id, { clear = true }),
      pattern = { "*.js", "*.ts" },
      callback = function(ctx)
        client:notify("$/onDidChangeTsOrJsFile", { uri = vim.uri_from_fname(ctx.match) })
      end,
    })
  end,
}
