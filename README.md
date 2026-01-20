# blink-cmp-fuzzy-path

A Neovim plugin that provides fuzzy file path completion for [blink.cmp](https://github.com/saghen/blink.cmp). Type `@` in configured filetypes to get intelligent file path suggestions. This plugin is basically created for usage with Claude Code or OpenCode.

NOTE: this is complete rewrite and simplification of original blink-cmp-fuzzy-path. This version relies solely on `fd` and on blink.cmp native fuzzy search. As well almost all configuration options are removed.

## Features

- 🎯 **Fuzzy path completion** - Type `@` to get all files and folders, blink.cmp handles fuzzy matching
- 📁 **Files and folders** - All files and directories included in search results
- 📝 **Filetype-specific** - Only activates in configured filetypes (default: markdown, json)
- 🔍 **Fast search** - Uses `fd` for blazing-fast path discovery with caching

## Requirements

- **Neovim** ≥ 0.9.0
- **blink.cmp** - The completion framework
- **fd** - Fast file finder
  - [fd](https://github.com/sharkdp/fd)

## Installation

### Using lazy.nvim

**Production** (from GitHub):

```lua
{
  'saghen/blink.cmp',
  version = '*',
  dependencies = {
    'daliusd/blink-cmp-fuzzy-path',
  },
  opts = {
    sources = {
      default = { 'fuzzy-path', 'lsp', 'path', 'snippets', 'buffer' },
      providers = {
        ['fuzzy-path'] = {
          name = 'Fuzzy Path',
          module = 'blink-cmp-fuzzy-path',
          score_offset = 0,
          opts = {
            filetypes = { 'markdown', 'json' }, -- optional
          },
        },
      },
    },
  },
}
```

## Configuration

The plugin uses `fd` with its default settings:
- Respects `.gitignore` files
- Excludes hidden files (dotfiles)
- Returns both files and folders
- Searches from current working directory

## Usage

1. Open a file in a configured filetype (e.g., `markdown`)
2. Type `@` to trigger completion
3. Type your fuzzy query (e.g., `prvd` will match `provider`)
4. blink.cmp will fuzzy filter all files and show matching results
5. Select a path to insert it

### Example

In a markdown file:
```
See @read
```

Typing `@read` will show fuzzy-matched suggestions including both files and folders:
- `src/readers/`
- `README.md`
- `docs/readme.md`
- `src/readers/file_reader.lua`

Folders are displayed with a trailing `/` for easy identification.

## How It Works

1. **Trigger Detection**: When you type the trigger character (`@` by default), the plugin activates
2. **File/Folder Search**: Uses `fd` to find all files and folders in your project (cached for 30 seconds)
3. **Fuzzy Filtering**: blink.cmp applies fuzzy matching to filter results based on your query
4. **Completion**: Shows results in the blink.cmp completion menu with appropriate icons (files vs folders)

## Troubleshooting

### No completions appearing

- **Check filetype**: Make sure your current buffer's filetype is in the configured `filetypes` list
- **Check trigger**: Ensure you're typing the correct trigger character (default: `@`)
- **Check fd**: Verify that `fd` is installed and available in your PATH:
  ```bash
  which fd
  ```

### Slow performance

- Results are cached for 30 seconds, so the first search may be slower
- If your project has millions of files, `fd` may take time to list them all
- `fd` respects `.gitignore` by default, which helps with performance

## Development

### Project Structure

```
blink-cmp-fuzzy-path/
├── lua/
│   └── blink-cmp-fuzzy-path/
│       ├── init.lua          # Main module & blink.cmp source
│       ├── config.lua         # Configuration management
│       └── path_search.lua    # Path search logic
├── README.md
└── LICENSE
```

## License

MIT License - see LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Acknowledgments

- [blink.cmp](https://github.com/saghen/blink.cmp) - The completion framework with fuzzy matching
- [fd](https://github.com/sharkdp/fd) - Fast file finder
- original [blink-cmp-fuzzy-path](https://github.com/newtoallofthis123/blink-cmp-fuzzy-path) - original plugin
