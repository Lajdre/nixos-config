return {
  'stevearc/oil.nvim',
  dependencies = { { 'echasnovski/mini.icons', opts = {} } },
  config = function()
    require('oil').setup({
      keymaps = {
        ['<C-h>'] = false,
        ['<C-l>'] = false,
        ['<C-p>'] = false,
        ['_'] = false,
        ['<Leader>p'] = 'actions.preview',
        ['g_'] = { 'actions.open_cwd', mode = 'n' },
        ['gy'] = {
          desc = 'Copy entry absolute path to clipboard',
          mode = 'n',
          callback = function()
            local oil = require('oil')
            local dir = oil.get_current_dir(0)
            local entry = oil.get_cursor_entry()
            if dir and entry then
              vim.fn.setreg('+', dir .. entry.name)
            end
          end,
        },
        ['Gy'] = {
          desc = 'Copy entry name to clipboard',
          mode = 'n',
          callback = function()
            local entry = require('oil').get_cursor_entry()
            if entry then
              vim.fn.setreg('+', entry.name)
            end
          end,
        },
        ['gY'] = {
          desc = 'Copy current directory to clipboard',
          mode = 'n',
          callback = function()
            local dir = require('oil').get_current_dir(0)
            if dir then
              vim.fn.setreg('+', dir)
            end
          end,
        },
        ['gd'] = {
          desc = 'Toggle file detail view',
          callback = function()
            detail = not detail
            if detail then
              require('oil').set_columns({ 'icon', 'permissions', 'size', 'mtime' })
            else
              require('oil').set_columns({ 'icon' })
            end
          end,
        },
      },
      view_options = {
        show_hidden = true,
      },
      win_options = {
        winbar = '%!v:lua.get_oil_winbar()',
      },
      skip_confirm_for_simple_edits = true,
      delete_to_trash = false,
    })

    -- Declare a global function to retrieve the current directory
    function _G.get_oil_winbar()
      local dir = require('oil').get_current_dir()
      if dir then
        return vim.fn.fnamemodify(dir, ':~')
      else
        -- If there is no current directory (e.g. over ssh), just show the buffer name
        return vim.api.nvim_buf_get_name(0)
      end
    end
  end,
}
