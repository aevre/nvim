require('toolchain').setup()

local keys = {
  {
    '<leader>cl',
    function()
      require('sources.lsp').picker()
    end,
    desc = 'Lsp Info',
  },
  {
    '<leader>lr',
    function()
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        client:_restart()
      end
    end,
    desc = 'Restart LSP',
  },
}

local function fzf(method)
  return function()
    require('fzf-lua')[method]()
  end
end

local function run_lsp(feature, fallback)
  return function()
    require('toolchain').lsp.run(feature, fallback)
  end
end

local action = setmetatable({}, {
  __index = function(_, name)
    return function()
      vim.lsp.buf.code_action({
        apply = true,
        context = { only = { name }, diagnostics = {} },
      })
    end
  end,
})

local source_action = run_lsp('source_action', function()
  -- Unresolved actions can have different effects despite identical titles.
  vim.lsp.buf.code_action({
    context = { only = { 'source', 'source.fixAll' }, diagnostics = {} },
  })
end)

local function rename_file_to(buf, old, new, cwd)
  new = vim.fs.abspath(new, { cwd = cwd })
  if new == old then
    return
  end

  local source, target = vim.uv.fs_stat(old), vim.uv.fs_stat(new)
  if
    source
    and target
    and source.dev == target.dev
    and source.ino == target.ino
  then
    return
  end
  if vim.uv.fs_lstat(new) then
    vim.notify('Rename target already exists: ' .. new, vim.log.levels.WARN)
    return
  end
  if
    vim.fs.normalize(old, { plain = true })
    == vim.fs.normalize(new, { plain = true })
  then
    return
  end

  local ok, err = pcall(vim.cmd.saveas, {
    args = { new },
    magic = { file = false, bar = false },
  })
  if not ok or not vim.uv.fs_stat(new) then
    -- :saveas can change the buffer name before the write succeeds.
    if
      vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_name(buf) ~= old
    then
      vim.api.nvim_buf_set_name(buf, old)
    end
    vim.notify(
      ok and ('Rename did not write the target: ' .. new) or tostring(err),
      vim.log.levels.ERROR
    )
    return
  end
  if source and vim.fn.delete(old) ~= 0 then
    vim.notify(
      'Saved new file but could not remove: ' .. old,
      vim.log.levels.WARN
    )
  end
end

local function rename_file()
  local buf = vim.api.nvim_get_current_buf()
  local old = vim.api.nvim_buf_get_name(buf)
  local cwd = vim.fn.getcwd()
  vim.ui.input({ prompt = 'Rename File: ', default = old }, function(new)
    if
      new
      and new ~= ''
      and vim.api.nvim_get_current_buf() == buf
      and vim.api.nvim_buf_get_name(buf) == old
    then
      rename_file_to(buf, old, new, cwd)
    end
  end)
end

-- stylua: ignore
local attached_keys = {
	{ "gd", run_lsp("definition", fzf("lsp_definitions")), desc = "Goto Definition" },
	{ "gr", run_lsp("references", fzf("lsp_references")), desc = "References" },
	{ "gI", run_lsp("implementation", fzf("lsp_implementations")), desc = "Goto Implementation" },
	{ "gy", run_lsp("type_definition", fzf("lsp_typedefs")), desc = "Goto T[y]pe Definition" },
	{ "gD", run_lsp("declaration", fzf("lsp_declarations")), desc = "Goto Declaration" },
	{ "<leader>ca", run_lsp("code_action", vim.lsp.buf.code_action), mode = { "n", "x" }, desc = "Code Action" },
	{ "<leader>cr", run_lsp("rename", vim.lsp.buf.rename), desc = "Rename" },
	{ "<leader>cR", rename_file, desc = "Rename File" },
	{ "<leader>ld", fzf("lsp_document_diagnostics"), desc = "LSP Open Diagnostic" },
	{ "<leader>co", run_lsp("organize_imports", action["source.organizeImports"]), desc = "Organize Imports" },
	{ "gai", fzf("lsp_incoming_calls"), desc = "Calls Incoming" },
	{ "gao", fzf("lsp_outgoing_calls"), desc = "Calls Outgoing" },
	{ "<leader>ss", fzf("lsp_document_symbols"), desc = "LSP Symbols" },
	{ "<leader>sS", fzf("lsp_workspace_symbols"), desc = "LSP Workspace Symbols" },
  { '<leader>cA', source_action, desc = 'Source Action' },
  { 'K', require('toolchain').lsp.hover.open, desc = 'Hover', method = 'textDocument/hover' },
  { 'gK', run_lsp('signature_help', function() return vim.lsp.buf.signature_help() end), desc = 'Signature Help', method = 'textDocument/signatureHelp' },
  { '<leader>uh', function()
    local bufnr = vim.api.nvim_get_current_buf()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
  end, desc = 'LSP: Toggle Inlay Hints', method = 'textDocument/inlayHint' },
  { '<leader>cc', function() vim.lsp.codelens.run({ bufnr = 0 }) end, desc = 'Run Codelens', method = 'textDocument/codeLens' },
}

