-- Gunships: one at a time (energy held full); each should park soon after
-- coming in, on its own side of the Ark (not cross the screen over it).
-- A parked one is taken away and the next comes.
-- tools/test_gunship.sh
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local f, n, worst, crossed, never = 0, 0, 0, 0, 0
local seen = {}
local WANT = 20
emu.register_frame_done(function()
  local m = manager:machine().devices[":maincpu"].spaces["program"]
  m:write_u8(0x259F, 1)                       -- (test: fire on the title, straight into deep space)
  m:write_u8(0x23EF, 1)                       -- no planets
  f = f + 1
  local hold = {}
  if f >= 300 and f <= 305 then hold["P1 Button 1"] = true end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(hold[name] and 1 or 0) end end
  if f <= 330 then return end
  m:write_u8(0x2386, 96)
  local any = false
  for i = 0, 5 do
    if m:read_u8(0x2460 + i) == 2 then
      any = true
      local x, y = m:read_u8(0x2466 + i), m:read_u8(0x2472 + i)
      local s = seen[i]
      if not s then s = {f0 = f, x0 = x, y0 = y}; seen[i] = s end
      local still = m:read_u8(0x247E + i) == 0 and m:read_u8(0x2484 + i) == 0 and m:read_u8(0x248A + i) == 0 and m:read_u8(0x2490 + i) == 0
      if still and f - s.f0 > 2 then
        local t = f - s.f0
        local side = (s.x0 <= 6 or s.x0 >= 153) and ((s.x0 - 80) * (x - 80) <= 0) or
                     (not (s.x0 <= 6 or s.x0 >= 153)) and ((s.y0 - 95) * (y - 95) <= 0)
        if side then crossed = crossed + 1 end
        if t > worst then worst = t end
        n = n + 1
        print(string.format("gunship %d: in at %d,%d, parked at %d,%d after %d frames%s", n, s.x0, s.y0, x, y, t, side and " (the far side)" or ""))
        m:write_u8(0x2460 + i, 0); seen[i] = nil
      elseif f - s.f0 > 600 then
        never = never + 1; n = n + 1
        print(string.format("gunship %d: in at %d,%d, not parked after 600 frames (at %d,%d)", n, s.x0, s.y0, x, y))
        m:write_u8(0x2460 + i, 0); seen[i] = nil
      end
    elseif seen[i] then seen[i] = nil
    end
  end
  if not any and m:read_u8(0x24C2) == 0 then m:write_u8(0x24C1, 0); m:write_u8(0x24C2, 1); m:write_u8(0x24C3, 2) end
  if n >= WANT or f > 40000 then
    print(string.format("gunships %d %d %d %d", n, crossed, never, worst))
    manager:machine():exit()
  end
end)
