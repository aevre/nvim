---@class utils.project
local M = {}

--- 项目根目录检测文件列表
local PROJECT_ROOT_MARKERS = {
  '.git',
  'go.mod',
  'go.work',
  'package.json',
  'pyproject.toml',
  'Cargo.toml',
  'pom.xml',
  'setup.py',
  'requirements.txt',
}

--- 缓存表
M._cache = {
  project_root = {},
}

local function normalize_path(path)
  if Utils.is_win() then
    path = path:gsub('/', '\\')
  end
  return path
end

--- 从文件列表检测项目根目录
---@param files string[] 文件列表
---@param buf? integer 缓冲区编号
---@return string 根目录路径
local function detect_root_from_files(files, buf)
  local buf_name = vim.api.nvim_buf_get_name(buf or 0)

  if buf_name == '' then
    return vim.uv.cwd() or vim.fn.getcwd()
  end

  local root = vim.fs.find(files, {
    upward = true,
    path = vim.fs.dirname(buf_name),
  })[1]

  if root then
    return vim.fs.dirname(root)
  end

  return vim.fs.dirname(buf_name)
end

---Find the nearest project marker from the current buffer without requiring LSP.
---@param buf? integer Buffer number, defaults to the current buffer.
---@return string root
function M.get_marker_root(buf)
  return detect_root_from_files(PROJECT_ROOT_MARKERS, buf)
end

---@class GetProjectRootOpts
---@field buf? integer 缓冲区编号，默认为当前缓冲区

--- 获取项目根目录
---@param opts? GetProjectRootOpts 配置选项
---@return string 项目根目录路径
M.get_project_root = function(opts)
  opts = opts or {}
  local buf = opts.buf or vim.api.nvim_get_current_buf()

  -- 检查缓存
  if M._cache.project_root[buf] then
    return M._cache.project_root[buf]
  end

  local root = nil

  -- 尝试 LSP 客户端根目录
  local clients = vim.lsp.get_clients({ bufnr = buf })
  if clients and #clients > 0 then
    for _, client in ipairs(clients) do
      if client.config.root_dir then
        root = client.config.root_dir
        break
      end
    end
  end

  -- 如果没有 LSP 根目录，从文件检测
  if not root then
    root = M.get_marker_root(buf)
  end

  root = normalize_path(root --[[@as string]])
  M._cache.project_root[buf] = root
  return root
end

--- 清除缓存
---@param buf? number 缓冲区编号，nil 表示清除所有缓存
M.clear_cache = function(buf)
  if buf then
    M._cache.project_root[buf] = nil
  else
    M._cache.project_root = {}
  end
end

M.change_cwd = function()
  local root = M.get_project_root()
  vim.cmd.cd(root)
  require('utils.log').info('切换工作目录到 ' .. root, { time = false })
end

--- 缓冲区自动清理
vim.api.nvim_create_autocmd('BufDelete', {
  callback = function(args)
    M.clear_cache(args.buf)
  end,
  desc = '清理已删除缓冲区的缓存',
})

return M