Utils.keymap.add(keys)

local grp = vim.api.nvim_create_augroup('SetupLSP', { clear = true })

vim.api.nvim_create_autocmd('LspAttach', {
  group = grp,
  callback = function(event)
    local bufnr = event.buf
    local client = vim.lsp.get_clients({ id = event.data.client_id })[1]
    if not client then
      return
    end

    for _, key in ipairs(attached_keys) do
      if not key.method or client:supports_method(key.method, bufnr) then
        vim.keymap.set(
          key.mode or 'n',
          key[1],
          key[2],
          { buf = bufnr, desc = key.desc }
        )
      end
    end

    if client:supports_method('textDocument/inlayHint', bufnr) then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end
    if client:supports_method('textDocument/codeLens', bufnr) then
      vim.lsp.codelens.enable(true, { bufnr = bufnr })
    end

    if client:supports_method('workspace/diagnostic', bufnr) then
      vim.lsp.buf.workspace_diagnostics({ client_id = client.id })
    end

    -- [folding]
    -- if client:supports_method("textDocument/foldingRange") then
    -- 	vim.opt_local.foldmethod = "expr"
    -- 	vim.opt_local.foldexpr = "v:lua.vim.lsp.foldexpr()"
    -- 	-- 可选：让 foldexpr 生效时更自然
    -- 	vim.opt_local.foldlevel = 99
    -- 	vim.opt_local.foldenable = true
    -- end

    if client:supports_method('textDocument/documentHighlight') then
      local hlg = vim.api.nvim_create_augroup(
        'LspDocumentHighlight_' .. bufnr,
        { clear = true }
      )

      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = hlg,
        buffer = bufnr,
        callback = function()
          pcall(vim.lsp.buf.document_highlight)
        end,
      })

      vim.api.nvim_create_autocmd(
        { 'CursorMoved', 'CursorMovedI', 'BufLeave' },
        {
          group = hlg,
          buffer = bufnr,
          callback = function()
            pcall(vim.lsp.buf.clear_references)
          end,
        }
      )
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  group = grp,
  callback = function(event)
    local buf = event.buf
    -- Neovim fires LspDetach before removing the departing client.
    local clients = vim.tbl_filter(function(client)
      return client.id ~= event.data.client_id
    end, vim.lsp.get_clients({ bufnr = buf }))
    vim.api.nvim_buf_call(buf, function()
      for _, key in ipairs(attached_keys) do
        if
          not vim.iter(clients):any(function(client)
            return not key.method or client:supports_method(key.method, buf)
          end)
        then
          for _, mode in
            ipairs(
              type(key.mode) == 'table' and key.mode or { key.mode or 'n' }
            )
          do
            local map = vim.fn.maparg(key[1], mode, false, true)
            if map.buffer == 1 and map.callback == key[2] then
              vim.keymap.del(mode, key[1], { buf = buf, lhs = true })
            end
          end
        end
      end
    end)
  end,
})

vim.diagnostic.config({
  update_in_insert = false,
  underline = true,
  virtual_text = {
    spacing = 4,
    source = true,
    prefix = '●',
  },
  float = {
    severity_sort = true,
    source = true,
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN] = ' ',
      [vim.diagnostic.severity.INFO] = ' ',
      [vim.diagnostic.severity.HINT] = ' ',
    },
    numhl = {
      [vim.diagnostic.severity.ERROR] = 'DiagnosticError',
      [vim.diagnostic.severity.WARN] = 'DiagnosticWarning',
      [vim.diagnostic.severity.INFO] = 'DiagnosticInfo',
      [vim.diagnostic.severity.HINT] = 'DiagnosticHint',
    },
  },
})
