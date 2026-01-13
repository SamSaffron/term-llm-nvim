local M = {}

local provider = require('term-llm.provider')
local terminal = require('term-llm.terminal')

M.config = {
  terminal = {
    position = 'botright',
    size = 15,
  },
}

-- Guard against double execution
local running = false

local function build_command(instruction, file, start_line, end_line)
  local file_spec = file
  if start_line and end_line then
    file_spec = file .. ':' .. start_line .. '-' .. end_line
  end

  local cmd = string.format(
    'term-llm edit %s --file %s',
    vim.fn.shellescape(instruction),
    vim.fn.shellescape(file_spec)
  )

  local current_provider = provider.get_full('edit')
  if current_provider then
    cmd = cmd .. ' --provider ' .. vim.fn.shellescape(current_provider)
  end

  return cmd
end

function M.run(instruction, file, start_line, end_line)
  -- Prevent double execution
  if running then
    return
  end
  running = true

  local cmd = build_command(instruction, file, start_line, end_line)

  -- Store original buffer/window for reload
  local orig_buf = vim.api.nvim_get_current_buf()
  local orig_win = vim.api.nvim_get_current_win()

  -- Pass terminal config
  terminal.config = M.config

  terminal.open(cmd, {
    on_exit = function(exit_code)
      running = false

      if exit_code == 0 then
        -- Reload original buffer to pick up changes
        if vim.api.nvim_buf_is_valid(orig_buf) and vim.api.nvim_win_is_valid(orig_win) then
          vim.api.nvim_set_current_win(orig_win)
          vim.cmd('checktime')
        end
        vim.notify('Edit applied', vim.log.levels.INFO)
      end
    end,
  })
end

return M
