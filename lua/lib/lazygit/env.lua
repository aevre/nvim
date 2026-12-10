local M = {}

---@type string?
local config_dir
local theme_path

---@param opts lib.lazygit.Config
function M.setup(opts)
  if not config_dir then
    local output = vim.fn.system({ 'lazygit', '-cd' })
    local lines = vim.split(output, '\n', { plain = true })
    if vim.v.shell_error ~= 0 or #lines <= 1 then
      vim.notify(
        'Failed to get **lazygit** config directory.\nWill not apply **lazygit** config.\n\n# Error:\n'
          .. vim.trim(output),
        vim.log.levels.ERROR,
        { title = 'lazygit' }
      )
      return
    end
    config_dir = lines[1]
  end
  local config_files = vim.tbl_filter(function(value)
    return value:match('%S') ~= nil
  end, vim.split(vim.env.LG_CONFIG_FILE or '', ',', { plain = true }))

  if #config_files == 0 then
    local default_config = vim.fs.normalize(config_dir .. '/config.yml')
    if vim.uv.fs_stat(default_config) then
      config_files[1] = default_config
    end
  end
  if theme_path and theme_path ~= opts.theme_path then
    config_files = vim.tbl_filter(function(value)
      return value ~= theme_path
    end, config_files)
    theme_path = nil
  end
  if not vim.tbl_contains(config_files, opts.theme_path) then
    config_files[#config_files + 1] = opts.theme_path
    theme_path = opts.theme_path
  end
  vim.env.LG_CONFIG_FILE = table.concat(config_files, ',')
end

return M
