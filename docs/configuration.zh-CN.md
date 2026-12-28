# 功能、依赖与排错

[English](configuration.md) | [简体中文](configuration.zh-CN.md)

[返回 README](../README.zh-CN.md) · [快捷键](keymaps.zh-CN.md) · [工具链](toolchain.zh-CN.md) · [本地库](lib/libraries.zh-CN.md)

## 插件加载与功能

Lazy 导入 `plugins` 以及 `coding`、`colorschemes`、`deps`、`editor`、`highlight`、`lsp`、`qol`、`ui` 分类。使用 `:Lazy` 查看插件状态。

| 功能         | 当前实现与触发                                                                                                                                 |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| 搜索         | fzf-lua 启动加载，提供文件、grep、Git、LSP 与自定义 source                                                                                     |
| 文件浏览     | Oil 启动加载并接管默认 explorer；mini.files 由 `<leader>e` 触发；Oil 诊断与 Git 扩展按 `oil` filetype 加载                                     |
| 补全         | blink.cmp 在 `InsertEnter` / `CmdlineEnter` 加载，使用 LSP、原生 `vim.snippet`、path、buffer、ripgrep、Minuet 源                               |
| 片段         | 原生 `vim.snippet` + friendly-snippets，另加载 `snippets/` 中的 VSCode 格式片段                                                                |
| 编辑         | blink.pairs、mini.ai/jump/move/splitjoin/surround、ts-comments、ts-autotag 多在 `BufEdit` 加载；Dial 提供增减操作                              |
| 跳转         | Flash 在 `VeryLazy` 加载；Treesitter textobjects 在 `BufEdit` 加载                                                                             |
| 格式化与检查 | Conform、nvim-lint 在 `BufEdit` 加载，工具关联由 toolchain 提供                                                                                |
| Git          | mini.git 与 mini.diff 在 `BufEdit` 加载；CodeDiff 通过命令/快捷键加载；Lazygit 使用本地终端封装                                                |
| 大纲与注释   | Aerial 通过 `<leader>cs` 加载；Neogen 通过命令/快捷键加载                                                                                      |
| 会话         | session.nvim 在 `BufReadPre` 加载；启用自动保存，关闭自动恢复与切换会话时保存；提供恢复、选择和手动保存键位                                    |
| 搜索替换     | grug-far 通过命令/快捷键加载                                                                                                                   |
| UI           | Alpha 在 `VimEnter`，Heirline 在 `UIEnter`；Incline、缩进线、Treesitter context 在 `BufEdit`                                                   |
| 消息与诊断   | `lib.cmdline` 与 `lib.notify` 在启动时接管命令行、消息界面、通知和 LSP 进度；tiny-inline-diagnostic 在 `LspAttach` 加载并关闭原生 virtual text |
| 其他         | Which-key 在 `VeryLazy`，Yanky 和 Screenkey 由键位触发；WakaTime 在 `BufEdit`                                                                  |
| HTTP         | nvim-http-client 通过 `VeryLazy`、`http/rest` 或快捷键加载；向上查找 `http-client.env.json`                                                    |
| AI           | Luma 在 `BufReadPost` 从本地 `~/Projects/lib/luma.nvim` 加载；Minuet 是 blink.cmp 的依赖                                                       |

明确禁用的 spec：persistence.nvim、noice.nvim、nvim-notify、refactoring.nvim、mini.pairs、rainbow-delimiters.nvim、tiny-cmdline.nvim、transparent.nvim、mini.clue、neoscroll.nvim、snacks.nvim、treesitter-parser-registry。`lspconfig.lua` 返回空表，当前不使用 nvim-lspconfig 插件配置 LSP。透明效果来自本地主题模块，与禁用的 transparent.nvim 无关。

`lib.cmdline` 启用命令行弹窗、消息与搜索视图，以及 NUI 补全菜单。`lib.notify` 将匹配 `saved …`、`written` 或 `已写入` 的保存确认发往内置 Fidget 视图，其余 `vim.notify()` 与 `msg.show.*` 消息进入常规通知。`<leader>n` 查看通知历史，`<leader>fn` 查看 Fidget 历史。[命令行](lib/cmdline.zh-CN.md) · [通知](lib/notify.zh-CN.md)

## 项目配置

项目级 Neovim 配置放在项目根目录的 `.nvim/` 下。Heirline 从缓冲区文件所在目录向上查找最近的 `.nvim/`，优先读取 `tab-labels.jsonc`，也支持原有的 `tab-labels.json`。两种文件都支持 `//` 行注释和 `/* ... */` 块注释。没有配置文件或规则未命中时，标签栏显示普通文件名。

把下面的内容保存为 Next.js 项目中的 `.nvim/tab-labels.jsonc`。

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

