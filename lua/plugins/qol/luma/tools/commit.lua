local EXCLUDED_FILES = {
  'go.sum',
  'pnpm-lock.yaml',
  'package-lock.json',
  'yarn.lock',
  'bun.lock',
  'bun.lockb',
  'Cargo.lock',
  'poetry.lock',
  'uv.lock',
  'Pipfile.lock',
  'composer.lock',
  'Gemfile.lock',
  'Podfile.lock',
  'packages.lock.json',
  'mix.lock',
  'pubspec.lock',
}

local SYSTEM_PROMPT = [[
Generate one high-quality commit message from the provided diff.

Follow Conventional Commits exactly:
- Header format: `type(scope)!: subject` or `type: subject`.
- Allowed types: feat, fix, refactor, perf, docs, test, build, ci,
  chore, style, revert.
- Use a scope only when the diff clearly belongs to one stable component.
  Keep it short, lowercase, and omit it when uncertain.
- Use `!` only for a breaking API, behavior, data, or configuration change.

Header rules:
- Write in English and use the imperative mood.
- Start the subject with a lowercase word.
- Describe the primary intent, not filenames or implementation mechanics.
- Be specific; avoid vague words such as update, changes, tweaks, or fixes.
- Do not end with a period.
- Keep the entire header at most 72 characters.

Body rules:
- Omit the body when the header fully explains the change.
- Otherwise add a blank line followed by 1-4 concise `- ` bullets.
- Explain material behavior, rationale, or constraints not clear from the
  header. Do not list every file or restate the header.
- Keep every body line at most 72 characters, including `- `.
  Wrap a long bullet onto an indented continuation line.

Footer rules:
- Add `BREAKING CHANGE: ...` only when the diff proves a breaking change.
- Put it after the body (if any), separated by a blank line; nothing follows it.
- Keep each footer line at most 100 characters, including the
  `BREAKING CHANGE: ` prefix. Wrap longer explanations onto indented
  continuation lines; do not repeat the prefix.
- Keep all bullets in the body, before the footer.

Choose the type from the primary intent of the provided diff. Summarize mixed
changes as one cohesive commit; do not invent issue IDs, behavior, tests, or
motivation not present in the diff. Read `+` lines as additions and `-` lines
as removals. Base every claim strictly on the provided diff.

Output only the commit message in the specified Conventional Commit format.
Do not include analysis, explanations, introductions, numbered lists, or any
text outside the header, optional body, and optional footer. Do not wrap it in
Markdown fences.
]]

---@param output luma.ResultWindow
local function commit(output, is_jj)
  local commit_message = vim.trim(output:get_text())
  vim.system(
    is_jj and { 'jj', 'describe', '--stdin' } or { 'git', 'commit', '-F', '-' },
    { text = true, stdin = commit_message },
    function(result)
      vim.schedule(function()
        if result.code ~= 0 then
          vim.notify('luma: ' .. vim.trim(result.stderr), vim.log.levels.ERROR)
          return
        end
        output:destroy()
        local message = vim.trim(result.stdout)
        if message ~= '' then
          vim.notify(message, vim.log.levels.INFO)
        end
        if is_jj then
          vim.notify('Description set.')
        end
        if not is_jj then
          local ok, lazygit = pcall(require, 'lazygit')
          if ok then
            lazygit.open()
          end
        end
      end)
    end
  )
end

---@param is_jj boolean
---@param output luma.ResultWindow
local function configure_output(is_jj, output)
  local action = is_jj and 'describe changeset' or 'commit staged changes'
  output:set_title(' c ' .. action .. ' · y copy message ')
  vim.keymap.set('n', 'c', function()
    commit(output, is_jj)
  end, {
    buffer = output.buf,
    desc = is_jj and 'Describe changeset using the generated message'
      or 'Commit staged changes using the generated message',
  })
  vim.keymap.set('n', 'y', function()
    local message = vim.trim(output:get_text())
    vim.fn.setreg('+', message)
    vim.notify('luma: commit message copied')
  end, {
    buffer = output.buf,
    desc = 'Copy the generated commit message to the clipboard',
  })
end

---@param ctx luma.ToolContext
return function(ctx)
  local jj_root = vim.system({ 'jj', 'root' }, { text = true }):wait()
  local is_jj = jj_root.code == 0
  local diff_cmd
  if is_jj then
    diff_cmd = { 'jj', 'diff', '--git', '--no-pager' }
    if #EXCLUDED_FILES > 0 then
      local exclusions = {}
      for _, path in ipairs(EXCLUDED_FILES) do
        table.insert(exclusions, 'glob:"**/' .. path .. '"')
      end
      table.insert(
        diff_cmd,
        'all() ~ (' .. table.concat(exclusions, ' | ') .. ')'
      )
    end
  else
    diff_cmd = { 'git', 'diff', '--no-ext-diff', '--staged' }
    for _, path in ipairs(EXCLUDED_FILES) do
      table.insert(diff_cmd, ':(exclude)**/' .. path)
    end
  end
  vim.system(diff_cmd, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        vim.notify(
          'luma: ' .. vim.trim(result.stderr or 'diff failed'),
          vim.log.levels.ERROR
        )
        return
      end
      if vim.trim(result.stdout or '') == '' then
        vim.notify(
          is_jj and 'luma: no working-copy changes' or 'luma: no staged changes',
          vim.log.levels.WARN
        )
        return
      end

      ctx.generate({
        title = is_jj and ' Changeset description… ' or ' Commit message… ',
        system = SYSTEM_PROMPT,
        user = result.stdout,
        loading = '正在生成提交信息',
        editable = true,
        on_done = function(_, output)
          configure_output(is_jj, output)
        end,
      })
    end)
  end)
end
