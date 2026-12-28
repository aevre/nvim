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

local hover_ns = vim.api.nvim_create_namespace('hover')

local function hover(config)
  config = vim.tbl_deep_extend('force', {
    border = 'rounded',
    focus_id = 'textDocument/hover',
    max_width = 80,
    max_height = 20,
  }, config or {})

  vim.lsp.buf_request_all(0, 'textDocument/hover', function(client)
    return vim.lsp.util.make_position_params(nil, client.offset_encoding)
  end, function(results, context)
    local bufnr = assert(context.bufnr)
    if vim.api.nvim_get_current_buf() ~= bufnr then
      return
    end

    local filtered = {}
    for client_id, resp in pairs(results) do
      local err, result = resp.err, resp.result
      if err then
        Utils.log.error((err.code or '') .. (err.message or ''))
      elseif result then
        filtered[client_id] = result
      end
    end

    if next(filtered) == nil then
      if config.silent ~= true then
        Utils.log.info('No information available', { title = 'Lsp Hover' })
      end
      return
    end

    vim.api.nvim_buf_clear_namespace(bufnr, hover_ns, 0, -1)

    local contents = {}
    local nresults = #vim.tbl_keys(filtered)
    local format = 'markdown'

    for client_id, result in pairs(filtered) do
      local client = assert(vim.lsp.get_clients({ id = client_id })[1])
      if nresults > 1 then
        contents[#contents + 1] = string.format('# %s', client.name)
      end

      if
        type(result.contents) == 'table'
        and result.contents.kind == 'plaintext'
      then
        if nresults == 1 then
          format = 'plaintext'
          contents =
            vim.split(result.contents.value or '', '\n', { trimempty = true })
        else
          contents[#contents + 1] = '```'
          vim.list_extend(
            contents,
            vim.split(result.contents.value or '', '\n', { trimempty = true })
          )
          contents[#contents + 1] = '```'
        end
      else
        vim.list_extend(
          contents,
          vim.lsp.util.convert_input_to_markdown_lines(result.contents)
        )
      end

      if result.range then
        local range = vim.range.lsp(bufnr, result.range, client.offset_encoding)
        vim.hl.range(
          bufnr,
          hover_ns,
          'LspReferenceTarget',
          { range.start_row, range.start_col },
          { range.end_row, range.end_col },
          { priority = vim.hl.priorities.user }
        )
      end

      contents[#contents + 1] = '---'
    end
    contents[#contents] = nil

    if next(contents) == nil then
      if config.silent ~= true then
        Utils.log.info('No information available', { title = 'Lsp Hover' })
      end
      return
    end

    local _, winid =
      vim.lsp.util.open_floating_preview(contents, format, config)

    vim.api.nvim_create_autocmd('WinClosed', {
      pattern = tostring(winid),
      once = true,
      callback = function()
        vim.api.nvim_buf_clear_namespace(bufnr, hover_ns, 0, -1)
      end,
    })
  end)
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

-- stylua: ignore
local attached_keys = {
	{ "gd", fzf("lsp_definitions"), desc = "Goto Definition" },
	{ "gr", fzf("lsp_references"), desc = "References" },
	{ "gI", fzf("lsp_implementations"), desc = "Goto Implementation" },
	{ "gy", fzf("lsp_typedefs"), desc = "Goto T[y]pe Definition" },
	{ "gD", fzf("lsp_declarations"), desc = "Goto Declaration" },
	{ "K", hover, desc = "Hover" },
	{ "<leader>ca", vim.lsp.buf.code_action, mode = { "n", "x" }, desc = "Code Action" },
	{ "<leader>cr", vim.lsp.buf.rename, desc = "Rename" },
	{ "<leader>cR", function()
    local old = vim.api.nvim_buf_get_name(0)
    local new = vim.fn.input("Rename: ", old)

    if new ~= "" then
      vim.cmd("saveas " .. new)
      vim.fn.delete(old)
    end
  end, desc = "Rename File" },
	{ "<leader>ld", fzf("lsp_document_diagnostics"), desc = "LSP Open Diagnostic" },
	{ "<leader>co", action["source.organizeImports"], desc = "Organize Imports" },
	{ "gai", fzf("lsp_incoming_calls"), desc = "Calls Incoming" },
	{ "gao", fzf("lsp_outgoing_calls"), desc = "Calls Outgoing" },
	{ "<leader>ss", fzf("lsp_document_symbols"), desc = "LSP Symbols" },
	{ "<leader>sS", fzf("lsp_workspace_symbols"), desc = "LSP Workspace Symbols" },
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

    Utils.keymap.add(attached_keys)

    -- [signature help]
    if client:supports_method('textDocument/signatureHelp') then
      -- stylua: ignore
	Utils.keymap({"gK", function() return vim.lsp.buf.signature_help() end, buf = bufnr, desc = "Signature Help",})
    end

    -- [inlay hint]
    if client:supports_method('textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      Utils.keymap({
        '<leader>uh',
        function()
          vim.lsp.inlay_hint.enable(
            not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
          )
        end,
        buffer = bufnr,
        desc = 'LSP: Toggle Inlay Hints',
      })
    end

    -- [codelens]
    if client:supports_method('textDocument/codeLens') then
      vim.lsp.codelens.enable(true, { bufnr = bufnr })
      Utils.keymap({
        '<leader>cc',
        function()
          vim.lsp.codelens.run({ bufnr = bufnr })
        end,
        buffer = bufnr,
        desc = 'Run Codelens',
      })
    end

    if client:supports_method('workspace/diagnostic', bufnr) then
      vim.lsp.buf.workspace_diagnostics({ client_id = client.id })
    end

    Utils.keymap({
      '<leader>cA',
      action.source,
      desc = 'Source Action',
    })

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
