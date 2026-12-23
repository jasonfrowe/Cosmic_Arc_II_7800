-- SWITCH test: see tools/test_switch.sh. Goes round the modes (RUN 1: a new
-- voyage; 2: that one continued, and everywhere else; 3: the opening), and takes a shot of each
-- frame a bank changes in and of the 13 after; says which is which.
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do for name, field in pairs(port.fields) do fields[name] = field end end
local function mem() return manager:machine().devices[":maincpu"].spaces["program"] end
local function r(a) return mem():read_u8(a) end
local function w(a, v) mem():write_u8(a, v) end
local steps, si, t0, f, last, left, shot = {}, 1, 0, 0, nil, 0, 0
local function step(n, press, fn) steps[#steps + 1] = {n, press, fn} end
step(300)
step(200, "P1 Button 1")                                      -- the title: the voyages
step(200, "P1 Button 1")                                      -- the first slot
if os.getenv("RUN") == "2" then
  step(100, "P1 Button 1")                                    -- dock at sector 1
  for i = 1, 3 do step(30, "P1 Button 2") end                 -- its tabs: TALK the fourth,
  step(60, "P1 Button 2")                                     --  and on
  step(60, nil, function() w(0x259B, 1) end)                  -- an encounter
  step(120, nil, function() w(0x238C, 4) end)                 -- over: the map
  step(120, nil, function() w(0x259B, 2) end)                 -- a planet
  step(200, nil, function() w(0x2714, 3) end)                 -- and up again
end
if os.getenv("RUN") == "3" then
  step(60, "P1 Button 2")                                     -- past the pictures: Oma Brisk
  step(60, "P1 Button 2")                                     -- past her: docked
end
emu.register_frame_done(function()
  f = f + 1
  local b = r(0x23EE)
  if b ~= last and f > 200 then print(string.format("switch %d %d %d", last, b, shot)); left = 14 end
  last = b
  if left > 0 then manager:machine():video():snapshot(); shot = shot + 1; left = left - 1 end
  local held, st = {}, steps[si]
  if st then
    if f - t0 == 1 and st[3] then st[3]() end
    if st[2] and f - t0 >= 2 and f - t0 <= 6 then held[st[2]] = true end
    if f - t0 >= st[1] then si = si + 1; t0 = f end
  else manager:machine():exit() end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
