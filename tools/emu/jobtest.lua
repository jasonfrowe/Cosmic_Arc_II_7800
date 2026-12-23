-- JOBS test: see tools/test_jobs.sh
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
local function check(name, ok, detail) n = n + 1; if not ok then bad = bad + 1; print("job: WRONG: " .. name .. " (" .. tostring(detail or "") .. ")") end end
local steps, si, t0, f = {}, 1, 0, 0
local function step(wait, press, fn) table.insert(steps, {wait, press, fn}) end
local function txt(row, col) local base = (row < 6) and (0x2200 + row * 40) or (0x2700 + (row - 6) * 40)
  local t = {}; for i = col, 39 do local c = r(base + i) // 2 + 32; t[#t + 1] = (c >= 32 and c < 96) and string.char(c) or "~" end
  return (table.concat(t):gsub("%s+$", "")) end
-- the galaxy, read again here
local DC, DR = {0, 1, 1, 1, 0, -1, -1, -1}, {-1, -1, 0, 1, 1, 1, 0, -1}
local BASE = {0, 1, 2, 2, 3}
local TYP = {2, 2, 1, 1, 2, 2, 3, 2, 1, 3, 1}
local SIDE = {0, 1, 1, 2, 0, 0, 1, 2, 2, 2, 1}
local OPP = {[1] = 7, [2] = 3, [3] = 2, [6] = 8, [7] = 1, [8] = 6, [9] = 10, [10] = 9}
local ST, WHO, DUE, TIME, PAY, DST, SIZE, WANT = 0, 1, 2, 4, 5, 7, 8, 9
local J, O = 0x152, 0x170
local function kind(s) return r(0x2680 + s) & 3 end
local function tier(s) return r(0x2680 + s) >> 6 end
local ports = {}
local function dists(from)
  local at = {}; for s = 0, 63 do at[r(0x2640 + s)] = s end
  local d, q = {[from] = 0}, {from}
  while #q > 0 do local s = table.remove(q, 1); local c = r(0x2640 + s)
    for k = 0, 7 do if r(0x2600 + s) & (1 << k) ~= 0 then
      local x, y = (c & 15) + DC[k + 1], (c >> 4) + DR[k + 1]
      local t = x >= 0 and x < 12 and y >= 0 and y < 8 and at[y * 16 + x]
      if t and not d[t] then d[t] = d[s] + 1; q[#q + 1] = t end end end end
  return d end
local function level(s) local l = 5; for i, t in ipairs({10, 16, 28, 44}) do if s < t then l = i; break end end
  if r(0x2680 + s) & 0x20 ~= 0 and l > 1 then l = l - 1 end; return l end
local function bcd(a) return tonumber(string.format("%02X%02X", r(a), r(a + 1))) end
local function creds() return tonumber(string.format("%02X%02X%02X", r(0x2594), r(0x2595), r(0x2596))) end
local function dump(b) local t = {}; for i = 0, 13 do t[#t + 1] = r(b + i) end; return table.concat(t, " ") end
local function date() return r(0x2592) + 256 * r(0x2593) end
local function setdate(d) w(0x2592, d & 255); w(0x2593, d >> 8) end
local function stands(v) for i = 0, 10 do w(0x147 + i, v) end end
local function standing() local t = {}; for i = 0, 10 do t[#t + 1] = r(0x147 + i) end; return table.concat(t, " ") end
local function at(p) w(0x2590, ports[p + 1]); w(0x259C, ports[p + 1]); w(0x259E, tier(ports[p + 1]) == 0 and 5 or 4) end
local function talk(p, fn) -- (from a port's screen) p's TALK tab, then fn
  step(4, nil, function() at(p); w(0x27FB, 2) end)
  step(14, "P1 Button 2", nil)
  step(45, nil, nil)
  step(2, nil, function() check("the TALK screen of " .. p, r(0x259B) == 4 and r(0x23EE) == 8 and r(0x22F0) == p, r(0x259B) .. " " .. r(0x23EE) .. " " .. r(0x22F0)); fn() end)
end
local function untalk() step(14, "P1 Button 2", nil); step(6, nil, nil) end

local offers, hard, kinds2, far = 0, 0, 0, 0
local function offer(p) -- the offer's right?
  local lv = r(0x147 + p) < 4 and 0 or r(0x147 + p) < 14 and 1 or r(0x147 + p) < 24 and 2 or 3
  local st, here, d = r(O + ST), ports[p + 1], dists(ports[p + 1])
  local id = string.format("person %d, date %d, level %d: %s", p, date(), lv, dump(O))
  if lv == 0 then check("POOR: only amends (test_amends.sh)", st & 0xC0 == 0x40, id .. txt(9, 1)); return end
  if st == 0 then check("an offer", false, id); return end
  offers = offers + 1
  local h, ty = st >= 128, st & 3
  if h then hard = hard + 1 end
  check("hard ones only for the TRUSTED", not h or lv >= 2, id)
  check("the kind of job is theirs", TYP[p + 1] & ty ~= 0, id)
  local pay, time
  if ty == 2 then
    local dst, pi = r(O + DST)
    for i, s in ipairs(ports) do if s == dst then pi = i - 1 end end
    check("a parcel: to another port", pi and pi ~= p and d[dst], id)
    if not (pi and d[dst]) then return end
    if d[dst] > 8 then far = far + 1 end
    if h then check("a hard parcel: the outer rim, 4 holds", pi >= 8 and r(O + SIZE) == 4, id)
    else local near = false; for i, s in ipairs(ports) do if d[s] and d[s] >= 2 and d[s] <= 8 then near = true end end
      check("an ordinary parcel: 2-8 warps if there's one, 2 or 3 holds", (not near or (d[dst] >= 2 and d[dst] <= 8)) and (r(O + SIZE) == 2 or r(O + SIZE) == 3), id .. " " .. d[dst]) end
    check("no pictures for a parcel", r(0x23C5) == 0, r(0x23C5))
    pay, time = 50 + 40 * d[dst] + 30 * r(O + SIZE), 2 * d[dst] + 4
    check("the parcel's words", txt(9, 1):match("^PARCEL TO SEC " .. string.format("%02d", dst + 1) .. ", %u"), txt(9, 1))
  else
    local tot, nk, route = 0, 0, 0; pay = 0
    for k = 0, 4 do local c = r(O + WANT + k)
      if c > 0 then tot = tot + c; nk = nk + 1; pay = pay + c * (30 + 8 * k) * (2 + tier(here))
        local kd, ks = 999, {}
        for s = 0, 63 do if kind(s) == 2 and d[s] then local b = BASE[level(s)]
          if k >= b and k <= b + 2 then if d[s] < kd then kd = d[s]; ks = {s} elseif d[s] == kd then ks[#ks + 1] = s end end end end
        check("there's a planet with kind " .. k, kd < 999, id)
        if not h and kd > 8 then far = far + 1 end
        local ok = {} -- (the nearest: which of several isn't fixed, so the way back may differ)
        for _, s in ipairs(ks) do ok[#ok + 1] = kd + (dists(s)[here] or 999) end
        table.sort(ok); if #ok > 0 then route = math.max(route, ok[1]); ks.max = ok[#ok] end
        offer_max = math.max(offer_max or 0, ks.max or 0) end end
    if nk > 1 then kinds2 = kinds2 + 1 end
    check("specimens: how many", h and tot == 3 and nk == 3 and r(O + WANT) == 0 or not h and (tot == 2 or tot == 3) and nk <= 2, id)
    check("specimens: the time", r(O + TIME) >= 2 * route + 10 + 4 * tot and r(O + TIME) <= 2 * offer_max + 10 + 4 * tot, id .. " route " .. route .. "-" .. offer_max)
    offer_max = nil
    check("specimens: back here", r(O + DST) == here, id)
    local at, want = {}, {}                                      -- each kind's picture over its name
    for i = 0, r(0x23C5) - 1 do at[#at + 1] = r(0x23C6 + i) .. "@" .. r(0x23C9 + i) end
    for k, nm in ipairs({"WALKER", "HOPPER", "RUNNER", "BURROWER", "GLIDER"}) do local c = txt(9, 0):find(nm)
      if c then want[#want + 1] = (k - 1) .. "@" .. ((c - 1) * 4 + #nm * 2 - 8) end end
    check("a picture over each kind's name", #at == nk and table.concat(at, " ") == table.concat(want, " "), table.concat(at, " ") .. " / " .. table.concat(want, " "))
    local dl, drawn = 0x1880 + 8 * 160, 0
    while r(dl + 1) & 0x5F ~= 0 do
      if r(dl + 1) & 0x1F ~= 0 then dl = dl + 4 else if r(dl + 1) == 0x40 and r(dl + 3) & 0x1F == 28 then drawn = drawn + 1 end; dl = dl + 5 end end
    check("... drawn, row 8's holey DMA off", drawn == nk and r(0x1809 + 8 * 3) & 0x40 == 0, drawn .. " of " .. nk)
    check("the specimens' words", txt(9, 1):match("^WANTED: %d %u"), txt(9, 1))
  end
  if time and r(O) & 7 == 2 and r(0x148) >= 14 then time = time + 3 end   -- (Pell's favour)
  if time then check("the time", r(O + TIME) == time, id .. " want " .. time) end
  local base = pay
  if SIDE[p + 1] == 2 then pay = pay + base // 2 end
  if lv == 3 then pay = pay + pay // 4 * 0 + (function(x) return x // 4 end)(pay) end
  check("the pay", bcd(O + PAY) == pay, id .. " want " .. pay)
  check("by when, for how much", txt(10, 1):match("^BY " .. string.format("%04d", date() + r(O + TIME)) .. "  PAYS " .. string.format("%04d", pay)), txt(10, 1))
  check("the help", txt(11, 1) == "FIRE: TAKE JOB   BUTTON 2: NEXT TAB", txt(11, 1))
end

step(300, nil, nil)
step(100, "P1 Button 1", nil)                                   -- New Game
step(40, "P1 Button 1", function() ports = {}; for s = 0, 63 do if kind(s) == 1 then ports[#ports + 1] = s end end
  w(0x16C, 255); w(0x16D, 7); w(0x16E, 0x11); w(0x16F, 12); w(0x25FE, 255); w(0x25FF, 255) end) -- (the story done, keepsakes had, achievements announced); dock at home
-- every person's offers
local DATES, LV = {3, 47, 258, 1234}, {{8, 8, 8, 8}, {14, 27, 18, 3}}
local seen = {}
for p = 0, 10 do for e = 1, 4 do
  local lv = LV[(p + e) % 2 + 1][e]
  step(1, nil, function() setdate(DATES[e]); stands(lv) end)
  talk(p, function() offer(p); seen[p * 4 + e] = dump(O); if e == 1 then snap() end end)
  untalk()
end end
-- asked again on the same visit: the same; coming back: another, with a kind
-- not in the last lot (nobody fetches them first)
local last, visits, news = nil, 0, 0
local function kinds() local m = 0; for k = 0, 4 do if r(O + WANT + k) > 0 then m = m | (1 << k) end end; return m end
for i, p in ipairs({2, 3, 6, 9, 10}) do for v = 0, 5 do
  step(1, nil, function() setdate(300 + 40 * i + (v == 5 and 12 or 3 * v)); stands(v % 3 == 2 and 18 or 8); if v == 0 then last = nil end end)
  if v == 5 then step(1, nil, function() stands(8) end) end       -- (the visit before again, at its standing: 18 or 8)
  talk(p, function()
    if v == 5 then check("asked again, the same offer", dump(O) == last.d, dump(O) .. " / " .. last.d); return end
    local k = kinds(); visits = visits + 1
    if last and last.d ~= dump(O) then news = news + 1 end
    if last and k ~= 0 and last.k ~= 0 then check("a kind not in the last lot: " .. p, k & ~last.k ~= 0, dump(O) .. " / " .. last.d) end
    last = {k = k ~= 0 and k or last and last.k or 0, d = dump(O)} end)
  untalk()
end end
step(1, nil, function() check("another offer each visit", news >= visits - 5 - 1, news .. " of " .. visits - 5) end)
-- Pell's parcel: no room, then taken, then delivered on docking
local before
step(1, nil, function() setdate(20); stands(8); w(0x2585, 9) end)
talk(1, nil or function() end)
step(14, "P1 Button 1", nil)
step(4, nil, function() check("no room for it", r(J) == 0 and txt(11, 1) == "NOT ENOUGH ROOM IN THE HOLDS", txt(11, 1)); w(0x2585, 1) end)
step(14, "P1 Button 1", nil)                                    -- (clears that)
step(14, "P1 Button 1", nil)
step(6, nil, function() check("taken", r(J) == 2 and r(J + WHO) == 1 and r(J + DUE) == 20 + r(J + TIME), dump(J))
  check("in hand", txt(10, 1):match("^FOR PELL  %d HOLDS  BY 00%d%d$") and txt(11, 1) == "LEFT: GIVE UP JOB   BUTTON 2: NEXT TAB", txt(10, 1) .. " / " .. txt(11, 1)); snap() end)
untalk()
step(4, nil, function() w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1); w(0x259D, 0) end) -- the sector view
step(6, nil, function() check("the job on the sector view", txt(3, 1):match("^JOB: PARCEL TO SEC %d%d  BY 00%d%d$"), txt(3, 1))
  check("its holds", txt(11, 26):match("^" .. string.format("%02d", 1 + r(J + SIZE))), txt(11, 26)); snap() end)
step(14, "P1 Button 2", nil)                                    -- the chart (its ! blinks)
step(40, nil, function() snap() end)
step(2, nil, function() local d = r(J + DST); w(0x2590, d); w(0x259C, d); w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1); w(0x25FB, 2)
  setdate(20 + r(J + TIME)); before = {creds(), bcd(J + PAY)}; for i, s in ipairs(ports) do if s == d then before[3] = i - 1 end end end)
step(10, nil, nil)
step(14, "P1 Button 1", nil)                                    -- dock, on the last day
step(50, nil, function() end)
step(2, nil, function() local x = {8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8}
  x[2] = x[2] + 2; x[8] = x[8] - 1; x[before[3] + 1] = x[before[3] + 1] + 1
  check("delivered: the TALK screen, by itself", r(0x259B) == 4 and r(0x22F0) == before[3] and r(J) == 0, r(0x259B) .. " " .. r(0x22F0) .. " " .. r(J))
  check("paid", creds() == before[1] + before[2], creds() .. " from " .. before[1] .. " + " .. before[2])
  check("standing: Pell 2 up, Juno 1 down, who it's for 1 up", standing() == table.concat(x, " "), standing())
  check("the news", txt(6, 1) == string.format("PARCEL DELIVERED. PAID %04d CREDITS", before[2]) and txt(7, 1) == "PELL STANDING UP: STRANGER", txt(6, 1) .. " / " .. txt(7, 1)); snap() end)
step(14, "P1 Button 1", nil)
step(4, nil, function() check("on from the news", r(0x17E) == 0 and txt(6, 1) ~= "" and not txt(6, 1):match("^PARCEL"), txt(6, 1)) end)
untalk()
step(4, nil, function() check("then the port's first tab", r(0x22FC) == 2 and r(0x27FB) == 0 and r(0x23EE) == 4, r(0x22FC) .. " " .. r(0x27FB)) end)
local era                                                       -- (the ten days it was delivered in)
talk(1, function() era = date() // 10 * 10 + 10
  check("no more work from Pell these ten days", r(O) == 0 and txt(9, 1) == string.format("NO WORK NOW. ASK AGAIN ON %04d", era), txt(9, 1)) end)
untalk()
step(1, nil, function() setdate(era) end)
talk(1, function() check("... and then there is", r(O) == 2, dump(O)) end)
untalk()
-- Dr Quill's specimens: taken, handed over in half the time
step(1, nil, function() setdate(140); stands(8); for i = 0, 5 do w(0x256B + i, 0) end end)
talk(2, function() end)
step(14, "P1 Button 1", nil)
step(4, nil, function() check("specimens taken", r(J) == 1 and txt(10, 1):match("^FOR DR QUILL  0/%d  BY 01%d%d$"), dump(J) .. txt(10, 1))
  for k = 0, 4 do w(0x256B + k, r(J + WANT + k) + (k == 0 and 1 or 0)) end; before = {creds(), bcd(J + PAY)} end)
step(14, "P1 Button 2", nil)
step(4, nil, function() w(0x27FB, 1); w(0x27F7, 1) end)
step(4, nil, function() local k = 0; while r(J + WANT + k) == 0 do k = k + 1 end
  check("the BOUNTY tab marks them", txt(3 + k, 11):match("^%d%d/%d JOB"), txt(3 + k, 11)); snap() end)
talk(3, function() check("not Lady Zill's to take", txt(11, 1):match("^LEFT: GIVE UP"), txt(11, 1)) end)
step(14, "P1 Button 1", nil)
step(2, nil, function() check("... not by fire either", r(J) == 1, dump(J)) end)
untalk()
talk(2, function() check("all aboard: hand over", txt(11, 1):match("^FIRE: HAND OVER"), txt(11, 1)); snap() end)
local tick
step(1, nil, function() tick = r(0x27F0) end)
step(30, nil, nil)
step(1, nil, function() check("60 frames a second with a job up", (r(0x27F0) - tick) % 256 >= 30, (r(0x27F0) - tick) % 256 .. " in 31") end)
step(14, "P1 Button 1", nil)
step(4, nil, function()
  check("handed over: gone from stasis, the rest kept", r(J) == 0 and r(0x256B) == 1 and r(0x256C) + r(0x256D) + r(0x256E) + r(0x256F) == 0, dump(J))
  check("paid for them", creds() == before[1] + before[2], creds() .. " from " .. before[1] .. " + " .. before[2])
  check("Quill 2 up, Zill 1 down", standing() == "8 8 10 7 8 8 8 8 8 8 8", standing())
  check("its news", txt(7, 1) == "DR QUILL STANDING UP: STRANGER" and txt(8, 1) == "LADY ZILL STANDING DOWN: STRANGER", txt(7, 1) .. " / " .. txt(8, 1)); snap() end)
untalk()
-- given up: asked twice
step(1, nil, function() setdate(150); stands(8); for i = 0, 5 do w(0x256B + i, 0) end end)
talk(3, function() end)
step(14, "P1 Button 1", nil)
step(14, "P1 Left", nil)
step(4, nil, function() check("sure?", r(J) == 1 and txt(11, 1):match("^SURE"), txt(11, 1)); snap() end)
step(14, "P1 Left", nil)
step(4, nil, function() check("given up: Zill 2 down", r(J) == 0 and standing() == "8 8 8 6 8 8 8 8 8 8 8" and txt(6, 1) == "JOB GIVEN UP", standing() .. txt(6, 1)) end)
untalk()
-- too late: a warp past the last day
step(1, nil, function() setdate(160); stands(8) end)
talk(0, function() end)
step(14, "P1 Button 1", nil)
step(2, nil, function() check("Oma's parcel taken", r(J) == 2, dump(J)) end)
untalk()
step(8, nil, function() setdate(r(J + DUE)); w(0x2590, 0); w(0x259C, 0); w(0x22FC, 0); w(0x22FB, 1); w(0x259D, 0); w(0x27F7, 1) end)
step(14, "P1 Button 1", nil)
step(8, nil, function() check("too late: Oma 4 down, the job gone, said so", r(J) == 0 and r(0x147) == 4 and r(0x259D) == 6, dump(J) .. " / " .. standing() .. " / message " .. r(0x259D))
  if r(0x259B) == 0 and r(0x22FC) == 0 then check("in words", txt(3, 1) == "JOB LATE. STANDING DOWN: OMA BRISK", txt(3, 1)); snap() end end)
emu.register_frame_done(function()
  f = f + 1
  local held = {}
  local st = steps[si]
  if st then
    if f - t0 == 1 and st[3] then st[3]() end
    if st[2] and f - t0 >= 2 and f - t0 <= 6 then held[st[2]] = true end
    if f - t0 >= st[1] then si = si + 1; t0 = f end
  else
    print(string.format("job: %d offers (%d hard, %d of more kinds than one, %d farther than 8 warps), %d checks, %d wrong", offers, hard, kinds2, far, n, bad))
    print("result " .. ((bad == 0 and n > 200) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
