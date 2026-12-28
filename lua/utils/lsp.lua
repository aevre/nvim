---@class utils.lsp
local M = {}

M.insert_package_json = function(root_files, field, fname)
  return M.root_markers_with_field(
    root_files,
    { 'package.json', 'package.json5' },
    field,
    fname
  )
end

--- @param root_files string[] Base root markers; the input is not modified.
--- @param new_names string[] Potential root-marker filenames (e.g. `{ 'package.json', 'package.json5' }`) to inspect for the given `field`.
--- @param field string|string[] Field(s) to search for in the given `new_names` files.
--- @param fname string Full path of the current buffer name to start searching upwards from.
--- @param match_mode? "all"|"any" Match mode for fields; defaults to "any".
M.root_markers_with_field = function(
  root_files,
  new_names,
  field,
  fname,
  match_mode
)
  root_files = vim.list_slice(root_files)
  local path = vim.fn.fnamemodify(fname, ':h')
  local found =
    vim.fs.find(new_names, { path = path, upward = true, type = 'file' })
  local fields ---@type string[]
  if type(field) == 'string' then
    fields = { field }
  else
    fields = field
  end

  for _, f in ipairs(found or {}) do
    local matched = false
    local remaining = vim.deepcopy(fields)
    local file = assert(io.open(f, 'r'))
    for line in file:lines() do
      if match_mode == 'all' then
        remaining = vim.tbl_filter(function(name)
          return not line:find(name)
        end, remaining)
        matched = #remaining == 0
      else
        matched = vim.iter(fields):any(function(name)
          return line:find(name) ~= nil
        end)
      end
      if matched then
        break
      end
    end
    file:close()

    if matched then
      root_files[#root_files + 1] = vim.fs.basename(f)
    end
  end

  return root_files
end

return M
