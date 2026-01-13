-- Sample file for testing term-llm-nvim
-- Try selecting these lines and pressing <leader>te

local function hello()
  print("Hello, world!")
end

local function add(a, b)
  return a + b
end

-- Test: Select the hello function and ask to "add a name parameter"
-- Test: Select the add function and ask to "add error handling for non-numbers"

hello()
print(add(1, 2))
