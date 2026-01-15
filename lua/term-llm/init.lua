local M = {}

local edit = require('term-llm.edit')
local ask = require('term-llm.ask')
local ui = require('term-llm.ui')
local provider = require('term-llm.provider')

-- Namespace for selection highlight
local ns_id = vim.api.nvim_create_namespace('term_llm_selection')

M.config = {
  provider = nil,
  keymaps = {
    edit = '<leader>te',
    ask = '<leader>ta',
    provider = '<leader>tp',
  },
  ui = {
    width = 60,
    height = 5,
    border = 'rounded',
  },
  terminal = {
    position = 'botright',
    size = 15,
  },
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend('force', M.config, opts or {})

  -- Pass config to submodules
  edit.config = M.config
  ask.config = M.config
  ui.config = M.config.ui
  provider.config = M.config

  -- Register commands
  vim.api.nvim_create_user_command('TermLLMEdit', function(cmd_opts)
    M.edit(cmd_opts.args ~= '' and cmd_opts.args or nil)
  end, { nargs = '?', range = true, desc = 'Edit with AI assistance' })

  vim.api.nvim_create_user_command('TermLLMProvider', function(cmd_opts)
    if cmd_opts.args ~= '' then
      provider.set(cmd_opts.args)
      vim.notify('Provider set to: ' .. cmd_opts.args, vim.log.levels.INFO)
    else
      M.select_provider()
    end
  end, { nargs = '?', desc = 'Select or set LLM provider' })

  vim.api.nvim_create_user_command('TermLLMAsk', function(cmd_opts)
    local line1 = cmd_opts.range > 0 and cmd_opts.line1 or nil
    local line2 = cmd_opts.range > 0 and cmd_opts.line2 or nil
    M.ask(cmd_opts.args ~= '' and cmd_opts.args or nil, line1, line2)
  end, { nargs = '?', range = true, desc = 'Ask AI a question' })

  vim.api.nvim_create_user_command('TermLLMRefreshProviders', function()
    provider.refresh_providers()
    vim.notify('Provider list refreshed', vim.log.levels.INFO)
  end, { desc = 'Refresh the list of available providers from term-llm' })

  -- Set up keymaps
  if M.config.keymaps.edit then
    vim.keymap.set('v', M.config.keymaps.edit, function()
      -- Exit visual mode first to set '< and '> marks
      local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
      vim.api.nvim_feedkeys(esc, 'x', false)
      -- Now get the marks and call edit
      vim.schedule(function()
        local bufnr = vim.api.nvim_get_current_buf()
        local start_line = vim.fn.line("'<")
        local end_line = vim.fn.line("'>")

        -- Add highlight to show selected region while modal is open
        vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
        for line = start_line, end_line do
          vim.api.nvim_buf_add_highlight(bufnr, ns_id, 'Visual', line - 1, 0, -1)
        end

        M.edit(nil, start_line, end_line, function()
          -- Clear highlight when done
          vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
        end)
      end)
    end, { desc = 'Edit selection with AI' })

    vim.keymap.set('n', M.config.keymaps.edit, function()
      M.edit()
    end, { desc = 'Edit file with AI' })
  end

  if M.config.keymaps.ask then
    vim.keymap.set('v', M.config.keymaps.ask, function()
      -- Exit visual mode first to set '< and '> marks
      local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
      vim.api.nvim_feedkeys(esc, 'x', false)
      -- Now get the marks and call ask
      vim.schedule(function()
        local bufnr = vim.api.nvim_get_current_buf()
        local start_line = vim.fn.line("'<")
        local end_line = vim.fn.line("'>")

        -- Add highlight to show selected region while modal is open
        vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
        for line = start_line, end_line do
          vim.api.nvim_buf_add_highlight(bufnr, ns_id, 'Visual', line - 1, 0, -1)
        end

        M.ask(nil, start_line, end_line, function()
          -- Clear highlight when done
          vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
        end)
      end)
    end, { desc = 'Ask AI about selection' })

    vim.keymap.set('n', M.config.keymaps.ask, function()
      M.ask()
    end, { desc = 'Ask AI a question' })
  end

  if M.config.keymaps.provider then
    vim.keymap.set('n', M.config.keymaps.provider, function()
      M.select_provider()
    end, { desc = 'Select LLM provider' })
  end
end

function M.edit(instruction, line1, line2, on_close)
  local function do_edit(instr)
    if on_close then on_close() end

    if not instr or instr == '' then
      vim.notify('No instruction provided', vim.log.levels.WARN)
      return
    end

    local file = vim.fn.expand('%:p')
    if file == '' then
      vim.notify('No file open', vim.log.levels.ERROR)
      return
    end

    -- Save buffer if modified
    if vim.bo.modified then
      vim.cmd('write')
    end

    -- Use provided line range or check visual marks
    local start_line = line1
    local end_line = line2

    if not start_line then
      -- Try to get from visual selection marks
      start_line = vim.fn.line("'<")
      end_line = vim.fn.line("'>")
    end

    -- Only use range if it's valid (not 0 or default marks)
    local has_selection = start_line and end_line and start_line > 0 and end_line > 0

    edit.run(instr, file, has_selection and start_line or nil, has_selection and end_line or nil)
  end

  if instruction then
    do_edit(instruction)
  else
    ui.show_instruction_input(do_edit)
  end
end

function M.ask(question, line1, line2, on_close)
  local function do_ask(q)
    if on_close then on_close() end

    if not q or q == '' then
      vim.notify('No question provided', vim.log.levels.WARN)
      return
    end

    -- Optionally include current file as context
    local file = vim.fn.expand('%:p')
    if file == '' then
      file = nil
    end

    -- Use provided line range or check visual marks
    local start_line = line1
    local end_line = line2

    if not start_line then
      -- Try to get from visual selection marks
      start_line = vim.fn.line("'<")
      end_line = vim.fn.line("'>")
    end

    -- Only use range if it's valid (not 0 or default marks)
    local has_selection = start_line and end_line and start_line > 0 and end_line > 0

    ask.run(q, file, has_selection and start_line or nil, has_selection and end_line or nil)
  end

  if question then
    do_ask(question)
  else
    ui.show_instruction_input(do_ask, { title_prefix = 'Ask' })
  end
end

function M.select_provider()
  ui.show_provider_picker(function(selected)
    if selected then
      provider.set(selected)
      vim.notify('Provider set to: ' .. selected, vim.log.levels.INFO)
    end
  end)
end

return M
