---@brief oxlint LSP config (correct + luaLS-safe)

local function oxlint_conf_mentions_typescript(root_dir)
  local fn = vim.fs.joinpath(root_dir, '.oxlintrc.json')
  for line in io.lines(fn) do
    if line:find('typescript') then
      return true
    end
  end
  return false
end

local function resolve_cmd(root_dir)
  if root_dir then
    for _, name in ipairs({ 'oxlint', 'vp' }) do
      local local_cmd = vim.fs.joinpath(root_dir, 'node_modules', '.bin', name)
      if vim.fn.executable(local_cmd) == 1 then
        return name == 'vp' and { local_cmd, 'lint', '--lsp' }
          or { local_cmd, '--lsp' }
      end
    end
  end

  if vim.fn.executable('oxlint') == 1 then
    return { 'oxlint', '--lsp' }
  elseif vim.fn.executable('vp') == 1 then
    return { 'vp', 'lint', '--lsp' }
  end

  return { 'oxlint', '--lsp' }
end

---@type vim.lsp.Config
return {
  filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'vue',
    'svelte',
    'astro',
  },

  root_markers = {
    { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' },
    { 'package.json', 'oxlint', 'vite%-plus' },
  },
  workspace_required = true,

  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root_markers = Utils.lsp.root_markers_with_field(
      Utils.lsp.insert_package_json(
        { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' },
        { 'oxlint', 'vite%-plus' },
        fname
      ),
      { 'vite.config.ts' },
      { 'vite%-plus', 'lint:' },
      fname
    )
    local root_marker = vim.fs.find(
      root_markers,
      { path = fname, type = 'file', limit = 1, upward = true }
    )[1]
    if root_marker then
      on_dir(vim.fs.dirname(root_marker))
    end
  end,

  cmd = function(dispatchers, config)
    local cmd = resolve_cmd(config and config.root_dir)

    ---@diagnostic disable-next-line: redundant-parameter
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,

  on_attach = function(client, bufnr)
    vim.api.nvim_buf_create_user_command(bufnr, 'LspOxlintFixAll', function()
      client:exec_cmd({
        title = 'Apply Oxlint automatic fixes',
        command = 'oxc.fixAll',
        arguments = { { uri = vim.uri_from_bufnr(bufnr) } },
      })
    end, {})
  end,

  settings = {},

  before_init = function(init_params, config)
    local settings = vim.deepcopy(config.settings or {}) --[[@as table]]
    local has_tsgolint = vim.fn.executable('tsgolint') == 1
    if not has_tsgolint and config.root_dir then
      local local_cmd =
        vim.fs.joinpath(config.root_dir, 'node_modules', '.bin', 'tsgolint')
      has_tsgolint = vim.fn.executable(local_cmd) == 1
    end

    if settings.typeAware == nil and has_tsgolint and config.root_dir then
      local ok, res = pcall(oxlint_conf_mentions_typescript, config.root_dir)
      if ok and res then
        settings.typeAware = true
      end
    end

    local init_options = vim.deepcopy(config.init_options or {})
    local init_settings = type(init_options.settings) == 'table'
        and init_options.settings
      or {}
    ---@diagnostic disable-next-line: param-type-mismatch
    init_options.settings = vim.tbl_extend('force', init_settings, settings)
    init_params.initializationOptions = init_options
  end,
}
