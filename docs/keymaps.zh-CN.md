# 快捷键参考

[English](keymaps.md) | [简体中文](keymaps.zh-CN.md)

[返回 README](../README.zh-CN.md)

`<leader>` 和 `<localleader>` 都是空格。下表只记录本配置显式注册的映射；`n` 普通、`i` 插入、`x` 可视、`o` 操作符等待、`t` 终端、`c` 命令行、`s` 选择；`v` 表示可视及选择模式。未标注时为 `n`。组合缩写中的后缀共用前缀，例如 `<leader>wh/wj/wk/wl`。插件快捷键需要相应插件加载完成；部分功能还需要外部工具。

## 编辑与移动

| 按键                         | 模式      | 用途                                   |
| ---------------------------- | --------- | -------------------------------------- |
| `jk`                         | `i`       | 返回普通模式                           |
| `j` / `k`、`<Down>` / `<Up>` | `n,x`     | 按屏幕行上下移动（有计数时保持原动作） |
| `<A-h/j/k/l>`                | `i`       | 插入时移动光标                         |
| `<A-h/l>`                    | `c`       | 命令行左右移动                         |
| `<A-h/j/k/l>`                | `t`       | 终端中发送方向键                       |
| `<C-j>` / `<C-k>`            | `n,i,v`   | 下移 / 上移当前行或选区                |
| `gV`                         | `n`       | 重新选择最近改动、粘贴或复制的文本     |
| `g/`                         | `x`       | 在可视选区内搜索                       |
| `<` / `>`                    | `x`       | 缩进并保持选区                         |
| `gco` / `gcO`                | `n`       | 在下方 / 上方新增注释行                |
| `<Esc>`                      | `i,n,s`   | 退出并清除搜索高亮                     |
| `n` / `N`                    | `n,x,o`   | 按搜索方向跳到下一个 / 上一个结果      |
| `,`、`.`、`;`                | `i`       | 建立撤销断点                           |
| `<C-s>`                      | `i,x,n,s` | 保存文件                               |
| `<leader>ur`                 | `n`       | 清除高亮、更新 diff、重绘              |
| `<leader>K`                  | `n`       | 执行 `keywordprg`                      |

来源：[general.lua](../lua/config/keymaps/general.lua)。Neovim 0.12 的 `gra/gri/grn/grr/grt/grx/gO`、插入态 `<C-s>` 和 `an/in` 等内置映射会被删除。

## 文件、缓冲区、窗口与标签页

