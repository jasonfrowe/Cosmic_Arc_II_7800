-- TALK test: see tools/test_talk.sh
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local function mem() return manager:machine().devices[":maincpu"].spaces["program"] end
-- story/people.txt
local people, key = {}, nil
for ln in io.lines(os.getenv("PEOPLE")) do
  local nm, k, v = ln:match("^%[(.+)%]"), ln:match("^(%l+):%s*(.-)%s*$")
  if nm then people[#people + 1] = {name = nm}
  elseif k then key = k; people[#people][k] = {v}
  elseif ln:match("^%s+%S") then table.insert(people[#people][key], ln:match("^%s*(.-)%s*$")) end
end
local out, bad = {}, {}
local function check(name, ok, detail) if not ok then table.insert(bad, name); print("talk: WRONG: " .. name .. " (" .. (detail or "") .. ")") end; table.insert(out, name) end
local steps, si, t0, f = {}, 1, 0, 0
local function step(wait, press, fn) table.insert(steps, {wait, press, fn}) end
local function txt(row, col) local m = mem(); local base = (row < 6) and (0x2200 + row * 40) or (0x2700 + (row - 6) * 40)
  local t = {}; for i = col, 39 do local c = m:read_u8(base + i) // 2 + 32; t[#t + 1] = (c >= 32 and c < 96) and string.char(c) or "~" end
  return (table.concat(t):gsub("%s+$", "")) end
local LV = {"poor", "stranger", "trusted", "friend"}
local PTS = {0, 3, 4, 13, 14, 23, 24, 30, 8, 18, 27}               -- each level's ends
local WANT = {1, 1, 2, 2, 3, 3, 4, 4, 2, 3, 4}
step(300, nil, nil)
step(100, "P1 Button 1", nil)                                   -- New Game
step(5, nil, function() local t = {}; for i = 0, 10 do t[#t + 1] = mem():read_u8(0x147 + i) end
  check("a new voyage: all strangers (8)", table.concat(t, " ") == "8 8 8 8 8 8 8 8 8 8 8", table.concat(t, " ")) end)
step(40, "P1 Button 1", nil)                                    -- dock at home
for p = 0, 10 do
  step(5, nil, function() local m = mem(); local n = 0
    for s = 0, 63 do if m:read_u8(0x2680 + s) & 3 == 1 then
      if n == p then m:write_u8(0x2590, s); m:write_u8(0x259C, s); m:write_u8(0x259E, (m:read_u8(0x2680 + s) >> 6) == 0 and 5 or 4) end
      n = n + 1 end end
    m:write_u8(0x147 + p, PTS[p + 1]); m:write_u8(0x16C, 255); m:write_u8(0x16D, 7); m:write_u8(0x27FB, 2) end)   -- (the SHIPYARD tab)
  step(16, "P1 Button 2", nil)
  step(40, nil, nil)                                            -- (their offer worked out: jobs.asm)
  step(8, nil, function() local m = mem(); local who, lv = people[p + 1], WANT[p + 1]
    check(who.name .. ": the TALK screen", m:read_u8(0x259B) == 4 and m:read_u8(0x23EE) == 8 and m:read_u8(0x22F0) == p,
      string.format("go %d, bank %d, person %d", m:read_u8(0x259B), m:read_u8(0x23EE), m:read_u8(0x22F0)))
    check(who.name .. ": name and title", txt(1, 10) == who.name and txt(2, 10) == who.title[1], txt(1, 10) .. " / " .. txt(2, 10))
    check(who.name .. ": standing", txt(3, 10) == "STANDING  " .. LV[lv]:upper(), txt(3, 10))
    for i = 1, 3 do check(who.name .. ": line " .. i, txt(5 + i, 1) == (who[LV[lv]][i] or ""), txt(5 + i, 1)) end
    for r = 1, 4 do                                             -- the portrait: a 320C object of 14 bytes a row, holey DMA off
      local dl, found = 0x1880 + r * 160, false
      while m:read_u8(dl + 1) & 0x5F ~= 0 do
        if m:read_u8(dl + 1) & 0x1F ~= 0 then dl = dl + 4 else
          if m:read_u8(dl + 1) == 0xC0 and m:read_u8(dl + 3) == 0x92 then found = true end; dl = dl + 5 end end
      check(who.name .. ": the portrait's row " .. r, found and m:read_u8(0x1809 + r * 3) == 0x0F, string.format("%s, DLL %02X", tostring(found), m:read_u8(0x1809 + r * 3)))
    end end)
  step(16, "P1 Button 2", nil)
  step(8, nil, function() local m = mem(); local tab = p <= 2 and 4 or 0
    local holey = true; for r = 0, 11 do if m:read_u8(0x1809 + r * 3) & 0x40 == 0 then holey = false end end
    check(people[p + 1].name .. ": back at the port", m:read_u8(0x259B) == 0 and m:read_u8(0x23EE) == 4 and m:read_u8(0x22FC) == 2 and m:read_u8(0x27FB) == tab and holey,
      string.format("go %d, bank %d, view %d, tab %d (%d), holey %s", m:read_u8(0x259B), m:read_u8(0x23EE), m:read_u8(0x22FC), m:read_u8(0x27FB), tab, tostring(holey))) end)
end
emu.register_frame_done(function()
  f = f + 1
  local held = {}
  local st = steps[si]
  if st then
    if f - t0 == 1 and st[3] then st[3]() end
    if st[2] and f - t0 >= 2 and f - t0 <= 6 then held[st[2]] = true end
    if f - t0 >= st[1] then si = si + 1; t0 = f end
  else
    print(string.format("talk: %d checks at %d ports, %d wrong", #out, #people, #bad))
    print("result " .. ((#bad == 0 and #out > 100) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
