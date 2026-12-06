-- commit: 46a1b268
-- category: revert
-- reason: Old print() ignores a __tostring metamethod for numbers.
debug.setmetatable(0, {__tostring = function(n) return "N" end})
print(1, 2.5)
debug.setmetatable(0, nil)