规则的键是相对项目根目录的 glob，由 Neovim 的 `vim.glob` 匹配。多个规则命中时，使用 glob 按字典序排列后的第一条。`${dirname}` 展开为文件的父目录名，`${dirname(1)}` 为上两级目录名，数字可继续增加。`src/app/dashboard/settings/page.tsx` 会显示为 `dashboard/settings - page.tsx`。在 Neovim 中保存规则文件或切回 Neovim 时会重新读取配置。

### 项目任务

使用 `:Task` 运行 `.nvim/tasks.json` 中的任务，使用 `:TaskOutput` 查看后台任务的输出。配置与自定义 action 见[项目任务](lib/task.zh-CN.md)。

## 工具链的实际行为

LSP 使用 `lsp/<名称>.lua` 和 `vim.lsp.enable()`。打开 filetype 时读取语言规格；有 Mason 名称映射的服务只有在对应 Mason 包已安装时才会启用，没有映射的名称直接通过这一检查。PATH 中存在同名服务并不能绕过已映射服务的 Mason 门槛。服务还需满足自身 filetype、root 和命令条件。

Mason 在 `VeryLazy` 刷新注册表并安装缺失包；安装成功后重新尝试已打开 buffer 的 LSP。当前自定义 `config` 直接使用 Mason registry，并未调用 mason-lspconfig 的 `setup()`。Java 使用原生 `vim.lsp`，包含多模块/单模块 root markers、共享 JDTLS cache configuration，以及按项目绝对路径散列的独立 `-data` workspace；`JDTLS_JVM_ARGS` 接受以空格分隔的 JVM 参数。不再安装 `nvim-jdtls`；Java 调试、测试发现、classfile buffer 和扩展重构仍需另行接入 java-debug/vscode-java-test。

Conform 的 `<leader>cf` 异步格式化，默认超时配置为 3000ms，允许 LSP fallback。没有设置 `format_on_save`。Web formatter 按 `prettier → biome → oxfmt` 的声明顺序筛选并执行可用项，不是严格三选一；Python 同样声明了 `ruff_format → isort → yapf`，Go 为 `goimports → gofumpt`。

nvim-lint 在 `BufReadPost`、`BufWritePost`、`InsertLeave` 上注册 100ms 防抖回调。ESLint 与 Oxlint 需满足工具规格中的配置文件条件；JavaScript/TypeScript 的 React filetype 被排除在这两项 CLI lint 映射之外，但 LSP 仍可能提供诊断。

Treesitter 使用 `main` 分支，在 `BufReadPre`、`BufNewFile` 或 `VeryLazy` 加载。启动回调只注册给 Treesitter 规格列出的 filetype。先尝试启动当前 buffer 的主 parser，再安装缺失的 parser 和依赖。安装成功后，对仍已加载、filetype 未变且尚未启动的相关 buffer 补启动一次。失败按 parser 只提示一次，不影响已启动的高亮。启动成功后设置该 buffer 的 Treesitter 缩进表达式。独立的 CSS/HTML 文件未配置 Treesitter 自动启动；Vue 规格额外声明了 CSS/SCSS parser。

