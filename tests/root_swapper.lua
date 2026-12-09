-- Checks root detection against a temporary directory tree.
-- Run from the repo root: nvim --clean --headless -l tests/root_swapper.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(root)

local swapper = require("root_swapper")

local tmp = vim.fn.resolve(vim.fn.tempname())
local project = tmp .. "/project"
local sub = project .. "/sub"
vim.fn.mkdir(sub .. "/deeper", "p")
vim.fn.writefile({}, project .. "/Gemfile")
vim.fn.writefile({}, sub .. "/package.json")
vim.fn.writefile({}, sub .. "/deeper/file.txt")

local failures = {}
local function check(name, expected)
  vim.cmd.edit(vim.fn.fnameescape(sub .. "/deeper/file.txt"))
  swapper.swap_root()
  local actual = vim.fn.getcwd(0)
  if actual == expected then
    print("ok   " .. name)
  else
    print("FAIL " .. name .. "\n     expected " .. expected .. "\n     got      " .. actual)
    failures[#failures + 1] = name
  end
  vim.cmd("silent! %bwipeout!")
end

swapper.setup()
check("default indicators find the Gemfile", project)

swapper.setup({ root_indicators = { "package.json" } })
check("new indicators from setup() replace roots cached with the old ones", sub)

swapper.setup()
check("going back to the defaults finds the Gemfile again", project)

vim.fn.delete(tmp, "rf")
if #failures > 0 then
  print(#failures .. " failed")
  os.exit(1)
end
print("all passed")
