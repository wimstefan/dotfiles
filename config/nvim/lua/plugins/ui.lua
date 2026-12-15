-- Messaging
local ui2 = require('vim._core.ui2')
ui2.enable({
  enable = true,
  msg = {
    targets = {
      [''] = 'msg',
      empty = 'cmd',
      confirm = 'dialog',
      emsg = 'pager',
      echo = 'msg',
      echomsg = 'msg',
      echoerr = 'pager',
      completion = 'cmd',
      list_cmd = 'cmd',
      lua_error = 'pager',
      lua_print = 'msg',
      progress = 'msg',
      quickfix = 'pager',
      rpc_error = 'pager',
      search_cmd = 'cmd',
      search_count = 'cmd',
      shell_cmd = 'msg',
      shell_err = 'pager',
      shell_out = 'msg',
      shell_ret = 'msg',
      undo = 'msg',
      verbose = 'pager',
      wildlist = 'cmd',
      wmsg = 'msg'
    }
  }
})

-- - Set location of msg window to upper right corner
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'msg',
  callback = function()
    local win = ui2.wins and ui2.wins.msg
    if win and vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_set_option_value(
        'winhighlight',
        'Normal:NormalFloat,FloatBorder:FloatBorder',
        { scope = 'local', win = win }
      )
    end
  end
})

local msgs = require('vim._core.ui2.messages')
local orig_set_pos = msgs.set_pos
msgs.set_pos = function(target)
  orig_set_pos(target)
  if (target == 'msg' or target == nil) and vim.api.nvim_win_is_valid(ui2.wins.msg) then
    pcall(vim.api.nvim_win_set_config, ui2.wins.msg, {
      relative = 'editor',
      anchor = 'NE',
      row = 1,
      col = vim.o.columns - 1,
      border = require('config.visuals').borders
    })
  end
end

-- - LSP progress
local progress = vim.defaulttable()
vim.api.nvim_create_autocmd('LspProgress', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local value = ev.data.params.value
    if not client or type(value) ~= 'table' then
      return
    end
    local p = progress[client.id]
    for i = 1, #p + 1 do
      if i == #p + 1 or p[i].token == ev.data.params.token then
        p[i] = {
          token = ev.data.params.token,
          msg = ('[%3d%%] %s%s'):format(
            value.kind == 'end' and 100 or value.percentage or 100,
            value.title or '',
            value.message and (' **%s**'):format(value.message) or ''
          ),
          done = value.kind == 'end',
        }
        break
      end
    end
    local msg = {}
    progress[client.id] = vim.tbl_filter(function(v)
      return table.insert(msg, v.msg) or not v.done
    end, p)
    local spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
    vim.notify(table.concat(msg, '\n'), 'info', {
      id = 'lsp_progress',
      title = client.name,
      opts = function(notif)
        notif.icon = #progress[client.id] == 0 and ' '
          or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
      end
    })
  end
})

vim.pack.add({
  { src = 'https://github.com/serhez/teide.nvim' }
})
require('teide').setup({
  style = 'darker',
  transparent = true
})

if vim.o.background == 'dark' then
  vim.cmd.colorscheme('teide')
else
  vim.cmd.colorscheme('default')
end

vim.pack.add({
  { src = 'https://github.com/sontungexpt/witch-colors' }
})
require('witch-colors').setup({
  style = 'bg',
  providers = {
    lsp = { enabled = true }
  }
})

vim.pack.add({
  { src = 'https://github.com/ETieppo/scaled_markdown.nvim' }
})
require('scaled_markdown').setup({
  renderer = 'plain',
  mods = {
    heading = {
      h1 = { plain = { icon = '󰉫' }, colors = { '#008787', '#eeeeee' }, style = 'pill' },
      h2 = { plain = { icon = '󰉬' }, colors = { '#00afd7', '#eeeeee' }, style = 'pill' },
      h3 = { plain = { icon = '󰉭' }, colors = { '#af5fff', '#eeeeee' }, style = 'pill' },
      h4 = { plain = { icon = '󰉮' }, colors = { '#ffd700', '#eeeeee' }, style = 'pill' },
      h5 = { plain = { icon = '󰉯' }, colors = { '#ff00af', '#eeeeee' }, style = 'pill' },
      h6 = { plain = { icon = '󰉰' }, colors = { '#00ffff', '#eeeeee' }, style = 'pill' }
    }
  }
})
vim.keymap.set('n', ',tm', function() require('scaled_markdown').toggle() end, { desc = 'Toggle Markdown' })

vim.pack.add({
  { src = 'https://github.com/folke/twilight.nvim' }
})
require('twilight').setup()
vim.keymap.set('n', ',tt', function() require('twilight').toggle() end, { desc = 'Toggle Twilight' })

vim.pack.add({
  { src = 'https://github.com/folke/zen-mode.nvim' }
})
require('zen-mode').setup({
  window = {
    options = {
      signcolumn = 'no',
      list = false,
      number = false,
      relativenumber = false
    }
  },
  plugins = {
    twilight = {
      enabled = true
    },
    gitsigns = {
      enabled = false
    }
  }
})
vim.keymap.set('n', ',tz', function() require('zen-mode').toggle() end, { desc = 'Toggle Zen mode' })
