# neovim-native

Native-first refactor of Jonte-P/neovim-files. Requires Neovim 0.12+ with `vim.pack`, Git, fzf and ripgrep. A Nerd Font is recommended. Tree-sitter parsers may require a compiler and tree-sitter CLI. Install language servers separately or opt into Mason.

## Isolated installation

Clone this repository into `~/.config/neovim-native`, then run:

```sh
NVIM_APPNAME=neovim-native nvim
```

First launch installs plugins. Review and commit the generated `nvim-pack-lock.json` after successful testing. On Neovim 0.12, update plugins with `:lua vim.pack.update()`; inspect them with `:lua vim.print(vim.pack.get())`; remove one with `:lua vim.pack.del({'plugin-name'})` after deleting its declaration. The `:packupdate` and `:packdel` Ex commands are not available in all Neovim versions (including 0.12.4). No lockfile is supplied because plugins have not been resolved in a running Neovim instance.

Optional Mason: `NVIM_USE_MASON=1 NVIM_APPNAME=neovim-native nvim`. Use `:Mason` to install servers. Node-based servers require Node on PATH; launch from an NVM-initialised shell if applicable.

## Changes

Native package management replaces lazy.nvim. Blink uses native snippets and the Lua fuzzy matcher (no Rust build required). fzf-lua replaces Telescope; Overseer replaces compiler.nvim (task templates may need project-specific configuration). Existing buffer, diagnostic and LSP shortcuts are retained; NvimTree is replaced by Oil (`\\t` opens the file explorer). `\\r` opens the task picker; `\\rf` toggles the task list. Catppuccin, Barbar, Lualine, Neogit, Diffview, Gitsigns, Which-key and Typst Preview remain. Tree-sitter manager remains, but automatic parser installation is disabled. Oil edits the filesystem as a buffer: use `Enter` to open, edit filenames as text, and `:w` to apply changes.

Language servers: pyright, clangd, vtsls, zls, lua_ls, gopls, rust_analyzer, jdtls, csharp_ls. Java and other project-specific servers may need additional setup.

## Validation

This is an initial migration, not a runtime-tested release. Run `:checkhealth`, test completion, task execution, parser installation and LSP attachment before replacing your existing configuration. Plugin APIs and versions need verification against the installed versions.

## Windows

For an isolated test in PowerShell:

```powershell
git clone https://github.com/Jonte-P/neovim-native "$env:LOCALAPPDATA\neovim-native"
$env:NVIM_APPNAME = 'neovim-native'
nvim
```

Verify the active config using `:lua print(vim.fn.stdpath('config'))`. It must point to `neovim-native`, not `nvim`. Native terminal Neovim does not need a `guifont` option; a `Vim:Unknown font` error usually comes from an existing GUI-oriented font setting in the startup configuration.
