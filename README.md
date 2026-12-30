# neovim-native

These are my modernised Neovim dotfiles, based on [neovim-files](https://github.com/Jonte-P/neovim-files). They use Neovim's built-in `vim.pack` rather than a third-party plugin manager.

## Requirements

Neovim **0.12+**, Git, and a Nerd Font of your choice (if you want icons).

* **Git** is needed for native plugin installation and updates.
* **A Nerd Font** displays the icons in Oil and other plugins. Choose a Nerd Font in your terminal, or set a suitable `guifont` in a GUI such as nvim-qt.
* **Node.js/npm** is useful for some language servers and is required for JavaScript/TypeScript debugging, but is not needed to start Neovim.
* **Language servers** can be installed with Mason (`:Mason`) or your system package manager. Mason is enabled by default but doesn't automatically install servers.
* **fzf** and **ripgrep (`rg`)** are recommended for `fzf-lua` search functions.
* **Prettier** (for JavaScript/TypeScript/web formats) and **StyLua** (for Lua) are optional external formatters for Conform. Use your project's local Prettier when available, or install a formatter on PATH. Formatting can also fall back to LSP where supported.
* **Node.js 22.6+** is needed for the TypeScript test runner's `--experimental-strip-types` flag. Only erasable TS syntax is supported; prefer project tasks/tsx for more complex TS programs.
* **Tree-sitter CLI and a C compiler** are only needed if you choose to build Tree-sitter parsers. The manager does not install any parsers automatically.

## Configuration and keybindings

* The global leader is **backslash** (`\`); the local leader is **space**.
* **`\t`** toggles a **32-column left Oil sidebar**, and **`\o`** opens [oil.nvim](https://github.com/stevearc/oil.nvim) normally in the current window. Pressing `Enter` on a directory navigates within the sidebar, while pressing `Enter` on a file opens it in an editor pane. Press `-` to navigate to the parent directory. When the first file replaces an untouched startup `[No Name]` buffer, that empty buffer is cleaned up automatically. Other buffers are preserved. Edit filenames and press `:w` to apply changes. `g?` displays Oil help. The sidebar is managed per tab, and will not close while it contains unsaved filesystem edits.
* **fzf-lua**: `\ff` finds files, `\fg` live-greps text, `\fb` lists buffers, `\fh` searches help tags, `\fr` opens recent files, `\fw` greps the word under the cursor, `\fd` shows document diagnostics, and `\\` (leader twice) resumes the last picker.
* **`\r`** opens an Overseer task picker and **`\rf`** toggles the task list.
* **`\F`** formats the current file/selection with Conform; no automatic formatting on save.
* **`\xx`** toggles project diagnostics and **`\xb`** toggles current-buffer diagnostics with Trouble.
* **`\rt`** runs the current JavaScript or TypeScript test file using Node's built-in `node --test` runner. Use Overseer (`\r` and `\rf`) for general script execution, including tasks that read terminal input.
* **DAP debugger**: `\db` toggle breakpoint, `\dc` start/continue, `\dn` step over, `\di` step into, `\do` step out, `\du` toggle debug UI, `\dq` terminate, and `\de` evaluate expression.
* **Which-key** displays available keybindings.
* **blink.cmp** provides completion with native `vim.snippet`, friendly-snippets, and custom JS/TS/Lua snippets. Documentation appears 350 ms after selecting a completion item, where available.
* **Catppuccin**, **Barbar**, **Lualine**, **Gitsigns**, **Neogit**, and **Typst Preview** are retained.
* **UI layout:** Lualine shows mode, Git branch and diff in a slim editor winbar, and filename/path, errors/warnings, active LSP, filetype and cursor position in the bottom statusline. Oil's sidebar has no winbar. Barbar hides automatically when only one buffer is listed, retains file icons, modified and diagnostic indicators, and has no ordinary close buttons or animations. Active buffers receive a clear left marker; existing buffer shortcuts remain unchanged.
* Native `vim.lsp` is enabled for Pyright, clangd, vtsls, zls, lua_ls, gopls, rust_analyzer, jdtls, and csharp_ls. The corresponding executables must be available on PATH.
* The Tree-sitter manager is installed but doesn't automatically build parsers.

## Buffers and tabpages

Use **buffers** for open files, **windows** for splits (including the Oil sidebar), and native **tabpages** for separate layouts rather than one tab per file. For example, keep coding/Oil in one tabpage, documentation in another, and a DAP/terminal layout in a third. Nothing is created automatically: this is an optional way to organize your session.

* `:tabnew` creates another tabpage, and `:tabclose` closes the current one.
* `gt` and `gT` move between tabpages. `:tabs` lists them.
* `\\fb` searches buffers using fzf-lua; the existing Alt-number and buffer shortcuts still work.
* Barbar shows the file bufferline only when more than one eligible buffer is open. Mouse clicks still switch buffers, but close buttons are hidden; use `Alt+c` or `:BufferClose` to close one.

The appearance is defined in `lua/config/ui.lua`, using the existing Catppuccin palette. The two-level Lualine layout is inspired by the screenshot, not intended as a pixel-for-pixel reproduction.

## Snippets and completion

[blink.cmp](https://github.com/Saghen/blink.cmp) uses Neovim's built-in `vim.snippet` engine. It loads [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) and the custom VS Code-compatible snippet definitions from `snippets/`. No LuaSnip installation or Tree-sitter CLI is required.

* **JavaScript** (`javascript.json`): `afn` (async arrow function), `tryc` (try/catch), `ntest` (Node.js test), `rlquestion` (terminal readline), `eclass` (exported class).
* **TypeScript** (`typescript.json`): `tfn` (typed function), `talias` (type), `tinterface` (interface), `tasync` (async function), `tntest` (test).
* **Lua** (`lua.json`): `lmod` (module), `lfn` (local function), `lpcall` (error handling), `lkeymap` (keymap), `lautocmd` (autocommand).

Type a prefix in insert mode and select its snippet from the blink completion menu. **Enter** accepts the selected completion; **Tab / Shift+Tab** navigate snippet placeholders (and continue to select menu candidates when the completion menu is open). **Ctrl+Space** opens completion or documentation. Documentation is shown automatically after **350 ms** when a candidate provides it; not all snippet entries offer a separate documentation preview, but their expansion is available upon acceptance.

The `snippets/package.json` file maps each language to its JSON file. Edit these files to add personal snippets, using standard VS Code snippet syntax (`$1`, `${1:placeholder}`, `$0`). Keep JSON valid. The search directory uses `vim.fn.stdpath('config')`, so it works on both Windows and Linux, including when using `NVIM_APPNAME`.

## Node.js tests and persistent undo

* **`\rt`** (or `:RunCurrentTest`) runs the currently open JS/TS test file with Node's `node --test` in a native terminal; it does not run the entire project's tests. Use an npm/Overseer task for a whole-suite run.
* **Persistent undo** is enabled using Neovim's `undofile` option, storing history in its normal state directory (not Git). Newly opened splits appear below/right; the sign column remains visible.

## Running code with Overseer

Open and save a standalone source file, then use `:OverseerRun` (or `\r`) and choose **Run current file**. This configuration supplies a task template for **Python, JavaScript (Node.js), Lua, Go, POSIX shell and PowerShell**. The interpreter must be installed and on PATH. Use `:OverseerToggle` or `\rf` to inspect tasks and output. For projects, Overseer also discovers supported project tasks such as npm and Cargo. If no task is available, check `:checkhealth overseer` and make sure you have opened a supported filetype. TypeScript requires a project-specific runner such as tsx and is not included in the standalone template.

## Formatting and interactive execution

Formatting is manual: press `\F` or use `:lua require('conform').format({ async = true, lsp_format = 'fallback' })`. For JS/TS/JSON/HTML/CSS/Markdown and similar files, Conform uses Prettier when found; for Lua it uses StyLua. External formatters are **not installed** by `vim.pack`. Check with `:ConformInfo`. No format-on-save is enabled.

For programs that read from standard input (for example, Node.js `readline`), use **Overseer**: run the desired task with `:OverseerRun` or `\r`, then open its terminal/output from the Overseer task list (`:OverseerToggle` or `\rf`). Enter terminal-input mode with `i` or `:startinsert` if needed. Overseer's terminal buffer can forward input to a running task; opening the task output after it has already finished will not restart the program. For more complex TypeScript execution use an npm/project task with `tsx`.

**To leave terminal-input mode and close the pane:** press **Ctrl+\\**, release the keys, then press **Ctrl+n**. Now you're in Normal mode and can type **`:q`** to close the terminal window. This also applies to the native terminal opened by `\rt`.

## Debugging JavaScript and TypeScript

This config includes [nvim-dap](https://github.com/mfussenegger/nvim-dap), [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui), and its required `nvim-nio` plugin. `vim.pack` installs these plugins, but the **external Node.js debug adapter** must be installed separately through Mason:

```vim
:MasonInstall js-debug-adapter
```

Open a saved JavaScript file within your project directory and run `:DapCheck` to verify Node.js and the adapter are available. Then press `\db` on a line to set a breakpoint and `\dc` to select **Launch current JavaScript file** or **Attach to Node.js process**. The DAP UI opens when a session begins and closes when it ends.

| Shortcut | Debug action |
| --- | --- |
| `\db` | Toggle breakpoint |
| `\dc` | Start or continue |
| `\dn` | Step over |
| `\di` | Step into |
| `\do` | Step out |
| `\du` | Toggle debugger UI |
| `\dq` | Terminate |
| `\de` | Evaluate expression under cursor or selection |

For standalone `.ts` files, **Launch current TypeScript file (Node type stripping)** runs Node with `--experimental-strip-types` and requires **Node 22.6+**. This only handles erasable TypeScript syntax. When debugging a compiled TypeScript project, `tsx` project, or a more complex npm application, use the project's debugging setup, source maps and an appropriate `.vscode/launch.json` instead. You can manually load compatible settings using `:DapLoadLaunchJson` from the project root (with `type: "pwa-node"`).

The launch configuration uses a TCP debug server started with `node` and the Mason-installed `dapDebugServer.js`, which avoids differences between Windows `.cmd` shims and Unix executables. It uses `integratedTerminal` for the launched process; the precise interactive console behaviour can vary with platform and adapter.

The debugger is intentionally configured **only for Node.js-based JavaScript/TypeScript**. Browser debugging and other languages can be added later if useful. For running code without debugging, use `\rt` for a current JS/TS test file or Overseer for general tasks.

## Plugin management

This configuration uses native `vim.pack` and does not wrap its update functionality.

* **Install:** add a repository to `lua/config/packages.lua`, then restart Neovim.
* **Update:** `:lua vim.pack.update()`.
* **Inspect:** `:lua vim.print(vim.pack.get())`.
* **Remove a plugin:** delete its declaration and associated setup code, restart, then run `:lua vim.pack.del({'plugin-name'})`.
* **Clean up unused plugins:** run **`:PackClean`**. This small, local convenience command shows the plugins that were *not registered by `vim.pack.add()` in the current session*, and asks for confirmation before removing them. It does not update plugins or touch unrelated plugin managers. Start a fresh Neovim session after editing the plugin list before cleaning.

Note: `:packupdate` and `:packdel` are not available in Neovim 0.12.4. Use the Lua API commands above.

Mason is installed automatically as a Neovim plugin. Use `:Mason` to open its interface, or `:MasonInstall vtsls lua-language-server` for JavaScript/TypeScript and Lua language servers. System-installed language servers are still supported. Mason installs external tools; native `vim.lsp` handles LSP configuration.

The `gh()` helper in `packages.lua` simply turns `owner/repo` into a GitHub URL. It is not a package manager.

Once plugins are installed, you can commit the generated `nvim-pack-lock.json` to keep Linux and Windows on the same plugin revisions. An actual lockfile is not included here until a successful runtime installation has resolved one.

## Screenshot

See the [original configuration](https://github.com/Jonte-P/neovim-files#screenshot) for an earlier screenshot. A screenshot of this new configuration can be added after testing.

## Installation

### Linux / macOS (replace the default configuration)

```bash
git clone https://github.com/Jonte-P/neovim-native ~/.config/nvim
nvim
```

To test it **alongside** an existing configuration instead:

```bash
git clone https://github.com/Jonte-P/neovim-native ~/.config/neovim-native
NVIM_APPNAME=neovim-native nvim
```

### Windows (PowerShell)

To use this as your **default** configuration:

```powershell
git clone https://github.com/Jonte-P/neovim-native "$env:LOCALAPPDATA\nvim"
nvim
```

For an independent test, clone into `$env:LOCALAPPDATA\neovim-native` and set `$env:NVIM_APPNAME = 'neovim-native'` before launching `nvim`.

If a config directory already exists, back it up or remove it first. Previous Neovim packages and caches may remain in separate data directories. For nvim-qt, configure a GUI font actually installed on Windows; the terminal's font is configured in the terminal itself.


### Neovim-Qt GUI font on Windows

The included `ginit.vim` sets **Cascadia Mono at 11 pt** for Neovim-Qt on Windows using the GUI's `:GuiFont!` command, with a `guifont` fallback. Unlike `init.lua`, this file runs after Neovim-Qt's GUI commands become available; terminal Neovim ignores it. The font must already be installed on Windows.

After pulling changes and restarting nvim-qt, check the selected font using `:GuiFont`. If it still displays `monospace:h11`, use `:scriptnames` and look for `ginit.vim` to confirm that the GUI actually sourced the file. Also run `:echo stdpath('config')` to confirm which configuration directory it loaded. This configuration is intended for `%LOCALAPPDATA%\\nvim\\ginit.vim` when using the default application name.


## Notes

This migration has been tested interactively on Windows and Linux but is still being refined. Run `:checkhealth` after installing the plugins, and test LSP attachment, completion, search and any Tree-sitter parsers you choose to install. Some project-specific language server and Overseer setup may still be necessary.
