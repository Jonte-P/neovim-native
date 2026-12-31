-- An optional left-side Oil pane, separate from Oil's normal :Oil command.
-- State is per tab, so toggling in one tab does not affect another.
local M = {}
local sidebars = {}
local editors = {}

local function current_tab()
  return vim.api.nvim_get_current_tabpage()
end

local function sidebar()
  local win = sidebars[current_tab()]
  if win and vim.api.nvim_win_is_valid(win) then
    return win
  end
  sidebars[current_tab()] = nil
  return nil
end

-- Don't replace a terminal, floating picker, DAP pane, or another Oil buffer.
local function is_editor(win, sidebar_win, tab)
  if not win or not vim.api.nvim_win_is_valid(win) or win == sidebar_win then
    return false
  end
  if vim.api.nvim_win_get_tabpage(win) ~= tab then
    return false
  end
  if vim.api.nvim_win_get_config(win).relative ~= '' then
    return false
  end
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].buftype == ''
end

function M.toggle()
  local existing = sidebar()
  if existing then
    -- Do not lose unsaved filesystem operations.
    local buf = vim.api.nvim_win_get_buf(existing)
    if vim.bo[buf].modified then
      vim.notify('Save or discard Oil changes before closing the sidebar.', vim.log.levels.WARN)
      vim.api.nvim_set_current_win(existing)
      return
    end
    vim.api.nvim_win_close(existing, false)
    sidebars[current_tab()] = nil
    return
  end

  -- Avoid making the existing editing window an Oil window.
  local original = vim.api.nvim_get_current_win()
  editors[current_tab()] = original
  vim.cmd('topleft 32vsplit')
  local win = vim.api.nvim_get_current_win()
  sidebars[current_tab()] = win
  vim.wo[win].winfixwidth = true
  vim.api.nvim_win_set_width(win, 32)
  require('oil').open(vim.fn.getcwd(), {}, function()
    if vim.api.nvim_win_is_valid(original) then
      vim.api.nvim_set_current_win(original)
    end
  end)
end

function M.select()
  local win = sidebar()
  if not win or vim.api.nvim_get_current_win() ~= win then
    return require('oil').select()
  end
  local tab = current_tab()
  -- Keep directory navigation in the sidebar; open regular files in an editor window.
  require('oil').select({
    handle_buffer_callback = function(buf)
      if not vim.api.nvim_buf_is_valid(buf) then return end

      -- Oil directories are buffers too. Keep them inside the sidebar;
      -- only send ordinary files to the editing window.
      -- Oil's local file adapter uses oil:// URLs for directory buffers.
      local name = vim.api.nvim_buf_get_name(buf)
      if vim.startswith(name, 'oil://') then
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_set_buf(win, buf)
          vim.api.nvim_set_current_win(win)
        end
        return
      end

      local target = editors[tab]
      if not is_editor(target, win, tab) then
        target = nil
        for _, candidate in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
          if is_editor(candidate, win, tab) then
            target = candidate
            break
          end
        end
      end
      if not target then
        -- A side pane always starts beside an editor, but another plugin may
        -- have closed that editor in the meantime.
        vim.api.nvim_set_current_win(win)
        vim.cmd('rightbelow vsplit')
        target = vim.api.nvim_get_current_win()
      end
      editors[tab] = target
      local previous = vim.api.nvim_win_get_buf(target)
      -- Reuse the editing window. If it held Neovim's initial, untouched
      -- [No Name] buffer, remove that buffer from the buffer list as well.
      -- vim_win_set_buf() alone leaves that empty buffer in the buffer list.
      local disposable = previous ~= buf
        and vim.api.nvim_buf_is_valid(previous)
        and vim.bo[previous].buftype == ''
        and not vim.bo[previous].modified
        and vim.api.nvim_buf_get_name(previous) == ''
        and vim.api.nvim_buf_line_count(previous) == 1
        and vim.api.nvim_buf_get_lines(previous, 0, 1, false)[1] == ''

      vim.api.nvim_win_set_buf(target, buf)
      vim.api.nvim_set_current_win(target)

      -- Never delete a buffer still displayed in another window.
      if disposable and vim.api.nvim_buf_is_valid(previous)
        and #vim.fn.win_findbuf(previous) == 0 then
        vim.api.nvim_buf_delete(previous, { force = false })
      end
    end,
  })
end

vim.api.nvim_create_user_command('OilSidebarToggle', M.toggle, {
  desc = 'Toggle Oil in a left sidebar',
})
return M