| 按键                           | 模式 | 用途                      |
| ------------------------------ | ---- | ------------------------- |
| `<leader>fs`                   | `n`  | 重新载入当前文件          |
| `<leader>fe`                   | `n`  | 修改当前工作目录          |
| `<S-h>` / `<S-l>`、`[b` / `]b` | `n`  | 上一个 / 下一个缓冲区     |
| `<leader>bb` / `` <leader>` `` | `n`  | 切换到另一个缓冲区        |
| `<leader>bD`                   | `n`  | 删除缓冲区及窗口          |
| `<leader>bd`                   | `n`  | 删除缓冲区                |
| `<leader>bo`                   | `n`  | 只保留当前缓冲区          |
| `<leader>wh/wj/wk/wl`          | `n`  | 移到左 / 下 / 上 / 右窗口 |
| `<leader>-` / `<leader>\|`     | `n`  | 下方水平 / 右侧垂直分屏   |
| `<leader>wd`                   | `n`  | 关闭当前窗口              |
| `<leader>+` / `<leader>_`      | `n`  | 增大 / 减小窗口高度       |
| `<leader>>` / `<leader><`      | `n`  | 增大 / 减小窗口宽度       |
| `<leader><tab><tab>`           | `n`  | 新建标签页                |
| `<leader><tab>[` / `]`         | `n`  | 上一个 / 下一个标签页     |
| `<leader><tab>d`               | `n`  | 关闭标签页                |
| `<leader><tab>f` / `l`         | `n`  | 第一个 / 最后一个标签页   |
| `<leader><tab>o`               | `n`  | 只保留当前标签页          |

来源：[file.lua](../lua/config/keymaps/file.lua)、[buffer.lua](../lua/config/keymaps/buffer.lua)、[window.lua](../lua/config/keymaps/window.lua)、[tab.lua](../lua/config/keymaps/tab.lua)。

窗口尺寸每次调整 2 行或列，可加计数倍增。`file.lua` 也将 `<leader>fn` 定义为新建文件，但启动加载的 fzf spec 将其复用于 Fidget 历史；新建空 buffer 可使用 `:enew`。

## 搜索、文件查找与替换

以下是 fzf-lua 的顶层 Lazy `keys`；该插件设置 `lazy = false`，随启动加载：

| 按键                                       | 模式  | 用途                                    |
| ------------------------------------------ | ----- | --------------------------------------- |
| `<leader><space>`、`<leader>ff`            | `n`   | 查找文件                                |
| `<leader>fc`                               | `n`   | 查找 Neovim 配置文件                    |
| `<leader>fr` / `<leader>fR`                | `n`   | 最近文件 / 当前目录最近文件             |
| `<leader>fb` / `<leader>,`；`<leader>fB`   | `n`   | 缓冲区；包括未加载的缓冲区              |
| `<leader>fg`                               | `n`   | Git 文件                                |
| `<leader>fz`                               | `n`   | zoxide                                  |
| `<leader>/`                                | `n`   | 实时 grep                               |
| `<leader>sw` / `<leader>sW`                | `n,x` | 搜索光标词 / WORD 或可视选择            |
| `<leader>sg` / `<leader>sG`                | `n`   | grep（native / 普通）                   |
| `<leader>sB` / `<leader>sb`                | `n`   | 项目 grep / 已加载缓冲区行（`lines()`） |
| `<leader>sr`                               | `n,x` | grug-far 搜索替换                       |
| `<leader>:`                                | `n`   | 命令历史                                |
| `<leader>s/`                               | `n`   | 搜索历史                                |
| `<leader>sC` / `<leader>sc`                | `n`   | 命令列表 / 命令历史                     |
| `<leader>sh` / `<leader>sH`                | `n`   | 帮助页 / 高亮组                         |
| `<leader>n` / `<leader>fn`                 | `n`   | 通知历史 / Fidget 历史                  |
| `<leader>cL`                               | `n`   | 语言配置                                |
| `<leader>sk`                               | `n`   | 查看键位                                |
| `<leader>sd` / `<leader>sD`                | `n`   | 工作区 / 当前文档诊断                   |
| `<leader>sq` / `<leader>sl`                | `n`   | quickfix / location list                |
| `<leader>su` / `<leader>sm`                | `n`   | undo 树 / marks                         |
| `<leader>sR`                               | `n`   | 恢复上次 fzf picker                     |
| `<leader>st`                               | `n`   | 查找 TODO/FIXME/NOTE/WARN               |
| `<leader>s"`                               | `n`   | 寄存器                                  |
| `<leader>sa` / `<leader>sj`                | `n`   | autocmd / jumps                         |
| `<leader>si` / `<leader>sM`                | `n`   | 图标 / man 页面                         |
| `<leader>uC`                               | `n`   | 选择配色                                |
| `<leader>gb` / `<leader>gs` / `<leader>gS` | `n`   | Git 分支 / 状态 / stash                 |
| `<leader>gf`                               | `n`   | 当前文件 Git 日志                       |
| `<leader>gd` / `<leader>gD`                | `n`   | diff hunks / 与 origin diff             |
| `<leader>gi` / `<leader>gI`                | `n`   | GitHub issue（open / all）              |
| `<leader>gp` / `<leader>gP`                | `n`   | GitHub PR（open / all）                 |

来源：[fzf.lua](../lua/plugins/qol/fzf.lua)、[grug-far.lua](../lua/plugins/qol/grug-far.lua)。选择器内的操作可通过 fzf-lua 帮助查看。

## 诊断与 LSP

