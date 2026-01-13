.PHONY: test test-interactive

test:
	RUN_TESTS=1 nvim --headless -u test/minimal_init.lua

test-interactive:
	nvim -u test/minimal_init.lua test/sample.lua
