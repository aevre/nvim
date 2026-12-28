# Features, Dependencies, and Troubleshooting

[English](configuration.md) | [简体中文](configuration.zh-CN.md)

[Back to README](../README.md) · [Keymaps](keymaps.md) · [Toolchain](toolchain.md) · [Local Libraries](lib/libraries.md)

## Plugin Loading and Features

Lazy imports `plugins` and the `coding`, `colorschemes`, `deps`, `editor`, `highlight`, `lsp`, `qol`, and `ui` categories. Use `:Lazy` to view plugin status.

| Feature                            | Current implementation and trigger                                                                                                                                                        |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Search                             | fzf-lua loads at startup and provides file, grep, Git, LSP, and custom sources                                                                                                            |
| File browsing                      | Oil loads at startup and takes over as the default explorer; mini.files is triggered by `<leader>e`; Oil diagnostics and Git extensions load for the `oil` filetype                       |
| Completion                         | blink.cmp loads on `InsertEnter` / `CmdlineEnter`, using LSP, native `vim.snippet`, path, buffer, ripgrep, and Minuet sources                                                             |
| Snippets                           | Native `vim.snippet` + friendly-snippets, plus VSCode-style snippets from `snippets/`                                                                                                     |
| Editing                            | blink.pairs, mini.ai/jump/move/splitjoin/surround, ts-comments, and ts-autotag mostly load on `BufEdit`; Dial provides increment/decrement operations                                     |
| Navigation                         | Flash loads on `VeryLazy`; Treesitter textobjects load on `BufEdit`                                                                                                                       |
| Formatting and linting             | Conform and nvim-lint load on `BufEdit`, with tool associations supplied by toolchain                                                                                                     |
| Git                                | mini.git and mini.diff load on `BufEdit`; CodeDiff loads through commands/keymaps; Lazygit uses a local terminal wrapper                                                                  |
| Outline and documentation comments | Aerial loads through `<leader>cs`; Neogen loads through commands/keymaps                                                                                                                  |
| Sessions                           | session.nvim loads on `BufReadPre`; autosave is enabled, automatic restoration and saving on session switch are disabled; keymaps restore, select, or save sessions                       |
| Search and replace                 | grug-far loads through commands/keymaps                                                                                                                                                   |
| UI                                 | Alpha loads on `VimEnter`, Heirline on `UIEnter`; Incline, indent guides, and Treesitter context load on `BufEdit`                                                                        |
| Messages and diagnostics           | `lib.cmdline` and `lib.notify` handle command-line UI, messages, notifications, and LSP progress at startup; tiny-inline-diagnostic loads on `LspAttach` and disables native virtual text |
| Other                              | Which-key loads on `VeryLazy`; Yanky and Screenkey are triggered by keymaps; WakaTime loads on `BufEdit`                                                                                  |
| HTTP                               | nvim-http-client loads through `VeryLazy`, `http/rest`, or keymaps; it searches upward for `http-client.env.json`                                                                         |
| AI                                 | Luma loads from the local `~/Projects/lib/luma.nvim` checkout on `BufReadPost`; Minuet is a dependency of blink.cmp                                                                       |

Explicitly disabled specs: persistence.nvim, noice.nvim, nvim-notify, refactoring.nvim, mini.pairs, rainbow-delimiters.nvim, tiny-cmdline.nvim, transparent.nvim, mini.clue, neoscroll.nvim, snacks.nvim, and treesitter-parser-registry. `lspconfig.lua` returns an empty table; LSP is currently configured without the nvim-lspconfig plugin. Transparency comes from the local theme module and is unrelated to the disabled transparent.nvim.

`lib.cmdline` enables the command-line popup, message and search views, and the NUI popup menu. `lib.notify` routes matching save confirmations (`saved …`, `written`, or `已写入`) to its Fidget view. Other `vim.notify()` and `msg.show.*` messages go to regular notifications. `<leader>n` opens notification history and `<leader>fn` opens Fidget history. [Command line](lib/cmdline.md) · [Notifications](lib/notify.md)

## Project Configuration

Keep project-specific Neovim settings in a `.nvim/` directory at the project root. Heirline searches upward from each buffer's file for the nearest `.nvim/` and looks for `tab-labels.jsonc` first, followed by `tab-labels.json`. Both files support `//` line comments and `/* ... */` block comments. Buffers with no applicable rule show their ordinary filename.

Save the following as `.nvim/tab-labels.jsonc` in a Next.js project.

