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

local function build_command(question, file, start_line, end_line)
  local cmd = string.format('term-llm ask %s', vim.fn.shellescape(question))

  if file and file ~= '' then
    local file_spec = file
    if start_line and end_line then
      file_spec = file .. ':' .. start_line .. '-' .. end_line
    end
    cmd = cmd .. ' --file ' .. vim.fn.shellescape(file_spec)
  end

  local current_provider = provider.get_full('ask')
  if current_provider then
    cmd = cmd .. ' --provider ' .. vim.fn.shellescape(current_provider)
  end

  return cmd
end

function M.run(question, file, start_line, end_line)
  -- Prevent double execution
  if running then
    return
  end
  running = true

  local cmd = build_command(question, file, start_line, end_line)

  -- Pass terminal config
  terminal.config = M.config

  terminal.open(cmd, {
    on_exit = function(_)
      running = false
    end,
  })
end

return M
