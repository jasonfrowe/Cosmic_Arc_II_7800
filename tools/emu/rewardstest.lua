-- REWARDS test: see tools/test_rewards.sh (PART: which)
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local function mem() return manager:machine().devices[":maincpu"].spaces["program"] end
local function r(a) return mem():read_u8(a) end
local function w(a, v) mem():write_u8(a, v) end
local SNAP = os.getenv("SNAP")
local function snap() if SNAP then manager:machine():video():snapshot() end end
local n, bad = 0, 0
local function check(name, ok, detail) n = n + 1; if not ok then bad = bad + 1; print("rewards: WRONG: " .. name .. " (" .. tostring(detail or "") .. ")") end end
local steps, si, t0, f = {}, 1, 0, 0
local function step(wait, press, fn) table.insert(steps, {wait, press, fn}) end
local function txt(row, col) local base = (row < 6) and (0x2200 + row * 40) or (0x2700 + (row - 6) * 40)
  local t = {}; for i = col, 39 do local c = r(base + i) // 2 + 32; t[#t + 1] = (c >= 32 and c < 96) and string.char(c) or "~" end
  return (table.concat(t):gsub("%s+$", "")) end
local PART, note = os.getenv("PART"), ""
local ST, WHO, DUE, TIME, PAY, DST, SIZE, WANT = 0, 1, 2, 4, 5, 7, 8, 9
local J, O = 0x152, 0x170
local ports = {}
local function tier(s) return r(0x2680 + s) >> 6 end
local function creds() return tonumber(string.format("%02X%02X%02X", r(0x2594), r(0x2595), r(0x2596))) end
local function setcreds(v) local h = string.format("%06d", v); for i = 0, 2 do w(0x2594 + i, tonumber(h:sub(2 * i + 1, 2 * i + 2), 16)) end end
local function dump(b) local t = {}; for i = 0, 13 do t[#t + 1] = r(b + i) end; return table.concat(t, " ") end
local function setdate(d) w(0x2592, d & 255); w(0x2593, d >> 8) end
local function stands(v) for i = 0, 10 do w(0x147 + i, v) end end
local function standing() local t = {}; for i = 0, 10 do t[#t + 1] = r(0x147 + i) end; return table.concat(t, " ") end
local function at(p) w(0x2590, ports[p + 1]); w(0x259C, ports[p + 1]); w(0x259E, tier(ports[p + 1]) == 0 and 5 or 4) end
local function stasis(...) local v = {...}; for i = 0, 5 do w(0x256B + i, v[i + 1] or 0) end end
local function talk(p, fn)
  step(4, nil, function() at(p); w(0x27FB, 2) end)
  step(14, "P1 Button 2", nil)
  step(45, nil, nil)
  step(2, nil, function() check("the TALK screen of " .. p, r(0x259B) == 4 and r(0x22F0) == p, r(0x259B) .. " " .. r(0x22F0)); fn() end)
end
local function untalk() step(14, "P1 Button 2", nil); step(6, nil, nil) end
step(300, nil, nil)
if PART:match("^pay") then                                        -- (straight into deep space, no planets)
  step(1, nil, function() w(0x259F, 1); w(0x23EF, 1) end)
  step(100, "P1 Button 1", nil)
else
  step(100, "P1 Button 1", nil)
  step(40, "P1 Button 1", function() ports = {}; for s = 0, 63 do if r(0x2680 + s) & 3 == 1 then ports[#ports + 1] = s end end; w(0x16F, 12) end)   -- (the story done)
end

-- a tab of person p's port
local function tab(p, t, fn, sel)
  step(6, nil, function() at(p); w(0x22FC, 2); w(0x27FB, t); w(0x22FB, sel or 0); w(0x259D, 0); w(0x27F7, 1) end)
  step(2, nil, fn)
end
local function rows(a, b) local t = {}; for i = a, b do t[#t + 1] = txt(i, 1) end; return table.concat(t, "/") end
if PART == "gifts" then
  local HULL, hull, c0 = {[4] = 1, [7] = 1, [10] = 1}, 0, 0
  step(2, nil, function() w(0x2588, 3); w(0x258F, 115); setdate(100); stands(8); hull = 3; check("nothing yet", r(0x16C) == 0 and r(0x16D) == 0 and r(0x16E) == 0) end)
  local fav, keep = {}, {}
  for l in io.lines(os.getenv("PEOPLE")) do
    local a, b = l:match("^favour: (.+)$"), l:match("^keepsake: (.+)$")
    if a then fav[#fav + 1] = a end; if b then keep[#keep + 1] = b end
  end
  for p = 0, 10 do
    step(1, nil, function() setdate(100 + p); stands(8); w(0x147 + p, 13) end)
    talk(p, function() check("a stranger: no favour shown", txt(4, 10) == "", txt(4, 10)) end)
    untalk()
    step(1, nil, function() w(0x147 + p, 23) end)
    talk(p, function() check("trusted: the favour, no keepsake", txt(4, 10) == fav[p + 1] and txt(6, 1) ~= "A KEEPSAKE, FROM A FRIEND:", txt(4, 10)); if p == 5 then snap() end end)
    untalk()
    step(1, nil, function() w(0x147 + p, 24); if p == 10 then w(0x2588, 30); hull = 30 end; setcreds(1000) end)
    talk(p, function()
      check("a friend's keepsake", txt(6, 1) == "A KEEPSAKE, FROM A FRIEND:" and txt(7, 1) == keep[p + 1] and txt(9, 1) == string.format("KEEPSAKES %02d/11", p + 1), rows(6, 11))
      check("kept", (r(0x16C) | r(0x16D) << 8) == (2 << p) - 1, r(0x16C) .. " " .. r(0x16D))
      if p == 10 then check("the hull at its most: 500 credits", creds() == 1500 and r(0x2588) == 30 and txt(8, 1) == "... AND 500 CREDITS", creds() .. rows(8, 8))
      else if HULL[p] then hull = hull + 1 end
        check("a hull upgrade from three", r(0x2588) == hull and creds() == 1000 and (txt(8, 1) == (HULL[p] and "... AND A HULL UPGRADE" or "")) and r(0x258F) == 100 + 5 * hull, r(0x2588) .. rows(8, 8)) end
      if p == 1 or p == 4 or p == 10 then snap() end end)
    step(14, "P1 Left", nil)
    step(2, nil, function() check("left does nothing", r(0x17E) == 5, r(0x17E)) end)
    step(14, "P1 Button 1", nil)
    step(4, nil, function() check("on to the job", r(0x17E) == 0 and txt(6, 1) ~= "A KEEPSAKE, FROM A FRIEND:", rows(6, 7)) end)
    untalk()
    talk(p, function() check("only once", r(0x17E) == 0 and r(0x2588) == hull, r(0x17E)) end)
    untalk()
  end
  step(6, nil, function() for a = 0x25F5, 0x25F6 do w(a, 255); w(a + 9, 255) end; w(0x22FC, 0); w(0x22FB, 0); w(0x259D, 0); w(0x27F7, 1) end)
  step(4, nil, function() check("KEEPSAKES earned, announced", r(0x16E) == 0x11 and txt(3, 1):match("KEEPSAKES"), r(0x16E) .. txt(3, 1)); snap(); w(0x259D, 0); w(0x27F7, 1) end)
  step(6, nil, function() check("... only once", not txt(3, 1):match("KEEPSAKES"), txt(3, 1)) end)
  for i = 1, 3 do step(30, "P1 Button 2", nil) end
  step(4, nil, function() check("the achievements", r(0x22F7) == 1 and r(0x259B) == 3, r(0x22F7)); w(0x22FB, 12); w(0x27F7, 1) end)
  step(14, "P1 Down", nil)
  step(6, nil, function() check("the fifth row", r(0x22FB) == 16 and txt(10, 1):match("^KEEPSAKES") and txt(11, 1) == "A KEEPSAKE FROM ALL 11 PEOPLE 11/11", r(0x22FB) .. rows(10, 11)); snap() end)
  step(14, "P1 Up", nil)
  step(4, nil, function() check("and up again", r(0x22FB) == 12, r(0x22FB)) end)
elseif PART == "favours" then
  -- Pell: 3 more days for a paid parcel (the time is even without)
  local parcels = {[13] = 0, [14] = 0}
  for i = 1, 8 do for _, s in ipairs({13, 14}) do
    step(1, nil, function() stands(8); w(0x148, s); w(J, 0); setdate(100 + 3 * i) end)
    talk(5, function() if r(O) & 0xC7 == 2 then parcels[s] = parcels[s] + 1; check("Pell at " .. s .. ": the days for a parcel", r(O + TIME) % 2 == s - 13, dump(O)) end end)
    untalk()
  end end
  step(1, nil, function() check("parcels seen", parcels[13] > 0 and parcels[14] > 0, parcels[13] .. " " .. parcels[14]) end)
  -- bounties: Lady Zill's port a quarter up, Sango Duval's never fall (row 7 on: each kind's)
  local function prices() local t = {}; for i = 1, 11 do local v = txt(i, 1):match("BOUNTY +(%d+)"); if v then t[#t + 1] = tonumber(v) end end; return t end
  local was
  local function bounty(p, who, glut, a, b, name, ok)
    tab(p, 1, function() end)
    step(6, nil, function() stands(8); w(0x147 + who, a); w(0x25CA + p, glut); w(0x27F7, 1) end)
    step(2, nil, function() was = prices() end)
    step(6, nil, function() w(0x147 + who, b); w(0x27F7, 1) end)
    step(2, nil, function() local now = prices(); local good = #was >= 5 and #was == #now
      for i = 1, #was do good = good and ok(was[i], now[i]) end
      check(name, good, table.concat(was, " ") .. " / " .. table.concat(now, " ")) end)
  end
  bounty(3, 3, 0, 13, 14, "Lady Zill's bounties", function(x, y) return y == x + x // 4 end)
  bounty(6, 3, 0, 13, 14, "... only at hers", function(x, y) return y == x end)
  bounty(8, 8, 4, 13, 14, "Sango Duval's bounties", function(x, y) return y == x * 2 or y == x * 2 + 1 end)
  bounty(6, 8, 4, 13, 14, "... only at his", function(x, y) return y == x end)
  -- repairs
  local each = {}
  for _, s in ipairs({13, 14}) do
    step(1, nil, function() stands(8); w(0x14B, s); w(0x2588, 0); w(0x258F, 100); w(0x2386, 90); setcreds(1000) end)
    tab(4, 2, function() for i = 1, 11 do local v = txt(i, 1):match("(%d) A POINT"); if v then each[s] = tonumber(v) end end end)
    step(14, "P1 Button 1", nil)
    step(4, nil, function() check("Tender Six at " .. s .. ": repairs", each[s] and r(0x2386) == 100 and creds() == 1000 - 10 * each[s] and each[s] == ({4, 5, 6, 8})[tier(ports[5]) + 1] // (s - 12), tostring(each[s]) .. " " .. creds() .. " " .. r(0x2386)) end)
  end
  -- the chart: every port with Vane's, a blinker world with Wren's
  for _, s in ipairs({13, 14}) do
    step(1, nil, function() at(6); stands(8); w(0x14C, s); w(0x151, s); for i = 0, 63 do w(0x26C0 + i, 0) end; w(0x26C0 + ports[7], 1); w(J, 0) end)
    tab(6, 0, function() end, 3)
    step(14, nil, function() setdate(100); w(0x16B, 10); w(0x2680 + ports[7], r(0x2680 + ports[7]) & 0x3F) end)
    step(2, nil, function() w(0x22FC, 2); w(0x27FB, 0); w(0x22FB, 3) end)
    step(20, "P1 Button 1", nil)
    step(4, nil, function() w(0x259D, 0) end)
    step(30, "P1 Button 2", nil)
    step(40, nil, function() local n = 0
      for i, q in ipairs(ports) do local c = r(0x2640 + q); local row, col = 1 + (c >> 4), 3 * (c & 15) + 2
        local b = r((row < 6 and 0x2200 or 0x2700 - 240) + row * 40 + col); if b >= 128 or b ~= 0 then n = n + 1 end end
      local blk = r(0x23CD)
      check("the chart with Vane and Wren at " .. s, r(0x22FC) == 1 and n >= (s == 14 and 11 or 1) and (s == 14 or n < 6), n .. " ports, view " .. r(0x22FC))
      check("the blinker world", s == 13 and blk == 255 or s == 14 and blk < 64 and r(0x2680 + blk) & 3 == 2, blk) end)
    if s == 14 then                                              -- the cursor onto the blinkers; both halves of the flash
      step(4, nil, function() local c = r(0x2640 + r(0x23CD)); w(0x237E, c & 15); w(0x237F, c >> 4); w(0x27F7, 1); w(0x27F0, 0); note = "blinkers in " .. r(0x23CD) + 1 .. ", " end)
      step(3, nil, function() check("its label", txt(9, 30) == "BLINKERS" or txt(9, 29) == "FIRE: WARP", txt(9, 1)); w(0x237F, r(0x237F) == 0 and 1 or 0); w(0x27F0, 2) end)
      step(1, nil, snap)
      step(3, nil, function() w(0x27F0, 18) end)
      step(1, nil, snap)
    end
  end
elseif PART == "nebula8" or PART == "nebula14" then
  local a, odds = tonumber(PART:match("%d+")), nil
  local want
  for i = 1, 40 do
    step(5, nil, function() if not odds then at(6); stands(8); w(0x14D, a); w(J, 0); w(0x259D, 0); for q = 0x25F5, 0x25F6 do w(q, 255); w(q + 9, 255) end; w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1) end end)
    step(2, nil, function() if odds then return end
      for k = 0, r(0x22FA) - 1 do local d = r(0x22F0 + k); if d < 64 and tier(d) > 0 then w(0x22FB, k); w(0x2680 + d, r(0x2680 + d) & 0xC0 | 3)
        want = ({30, 45, 60})[tier(d)] + (a < 14 and 25 or 0) end end end)
    for k = 1, 9 do step(1, k <= 5 and "P1 Button 1" or nil, function() if not odds and r(0x259B) == 1 then odds = r(0x27F4) end end) end
  end
  step(1, nil, function() check("a nebula with Sister Ansel at " .. a, odds and odds == want, tostring(odds) .. ", not " .. tostring(want)); note = "odds " .. tostring(odds) .. "%, " end)
elseif PART == "depart8" or PART == "depart14" then
  local a, enc = tonumber(PART:match("%d+")), 0
  for i = 1, 30 do
    step(6, nil, function() if enc > 0 then return end
      at(6); local s = ports[7]; w(0x2680 + s, 0xC0 | r(0x2680 + s) & 0x3F); w(0x259E, 4); stands(8); w(0x14E, a); w(J, 0); w(0x259D, 0); w(0x22FC, 2); w(0x27FB, 0); w(0x22FB, 3); w(0x27F7, 1) end)
    step(8, "P1 Button 1", nil)
    step(12, nil, nil)
    step(2, nil, function() if r(0x23EE) == 2 then enc = enc + 1 elseif enc == 0 then check("left the port", r(0x22FC) == 0, r(0x22FC)) end end)
  end
  step(1, nil, function() check("leaving ports with Juno Kesh at " .. a, (a >= 14) == (enc == 0), enc); note = (enc > 0 and "met" or "nobody") .. ", " end)
elseif PART == "pay8" or PART == "pay14" then
  local a, got = tonumber(PART:match("%d+")), {}
  for i = 1, 60 do
    local ty, c0, k0, sl
    step(20, nil, function() w(0x2386, 96); w(0x150, a); ty = nil
      for s = 0, 5 do local t = r(0x2460 + s); if not ty and (t == 1 or t == 2) then ty, sl = t, s end end
      if not ty and r(0x24C2) == 0 then w(0x24C1, 0); w(0x24C2, 1); w(0x24C3, 1 + i % 2) end
      if ty then setcreds(950); c0, k0 = 950, r(0x25F7); w(0x249C + sl, 1); w(0x2368, r(0x2466 + sl) - 2); w(0x236C, r(0x2472 + sl) - 2); w(0x2378, 20); w(0x2370, 0); w(0x2374, 0); w(0x2364, 20) end end)
    step(2, nil, function() if ty and r(0x25F7) == k0 + 1 then got[ty] = (got[ty] or 0) + 1
      check("a pirate's bounty with Marrow at " .. a, creds() - c0 == ({10, 25})[ty] * (a >= 14 and 2 or 1), creds() - c0) end end)
  end
  step(1, nil, function() check("both kinds destroyed", got[1] and got[2], tostring(got[1]) .. " " .. tostring(got[2])) end)
end
emu.register_frame_done(function()
  f = f + 1
  local held = {}
  local st = steps[si]
  if st then
    if f - t0 == 1 and st[3] then st[3]() end
    if st[2] and (f - t0 >= 2 and f - t0 <= 6 or st[1] == 1) then held[st[2]] = true end
    if f - t0 >= st[1] then si = si + 1; t0 = f end
  else
    print(string.format("rewards (%s): %s%d checks, %d wrong", PART, note, n, bad))
    print("result " .. ((bad == 0 and n > 0) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