| 按键                        | 模式  | 用途                                             |
| --------------------------- | ----- | ------------------------------------------------ |
| `<leader>cd`                | `n`   | 打开当前行诊断浮窗                               |
| `[d` / `]d`                 | `n`   | 上一个 / 下一个诊断                              |
| `[e` / `]e`                 | `n`   | 上一个 / 下一个错误                              |
| `[w` / `]w`                 | `n`   | 上一个 / 下一个警告                              |
| `<leader>cl`                | `n`   | LSP 信息选择器                                   |
| `gd` / `gD`                 | `n`   | 定义 / 声明                                      |
| `gr`                        | `n`   | 引用                                             |
| `gI`                        | `n`   | 实现                                             |
| `gy`                        | `n`   | 类型定义                                         |
| `K`                         | `n`   | 悬停文档                                         |
| `gK`                        | `n`   | 签名帮助（client 支持时）                        |
| `<leader>ca`                | `n,x` | Code Action                                      |
| `<leader>cr`                | `n`   | 符号重命名                                       |
| `<leader>cR`                | `n`   | `saveas` 新路径后删除旧文件，不是 LSP 文件重命名 |
| `<leader>ld`                | `n`   | 当前文档 LSP 诊断                                |
| `<leader>co`                | `n`   | 整理 imports                                     |
| `gai` / `gao`               | `n`   | incoming / outgoing calls                        |
| `<leader>ss` / `<leader>sS` | `n`   | 文档 / 工作区 symbols                            |
| `<leader>uh`                | `n`   | 切换 inlay hints（client 支持时）                |
| `<leader>cc`                | `n`   | 运行 codelens（client 支持时）                   |
| `<leader>cA`                | `n`   | Source Action                                    |

来源：[lsp.lua](../lua/config/lsp.lua)、[diagnostic.lua](../lua/config/keymaps/diagnostic.lua)。导航、重命名和 code action 等映射只为已连接 LSP 的缓冲区注册，最后一个客户端断开时移除。Hover、签名帮助、inlay hints 和 codelens 的映射在最后一个支持该功能的客户端断开时移除。

## 终端、Git、插件与会话

| 按键                          | 模式  | 用途                                       |
| ----------------------------- | ----- | ------------------------------------------ |
| `<leader>ts`                  | `n`   | 选择终端                                   |
| `<leader>tf`                  | `n`   | 切换浮动终端                               |
| `<leader>tk/tj/th/tl`         | `n`   | 切换上 / 下 / 左 / 右侧终端                |
| `<leader>tm`                  | `n`   | 浮动 `rmpc`                                |
| `<leader>gg`                  | `n`   | Lazygit                                    |
| `<leader>jj`                  | `n`   | 搜索 Jujutsu 改动文件                      |
| `<leader>jL` / `<leader>jl`   | `n`   | Jujutsu 日志 / 全历史视图（最多 1000 条）  |
| `<leader>jbc`                 | `n`   | 创建 Jujutsu bookmark                      |
| `<leader>jpb`                 | `n`   | 选择并推送一个本地 bookmark（含首次推送）  |
| `<leader>jpp`                 | `n`   | 按 Jujutsu 默认范围推送                    |
| `<leader>jpr` / `<leader>jpl` | `n`   | 打开当前 bookmark 的 PR / 先选择 bookmark  |
| `<leader>pu`                  | `n`   | 调用 `vim.pack.update()`（不是 Lazy 更新） |
| `jk`                          | `t`   | 本配置的终端窗口 / rmpc 返回普通模式       |
| `<leader>L`                   | `n`   | Lazy                                       |
| `<leader>qs` / `<leader>qS`   | `n`   | 恢复 / 选择会话                            |
| `<leader>ql`                  | `n`   | 恢复最近会话                               |
| `<leader>qw`                  | `n`   | 保存当前会话（`SessionSave`）              |
| `<leader>qd`                  | `n`   | 选择并删除会话                             |
| `<leader>qD`                  | `n`   | 删除当前活动会话                           |
| `<leader>qr`                  | `n`   | 重命名当前活动会话                         |
| `<leader>qR`                  | `n`   | 选择会话并重命名                           |
| `<leader>v`                   | `n,x` | Yank 历史                                  |
| `[y` / `]y`                   | `n`   | 循环 Yank 历史                             |
| `y`、`p`、`P`、`gp`、`gP`     | `n,x` | Yanky 复制与粘贴                           |
| `<leader>uk`                  | `n`   | 切换 Screenkey                             |
| `<leader>cm`                  | `n`   | Mason                                      |
| `<leader>cf`                  | `n`   | 格式化                                     |
| `<leader>cD`                  | `n`   | CodeDiff                                   |

