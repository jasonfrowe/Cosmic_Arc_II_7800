-- A planet's clear (the Ark leaves by itself) only with every creature and
-- both crates delivered, and not once the klaxon's sounded.
-- tools/test_clear.sh
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local function mem() return manager:machine().devices[":maincpu"].spaces["program"] end
local out, bad = {}, {}
local function check(name, ok, detail) table.insert(out, string.format("%s: %s%s", name, ok and "ok" or "WRONG", detail and (" (" .. detail .. ")") or "")); if not ok then table.insert(bad, name) end end
local steps, si, t0, f = {}, 1, 0, 0
local function step(wait, press, fn) table.insert(steps, {wait, press, fn}) end
local function allcaught(m) m:write_u8(0x2716, m:read_u8(0x2717) - m:read_u8(0x27B9)) end
local function state() return mem():read_u8(0x2714) end
step(300, nil, nil)
step(100, "P1 Button 1", nil)                                  -- New Game
step(5, nil, function() local m = mem()
  m:write_u8(0x2680, 2); m:write_u8(0x25D5, 0); m:write_u8(0x22FB, 0); m:write_u8(0x27F7, 1) end)
step(40, "P1 Button 1", nil)                                   -- land
step(260, nil, function() end)
step(30, nil, function() allcaught(mem()) end)                 -- the creatures, not the crates
step(5, nil, function() local m = mem()
  check("creatures caught, crates left: stays", state() == 0, string.format("state %d, crates %d %d", state(), m:read_u8(0x2760), m:read_u8(0x2761))) end)
step(30, nil, function() local m = mem()                       -- the crates too, the klaxon going
  m:write_u8(0x27D2, 1); m:write_u8(0x2760, 0); m:write_u8(0x2761, 0); allcaught(m) end)
step(5, nil, function()
  check("everything, after the klaxon: stays", state() == 0, "state " .. state()) end)
step(10, nil, function() mem():write_u8(0x27D2, 0) end)        -- before the klaxon
step(5, nil, function()
  check("everything, before the klaxon: clear", state() == 1, "state " .. state()) end)
emu.register_frame_done(function()
  f = f + 1
  local held = {}
  local st = steps[si]
  if st then
    if f - t0 == 1 and st[3] then st[3]() end
    if st[2] and f - t0 >= 2 and f - t0 <= 6 then held[st[2]] = true end
    if f - t0 >= st[1] then si = si + 1; t0 = f end
  else
    print("clear: " .. table.concat(out, "; "))
    print("result " .. ((#bad == 0 and #out >= 3) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
