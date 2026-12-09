---@class LintContext
---@field filename string Absolute path of the file being linted.
---@field dirname string Parent directory of `filename`.

---@class LintLinter
---@field condition? fun(ctx: LintContext): boolean Optional project availability predicate.

---@class LintSpec
---@field linter LintLinter Fields merged into nvim-lint's built-in linter definition.
---@field events? string[] Autocmd events that trigger this linter.
---@field config_files? string[] Recognized config filenames; the first names the template in lint/config and the default project config.

local M = {}
---@type table<string, LintSpec>
local specs = require('toolchain.specs').load('lint', function(spec)
  return type(spec.linter) == 'table'
end)

---Return copies so plugin setup cannot mutate the cached specifications.
---@return table<string, LintLinter>
function M.get_linter_configs()
  local result = {}
  for name, spec in pairs(specs) do
    result[name] = vim.deepcopy(spec.linter)
  end
  return result
end

function M.get_events()
  local result = {}
  for name, spec in pairs(specs) do
    for _, event in ipairs(spec.events or {}) do
      result[event] = result[event] or {}
      result[event][#result[event] + 1] = name
    end
  end
  return result
end

function M.add_config()
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' then
    vim.notify('Open a project file first', vim.log.levels.WARN)
    return
  end

  local names = require('toolchain').get_linters()[vim.bo.filetype] or {}
  local choices = {}
  for _, name in ipairs(names) do
    if specs[name] and specs[name].config_files then
      choices[#choices + 1] = name
    end
  end
  if #choices == 0 then
    vim.notify('No lint config template for this filetype', vim.log.levels.WARN)
    return
  end

  local root = require('utils.project').get_marker_root()

  local function add(name)
    if not name then
      return
    end
    local spec = specs[name]
    for _, config in ipairs(spec.config_files) do
      local existing = vim.fs.joinpath(root, config)
      if vim.uv.fs_stat(existing) then
        vim.cmd.edit(vim.fn.fnameescape(existing))
        return
      end
    end

    local template = vim.fs.joinpath(
      vim.fn.stdpath('config'),
      'lua',
      'toolchain',
      'lint',
      'config',
      spec.config_files[1]
    )
    local target = vim.fs.joinpath(root, spec.config_files[1])
    vim.ui.select({ 'Cancel', 'Create' }, {
      prompt = ('Create %s config at %s?'):format(name, target),
    }, function(choice)
      if choice ~= 'Create' then
        return
      end
      -- 1 is UV_FS_COPYFILE_EXCL: never overwrite a config created in the meantime.
      local ok, err = vim.uv.fs_copyfile(template, target, 1)
      if not ok then
        vim.notify(
          'Cannot create ' .. target .. ': ' .. err,
          vim.log.levels.ERROR
        )
        return
      end
      vim.cmd.edit(vim.fn.fnameescape(target))
    end)
  end

  if #choices == 1 then
    add(choices[1])
  else
    vim.ui.select(choices, { prompt = 'Lint config:' }, add)
  end
end

return M
