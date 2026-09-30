-- readit's Neovim plugin only lives in the local monorepo checkout on the
-- MacBook; it isn't published to npm (only the readit CLI is) and lazy.nvim
-- can't install the repo subdir. So load it only when that dir is present —
-- other machines (VPS, etc.) skip it silently instead of erroring.
local readit_dir = "/Users/jay/Developer/github.com/peaske7/readit/nvim-readit"

local plugins = {
  {
    'AckslD/nvim-FeMaco.lua',
    config = function()
      require("femaco").setup()
    end,
  },

  'Nedra1998/nvim-mdlink',
}

if vim.fn.isdirectory(readit_dir) == 1 then
  table.insert(plugins, 1, {
    dir = readit_dir,
    name = "readit",
    ft = { "markdown" },
    cmd = { "Readit", "ReaditStop", "ReaditStatus", "ReaditReload", "ReaditList" },
    -- opts (not the plugin's own scheduled bootstrap) so setup() runs
    -- synchronously at load: cmd-lazy-loading re-dispatches the command
    -- immediately after loading, before a deferred setup would have run.
    opts = {},
  })
end

return plugins
