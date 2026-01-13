-- Minimal init for testing term-llm-nvim
-- Usage: nvim -u test/minimal_init.lua

-- Add plugin to runtimepath
local plugin_path = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':h:h')
vim.opt.runtimepath:prepend(plugin_path)

-- Basic settings
vim.opt.termguicolors = true
vim.g.mapleader = ' '

-- Load the plugin
require('term-llm').setup({
  keymaps = {
    edit = '<leader>te',
    provider = '<leader>tp',
  },
})

-- Run tests if requested
if vim.env.RUN_TESTS then
  vim.schedule(function()
    local test = require('test.manual_test')
    local success = test.run()
    vim.cmd('qa' .. (success and '' or '!'))
  end)
end
