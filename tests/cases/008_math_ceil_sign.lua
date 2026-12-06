-- commit: 674afcd4
-- category: same
-- reason: The fix changed only the SSE interpreter. Noita uses the x87 interpreter.
local function s(x) return (1 / x < 0) and "-0" or tostring(x) end
local function run()
  local o = {}
  for _, v in ipairs{-0.9, -0.5, -0.1, -0, 0, 0.1, 0.9, -1.5, 1.5} do
    o[#o + 1] = s(math.ceil(v)) .. "/" .. s(math.floor(v))
  end
  return table.concat(o, " ")
end
local r
for i = 1, 100 do r = run() end
print(r)
