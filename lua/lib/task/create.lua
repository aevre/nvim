local config = require('lib.task.config')
local ui = require('lib.task.ui')
local uv = vim.uv
local M = {}

---@param path string
---@param name string
---@param spec lib.task.Spec
local function save(path, name, spec)
  local stat, err, code = uv.fs_lstat(path)
  if not stat and code ~= 'ENOENT' then
    error(err, 0)
  elseif stat and stat.type ~= 'file' then
    error('expected a regular tasks.json file', 0)
  end

  local realpath = uv.fs_realpath(path) or path
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].modified then
      local filename = vim.api.nvim_buf_get_name(buf)
      if filename == path or uv.fs_realpath(filename) == realpath then
        error('save or discard unsaved changes to tasks.json first', 0)
      end
    end
  end

  local tasks = stat
      and config.decode(table.concat(vim.fn.readfile(path), '\n'))
    or {}
  if tasks[name] ~= nil then
    error(('task %q already exists'):format(name), 0)
  end
  tasks[name] = spec
  local contents = vim.json.encode(tasks, { indent = '  ', sort_keys = true })
    .. '\n'

  vim.fn.mkdir(vim.fs.dirname(path), 'p')
  local fd, temp, open_err = uv.fs_mkstemp(path .. '.XXXXXX')
  if not fd or not temp then
    error(temp or open_err, 0)
  end
  local written, write_err = uv.fs_write(fd, contents, 0)
  ---@type boolean?, string?
  local mode_ok, mode_err = true, nil
  if stat then
    mode_ok, mode_err = uv.fs_fchmod(fd, stat.mode % 512)
  end
  local closed, close_err = uv.fs_close(fd)
  local saved, save_err
  if written == #contents and mode_ok and closed then
    if stat then
      local latest = uv.fs_lstat(path)
      if
        latest
        and latest.ino == stat.ino
        and vim.deep_equal(latest.ctime, stat.ctime)
      then
        saved, save_err = uv.fs_rename(temp, path)
      else
        save_err = 'tasks.json changed during the write, retry creation'
      end
    else
      -- Publish the new file without replacing one created in the meantime.
      saved, save_err = uv.fs_link(temp, path)
    end
  end
  uv.fs_unlink(temp)
  if not saved then
    error(
      write_err or mode_err or close_err or save_err or 'incomplete write',
      0
    )
  end
end

---@param actions table<string, lib.task.Action>
---@param inputs table<string, lib.task.Input>
function M.open(actions, inputs)
  local cwd, dir, buf = config.context()
  local path =
    vim.fs.joinpath(dir or vim.fs.joinpath(cwd, '.nvim'), 'tasks.json')
  local function report(err)
    vim.notify(path .. ': ' .. tostring(err), vim.log.levels.ERROR)
  end

  ui.input('Task name: ', function(name)
    if not name or vim.trim(name) == '' then
      return
    end
    name = vim.trim(name)
    local names = vim.tbl_keys(actions)
    table.sort(names)
    vim.ui.select(
      names,
      { prompt = 'Task action:', kind = 'task_action' },
      function(action)
        if not action then
          return
        end
        local ctx = { name = name, cwd = cwd, bufnr = buf }
        local input = inputs[action]
        local completed = false
        ---@param cmd? lib.task.Command
        local function done(cmd)
          if completed then
            return
          end
          completed = true
          if cmd == nil then
            return
          end
          if not config.valid_command(cmd) then
            report(
              'expected a nonempty command string or argv array for ' .. action
            )
            return
          end
          local ok, err =
            pcall(save, path, name, { action = action, cmd = cmd })
          if ok then
            vim.cmd.checktime()
            vim.notify(
              ('Added %q to %s. Review and trust it with :TaskTrust.'):format(
                name,
                path
              )
            )
          else
            report(err)
          end
        end
        if input then
          local ok, err = pcall(input, ctx, done)
          if not ok then
            completed = true
            report(err)
          end
        else
          ui.input('Command: ', done)
        end
      end
    )
  end)
end

return M