调试使用工具链中的 DAP 规格，仅增加 `nvim-dap` 和 `nvim-dap-view`；GDB 14.1+ 由系统提供，Delve、debugpy 和 JS 调试适配器按 filetype 选择 Mason 包。适配器行为、launch.json 支持、限制和测试见[工具链配置](toolchain.zh-CN.md#调试)。

## 需要自行准备的集成

| 工具或配置          | 使用场景                                                                                            |
| ------------------- | --------------------------------------------------------------------------------------------------- |
| `lazygit`           | `<leader>gg`                                                                                        |
| `rmpc`              | `<leader>tm` 音乐终端                                                                               |
| `zoxide`            | fzf 的目录历史入口                                                                                  |
| `gh` 与 GitHub 登录 | GitHub issue / PR 查询                                                                              |
| `curl`              | HTTP/API 相关插件所需的外部请求环境                                                                 |
| `rustfmt`           | Rust 格式化，当前没有 Mason 名称映射，通常通过 rustup 安装                                          |
| Dart SDK            | `dartls` 调用 `dart language-server`，没有 Mason 映射                                               |
| Qt/QML 环境         | `qmlls` 及项目所需 Qt 工具                                                                          |
| 输入法命令          | 非 Windows 分支依次检测 `fcitx5-remote`、`fcitx-remote`、`ibus`；未找到会警告并回退到 fcitx5 命令名 |
| WakaTime 账户配置   | 已启用 WakaTime 插件，需要自行完成认证                                                              |
| `OPENROUTER_TOKEN`  | Minuet 补全及 Luma 的 OpenRouter 模型                                                               |
| `TAVILY_TOKEN`      | Luma 网页搜索                                                                                       |

Minuet 和 Luma 使用 OpenRouter 的 `nvidia/nemotron-3.5-lightning:free` 模型。Luma 聊天历史保存于 `stdpath('cache')/luma-history`，最多保留 15 条。用户定义的 Luma 工具按 `lua/plugins/qol/luma/tools/*.lua` 分模块保存，可分别修改提示词和行为，例如提交信息提示词位于 `tools/commit.lua`。`tools/translate.lua` 打开独立的一次性翻译窗口：每次提交只发送翻译提示词和当前输入，随后清空输入，并将历史保存到 `luma-history/tools/translate`，不会修改主 Chat。窗口内按 `m` 切换模型，按 `h` 查看翻译历史。`tools/word_translate.lua` 翻译光标下单词或可视选区。可在任一工具模块中设置 `model = "模型名"` 作为工具默认模型；`nil` 表示跟随全局模型。提交和 Bash 执行仍在对应用户工具模块中要求显式确认。

## 文件类型与主题

`after/ftplugin/` 为 Vue、Oil、mini.files 提供补充行为。本地 VSCode 格式片段由 `snippets/package.json` 注册；blink.cmp 会将其与 friendly-snippets 一同加载，并通过原生 `vim.snippet` 展开。

`lua/config/filetype.lua` 为 Shell dotfile、Git 配置文件、`Taskfile`、`Brewfile` 等列出的文件名补充类型检测，同时识别对应的 `.tmpl` 和 chezmoi 前缀变体，例如 `dot_zshrc`、`private_dot_zshrc.tmpl`。

自动命令将 `*.env` / `.env.*` 设为 `sh`，`*.ejs` / `*.ejs.t` 设为 `embedded_template`，`*.code-snippets` 设为 `json`。JSON/JSONC 不隐藏文本；多个特殊窗口注册 `q` 关闭并从 buffer 列表隐藏。`FileType` 时移除 `formatoptions` 的 `c/r/o`，关闭注释自动排版和续写。

主题从 `lua/theme/palette.lua` 取得基础颜色（内置完整的 `tokyonight` 与 `catppuccin` 深/浅预设，配置刚 clone 完无需等待 Lazy 下载插件即可立即生效），并合并 `palette.json`。当 `json = true` 且缺少 `palette.json` 时，启动会自动按当前预设生成 `palette.json`（默认 `preset = "tokyonight"`，可用 `:ThemePreset [tokyonight|catppuccin]` 切换并重写），若文件不可读仍回退到规范化内置预设；默认 `variant = "auto"` 跟随 `background`（存在单模式 `mode` 字段时以对应模式为基准）。由 Noctalia（`~/.config/noctalia/templates/nvim/`）驱动时，模板传入 Material 角色（`primary`、`surface`、`on_surface`、`secondary`、`tertiary`、`error`、容器/边框色）以及 `terminal_background` 和 `mode`，在保留原始 `primary` HEX 的同时对正文、语法和交互配对执行对比度校准（`>= 4.5:1`），并避开与 `terminal_background` 完全逐字节相等以保证 Kitty 下不透明模式生效。透明状态统一由 `stdpath('data')/transparent` 标记文件持久化：终端透明模式下将编辑区、浮窗、补全菜单、状态栏与标签栏底面设为 `NONE`，保留选区/搜索/diff/诊断底色及边框边界，Neovide 则保留主题背景色并在配置的 `g.neovide_opacity` 与 `1.0` 之间切换。`:TransparentToggle` 无论在哪个前端执行都会更新同一状态；SIGUSR1 会重新读取并触发 `User ThemeApply` 刷新 Heirline 与相关消费者。

## 排错

| 现象                 | 检查步骤                                                                                                                                |
| -------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| 启动或插件安装失败   | `:messages`、`:Lazy` 日志；确认 Git、网络、Neovim 版本及构建环境                                                                        |
| 终端或外部命令失败   | `:set shell?`，确认 `zsh` / `nu`；再检查具体命令是否在 PATH                                                                             |
| LSP 未连接           | `:set ft?` → `<leader>cL` 确认声明 → `:Mason` 确认包 → `<leader>cl` 查看状态 → 检查 `lsp/` root 与 cmd；也可运行 `:checkhealth vim.lsp` |
| 格式化未执行         | `:ConformInfo` 查看当前 formatter、可执行文件与日志；确认项目配置满足条件；保存本身不会调用 Conform                                     |
| lint 缺失            | 查看 `:lua vim.print(require('lint').linters_by_ft[vim.bo.filetype])`，检查配置文件条件和 CLI 是否可执行                                |
| Treesitter 无高亮    | 确认语言规格的 parser/filetype，再查看 `:messages` 和 `:checkhealth nvim-treesitter`；首次安装需等待                                    |
| 图标乱码或剪贴板失败 | 使用 Nerd Font，执行 `:checkhealth`；SSH 下系统剪贴板同步本来就被关闭                                                                   |
| 键位与预期不同       | `:verbose nmap <键>` / `:verbose imap <键>` 查看最终定义与来源；注意延迟加载和 LSP attach 会影响注册顺序                                |