```jsonc
{
  // Next.js App Router
  "**/app/**/page.tsx": "${dirname(1)}/${dirname} - page.tsx",
  "**/app/**/layout.tsx": "${dirname(1)}/${dirname} - layout.tsx",
  "**/app/**/loading.tsx": "${dirname(1)}/${dirname} - loading.tsx",
  "**/app/**/error.tsx": "${dirname(1)}/${dirname} - error.tsx",
  "**/app/**/not-found.tsx": "${dirname(1)}/${dirname} - not-found.tsx",
  "**/app/**/template.tsx": "${dirname(1)}/${dirname} - template.tsx",
  "**/app/**/default.tsx": "${dirname(1)}/${dirname} - default.tsx",
  "**/app/**/route.ts": "${dirname(1)}/${dirname} - route.ts",
}
```

Rule keys are project-relative globs matched by `vim.glob`. If multiple rules match, Heirline uses the first glob in lexicographic order. `${dirname}` expands to the immediate parent directory name. `${dirname(1)}` expands to the next directory up, and larger indices continue upward. For example, `src/app/dashboard/settings/page.tsx` appears as `dashboard/settings - page.tsx`. Saving the rule file in Neovim or returning focus to Neovim reloads the configuration.

### Project Tasks

Use `:Task` to run a task from `.nvim/tasks.json` and `:TaskOutput` to inspect a background run. See [Project Tasks](lib/task.md) for configuration and custom actions.

## Actual Toolchain Behavior

LSP uses `lsp/<name>.lua` and `vim.lsp.enable()`. Language specs are read when a filetype is opened. Servers with a Mason name mapping are enabled only if the corresponding Mason package is installed; names without a mapping pass this check directly. Having a server with the same name in PATH does not bypass the Mason requirement for mapped servers. Servers must also meet their own filetype, root, and command requirements.

Mason refreshes its registry and installs missing packages on `VeryLazy`; after a successful installation, it retries LSP for buffers that are already open. The current custom `config` uses the Mason registry directly and does not call mason-lspconfig's `setup()`. Java uses native `vim.lsp` with multi-module/single-module root markers, shared JDTLS cache configuration, and a distinct hashed `-data` workspace per project. `JDTLS_JVM_ARGS` accepts space-separated JVM arguments. `nvim-jdtls` is not installed; Java debugging, test discovery, classfile buffers, and extended refactorings require separate java-debug/vscode-java-test integration.

Conform's `<leader>cf` formats asynchronously, with a default timeout configured to 3000ms and LSP fallback allowed. No `format_on_save` is configured. Web formatters are filtered for availability and run in their declared order, `prettier → biome → oxfmt`; this is not a strict choice of just one of the three. Python similarly declares `ruff_format → isort → yapf`, and Go declares `goimports → gofumpt`.

nvim-lint registers callbacks with a 100ms debounce on `BufReadPost`, `BufWritePost`, and `InsertLeave`. ESLint and Oxlint must satisfy the configuration file requirements in their tool specs. The React filetypes for JavaScript/TypeScript are excluded from these two CLI lint mappings, though LSP may still provide diagnostics.

Treesitter uses the `main` branch and loads on `BufReadPre`, `BufNewFile`, or `VeryLazy`. Startup callbacks are registered for filetypes listed by the Treesitter specifications. The buffer's main parser starts if available, before any missing parsers and dependencies are installed. After successful installation, buffers that still match and have not started get one more startup attempt. Failures are reported once per parser without stopping existing highlighting. Successful startup sets the buffer's Treesitter indentation expression. Standalone CSS and HTML files do not start Treesitter automatically. The Vue spec additionally declares CSS/SCSS parsers.

Debugging uses the toolchain's DAP specs and adds only `nvim-dap` plus `nvim-dap-view`; GDB 14.1+ is provided by the system, while Delve, debugpy, and JS debug adapter packages are selected per filetype. See [Toolchain Configuration](toolchain.md#debugging) for adapter behavior, launch.json support, limitations, and tests.

## Integrations You Need to Prepare Yourself

| Tool or configuration          | Use case                                                                                                                                                 |
| ------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `lazygit`                      | `<leader>gg`                                                                                                                                             |
| `rmpc`                         | `<leader>tm` music terminal                                                                                                                              |
| `zoxide`                       | fzf's directory history entry                                                                                                                            |
| `gh` and GitHub authentication | GitHub issue / PR queries                                                                                                                                |
| `curl`                         | External requests required by HTTP/API plugins                                                                                                           |
| `rustfmt`                      | Rust formatting; currently has no Mason name mapping and is usually installed through rustup                                                             |
| Dart SDK                       | `dartls` invokes `dart language-server`; no Mason mapping                                                                                                |
| Qt/QML environment             | `qmlls` and the Qt tools required by the project                                                                                                         |
| Input method commands          | The non-Windows branch checks `fcitx5-remote`, `fcitx-remote`, and `ibus` in order; if none is found, it warns and falls back to the fcitx5 command name |
| WakaTime account configuration | The WakaTime plugin is enabled; you need to complete authentication yourself                                                                             |
| `OPENROUTER_TOKEN`             | Minuet completion and Luma's OpenRouter model                                                                                                            |
| `TAVILY_TOKEN`                 | Luma web search                                                                                                                                          |

