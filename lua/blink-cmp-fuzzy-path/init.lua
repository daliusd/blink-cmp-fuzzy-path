local config_module = require('blink-cmp-fuzzy-path.config')
local path_search = require('blink-cmp-fuzzy-path.path_search')

local Source = {}
Source.__index = Source

-- Constructor
function Source:new(opts)
  opts = opts or {}
  local config = config_module.setup(opts)

  local self = setmetatable({
    config = config,
  }, Source)

  return self
end

-- Check if source should be enabled for current buffer
function Source:enabled()
  return vim.tbl_contains(self.config.filetypes, vim.bo.filetype)
end

-- Return trigger characters
function Source:get_trigger_characters()
  return { '@' }
end

-- Check if trigger character exists in line before cursor
local function has_trigger(line, trigger_char, cursor_col)
  cursor_col = cursor_col or #line

  -- Find the last occurrence of trigger character before cursor
  for i = cursor_col, 1, -1 do
    if line:sub(i, i) == trigger_char then
      return true
    end
  end

  return false
end

-- Main completion function
function Source:get_completions(ctx, callback)
  local trigger_char = '@'
  local line = ctx.line or ''
  local cursor_col = ctx.col or #line + 1

  -- If no trigger found, return empty
  if not has_trigger(line, trigger_char, cursor_col) then
    callback({ items = {} })
    return
  end

  -- Get current buffer path for relative path calculation
  local bufpath = vim.api.nvim_buf_get_name(ctx.bufnr or 0)

  -- Perform path search (async) - always search from current working directory
  local cancel_fn = path_search.search_paths_async(nil, nil, bufpath, function(paths)
    -- Convert to completion items
    local items = {}
    for index, path in ipairs(paths) do
      -- Determine if this is a folder (has trailing slash)
      local is_folder = vim.endswith(path, '/')
      local kind = is_folder and vim.lsp.protocol.CompletionItemKind.Folder or vim.lsp.protocol.CompletionItemKind.File

      local item = {
        label = path,
        kind = kind,
        insertText = path,
        filterText = path,
        -- Use lower sortText values to prioritize these results
        -- Format: "0000", "0001", "0002" ensures they sort before most other sources
        sortText = string.format('%04d', index),
        score_offset = 5, -- Boost score for this source
      }

      table.insert(items, item)
    end

    -- Call callback with results
    callback({
      items = items,
      is_incomplete_forward = false, -- Do not refetch as user types more
      is_incomplete_backward = false, -- Do not refetch as user deletes characters
    })
  end)

  -- Return cancellation function so blink.cmp can cancel if user types quickly
  return cancel_fn
end

-- Export
return {
  new = function(opts)
    return Source:new(opts)
  end,
}
