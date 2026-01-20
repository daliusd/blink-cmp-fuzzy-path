local M = {}

-- Default configuration
local defaults = {
  filetypes = { 'markdown', 'json' },
}

-- Validate configuration
local function validate_config(config)
  vim.validate({
    filetypes = { config.filetypes, 'table' },
  })
end

-- Merge user config with defaults
function M.setup(user_config)
  user_config = user_config or {}
  local config = vim.tbl_deep_extend('force', defaults, user_config)
  validate_config(config)
  return config
end

return M
