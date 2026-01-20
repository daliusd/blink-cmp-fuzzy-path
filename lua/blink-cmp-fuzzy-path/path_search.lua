local M = {}

-- Cache for fd results
-- Key: search_dir
-- Value: { paths = {...}, timestamp = ... }
local cache = {}
local CACHE_TTL = 30000 -- 30 seconds in milliseconds

-- Check if a command exists
local function command_exists(cmd)
  return vim.fn.executable(cmd) == 1
end

-- Search using fd (async)
-- Returns all paths (files and folders) without filtering
-- Let blink.cmp handle fuzzy matching
local function search_with_fd_async(search_dir, callback)
  if not command_exists('fd') then
    vim.notify("blink-cmp-fuzzy-path: 'fd' not found. Please install fd.", vim.log.levels.ERROR)
    callback({})
    return nil
  end

  -- Use fd with default settings:
  -- - Respects .gitignore
  -- - Doesn't show hidden files
  -- - Returns both files and folders (paths)
  local args = {}

  -- Determine search path
  local search_path = search_dir or vim.fn.getcwd()

  local stdout = vim.loop.new_pipe(false)
  local handle, pid
  local results = {}
  local stdout_data = ''

  handle, pid = vim.loop.spawn(
    'fd',
    {
      args = args,
      stdio = { nil, stdout, nil },
      cwd = search_path,
    },
    vim.schedule_wrap(function(code, signal)
      stdout:close()
      if handle and not handle:is_closing() then
        handle:close()
      end

      -- Process any remaining data
      if stdout_data ~= '' then
        for line in stdout_data:gmatch('([^\n]+)') do
          if line ~= '' then
            table.insert(results, line)
          end
        end
      end

      callback(results)
    end)
  )

  if not handle then
    callback({})
    return nil
  end

  stdout:read_start(vim.schedule_wrap(function(err, data)
    if err then
      callback({})
      return
    end

    if data then
      stdout_data = stdout_data .. data
    end
  end))

  -- Return cancellation function
  return function()
    if handle and not handle:is_closing() then
      handle:close()
    end
    if stdout and not stdout:is_closing() then
      stdout:close()
    end
  end
end

-- Main search function (async) with caching
function M.search_paths_async(query, search_dir, bufpath, callback)
  local cache_key = search_dir or vim.fn.getcwd()
  local now = vim.loop.now()

  -- Check if we have valid cached results
  if cache[cache_key] and (now - cache[cache_key].timestamp) < CACHE_TTL then
    -- Return cached results immediately
    callback(cache[cache_key].paths)
    return nil -- No cancellation needed for cached results
  end

  -- Cache miss - perform fd search
  local cancel_fn = search_with_fd_async(search_dir, function(paths)
    -- Store in cache
    cache[cache_key] = {
      paths = paths,
      timestamp = vim.loop.now(),
    }

    callback(paths)
  end)

  return cancel_fn
end

return M
