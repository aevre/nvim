local M = {}
local roots = {}
local rules = {}
local config_names = { 'tab-labels.jsonc', 'tab-labels.json' }

local function read_rules(root)
  local result = {}
  local path
  for _, name in ipairs(config_names) do
    local candidate = vim.fs.joinpath(root, '.nvim', name)
    local stat = vim.uv.fs_stat(candidate)
    if stat and stat.type == 'file' then
      path = candidate
      break
    end
  end
  if not path then
    return result
  end

  local ok, patterns = pcall(function()
    local text = table.concat(vim.fn.readfile(path), '\n')
    return vim.json.decode(text, { skip_comments = true })
  end)
  if not ok or type(patterns) ~= 'table' or vim.islist(patterns) then
    return result
  end

  for _, glob in ipairs(vim.fn.sort(vim.tbl_keys(patterns))) do
    local label = patterns[glob]
    if type(label) == 'string' and label ~= '' and not label:find('%c') then
      local valid, matcher = pcall(vim.glob.to_lpeg, glob)
      if valid then
        result[#result + 1] = { matcher = matcher, label = label }
      end
    end
  end
  return result
end

local function expand_label(label, path)
  return (
    label:gsub('%${(dirname[^}]*)}', function(token)
      local index = token == 'dirname' and 0
        or tonumber(token:match('^dirname%((%d+)%)$'))
      if not index then
        return nil
      end

      local dir = vim.fs.dirname(path)
      for _ = 1, index do
        local parent = vim.fs.dirname(dir)
        if not parent or parent == dir then
          return ''
        end
        dir = parent
      end
      return vim.fs.basename(dir)
    end)
  )
end

function M.get(path)
  local dir = vim.fs.dirname(path)
  local root = roots[dir]
  if root == nil then
    local config_dir = vim.fs.find('.nvim', {
      path = dir,
      upward = true,
      type = 'directory',
    })[1]
    root = config_dir and vim.fs.dirname(config_dir) or false
    roots[dir] = root
  end
  if not root then
    return nil
  end

  rules[root] = rules[root] or read_rules(root)
  local relative_path = vim.fs.relpath(root, path)
  if relative_path then
    for _, rule in ipairs(rules[root]) do
      if rule.matcher:match(relative_path) then
        local label = expand_label(rule.label, path)
        return label ~= '' and label or nil
      end
    end
  end
end

vim.api.nvim_create_autocmd({ 'BufWritePost', 'FocusGained' }, {
  group = vim.api.nvim_create_augroup('HeirlineTabLabels', { clear = true }),
  callback = function(args)
    if
      args.event == 'FocusGained'
      or vim.tbl_contains(config_names, vim.fs.basename(args.file))
    then
      roots = {}
      rules = {}
      vim.cmd.redrawtabline()
    end
  end,
})

return M
