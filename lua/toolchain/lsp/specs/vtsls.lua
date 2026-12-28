local function supports_hover(bufnr, position, encoding)
  if vim.bo[bufnr].filetype ~= 'vue' then
    return true
  end
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, position.line + 1, false)
  local line = lines[#lines]
  if not line then
    return false
  end
  local col = vim.str_byteindex(line, encoding, position.character, false)
  lines[#lines] = line:sub(1, col)
  local prefix = '\n' .. table.concat(lines, '\n')
  -- shortcut: scan SFC tags rather than parsing HTML; use a parser if embedded tags need disambiguation.
  local script = prefix:match('.*\n[ \t]*<script%f[%s>][^>]*>(.*)$')
  return script ~= nil
    and not script:match('</script%s*>')
    and not line:sub(col + 1):match('^</script%s*>')
end

return {
  hover = function(client, bufnr, params, level, callback)
    if not supports_hover(bufnr, params.position, client.offset_encoding) then
      callback(nil, nil, false)
      return
    end
    local function stringify(value)
      if type(value) == 'table' then
        return vim.inspect(value)
      end
      return tostring(value)
    end
    local function links(text)
      text = text:gsub('{@link%s+([^}|%s]+)%s*|%s*([^}]+)}', '[%2](%1)')
      text = text:gsub('{@link%s+([^}%s]+)%s+([^}]+)}', '[%2](%1)')
      return text:gsub('{@link%s+([^}%s]+)}', '<%1>')
    end

    local function content_text(content)
      if content == nil then
        return ''
      elseif type(content) == 'string' then
        return content
      elseif type(content) == 'table' then
        local parts = {}
        for _, part in ipairs(content) do
          local text = type(part) == 'table' and part.text
          if type(text) == 'string' then
            parts[#parts + 1] = text
          end
        end
        return table.concat(parts)
      end
      return tostring(content)
    end

    local function format_tag(tag)
      local text = links(content_text(tag.text))
      local parameter
      if type(tag.text) == 'string' and tag.name == 'param' then
        parameter, text = text:match('^(%S+)%s*(.*)$')
      elseif
        type(tag.text) == 'table'
        and tag.text[1]
        and tag.text[1].kind == 'parameterName'
      then
        parameter = tag.text[1].text
        local rest = {}
        for index = 2, #tag.text do
          rest[#rest + 1] = tag.text[index]
        end
        text = content_text(rest)
      end
      if tag.name == 'example' then
        return '*@example*  ' .. (text ~= '' and '\n' .. text or '')
      elseif tag.name == 'param' and parameter then
        return '*@param* `'
          .. parameter
          .. '`'
          .. (text ~= '' and ' — ' .. text or '')
          .. '  '
      elseif tag.name == 'see' then
        return '*@see* — ' .. text .. '  '
      end
      return '*@'
        .. tostring(tag.name or '')
        .. '*'
        .. (text ~= '' and ' — ' .. text or '')
        .. '  '
    end

    local supported = client.server_capabilities.executeCommandProvider
    local commands = type(supported) == 'table' and supported.commands or {}
    if not vim.list_contains(commands, 'typescript.tsserverRequest') then
      callback(nil, nil, false)
      return
    end

    local path = vim.uri.to_fname(params.textDocument.uri)
    local position = params.position
    local command = {
      title = 'TypeScript quickinfo',
      command = 'typescript.tsserverRequest',
      arguments = {
        'quickinfo',
        {
          file = path,
          line = position.line + 1,
          offset = position.character + 1,
          verbosityLevel = level,
        },
      },
    }
    local completed = false
    local function finish(err, result)
      if completed then
        return
      end
      completed = true
      local body = result and result.body
      if err then
        callback(stringify(err), nil, false)
        return
      end
      if
        not body
        or result.type ~= 'response'
        or body.canIncreaseVerbosityLevel == nil
      then
        callback(nil, nil, false)
        return
      end
      local value = '```typescript\n'
        .. tostring(body.displayString or '')
        .. '\n```'
      local documentation = content_text(body.documentation)
      if documentation ~= '' then
        value = value .. '\n\n' .. links(documentation)
      end
      for _, tag in ipairs(body.tags or {}) do
        value = value .. '\n\n' .. format_tag(tag)
      end
      callback(nil, {
        contents = {
          kind = 'markdown',
          value = value,
        },
        range = {
          start = {
            line = body.start.line - 1,
            character = body.start.offset - 1,
          },
          ['end'] = {
            line = body['end'].line - 1,
            character = body['end'].offset - 1,
          },
        },
      }, body.canIncreaseVerbosityLevel == true)
    end
    local ok, err =
      pcall(client.exec_cmd, client, command, { bufnr = bufnr }, finish)
    if not ok then
      finish(err)
    end
  end,
}