Minuet and Luma use OpenRouter's `nvidia/nemotron-3.5-lightning:free` model. Luma chat history is saved in `stdpath('cache')/luma-history`, with at most 15 entries. User-defined Luma tools live in separate `lua/plugins/qol/luma/tools/*.lua` modules, so prompts and behavior can be customized per tool; for example, the commit prompt is in `tools/commit.lua`. `tools/translate.lua` opens an independent one-shot translator: each submission uses only the translation prompt and current input, clears the prompt, and saves history under `luma-history/tools/translate` without touching the main chat. Press `m` to switch its model and `h` to inspect translation history. `tools/word_translate.lua` translates the word under the cursor or a visual selection. Set `model = "name"` in either tool module to choose a tool-specific default; `nil` follows the global model. Commit and Bash execution require explicit confirmation in those user tool modules.

## Filetypes and Theme

`after/ftplugin/` provides additional behavior for Vue, Oil, and mini.files. Local VSCode-style snippets are registered by `snippets/package.json`; blink.cmp loads them together with friendly-snippets and expands them through native `vim.snippet`.

`lua/config/filetype.lua` extends filename detection for shell dotfiles, Git configuration files, `Taskfile`, `Brewfile`, and other listed names, including their `.tmpl` and chezmoi-prefixed variants (such as `dot_zshrc` and `private_dot_zshrc.tmpl`).

Autocommands set `*.env` / `.env.*` to `sh`, `*.ejs` / `*.ejs.t` to `embedded_template`, and `*.code-snippets` to `json`. JSON/JSONC do not conceal text. Several special windows register `q` to close them and are hidden from the buffer list. On `FileType`, `c/r/o` are removed from `formatoptions`, disabling automatic comment formatting and continuation.

The theme gets its base colors from `lua/theme/palette.lua` (which bundles self-contained `tokyonight` and `catppuccin` dark/light presets so colors apply immediately after cloning, before Lazy installs plugins) and merges in `palette.json`. When `json = true` and `palette.json` is missing, startup automatically generates `palette.json` from the active preset (`preset = "tokyonight"` by default; switchable via `:ThemePreset [tokyonight|catppuccin]`), and falls back to normalized built-in presets if the file cannot be read; the default `variant = "auto"` follows `background` (or `palette.json`'s `mode` when present). When fed by Noctalia (`~/.config/noctalia/templates/nvim/`), the template passes Material roles (`primary`, `surface`, `on_surface`, `secondary`, `tertiary`, `error`, containers, outlines) plus `terminal_background` and `mode` while preserving the raw `primary` HEX, enforcing contrast targets (`>= 4.5:1` for text/syntax/interactive pairs) and avoiding byte-exact `terminal_background` collisions so opaque mode stays solid in Kitty. Transparency has one persisted state in `stdpath('data')/transparent`: terminals remove background highlights across editor, float, popup menu, statusline, and tabline surfaces (`NONE`) while keeping explicit selection/search/diff/diagnostic fills and borders, whereas Neovide keeps the theme background and switches between the configured `g.neovide_opacity` and `1.0`. `:TransparentToggle` updates the same state from either frontend, and SIGUSR1 reloads and applies it (`User ThemeApply` refreshes Heirline and external consumers).

## Troubleshooting

| Symptom                              | Checks                                                                                                                                                                                          |
| ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Startup or plugin installation fails | Check `:messages` and `:Lazy` logs; verify Git, network access, the Neovim version, and the build environment                                                                                   |
| Terminal or external command fails   | Check `:set shell?` and verify `zsh` / `nu`; then check whether the specific command is in PATH                                                                                                 |
| LSP does not attach                  | `:set ft?` → `<leader>cL` to confirm the declaration → `:Mason` to confirm the package → `<leader>cl` to inspect status → check root and cmd in `lsp/`; you can also run `:checkhealth vim.lsp` |
| Formatting does not run              | Use `:ConformInfo` to inspect current formatters, executables, and logs; confirm that project configuration meets the requirements; saving alone does not invoke Conform                        |
| Lint diagnostics are missing         | Check `:lua vim.print(require('lint').linters_by_ft[vim.bo.filetype])`, the configuration file requirements, and whether the CLI is executable                                                  |
| No Treesitter highlighting           | Confirm the parser/filetype in the language spec, then check `:messages` and `:checkhealth nvim-treesitter`; the first installation requires waiting                                            |
| Garbled icons or clipboard failure   | Use a Nerd Font and run `:checkhealth`; system clipboard synchronization is explicitly disabled over SSH                                                                                        |
| Keymaps differ from expectations     | Use `:verbose nmap <key>` / `:verbose imap <key>` to inspect the final definition and its source; lazy loading and LSP attachment can affect registration order                                 |
