---@alias ToolchainLspFeature
---| 'definition'
---| 'references'
---| 'implementation'
---| 'type_definition'
---| 'declaration'
---| 'code_action'
---| 'rename'
---| 'organize_imports'
---| 'source_action'
---| 'signature_help'
---| 'hover'

---@class ToolchainLspSpec
---@field definition? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field references? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field implementation? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field type_definition? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field declaration? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field code_action? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field rename? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field organize_imports? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field source_action? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field signature_help? fun(client: vim.lsp.Client, bufnr: integer, fallback: fun())
---@field hover? fun(client: vim.lsp.Client, bufnr: integer, params: table, level: integer, callback: fun(err: any, result: any, can_increase: boolean))

---@class ToolchainLsp
---@field hover { open: fun(config?: table) }
---@field run fun(feature: ToolchainLspFeature, fallback: fun())
local M = {}

local features = {
  definition = true,
  references = true,
  implementation = true,
  type_definition = true,
  declaration = true,
  code_action = true,
  rename = true,
  organize_imports = true,
  source_action = true,
  signature_help = true,
  hover = true,
}

---@type table<string, ToolchainLspSpec>
local specs = require('toolchain.specs').load('lsp', function(spec)
  for feature, override in pairs(spec) do
    if not features[feature] or type(override) ~= 'function' then
      return false
    end
  end
  return true
end)

---@param client_name string
---@param feature ToolchainLspFeature
---@return function?
function M.get(client_name, feature)
  local spec = specs[client_name]
  return spec and spec[feature]
end

---@param feature ToolchainLspFeature
---@param fallback fun()
function M.run(feature, fallback)
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  local overrides = {}
  for _, client in ipairs(clients) do
    local override = M.get(client.name, feature)
    if override then
      overrides[#overrides + 1] = { client = client, override = override }
    end
  end

  if #overrides > 1 then
    vim.notify(
      ('Multiple LSP overrides for %s: %s'):format(
        feature,
        table.concat(
          vim.tbl_map(function(item)
            return item.client.name
          end, overrides),
          ', '
        )
      ),
      vim.log.levels.ERROR
    )
    fallback()
  elseif #overrides == 0 then
    fallback()
  else
    local item = overrides[1]
    local called = false
    local function once()
      if not called then
        called = true
        fallback()
      end
    end
    local ok, err = pcall(item.override, item.client, bufnr, once)
    if not ok then
      vim.notify(tostring(err), vim.log.levels.ERROR)
      once()
    end
  end
end

M.hover = require('toolchain.lsp.hover')

---@cast M ToolchainLsp
return M
