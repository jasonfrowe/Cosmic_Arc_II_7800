-- AMENDS test: see tools/test_amends.sh (PART: which)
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
local function check(name, ok, detail) n = n + 1; if not ok then bad = bad + 1; print("amends: WRONG: " .. name .. " (" .. tostring(detail or "") .. ")") end end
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
-- a person's amends of type t: visits, a stardate apart, till that's what's asked
local seek = {}
local date = 100
step(300, nil, nil)
step(100, "P1 Button 1", nil)
step(40, "P1 Button 1", function() ports = {}; for s = 0, 63 do if r(0x2680 + s) & 3 == 1 then ports[#ports + 1] = s end end end)

local SUITS = {[0] = {2, 4}, {2, 4}, {1, 4}, {1, 4}, {2, 3}, {2, 4}, {1, 4}, {2, 3}, {1, 4}, {3, 4}, {1, 3}}
if PART == "amends" then
  local seen = {}
  for p = 0, 10 do for v = 1, 3 do
    step(1, nil, function() setdate(100 + 7 * (3 * p + v)); stands(2) end)
    talk(p, function() local st, id = r(O), "person " .. p .. ": " .. dump(O); local ty, T = st & 7, tier(ports[p + 1])
      seen[ty] = (seen[ty] or 0) + 1
      check("amends, one of theirs", st & 0xC0 == 0x40 and (ty == SUITS[p][1] or ty == SUITS[p][2]), id)
      if ty == 4 then check("a donation", r(O + PAY) == ({0x10, 0x15, 0x20, 0x30})[T + 1] and txt(9, 1):match("^DONATE %d%d00 CREDITS$") and txt(10, 1) == "TO MAKE AMENDS" and txt(11, 1):match("^FIRE: DONATE"), id .. txt(9, 1) .. txt(10, 1))
      else check("unpaid", r(O + PAY) == 0 and r(O + PAY + 1) == 0 and txt(10, 1):match("^TO MAKE AMENDS, UNPAID") and txt(11, 1):match("^FIRE: TAKE JOB"), id .. txt(10, 1)) end
      if ty == 1 then local t, k = 0, 0; for i = 0, 4 do t = t + r(O + WANT + i); if r(O + WANT + i) > 0 then k = k + 1 end end; check("two of a kind", t == 2 and k == 1, id) end
      if ty == 2 then check("a parcel", r(O + SIZE) == 2 or r(O + SIZE) == 3, id) end
      if ty == 3 then check("pirates", r(O + TIME) == ({5, 6, 8, 9})[T + 1] and txt(9, 1) == "DESTROY " .. r(O + TIME) .. " PIRATES", id .. txt(9, 1)) end
      if v == 1 then snap() end end)
    untalk()
  end end
  -- do one of each: visit till it's asked for (the date moves on, up to 12 times), then fn's steps
  local function get(p, t, tries)
    local done = false
    for i = 1, 12 do
      step(1, nil, function() if not done then date = date + 1; setdate(date); stands(8); w(0x147 + p, 1); at(p); w(0x27FB, 2) end end)
      step(14, "P1 Button 2", nil); step(45, nil, function() if done then T_skip = true end end)
      step(2, nil, function() if r(0x259B) == 4 and r(O) & 7 == t then done = true end end)
      -- (found: leave and come back on the same stardate is the same offer)
      untalk()
      step(2, nil, nil)
      seek[#seek + 1] = i
    end
    step(4, nil, function() check("found amends of kind " .. t .. " from " .. p, done, dump(O)); at(p); w(0x27FB, 2) end)
    step(14, "P1 Button 2", nil); step(45, nil, nil)
  end
  local before
  get(3, 4)                                                       -- Lady Zill: a donation
  step(2, nil, function() check("the donation", r(O) == 0x44, dump(O)); setcreds(123) end)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("not enough credits", creds() == 123 and r(0x14A) == 1 and txt(11, 1) == "NOT ENOUGH CREDITS", txt(11, 1)); setcreds(5000) end)
  step(14, "P1 Button 1", nil)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("given: a stranger again, Quill as he was", creds() == 5000 - ({1000, 1500, 2000, 3000})[tier(ports[4]) + 1] and standing() == "8 8 8 8 8 8 8 8 8 8 8" and r(J) == 0, creds() .. " / " .. standing())
    check("its news", txt(6, 1) == "AMENDS MADE" and txt(7, 1) == "LADY ZILL STANDING UP: STRANGER", txt(6, 1) .. " / " .. txt(7, 1)); snap() end)
  step(14, "P1 Button 1", nil)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("... and only once", creds() >= 2000 and r(J) == 0 and txt(9, 1):match("^NO WORK NOW"), creds() .. txt(9, 1)) end)
  untalk()
  get(9, 3)                                                       -- Marrow: pirates
  step(2, nil, function() w(0x25F7, 0xFE); w(0x25F8, 0) end)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("pirates: none yet", r(J) == 0x43 and txt(10, 1):match("^FOR MARROW  0/%d  AMENDS$") and txt(11, 1):match("^LEFT"), dump(J) .. txt(10, 1)) end)
  untalk()
  step(2, nil, function() local k = 0xFE + r(J + TIME) - 1; w(0x25F7, k & 255); w(0x25F8, k >> 8); setdate(date + 200) end)
  talk(9, function() check("one short", txt(10, 1):match("^FOR MARROW  (%d)/(%d)") and txt(11, 1):match("^LEFT"), txt(10, 1)); w(0x25F7, r(0x25F7) + 1) end)
  untalk()
  step(4, nil, function() w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1); w(0x259D, 0); for a = 0x25F5, 0x25F6 do w(a, 255); w(a + 9, 255) end end)
  step(6, nil, function() check("on the sector view", txt(3, 1):match("^JOB: MARROW (%d)/%1  AMENDS$"), txt(3, 1)); w(0x22FC, 2); w(0x27F7, 1) end)
  talk(9, function() check("all destroyed", txt(11, 1):match("^FIRE: REPORT"), txt(11, 1)); snap() end)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("reported: Marrow a stranger again, Wren as before", standing() == "8 8 8 8 8 8 8 8 8 8 8" and r(J) == 0, standing()) end)
  untalk()
  step(1, nil, function() date = date + 210 end)
  get(2, 1)                                                       -- Dr Quill: creatures
  step(2, nil, function() stasis() end)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("creatures", r(J) == 0x41, dump(J)); for k = 0, 4 do w(0x256B + k, r(J + WANT + k)) end; before = creds() end)
  untalk()
  talk(2, function() check("hand over", txt(11, 1):match("^FIRE: HAND"), txt(11, 1)) end)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("handed over, for nothing", creds() == before and r(0x149) == 8 and r(0x14A) == 8 and r(0x256B) + r(0x256C) + r(0x256D) + r(0x256E) + r(0x256F) == 0, creds() .. " " .. standing()) end)
  untalk()
  step(1, nil, function() date = date + 20 end)
  get(1, 2)                                                       -- Pell: a parcel; given up, taken again, delivered long after
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("the parcel", r(J) == 0x42 and txt(10, 1):match("^FOR PELL  %d HOLDS  AMENDS$"), dump(J) .. txt(10, 1)) end)
  step(14, "P1 Left", nil)
  step(2, nil, function() check("sure?", txt(11, 1) == "SURE? IT COSTS NOTHING. LEFT: YES", txt(11, 1)) end)
  step(14, "P1 Left", nil)
  step(4, nil, function() check("given up for nothing", r(J) == 0 and r(0x148) == 1, standing()) end)
  step(14, "P1 Button 1", nil)
  step(14, "P1 Button 1", nil)
  step(4, nil, function() check("and taken up again", r(J) == 0x42, dump(J)) end)
  untalk()
  step(4, nil, function() local d = r(J + DST); setdate(date + 900); w(0x2590, d); w(0x259C, d); w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1); w(0x25FB, 2); before = {creds(), 0}
    for i, s in ipairs(ports) do if s == d then before[2] = i - 1 end end end)
  step(10, nil, nil)
  step(14, "P1 Button 1", nil)
  step(60, nil, nil)
  step(2, nil, function() check("delivered: no pay, Pell a stranger again, who it's for 1 up, no-one down", r(J) == 0 and creds() == before[1] and r(0x148) == 8 and r(0x147 + before[2]) == 9 and r(0x14E) >= 8, standing())
    check("the news of it", txt(6, 1) == "AMENDS MADE", txt(6, 1)); snap() end)