Jujutsu 日常操作可以从 `<leader>jL` 进入：在目标 revision 上按 `p` 推送其 bookmark，按 `o` 打开 PR。刚创建的 bookmark 也可以从任意普通缓冲区用 `<leader>jpb` 选择并首次推送。

来源：[jj.lua](../lua/plugins/qol/jj.lua)、[terminal.lua](../lua/config/keymaps/terminal.lua)、[lazy.lua](../lua/config/lazy.lua)、[session.lua](../lua/plugins/qol/session.lua)、[yanky.lua](../lua/plugins/qol/yanky.lua)、[screenkey.lua](../lua/plugins/ui/screenkey.lua)、[mason.lua](../lua/plugins/lsp/mason.lua)、[formatter.lua](../lua/plugins/formatter.lua)、[codediff.lua](../lua/plugins/editor/codediff.lua)。这里配置的所有终端位置均使用 `jk` 退出终端模式。

## 项目任务

| 按键         | 模式 | 用途                              |
| ------------ | ---- | --------------------------------- |
| `<leader>tt` | `n`  | 选择并运行任务                    |
| `<leader>tc` | `n`  | 创建任务                          |
| `<leader>to` | `n`  | 查看任务输出                      |
| `<leader>tx` | `n`  | 选择要停止的任务                  |
| `<leader>td` | `n`  | 选择任务，清除该任务已结束的记录  |
| `<leader>tD` | `n`  | 清除当前项目所有已结束的记录      |
| `x` / `q`    | `n`  | 停止当前显示的任务 / 关闭输出窗口 |

[任务键位](../lua/config/keymaps/task.lua) · [任务文档](lib/task.zh-CN.md)

## 编码、补全与文本对象

| 按键                             | 模式    | 用途                                                       |
| -------------------------------- | ------- | ---------------------------------------------------------- |
| `<CR>`                           | `i`     | 接受补全，否则回退                                         |
| `<Tab>` / `<S-Tab>`              | `i`     | 下一个 / 上一个补全或 snippet 跳转                         |
| `<S-space>`                      | `i`     | 显示补全 / 文档                                            |
| `<C-h>`                          | `i`     | 隐藏 / 显示补全                                            |
| `<C-b>` / `<C-f>`                | `i`     | 补全文档向上 / 向下滚动                                    |
| `<A-1>`…`<A-0>`                  | `i`     | 接受第 1…10 项补全                                         |
| `s` / `S`                        | `n,x,o` | Flash 跳转 / Treesitter 跳转                               |
| `r`                              | `o`     | Flash remote                                               |
| `R`                              | `o,x`   | Treesitter 搜索                                            |
| `gl`                             | `n,x,o` | Flash 到行首                                               |
| `<C-Space>`                      | `n,o,x` | Treesitter 增量选择；再按 `<C-Space>` / `<BS>` 前进 / 后退 |
| `<C-s>`                          | `c`     | 切换 Flash 搜索                                            |
| `f` / `t`、`F` / `T`             | `n,x`   | 字符跳转：先压暗对应方向的搜索区域，再输入字符和标签       |
| `;` / `,`                        | `n,x`   | 同向 / 反向重复上次字符跳转                                |
| `;` / `,`                        | `o`     | 重复上次 Treesitter 移动的正向 / 反向动作                  |
| `]f` / `[f`、`]F` / `[F`         | `n,x,o` | 下一个 / 上一个函数起点或终点                              |
| `]c` / `[c`、`]C` / `[C`         | `n,x,o` | 下一个 / 上一个 class 起点或终点                           |
| `]a` / `[a`、`]A` / `[A`         | `n,x,o` | 下一个 / 上一个参数起点或终点                              |
| `]z`                             | `n,x,o` | 下一个 fold 点                                             |
| `]=` / `[=`、`]r` / `[r`         | `n`     | 下一个 / 上一个 assignment、return                         |
| `<leader>ma/mA`、`<leader>mf/mF` | `n`     | 与下一个 / 上一个参数或函数交换                            |
| `gsa`                            | `n,x`   | 添加环绕（普通模式后接动作）                               |
| `gsd` / `gsr`                    | `n`     | 删除 / 替换环绕                                            |
| `gsf` / `gsF` / `gsh`            | `n`     | 向右找 / 向左找 / 高亮环绕                                 |
| `<C-a>` / `<C-x>`                | `n,v`   | 增大 / 减小数字、日期、布尔值等                            |
| `g<C-a>` / `g<C-x>`              | `n,x`   | 对选区逐项增大 / 减小                                      |

