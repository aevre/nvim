local toolchain = require('toolchain')

local language_treesitter = toolchain.get_treesitter()
local filetypes = language_treesitter.filetypes

local installing = {}
local reported = {}

for _, filetype in ipairs(language_treesitter.filetypes) do
  if not vim.tbl_contains(filetypes, filetype) then
    filetypes[#filetypes + 1] = filetype
  end
end

---@param buf integer
---@return boolean, any?
local function start_treesitter(buf)
  local ok, err = pcall(vim.treesitter.start, buf)
  if not ok then
    return false, err
  end

  vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  return true
end

---@param parser string
---@param err any
local function notify_failure(parser, err)
  if reported[parser] then
    return
  end
  reported[parser] = true
  vim.notify(
    ("Treesitter setup for '%s': %s"):format(parser, tostring(err)),
    vim.log.levels.WARN,
    { title = 'Treesitter' }
  )
end

---@param buf integer
local function install_and_start(buf)
  if not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  local filetype = vim.bo[buf].filetype
  local started = start_treesitter(buf)
  local root_parser = vim.treesitter.language.get_lang(filetype) or filetype
  local definition = toolchain.get_language_by_filetype(filetype)
  local parsers = definition and definition.treesitter or { root_parser }
  local key = table.concat(parsers, ',')

  local pending = installing[key]
  if pending then
    pending[buf] = not started and filetype or nil
    return
  end
  pending = { [buf] = not started and filetype or nil }
  installing[key] = pending

  local ok, treesitter = pcall(require, 'nvim-treesitter')
  if not ok then
    installing[key] = nil
    notify_failure(root_parser, treesitter)
    return
  end

  local task = treesitter.install(parsers, { summary = false })
  task:await(function(err, success)
    vim.schedule(function()
      installing[key] = nil
      if err or not success then
        notify_failure(root_parser, err or 'installation failed')
        return
      end

      for bufnr, ft in pairs(pending) do
        if
          vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].filetype == ft
        then
          local ok_start, start_err = start_treesitter(bufnr)
          if not ok_start then
            notify_failure(
              vim.treesitter.language.get_lang(ft) or ft,
              start_err
            )
          end
        end
      end
    end)
  end)
end

---@type LazyPluginSpec
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  build = ':TSUpdate',
  event = { 'BufReadPre', 'BufNewFile', 'VeryLazy' },
  opts = {},
  init = function()
    local group = vim.api.nvim_create_augroup('ToolchainTreesitter', {
      clear = true,
    })

    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = filetypes,
      callback = function(event)
        install_and_start(event.buf)
      end,
    })
  end,
}
