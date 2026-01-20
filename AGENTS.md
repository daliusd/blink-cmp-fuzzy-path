# Agent Guidelines for blink-cmp-fuzzy-path

This document provides guidelines for AI coding agents working on this Neovim plugin.

## Project Overview

**blink-cmp-fuzzy-path** is a Neovim plugin that provides fuzzy file path completion for blink.cmp.
- Written in Lua (Neovim plugin)
- Provides a completion source for the blink.cmp framework
- Uses `fd` for fast file discovery with caching
- Activates on `@` trigger in configured filetypes

## Build/Test/Lint Commands

### Formatting
```bash
# Format all Lua files with StyLua
stylua lua/

# Check formatting without changes
stylua --check lua/
```

### Testing
This project does not have automated tests yet. Manual testing is required:
1. Install the plugin in a Neovim instance with blink.cmp
2. Open a file in a configured filetype (e.g., markdown)
3. Type `@` and verify completions appear
4. Test various scenarios (folders, files, fuzzy matching, cache)

### Linting
No automated linting is configured. Code should follow Lua best practices.

### Git Commits
Follow conventional commits format:
- `feat:` - New features
- `fix:` - Bug fixes
- `chore:` - Documentation, maintenance
- Keep messages short and descriptive

## Code Style Guidelines

### Formatting (StyLua Configuration)

**File:** `stylua.toml`
- **Column width:** 120 characters
- **Indentation:** 2 spaces (no tabs)
- **Line endings:** Unix (LF)
- **Quote style:** Auto-prefer single quotes (`'string'` over `"string"`)
- **Call parentheses:** Always required (no_call_parentheses = false)
- **Require sorting:** Enabled

### File Organization

```
lua/
└── blink-cmp-fuzzy-path/
    ├── init.lua          # Main module & blink.cmp source (exports setup, new)
    ├── config.lua        # Configuration management
    └── path_search.lua   # Path search logic with caching
```

### Module Structure

#### Module Pattern
```lua
local M = {}

-- Functions...

function M.public_function()
  -- Implementation
end

return M
```

#### Object-Oriented Pattern (for Sources)
```lua
local Source = {}
Source.__index = Source

function Source:new(opts)
  local self = setmetatable({
    config = config,
  }, Source)
  return self
end

return {
  new = function(opts)
    return Source:new(opts)
  end,
}
```

### Imports and Dependencies

**Order:**
1. Built-in Lua modules
2. Local project modules (using relative paths)

**Style:**
```lua
local config_module = require('blink-cmp-fuzzy-path.config')
local path_search = require('blink-cmp-fuzzy-path.path_search')
```

**Note:** StyLua will auto-sort requires when enabled.

### Naming Conventions

- **Modules:** `snake_case` (e.g., `path_search.lua`)
- **Functions:** `snake_case` (e.g., `extract_query`, `search_files_async`)
- **Variables:** `snake_case` (e.g., `search_dir`, `cache_key`)
- **Constants:** `UPPER_SNAKE_CASE` (e.g., `CACHE_TTL`)
- **Private functions:** Prefix with `_` or use local (e.g., `local function command_exists()`)
- **Classes/Objects:** `PascalCase` (e.g., `Source`)

### Types and Validation

Use Neovim's built-in `vim.validate()` for runtime validation:

```lua
vim.validate({
  filetypes = { config.filetypes, 'table' },
  search_dir = { search_dir, 'string', true }, -- true = optional
})
```

### Comments

- Use `--` for single-line comments
- Document complex logic inline
- Add section headers for clarity:

```lua
-- Cache for fd results
-- Key: search_dir
-- Value: { files = {...}, timestamp = ... }
local cache = {}
```

### Error Handling

Use `vim.notify()` for user-facing messages:

```lua
vim.notify('Error message', vim.log.levels.ERROR)
vim.notify('Info message', vim.log.levels.INFO)
vim.notify('Warning message', vim.log.levels.WARN)
```

Return early on errors:
```lua
if not command_exists('fd') then
  vim.notify("'fd' not found. Please install fd.", vim.log.levels.ERROR)
  callback({})
  return nil
end
```

### Async Patterns

Use `vim.loop` (libuv) for async operations:

```lua
-- Always wrap callbacks with vim.schedule_wrap for Neovim API safety
handle, pid = vim.loop.spawn('fd', {
  args = args,
  stdio = { nil, stdout, nil },
}, vim.schedule_wrap(function(code, signal)
  -- Handle completion
end))
```

Provide cancellation functions for async operations:
```lua
return function()
  if handle and not handle:is_closing() then
    handle:close()
  end
end
```

### Lua Best Practices

- Prefer local variables over global
- Use `vim.tbl_*` functions for table operations (`vim.tbl_deep_extend`, `vim.tbl_contains`)
- Use `vim.fn.*` for Vim functions, `vim.api.*` for Neovim API
- Use `vim.loop.*` for async/libuv operations
- Check if handles are closing before closing: `if not handle:is_closing() then handle:close() end`

### Configuration

- Merge user config with defaults: `vim.tbl_deep_extend('force', defaults, user_config)`
- Validate all configuration options
- Support configuration through both plugin `opts` and blink.cmp provider `opts`

### Performance

- **Cache expensive operations** (fd results cached for 30s)
- **Provide cancellation** for async operations (user may type quickly)
- **Use efficient algorithms** (avoid nested loops where possible)

## Plugin Integration

### blink.cmp Source API

Required methods:
- `enabled()` - Return true if source should be active for current buffer
- `get_trigger_characters()` - Return array of trigger characters (e.g., `{ '@' }`)
- `get_completions(ctx, callback)` - Main completion function, return cancellation function

Completion item structure:
```lua
{
  label = 'display text',
  kind = vim.lsp.protocol.CompletionItemKind.File,
  insertText = 'text to insert',
  filterText = 'text for filtering',
  sortText = '0001', -- Lower values = higher priority
  documentation = { kind = 'markdown', value = '...' },
}
```

## Common Patterns

### Path Handling
```lua
-- Expand ~ and relative paths
local expanded_path = vim.fn.expand(path)
-- Get absolute path
local abs_path = vim.fn.fnamemodify(expanded_path, ':p')
-- Check if directory exists
if vim.fn.isdirectory(abs_path) ~= 1 then
  -- Handle error
end
```

### String Operations
```lua
-- Check string suffix
if vim.endswith(file, '/') then
  -- Is a folder
end
```

## When Making Changes

1. **Read existing code** - Understand patterns before changing
2. **Test manually** - No automated tests, verify changes work in Neovim
3. **Follow conventions** - Match existing style, naming, structure
4. **Update README** - Document user-facing changes
5. **Format code** - Run `stylua lua/` before committing
