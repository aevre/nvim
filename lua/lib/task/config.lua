local M = {}

---@param value unknown
function M.nonblank(value)
  return type(value) == 'string' and value:find('%S') ~= nil
end

---@param cmd unknown
function M.valid_command(cmd)
  if type(cmd) == 'string' then
    return M.nonblank(cmd) and not cmd:find('%z')
  end
  return type(cmd) == 'table'
    and vim.islist(cmd)
    and M.nonblank(cmd[1])
    and vim.iter(cmd):all(function(arg)
      return type(arg) == 'string' and not arg:find('%z')
    end)
end

---@param contents string
function M.decode(contents)
  local tasks = vim.json.decode(contents)
  if type(tasks) ~= 'table' or vim.islist(tasks) then
    error('expected a JSON object mapping task names to commands', 0)
  end
  return tasks
end

---@param file string
---@return table<string, lib.task.Spec>?
function M.read(file)
  local contents = vim.secure.read(file)
  if type(contents) ~= 'string' then
    return
  end

  local specs = {}
  for name, value in pairs(M.decode(contents)) do
    local spec = value
    if type(value) ~= 'table' or vim.islist(value) then
      spec = { cmd = value }
    end
    local action = spec.action
    if action == nil then
      action = 'shell'
    end
    if
      not M.nonblank(name)
      or not M.nonblank(action)
      or not M.valid_command(spec.cmd)
    then
      error(
        ('invalid task %q: expected a command string or argv array and an optional action name'):format(
          name
        ),
        0
      )
    end
    specs[name] = { action = action, cmd = spec.cmd }
  end
  return specs
end

function M.context()
  local buf = vim.api.nvim_get_current_buf()
  local path = vim.bo[buf].buftype == '' and vim.api.nvim_buf_get_name(buf)
    or ''
  local start = path ~= '' and vim.fs.dirname(path) or vim.fn.getcwd()
  local dirs = vim.fs.find(function(name, parent)
    if name == '.nvim' then
      local stat = vim.uv.fs_stat(vim.fs.joinpath(parent, name, 'tasks.json'))
      return stat ~= nil and stat.type == 'file'
    end
    return false
  end, { upward = true, path = start, type = 'directory', follow = true })
  local dir = dirs[1]
  local cwd = dir and vim.fs.dirname(dir)
    or (path ~= '' and require('utils.project').get_marker_root(buf) or start)

  return cwd, dir, buf
end

return M
