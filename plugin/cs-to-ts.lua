-- plugin/cs-to-ts.lua
-- This file is loaded automatically by Neovim
-- It provides a default setup if the user doesn't call setup() manually

-- Prevent loading the plugin twice
if vim.g.loaded_cs_to_ts then
  return
end
vim.g.loaded_cs_to_ts = true

-- Auto-setup with default configuration if not already configured
-- Users can still override this by calling require("cs-to-ts").setup() in their config
local ok, cs_to_ts = pcall(require, "cs-to-ts")
if ok then
  -- Only setup if not already done
  if not vim.g.cs_to_ts_setup_done then
    cs_to_ts.setup()
    vim.g.cs_to_ts_setup_done = true
  end
end
