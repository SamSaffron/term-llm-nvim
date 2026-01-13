# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

term-llm-nvim is a Neovim plugin (Lua) that integrates with the `term-llm` CLI for AI-powered code editing. It allows users to select text, enter edit instructions via a floating window, and apply LLM-generated edits.

## Commands

```bash
make test              # Run headless automated tests
make test-interactive  # Open nvim with plugin loaded for manual testing
```

## Architecture

```
lua/term-llm/
├── init.lua      # Entry point: setup(), commands, keymaps
├── ui.lua        # Floating windows for instruction input and provider picker
├── edit.lua      # Builds term-llm CLI command, runs in terminal split
└── provider.lua  # Session-scoped provider/model state management

plugin/term-llm.vim  # Vim autoload trigger
```

**Flow**: User triggers edit → `init.lua` captures visual selection → `ui.lua` shows floating input → user enters instruction → `edit.lua` runs `term-llm edit` in terminal split → user approves diff → buffer reloads.

**Provider format**: Uses `provider:model` format (e.g., `anthropic:claude-sonnet-4-5`). The `provider.lua` module stores session state and `get_full()` returns the CLI-compatible string.

## Dependencies

- Requires `term-llm` CLI installed and configured
- Neovim 0.7+ (uses native Lua API for floating windows)
- No external nvim plugin dependencies
