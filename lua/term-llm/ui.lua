local M = {}

local provider = require('term-llm.provider')

M.config = {
  width = 60,
  height = 5,
  border = 'rounded',
}

local function get_title(prefix, mode)
  prefix = prefix or 'Edit'
  mode = mode or 'edit'
  local p = provider.get(mode)
  local m = provider.get_model(mode)
  if p and m then
    return prefix .. ' [' .. p .. ':' .. m .. '] (C-p: change)'
  elseif p then
    return prefix .. ' [' .. p .. '] (C-p: change)'
  else
    return prefix .. ' (C-p: select provider)'
  end
end

local function create_floating_window(opts)
  opts = opts or {}
  local width = opts.width or M.config.width
  local height = opts.height or M.config.height
  local title = opts.title or ''

  -- Calculate position (centered)
  local ui_width = vim.api.nvim_get_option('columns')
  local ui_height = vim.api.nvim_get_option('lines')
  local row = math.floor((ui_height - height) / 2)
  local col = math.floor((ui_width - width) / 2)

  -- Create buffer
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'

  -- Window options
  local win_opts = {
    relative = 'editor',
    width = width,
    height = height,
    row = row,
    col = col,
    style = 'minimal',
    border = M.config.border,
    title = title ~= '' and ' ' .. title .. ' ' or nil,
    title_pos = title ~= '' and 'center' or nil,
  }

  local win = vim.api.nvim_open_win(buf, true, win_opts)

  return buf, win
end

local function update_window_title(win, title)
  if vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_set_config(win, {
      title = ' ' .. title .. ' ',
      title_pos = 'center',
    })
  end
end

function M.show_instruction_input(callback, opts)
  opts = opts or {}
  local title_prefix = opts.title_prefix or 'Edit'
  local mode = title_prefix:lower()

  local buf, win = create_floating_window({
    title = get_title(title_prefix, mode),
  })

  -- Set buffer options for scratch buffer
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].swapfile = false

  local function submit()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local text = vim.fn.trim(table.concat(lines, '\n'))
    vim.api.nvim_win_close(win, true)
    if callback then
      callback(text ~= '' and text or nil)
    end
  end

  local function cancel()
    vim.api.nvim_win_close(win, true)
    if callback then
      callback(nil)
    end
  end

  -- Handle submit (Enter in insert mode, or <CR> in normal mode)
  vim.keymap.set('i', '<CR>', submit, { buffer = buf, nowait = true })
  vim.keymap.set('n', '<CR>', submit, { buffer = buf, nowait = true })

  -- Handle cancel (Esc in insert mode, q in normal mode)
  vim.keymap.set('i', '<Esc>', '<Esc>', { buffer = buf })  -- Exit to normal mode
  vim.keymap.set('n', '<Esc>', cancel, { buffer = buf, nowait = true })
  vim.keymap.set('n', 'q', cancel, { buffer = buf, nowait = true })

  -- Handle provider selection (C-p)
  local function open_provider_picker()
    M.show_provider_picker(function(selected)
      if selected then
        update_window_title(win, get_title(title_prefix, mode))
      end
      -- Return focus to instruction input
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_set_current_win(win)
        vim.cmd('startinsert!')
      end
    end, mode)
  end
  vim.keymap.set('i', '<C-p>', open_provider_picker, { buffer = buf, nowait = true })
  vim.keymap.set('n', '<C-p>', open_provider_picker, { buffer = buf, nowait = true })

  -- Add newline with Shift+Enter or Ctrl+Enter
  vim.keymap.set('i', '<S-CR>', '<CR>', { buffer = buf, nowait = true })
  vim.keymap.set('i', '<C-CR>', '<CR>', { buffer = buf, nowait = true })

  -- Start in insert mode
  vim.cmd('startinsert')
end

function M.show_provider_picker(callback, mode)
  mode = mode or 'edit'
  local choices = provider.list()

  vim.ui.select(choices, {
    prompt = 'Select Provider/Model:',
  }, function(choice)
    if choice then
      -- Parse provider:model format
      local p, m = choice:match('^([^:]+):?(.*)$')
      if m == '' then m = nil end
      provider.set(p, m, mode)
      if callback then
        callback(choice)
      end
    elseif callback then
      callback(nil)
    end
  end)
end

return M