来源：[blink-cmp.lua](../lua/plugins/coding/blink-cmp.lua)、[flash.lua](../lua/plugins/qol/flash.lua)、[treesitter-textobjects.lua](../lua/plugins/editor/treesitter-textobjects.lua)、[mini-surround.lua](../lua/plugins/editor/mini-surround.lua)、[dial.lua](../lua/plugins/editor/dial.lua)。普通和可视模式的字符跳转由 [jump.lua](../lua/plugins/qol/jump.lua) 提供；操作符等待模式下，Treesitter 仍包装 `f/F/t/T` 以支持重复移动。Blink 的表描述插入态显式键位；命令行补全另有配置，不能将整张表直接视为命令行映射。`mini-pairs` 已禁用。Treesitter 搜索与增量选择由 Flash 提供；命令行界面使用 cmdline.nvim，noice.nvim 和 tiny-cmdline.nvim 均已禁用。

[mini-ai.lua](../lua/plugins/editor/mini-ai.lua) 在 `x,o` 模式提供 `a/i`、`an/in`（下一个）、`al/il`（上一个）文本对象前缀，`g[/g]` 在 `n,x,o` 跳到对象左/右边界。自定义对象：`o` 块/条件/循环、`f` 函数、`c` 类、`a` 参数、`d` 数字、`e` 大小写词段、`g` 整个缓冲区、`u/U` 函数调用。例如 `dif` 删除函数内部、`yaa` 复制带分隔符的参数、`yag` 复制整个缓冲区；`ap/ip` 保留 mini.ai 的段落对象。启动时删除的内置 `an/in` 不妨碍 mini.ai 加载后重新注册。Treesitter 交换使用 `<leader>ma/mA` 交换下一个/上一个参数，使用 `<leader>mf/mF` 交换下一个/上一个函数。

[blink-pairs.lua](../lua/plugins/editor/blink-pairs.lua) 配置 `<C-b>` / `<C-S-b>` 包裹动作以移动闭合 / 开启括号（插入态，并启用命令行映射）；插入态 `<C-b>` 与 Blink 补全文档滚动重叠，实际优先级取决于注册顺序。

[Yanky](../lua/plugins/qol/yanky.lua) 还显式设置普通模式：`]p/]P`、`[p/[P` 在后/前粘贴并对齐缩进；`>p/<p`、`>P/<P` 在后/前粘贴并右/左缩进；`=p/=P` 在后/前粘贴并过滤。

[mini-diff.lua](../lua/plugins/ui/mini-diff.lua)：`gh/gH`（`n,x`）应用/重置 hunk，`gh`（`o`）为 hunk 文本对象。

生成注释 `<leader>cn`（`n`，[neogen.lua](../lua/plugins/coding/neogen.lua)）；切换代码大纲 `<leader>cs`（`n`，[aerial.lua](../lua/plugins/coding/aerial.lua)）。

## 文件浏览器与特殊窗口

| 按键                          | 模式                                  | 用途                                                   |
| ----------------------------- | ------------------------------------- | ------------------------------------------------------ |
| `-`                           | `n`                                   | 打开 Oil 父目录                                        |
| `g?`                          | Oil `n`                               | 帮助                                                   |
| `<CR>` / `\` / `\|` / `<C-t>` | Oil `n,v,o`                           | 当前项打开 / 水平 / 垂直 / 新标签页                    |
| `<C-r>` / `<C-p>`             | Oil `n,v,o`                           | 刷新 / 预览                                            |
| `<C-c>` / `-` / `q`           | Oil `n`                               | 关闭                                                   |
| `zh` / `gh`                   | Oil `n` / `n,v,o`                     | 切换隐藏文件可见性 / 自定义 dotfile 与 gitignored 过滤 |
| `` ` `` / `~`                 | Oil `n`                               | 切换到目录 / tab 目录                                  |
| `gs` / `gx` / `<BS>` / `gd`   | Oil `n` / `n,v,o` / `n,v,o` / `n,v,o` | 排序 / 外部打开 / 父目录 / 文件详情                    |
| `<leader>e`                   | `n`                                   | 用 MiniFiles 打开当前文件路径                          |
| `q`                           | 特殊窗口 `n`                          | 关闭特殊窗口                                           |
| `jk`                          | fzf terminal `t`                      | 离开 fzf terminal 模式                                 |

