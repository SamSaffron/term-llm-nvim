# term-llm-nvim

A Neovim plugin that integrates with [term-llm](https://github.com/samsaffron/term-llm) CLI for AI-powered code editing and Q&A directly from your editor.

## Features

- **Edit code with AI**: Select text and describe changes in natural language
- **Ask questions**: Get AI explanations about code with optional context from your current file
- **Multiple providers**: Supports Anthropic, OpenAI, Gemini, Ollama, LM Studio, and more
- **Persistent provider selection**: Provider/model choices are saved between sessions
- **Separate providers for edit/ask**: Configure different models for editing vs asking
- **Interactive diff review**: Review and approve changes before they're applied

## Requirements

- Neovim 0.7+
- [term-llm](https://github.com/samsaffron/term-llm) CLI installed and configured
- API keys configured for your chosen provider(s)

## Installation

### lazy.nvim

```lua
{
  'samsaffron/term-llm-nvim',
  config = function()
    require('term-llm').setup({
      -- optional configuration
    })
  end,
}
```

### packer.nvim

```lua
use {
  'samsaffron/term-llm-nvim',
  config = function()
    require('term-llm').setup()
  end
}
```

### vim-plug

```vim
Plug 'samsaffron/term-llm-nvim'
```

Then in your init.lua:
```lua
require('term-llm').setup()
```

### Manual

Clone to your Neovim packages directory:

```bash
git clone https://github.com/samsaffron/term-llm-nvim \
  ~/.local/share/nvim/site/pack/plugins/start/term-llm-nvim
```

## Configuration

Default configuration with all options:

```lua
require('term-llm').setup({
  -- Default provider (optional, can be selected interactively)
  provider = nil,  -- e.g., 'anthropic:claude-sonnet-4-5'

  -- Keymaps (set to false to disable)
  keymaps = {
    edit = '<leader>te',     -- Edit with AI
    ask = '<leader>ta',      -- Ask AI a question
    provider = '<leader>tp', -- Select provider
  },

  -- Floating window settings
  ui = {
    width = 60,
    height = 5,
    border = 'rounded',  -- 'single', 'double', 'rounded', 'solid', 'shadow', 'none'
  },

  -- Terminal split settings
  terminal = {
    position = 'botright',  -- 'botright', 'topleft', 'vertical', etc.
    size = 15,              -- Height (or width for vertical splits)
  },
})
```

### Disabling Default Keymaps

To set your own keymaps:

```lua
require('term-llm').setup({
  keymaps = {
    edit = false,
    ask = false,
    provider = false,
  },
})

-- Custom keymaps
vim.keymap.set('v', '<leader>e', function()
  vim.cmd('TermLLMEdit')
end, { desc = 'Edit with AI' })
```

## Usage

### Commands

| Command | Description |
|---------|-------------|
| `:TermLLMEdit [instruction]` | Edit current file or selection with AI. Opens input prompt if no instruction given. |
| `:TermLLMAsk [question]` | Ask AI a question, optionally with file context. |
| `:TermLLMProvider [provider]` | Set provider directly or open picker if no argument. |

### Default Keymaps

| Mode | Key | Action |
|------|-----|--------|
| Normal | `<leader>te` | Edit entire file with AI |
| Visual | `<leader>te` | Edit selected lines with AI |
| Normal | `<leader>ta` | Ask AI a question |
| Visual | `<leader>ta` | Ask AI about selected code |
| Normal | `<leader>tp` | Open provider picker |

### Workflow

1. **Edit code**: Select text (or not, to edit entire file), press `<leader>te`
2. **Enter instruction**: Type what you want changed in the floating prompt
3. **Change provider** (optional): Press `<C-p>` in the prompt to select a different provider
4. **Submit**: Press `<Enter>` to send to the AI
5. **Review diff**: The terminal shows a diff of proposed changes
6. **Accept/reject**: Follow term-llm prompts to apply or discard changes
7. **Close**: Press `q` to close the terminal when done

### Input Prompt Keys

| Key | Action |
|-----|--------|
| `<Enter>` | Submit instruction |
| `<Esc>` | Cancel (in normal mode) |
| `q` | Cancel (in normal mode) |
| `<C-p>` | Open provider picker |
| `<S-Enter>` / `<C-Enter>` | Insert newline (for multi-line instructions) |

## Providers

The plugin supports multiple LLM providers through term-llm:

- **anthropic**: Claude models (claude-sonnet-4-5, claude-opus-4-5, claude-haiku-4-5)
- **openai**: GPT models
- **gemini**: Google Gemini models
- **ollama**: Local models via Ollama
- **lmstudio**: Local models via LM Studio
- **openai-compat**: Any OpenAI-compatible API
- **openrouter**: OpenRouter aggregator

### Provider Format

Providers use the format `provider:model`, for example:
- `anthropic:claude-sonnet-4-5`
- `openai:gpt-5.2`
- `ollama` (uses default model)

### Separate Edit/Ask Providers

The plugin maintains separate provider selections for edit and ask commands. This lets you use a more capable (and expensive) model for edits while using a faster model for questions.

Provider selections persist across Neovim sessions (stored in `~/.local/share/nvim/term-llm-provider.json`).

## License

MIT

## Related

- [term-llm](https://github.com/samsaffron/term-llm) - The CLI tool this plugin wraps
