local M = {}

M.config = {
  terminal = {
    position = 'botright',
    size = 15,
  },
}

--- Open a terminal with the given command
--- Uses nvim_open_term + jobstart pattern to avoid "[Process Exited]" message
---@param cmd string The shell command to run
---@param opts table Options: on_exit(exit_code), orig_buf, orig_win
---@return table|nil handle { buf, win, job_id, term_chan } or nil if already running
function M.open(cmd, opts)
  opts = opts or {}

  -- Create a new scratch buffer for the terminal
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'

  -- Open split with the new buffer
  local pos = M.config.terminal.position
  local size = M.config.terminal.size
  vim.cmd(pos .. ' ' .. size .. 'split')
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)

  -- Disable line numbers in terminal
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.bo[buf].syntax = ''

  -- Job ID will be set after jobstart
  local job_id = nil

  -- Create virtual terminal (not connected to a process)
  local term_chan = vim.api.nvim_open_term(buf, {
    on_input = function(_, _, _, data)
      -- Forward input to the job if still running
      if job_id and vim.fn.jobwait({ job_id }, 0)[1] == -1 then
        vim.fn.chansend(job_id, data)
      end
    end,
  })

  -- Start the job with PTY
  job_id = vim.fn.jobstart(cmd, {
    pty = true,
    width = vim.api.nvim_win_get_width(win),
    height = vim.api.nvim_win_get_height(win),
    on_stdout = function(_, data)
      if data and vim.api.nvim_buf_is_valid(buf) then
        -- Join lines and send to terminal
        local output = table.concat(data, '\r\n')
        if output ~= '' then
          vim.api.nvim_chan_send(term_chan, output)
        end
      end
    end,
    on_exit = function(_, exit_code, _)
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(buf) then
          return
        end

        -- Show exit message and instructions
        local msg = exit_code == 0
          and '\r\n\r\n--- Done. Press q to close ---'
          or string.format('\r\n\r\n--- Exited with code %d. Press q to close ---', exit_code)
        vim.api.nvim_chan_send(term_chan, msg)

        -- Exit terminal mode and set up q keymap
        local esc = vim.api.nvim_replace_termcodes('<C-\\><C-n>', true, false, true)
        vim.api.nvim_feedkeys(esc, 'n', false)

        vim.keymap.set('n', 'q', function()
          if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
          end
        end, { buffer = buf, nowait = true })

        -- Call user's on_exit callback
        if opts.on_exit then
          opts.on_exit(exit_code)
        end
      end)
    end,
  })

  -- Handle resize events
  local resize_autocmd = vim.api.nvim_create_autocmd('WinResized', {
    callback = function()
      if vim.api.nvim_win_is_valid(win) and job_id and vim.fn.jobwait({ job_id }, 0)[1] == -1 then
        local width = vim.api.nvim_win_get_width(win)
        local height = vim.api.nvim_win_get_height(win)
        vim.fn.jobresize(job_id, width, height)
      end
    end,
  })

  -- Clean up autocmd when buffer is deleted
  vim.api.nvim_create_autocmd('BufDelete', {
    buffer = buf,
    once = true,
    callback = function()
      pcall(vim.api.nvim_del_autocmd, resize_autocmd)
      -- Stop job if still running
      if job_id and vim.fn.jobwait({ job_id }, 0)[1] == -1 then
        vim.fn.jobstop(job_id)
      end
    end,
  })

  -- Enter terminal mode
  vim.schedule(function()
    if vim.api.nvim_buf_is_valid(buf) then
      vim.cmd('startinsert')
    end
  end)

  return {
    buf = buf,
    win = win,
    job_id = job_id,
    term_chan = term_chan,
  }
end

return M
