-- commit: base
-- category: base
-- reason: Mods can match error text.
local cases = {
  function() return nil + 1 end,
  function() local t = nil; return t.x end,
  function() return #5 end,
  function() return {} < {} end,
  function() return ("x"):rep(-1) .. nil end,
  function() error({}) end,
  function() error("msg", 2) end,
  function() return string.rep() end,
  function() return setmetatable(1, {}) end,
  function() return tostring() end,
  function() return ("abc"):bad() end,
  function() local a = "x" + 1 end,
}
for i, f in ipairs(cases) do print(i, pcall(f)) end
print(select(2, loadstring("x = = 1")))
print(select(2, loadstring("for i = 1 do end")))