elseif PART == "theft" then
  -- leaving her port, 90 times over 90 eras (its sector made safe space, so no encounters)
  local thefts, cr, kinds, twice = 0, 0, {}, 0
  for i = 1, 90 do local c0
    step(3, nil, function() at(3); local s = ports[4]; w(0x2680 + s, r(0x2680 + s) & 0x3F); setdate(20 + 10 * i); stands(8)
      setcreds(i % 3 == 0 and 12345 or 2340); stasis(1, 2, 0, 1, 3, 1); c0 = creds()
      for k = 0, 13 do w(J + k, 0) end; w(J, 1); w(J + WHO, 2); w(J + WANT, 1); w(J + WANT + 1, 1); w(J + WANT + 4, 3); w(J + DUE + 1, 60); w(0x259D, 0)
      w(0x22FC, 2); w(0x27FB, 0); w(0x22FB, 3); w(0x27F7, 1) end)
    step(8, "P1 Button 1", nil)
    step(3, nil, function() local b = {}; for k = 0, 5 do b[k + 1] = r(0x256B + k) end
      local id = table.concat(b, " ") .. " / " .. creds() .. " / " .. r(0x259D) .. " view " .. r(0x22FC)
      check("left", r(0x22FC) == 0 and r(0x259B) == 0, id)
      local same = id:match("^1 2 0 1 3 1 / " .. c0 .. " ")
      if r(0x259D) == 8 then thefts = thefts + 1
        if creds() < c0 then cr = cr + 1; local a = math.min(c0 // 10, 500)
          check("a tenth, 500 at most", creds() == c0 - a and id:match("^1 2 0 1 3 1 "), id)
          check("said so", txt(3, 1) == string.format("%04d CREDITS LIGHTER. LADY ZILL WAVES.", a), txt(3, 1)); if cr == 1 then snap() end
        else check("a creature the job doesn't need, not a blinker", id:match("^1 1 0 1 3 1 ") or id:match("^1 2 0 0 3 1 "), id)
          local nm = b[2] == 1 and "HOPPER" or "BURROWER"; kinds[nm] = 1
          check("said so", txt(3, 1) == "ONE " .. nm .. " LIGHTER. LADY ZILL WAVES.", txt(3, 1)); if nm == "BURROWER" then snap() end end
        check("remembered", r(0x16B) == (2 + i) & 255, r(0x16B))
      else check("nothing gone", same, id) end end)
  end
  step(2, nil, function() check("about one time in five", thefts >= 7 and thefts <= 33 and cr > 0 and kinds.HOPPER and kinds.BURROWER, thefts .. " of 90, " .. cr .. " credits")
    note = thefts .. " thefts in 90 visits (" .. cr .. " of credits), " end)
  for i = 1, 40 do                                                -- the same era, just stolen from: never
    step(3, nil, function() at(3); setdate(2005); w(0x16B, 200); stasis(3, 3, 3, 3, 3, 0); w(J, 0); w(0x259D, 0); w(0x22FC, 2); w(0x27FB, 0); w(0x22FB, 3); w(0x27F7, 1) end)
    step(8, "P1 Button 1", nil)
    step(3, nil, function() if r(0x259D) == 8 then twice = twice + 1 end end)
  end
  step(2, nil, function() check("not twice in ten stardates", twice == 0, twice) end)
  for i = 1, 30 do                                                -- anyone else's port: never
    step(3, nil, function() at(1); setdate(20 + 10 * i); w(0x259D, 0); w(0x22FC, 2); w(0x27FB, 0); w(0x22FB, 3); w(0x27F7, 1) end)
    step(8, "P1 Button 1", nil)
    step(3, nil, function() if r(0x259D) == 8 then twice = twice + 1 end end)
  end
  step(2, nil, function() check("only at hers", twice == 0, twice) end)
else
  -- warp from a mid-rim port till there's an encounter: its odds (sv_t3) are left behind
  local z, odds, want = tonumber(PART:match("%d")), nil, nil
  for i = 1, 40 do
    step(5, nil, function() if not odds then at(6); stands(8); w(0x14A, z); w(J, 0); w(0x259D, 0); for a = 0x25F5, 0x25F6 do w(a, 255); w(a + 9, 255) end; w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1) end end)
    step(2, nil, function() if odds then return end
      for k = 0, r(0x22FA) - 1 do local d = r(0x22F0 + k); if d < 64 and tier(d) > 0 then w(0x22FB, k)
        want = ({30, 45, 60})[tier(d)] + (r(0x2680 + d) & 3 == 3 and 25 or 0) + (z < 4 and 30 or 0) end end end)
    for k = 1, 9 do step(1, k <= 5 and "P1 Button 1" or nil, function() if not odds and r(0x259B) == 1 then odds = r(0x27F4) end end) end
  end
  step(1, nil, function() check("the odds with Lady Zill at " .. z, odds and odds == want, tostring(odds) .. ", not " .. tostring(want)); note = "odds " .. tostring(odds) .. "%, " end)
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
    print(string.format("amends (%s): %s%d checks, %d wrong", PART, note, n, bad))
    print("result " .. ((bad == 0 and n > 0) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
