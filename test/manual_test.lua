-- Manual test script for term-llm-nvim
-- Run with: nvim -u test/minimal_init.lua test/sample.lua

-- Test 1: Check plugin loads
local function test_load()
  local ok, term_llm = pcall(require, 'term-llm')
  if not ok then
    print('FAIL: Could not load term-llm module')
    print(term_llm)
    return false
  end
  print('PASS: term-llm module loaded')
  return true
end

-- Test 2: Check submodules load
local function test_submodules()
  local modules = { 'term-llm.ui', 'term-llm.edit', 'term-llm.provider' }
  for _, mod in ipairs(modules) do
    local ok, err = pcall(require, mod)
    if not ok then
      print('FAIL: Could not load ' .. mod)
      print(err)
      return false
    end
  end
  print('PASS: All submodules loaded')
  return true
end

-- Test 3: Check setup works
local function test_setup()
  local term_llm = require('term-llm')
  local ok, err = pcall(term_llm.setup, {})
  if not ok then
    print('FAIL: setup() failed')
    print(err)
    return false
  end
  print('PASS: setup() completed')
  return true
end

-- Test 4: Check commands registered
local function test_commands()
  local commands = vim.api.nvim_get_commands({})
  local expected = { 'TermLLMEdit', 'TermLLMProvider' }
  for _, cmd in ipairs(expected) do
    if not commands[cmd] then
      print('FAIL: Command ' .. cmd .. ' not registered')
      return false
    end
  end
  print('PASS: Commands registered')
  return true
end

-- Test 5: Check provider module
local function test_provider()
  local provider = require('term-llm.provider')

  -- Test set/get
  provider.set('anthropic')
  if provider.get() ~= 'anthropic' then
    print('FAIL: provider.set/get not working')
    return false
  end

  -- Test clear
  provider.clear()
  if provider.get() ~= nil then
    print('FAIL: provider.clear not working')
    return false
  end

  -- Test list
  local list = provider.list()
  if #list < 5 then
    print('FAIL: provider.list should return multiple providers')
    return false
  end

  print('PASS: Provider module works')
  return true
end

-- Run all tests
local function run_tests()
  print('=== term-llm-nvim tests ===')
  print('')

  local tests = {
    test_load,
    test_submodules,
    test_setup,
    test_commands,
    test_provider,
  }

  local passed = 0
  local failed = 0

  for _, test in ipairs(tests) do
    if test() then
      passed = passed + 1
    else
      failed = failed + 1
    end
  end

  print('')
  print(string.format('Results: %d passed, %d failed', passed, failed))

  return failed == 0
end

-- Export for use
return {
  run = run_tests,
}