来源：[oil.lua](../lua/plugins/qol/oil.lua)、[mini-files.lua](../lua/plugins/qol/mini-files.lua)、[autocmds.lua](../lua/config/autocmds.lua)。Oil 使用 `use_default_keymaps = false`，表中只列显式配置。[oil.lua](../after/ftplugin/oil.lua) 和 [minifiles.lua](../after/ftplugin/minifiles.lua) 只设置补全变量；[vue.lua](../after/ftplugin/vue.lua) 只配置高亮与语言服务，三者都没有额外映射。

## Luma、HTTP 与预览

| 按键                                       | 模式              | 用途                                                                 |
| ------------------------------------------ | ----------------- | -------------------------------------------------------------------- |
| `<leader>ac`                               | `n`               | 打开或关闭 Luma 聊天                                                 |
| `<leader>aa`                               | `x`               | 将选区附加到聊天                                                     |
| `<leader>ak`                               | `n`               | 向 Luma 提问                                                         |
| `<leader>ae`                               | `n,x`             | 解释当前缓冲区或选区                                                 |
| `<leader>aw`                               | `n,x`             | 翻译光标下单词或选区                                                 |
| `<leader>at`                               | `n`               | 打开预填翻译指令的 Luma Chat                                         |
| `<leader>aT` / `<leader>ao`                | `x`               | 生成测试 / 改写                                                      |
| `<leader>ag` / `<leader>ab`                | `n` / `n,x`       | 生成提交信息 / Bash 脚本                                             |
| `<leader>an` / `<leader>ah` / `<leader>am` | `n`               | 新建聊天 / 历史 / 模型选择                                           |
| `<leader>ax`                               | `n`               | 取消当前请求                                                         |
| `<C-s>` / `<C-c>` / `<C-r>`                | Luma Prompt `i,n` | 提交 / 取消 / 重发                                                   |
| `i` / `o` / `m` / `h`                      | Luma 窗口 `n`     | 聚焦 Prompt / Chat / Models / History                                |
| `q`                                        | Luma 窗口 `n`     | 关闭整个聊天窗口组                                                   |
| `<leader>Rc/Re/Rf/Rp/Rs/RS/Rq`             | `n`               | HTTP 复制 cURL / 环境 / 环境文件 / profiling / 执行 / dry-run / 停止 |
| `<leader>cps/cpc/cpp`                      | `n`               | Live Preview 启动 / 关闭 / 选择                                      |

来源：[luma/init.lua](../lua/plugins/qol/luma/init.lua)、[luma/tools/init.lua](../lua/plugins/qol/luma/tools/init.lua)、[http-client.lua](../lua/plugins/coding/http-client.lua)、[live-preview.lua](../lua/plugins/qol/live-preview.lua)。

## 帮助与退出

- `<leader>?`（`n`）显示当前缓冲区局部映射：[which-key.lua](../lua/plugins/qol/which-key.lua)。其中 `spec` 只是提示分组，`icons.keys` 只是图标文本，不创建动作。
- `<leader>xl/xq`（`n`）切换 location/quickfix 窗口；`[q/]q` 跳转 quickfix；`<leader>qq` 退出所有窗口；`<leader>ui/uI` 检查位置/Treesitter 树：[general.lua](../lua/config/keymaps/general.lua)。
- Alpha 首页（`n`）的 `f/g/r/c` 查找文件/搜索文本/最近文件/配置文件，`s/S/L/q` 恢复会话/选择会话/打开 Lazy/退出：[dashboard.lua](../lua/plugins/ui/dashboard.lua)。
- 遇到覆盖可运行 `:verbose nmap <按键>`、`:verbose imap <按键>` 或对应模式命令，检查当前映射与最后设置位置。
