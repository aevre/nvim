local M = {}

local function read(path)
  local file, err = io.open(path, 'rb')
  if not file then
    return nil, err
  end
  local contents, read_err = file:read('*a')
  file:close()
  return contents, read_err
end

-- Neovim 0.13 has no non-interactive trust lookup. Use its on-disk format,
-- but leave writes to vim.secure.trust().
local function trust_token(path)
  local database = read(vim.fn.stdpath('state') .. '/trust') or ''
  local token
  for line in vim.gsplit(database, '\n', { plain = true }) do
    local hash, file = line:match('^(%S+) (.+)$')
    if file == path then
      token = hash
    end
  end
  return token
end

local function snapshot(file)
  local real = vim.uv.fs_realpath(file)
  if real and not real:find('%c') then
    local path = vim.fs.normalize(real)
    local stat = vim.uv.fs_stat(path)
    if stat and stat.type == 'file' then
      local contents, err = read(path)
      return contents, path, err
    end
  end
  return nil, nil, 'Expected a regular tasks.json file'
end

-- Hash the reviewed bytes via the buffer API, never re-hash the path on disk.
local function allow(path, contents)
  local buf = vim.fn.bufadd(path)
  local loaded = vim.api.nvim_buf_is_loaded(buf)
  local ok, result, message = pcall(function()
    vim.api.nvim_cmd({
      cmd = 'call',
      args = { 'bufload(' .. buf .. ')' },
      mods = { noautocmd = true },
    }, {})
    local bo = vim.bo[buf]
    local newline = ({ unix = '\n', dos = '\r\n', mac = '\r' })[bo.fileformat]
    local actual =
      table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), newline)
    if
      bo.endofline
      and (
        actual ~= ''
        or vim.api.nvim_buf_call(buf, function()
          return vim.fn.line2byte(1) ~= -1
        end)
      )
    then
      actual = actual .. newline
    end
    if bo.modified or actual ~= contents then
      return false,
        'The file buffer differs from the preview. Save or discard its changes and reopen the preview.'
    end
    return vim.secure.trust({ action = 'allow', bufnr = buf })
  end)
  if not loaded and vim.api.nvim_buf_is_loaded(buf) then
    vim.api.nvim_cmd(
      { cmd = 'bunload', args = { tostring(buf) }, mods = { noautocmd = true } },
      {}
    )
  end
  return ok and result, ok and message or result
end

---@param file string
---@param done? fun(contents: string)
---@param preview? boolean
function M.open(file, done, preview)
  local contents, path, err = snapshot(file)
  if not contents or not path then
    vim.notify(file .. ': ' .. tostring(err), vim.log.levels.ERROR)
    return
  end
  if not preview then
    local token = trust_token(path)
    if token == '!' then
      vim.notify(
        'Task file is denied. Use :TaskTrust to review it.',
        vim.log.levels.WARN
      )
      return
    end
    if token == vim.fn.sha256(contents) then
      if done then
        done(contents)
      end
      return
    end
  end

  require('lib.win')({
    border = 'rounded',
    title = ' Trust ' .. vim.fn.strtrans(path) .. ' ',
    footer = ' t Trust   q Cancel ',
    width = 0.85,
    height = 0.7,
    text = vim.split(contents:gsub('\r\n', '\n'), '\n', { plain = true }),
    bo = {
      filetype = 'json',
      modifiable = false,
      readonly = true,
      bufhidden = 'wipe',
    },
    wo = {
      conceallevel = 0,
      winhighlight = 'Normal:TaskNormal,NormalNC:TaskNormal,FloatBorder:TaskBorder,FloatTitle:TaskTitle,FloatFooter:TaskFooter',
    },
    keys = {
      q = 'close',
      t = {
        't',
        function(win)
          local current, resolved = snapshot(file)
          if resolved ~= path or current ~= contents then
            win:close()
            vim.notify(
              'tasks.json changed. Reopen the preview to review the new content.',
              vim.log.levels.WARN
            )
            return
          end
          local ok, message = allow(path, contents)
          if not ok then
            vim.notify(tostring(message), vim.log.levels.ERROR)
            return
          end
          win:close()
          vim.notify('Trusted ' .. path, vim.log.levels.INFO)
          if done then
            done(contents)
          end
        end,
        desc = 'Trust task file',
      },
    },
  })
end

return M
