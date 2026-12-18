local icons = require('config.icons')

local function truncate_tail(str, max)
  if #str <= max then
    return str
  end
  return str:sub(1, max - 3) .. '...'
end

local jj_heads = {}
local pending = {}
local timers = {}
local roots = {}
local group = vim.api.nvim_create_augroup('heirline_branch', { clear = true })

local function refresh(buf, invalidate)
  if invalidate then
    roots[buf] = nil
  end
  local name = vim.api.nvim_buf_get_name(buf)
  local root = roots[buf]
  if root == nil then
    local marker
    if
      name ~= ''
      and vim.bo[buf].buftype == ''
      and vim.fn.executable('jj') == 1
    then
      marker = vim.fs.find({ '.jj' }, {
        path = vim.fs.dirname(name),
        upward = true,
      })[1]
    end
    root = marker and vim.fs.dirname(marker) or false
    roots[buf] = root
  end
  vim.b[buf].heirline_jj_root = root or nil
  if not root or pending[root] or timers[root] then
    return
  end

  timers[root] = vim.defer_fn(function()
    timers[root] = nil
    pending[root] = true
    local template = [[separate("|",
      parents.map(|p| if(p.local_bookmarks(), p.local_bookmarks().first().name(),
        p.change_id().shortest().prefix())).join(", "),
      parents.map(|p| if(p.local_bookmarks(), "-",
        p.change_id().shortest(40).rest().substr(0, 2))).join(", "),
      change_id.shortest().prefix(),
      change_id.shortest(40).rest().substr(0, 2)
    )]]
    vim.system(
      {
        'jj',
        '--ignore-working-copy',
        '--no-pager',
        '--color=never',
        'log',
        '--no-graph',
        '-r',
        '@',
        '-T',
        template,
      },
      { cwd = root, text = true, timeout = 3000 },
      vim.schedule_wrap(function(result)
        pending[root] = nil
        local head
        if result.code == 0 then
          local parent, parent_suffix, label, suffix = (result.stdout or ''):match(
            '^([^|]*)|([^|]*)|([^|]*)|([^|]*)$'
          )
          if label then
            head = {
              parent = parent,
              parent_suffix = parent_suffix:gsub('%-', ''),
              label = label,
              suffix = suffix,
            }
          end
        end
        if not vim.deep_equal(jj_heads[root], head) then
          jj_heads[root] = head
          vim.cmd.redrawstatus()
        end
      end)
    )
  end, 100)
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufFilePost', 'BufWritePost' }, {
  group = group,
  callback = function(args)
    refresh(args.buf, args.event == 'BufFilePost')
  end,
})

vim.api.nvim_create_autocmd('BufWipeout', {
  group = group,
  callback = function(args)
    roots[args.buf] = nil
  end,
})

local function refresh_windows()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    refresh(vim.api.nvim_win_get_buf(win))
  end
end

vim.api.nvim_create_autocmd(
  'FocusGained',
  { group = group, callback = refresh_windows }
)
refresh_windows()

local function head()
  local summary = vim.b.minigit_summary
  return jj_heads[vim.b.heirline_jj_root]
    or (
      summary
      and {
        label = truncate_tail(summary.head_name or '', 10),
      }
    )
end

return {
  head = head,
  condition = function(self)
    return self.branch_head ~= nil
  end,
  {
    hl = function(self)
      return {
        fg = self.mode_pill_fgs[self.mode_key],
        bg = self.pill_bg,
        bold = true,
      }
    end,
    {
      provider = function(self)
        return ' ' .. icons.branch .. ' ' .. (self.branch_head.parent or '')
      end,
    },
    {
      provider = function(self)
        return self.branch_head.parent_suffix or ''
      end,
      hl = function(self)
        return { fg = self.palette.fg_muted, bold = false }
      end,
    },
    {
      provider = ' · ',
      condition = function(self)
        return self.branch_head.parent ~= nil
      end,
    },
    {
      provider = function(self)
        return (
          self.branch_head.parent == nil and ' ' .. icons.branch .. ' ' or ''
        ) .. self.branch_head.label
      end,
    },
    {
      provider = function(self)
        return self.branch_head.suffix or ''
      end,
      hl = function(self)
        return { fg = self.palette.fg_muted, bold = false }
      end,
    },
    { provider = ' ' },
  },
  -- Branch 结尾的右半圆
  {
    provider = '',
    hl = function(self)
      return { fg = self.pill_bg, bg = self.bar_bg }
    end,
  },
}
