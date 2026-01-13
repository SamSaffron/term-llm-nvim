local M = {}

M.config = {
  provider = nil,
  model = nil,
}

-- Persistence file path
local function get_state_file()
  local data_dir = vim.fn.stdpath('data')
  return data_dir .. '/term-llm-provider.json'
end

-- Load state from disk
local function load_state()
  local file = get_state_file()
  local f = io.open(file, 'r')
  if not f then
    return {
      edit = { provider = nil, model = nil },
      ask = { provider = nil, model = nil },
    }
  end
  local content = f:read('*a')
  f:close()
  local ok, data = pcall(vim.json.decode, content)
  if ok and data then
    return {
      edit = data.edit or { provider = nil, model = nil },
      ask = data.ask or { provider = nil, model = nil },
    }
  end
  return {
    edit = { provider = nil, model = nil },
    ask = { provider = nil, model = nil },
  }
end

-- Save state to disk
local function save_state(s)
  local file = get_state_file()
  local f = io.open(file, 'w')
  if f then
    f:write(vim.json.encode(s))
    f:close()
  end
end

-- Load persisted state on module load
local state = load_state()

function M.get(mode)
  mode = mode or 'edit'
  return state[mode].provider or M.config.provider
end

function M.get_model(mode)
  mode = mode or 'edit'
  return state[mode].model or M.config.model
end

-- Returns "provider:model" or just "provider" for CLI
function M.get_full(mode)
  local p = M.get(mode)
  local m = M.get_model(mode)
  if p and m then
    return p .. ':' .. m
  end
  return p
end

function M.set(p, m, mode)
  mode = mode or 'edit'
  state[mode].provider = p
  state[mode].model = m
  save_state(state)
end

function M.set_model(m, mode)
  mode = mode or 'edit'
  state[mode].model = m
  save_state(state)
end

function M.clear(mode)
  if mode then
    state[mode].provider = nil
    state[mode].model = nil
  else
    state.edit = { provider = nil, model = nil }
    state.ask = { provider = nil, model = nil }
  end
  save_state(state)
end

function M.list()
  return {
    'anthropic:claude-sonnet-4-5',
    'anthropic:claude-opus-4-5',
    'anthropic:claude-haiku-4-5',
    'openai:gpt-5.2',
    'openai:gpt-5.2-codex',
    'openai:gpt-5.2-codex-xhigh',
    'gemini:gemini-3-flash-preview',
    'gemini:gemini-3-pro-preview',
    'zen:glm-4.7-free',
    'ollama',
    'lmstudio',
    'openai-compat',
    'openrouter',
  }
end

return M
