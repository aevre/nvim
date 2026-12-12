-- vim.opt accepts raw values on assignment, but its type only describes reads.
---@diagnostic disable: assign-type-mismatch
local o = vim.o
local g = vim.g

g.editorconfig = true

-------------------------------------------------------------------------------
-- 系统环境与终端设置
-------------------------------------------------------------------------------
-- 根据操作系统设置默认 Shell
if Utils.is_win() then
  Utils.terminal('nu')
else
  Utils.terminal('zsh')
end

-- 剪贴板配置：SSH 环境下禁用，本地环境下使用系统剪贴板
o.clipboard = vim.env.SSH_CONNECTION and '' or 'unnamedplus'

-- 检测 WezTerm 环境变量
if vim.env.TERM_PROGRAM == 'WezTerm' then
  g.wezterm_render = true
end

-------------------------------------------------------------------------------
-- 核心编辑器行为 (Editing Behavior)
-------------------------------------------------------------------------------
o.autowrite = true -- 自动保存
o.autoread = true
o.undofile = true -- 开启持久化撤销
o.undolevels = 10000 -- 最大撤销步数
o.updatetime = 200 -- 响应时间（影响插件触发速度）
o.timeoutlen = g.vscode and 1000 or 300 -- 键序列超时时间
o.confirm = false -- 退出未保存文件时不弹出确认框
o.mouse = 'a' -- 开启鼠标支持

-- 单词识别与文本处理
-- 将下划线从单词定义中移除，使 user_name 被视为两个词
o.iskeyword = o.iskeyword:gsub(',_', '')
o.textwidth = 80 -- 文本最大宽度
o.formatoptions = 'jcroqlnt' -- 自动排版优化

-------------------------------------------------------------------------------
-- 缩进与排版 (Indent & Tabs)
-------------------------------------------------------------------------------
o.expandtab = true -- 将 Tab 转换为转换空格
o.shiftwidth = 2 -- 缩进宽度为 2
o.tabstop = 2 -- Tab 占据的空格数
o.shiftround = true -- 缩进对齐到 shiftwidth 的倍数
o.smartindent = true -- 智能缩进
o.linebreak = true -- 折行时不截断单词
o.breakindent = true -- 折行时保持缩进对齐

-------------------------------------------------------------------------------
-- 搜索与过滤 (Search & Grep)
-------------------------------------------------------------------------------
o.ignorecase = true -- 搜索忽略大小写
o.smartcase = true -- 存在大写字母时自动开启大小写敏感
o.inccommand = 'nosplit' -- 实时预览替换效果
o.grepprg = 'rg --vimgrep' -- 使用 ripgrep 作为 grep 工具
o.grepformat = '%f:%l:%c:%m'

-------------------------------------------------------------------------------
-- 界面视觉设置 (UI Appearance)
-------------------------------------------------------------------------------
o.number = true -- 显示行号
o.relativenumber = true -- 显示相对行号
o.numberwidth = 4 -- 行号列宽度
o.cursorline = true -- 高亮当前行
o.signcolumn = 'yes' -- 始终显示左侧标志列（防止抖动）
o.laststatus = 3 -- 全局状态栏（Neovim 0.7+ 特性）
o.showmode = false -- 不显示模式信息（通常状态栏插件已提供）
o.showcmdloc = 'statusline' -- 在状态栏显示按键提示
o.ruler = false -- 隐藏标尺
o.termguicolors = true -- 开启 24 位真彩色支持
o.winminwidth = 5 -- 窗口最小宽度
o.pumheight = 10 -- 补全菜单最大高度
o.pumblend = 0 -- 补全菜单透明度

o.guicursor = {
  'n-v-sm:block-Cursor',
  'i-ci-ve:ver25-Cursor',
  'c:ver25-Cursor',
  'r-cr-o:hor20-Cursor',
}

-- 布局方案
o.splitbelow = true -- 水平分割窗口在下方
o.splitright = true -- 垂直分割窗口在右方

-- 列表字符显示 (不可见字符)
o.list = true
o.fillchars = {
  foldopen = '',
  foldclose = '',
  fold = ' ',
  foldsep = ' ',
  diff = ' ',
  eob = ' ',
}

-------------------------------------------------------------------------------
-- 补全、折叠与跳转 (Navigation & Completion)
-------------------------------------------------------------------------------
o.completeopt = { 'menu', 'menuone', 'noselect' }
o.complete = '' -- 禁用所有内置补全源（交给插件处理）
o.jumpoptions = 'stack' -- 跳转列表以栈形式工作
o.sessionoptions = {
  'buffers',
  'curdir',
  'tabpages',
  'winsize',
  'help',
  'globals',
  'skiprtp',
  'folds',
}

-- 折叠设置
o.foldlevel = 99
o.foldmethod = 'indent' -- 基于缩进进行折叠
o.foldtext = ''
o.conceallevel = 2 -- 隐藏某些特定标记（如 Markdown）

-- 滚动平滑度
o.scrolloff = 10 -- 光标距离上下边界保留 10 行
o.sidescrolloff = 8 -- 光标距离左右边界保留 8 列
o.smoothscroll = true -- 开启平滑滚动（Neovim 0.9+）
o.virtualedit = 'onemore' -- 光标可以移动到行尾最后一个字符之后

-------------------------------------------------------------------------------
-- 语言与外部渲染 (Fonts & External Tools)
-------------------------------------------------------------------------------
o.spelllang = { 'en' }
g.have_nerd_font = true
o.guifont = 'Maple Mono NF CN:h14'
o.winborder = 'rounded' -- 窗口边框圆角

-------------------------------------------------------------------------------
-- Neovide 专属配置 (GUI Setting)
-------------------------------------------------------------------------------
-- 窗口设置
g.neovide_fullscreen = false
g.neovide_opacity = 0.90
g.neovide_window_blurred = true
g.neovide_hide_mouse_when_typing = true

-- 性能优化
g.neovide_refresh_rate = 165
g.neovide_refresh_rate_idle = 5

-- 光标特效与动画
g.neovide_cursor_animation_length = 0.10
g.neovide_cursor_short_animation_length = 0.02
g.neovide_cursor_trail_size = 0.5
g.neovide_cursor_vfx_mode = 'pixiedust'
g.neovide_cursor_antialiasing = true
