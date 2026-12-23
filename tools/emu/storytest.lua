-- STORY test: see tools/test_story.sh (PART: which)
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
local function check(name, ok, detail) n = n + 1; if not ok then bad = bad + 1; print("story: WRONG: " .. name .. " (" .. tostring(detail or "") .. ")") end end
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
if PART:match("^opening") then                                     -- (the real ROM: its opening left on)
  step(100, "P1 Button 1", nil)
elseif PART:match("^pay") then                                        -- (straight into deep space, no planets)
  step(1, nil, function() w(0x259F, 1); w(0x23EF, 1) end)
  step(100, "P1 Button 1", nil)
else
  step(100, "P1 Button 1", nil)
  step(40, "P1 Button 1", function() ports = {}; for s = 0, 63 do if r(0x2680 + s) & 3 == 1 then ports[#ports + 1] = s end end end)
end

-- a tab of person p's port
local function tab(p, t, fn, sel)
  step(6, nil, function() at(p); w(0x22FC, 2); w(0x27FB, t); w(0x22FB, sel or 0); w(0x259D, 0); w(0x27F7, 1) end)
  step(2, nil, fn)
end
local function rows(a, b) local t = {}; for i = a, b do t[#t + 1] = txt(i, 1) end; return table.concat(t, "/") end
local ST, ACH3, REL = 0x16F, 0x16E, 0x25FB
local function stage() return r(ST) & 15 end
local function fire() step(14, "P1 Button 1", nil) end
local function keep(...) local v = {...}; for i = 0, 5 do w(0x25A0 + i, v[i + 1] or 0) end end
local function quiet() w(0x16C, 255); w(0x16D, 7); w(ACH3, r(ACH3) | 0x11); w(0x25FE, 255); w(0x25FF, 255); w(0x259D, 0) end   -- (keepsakes had, achievements told)
local function saw(name, title, line) check(name, r(0x17E) == 6 and txt(6, 1) == title and txt(7, 1) == line, r(0x17E) .. " " .. rows(6, 8)) end
local function none(name) check(name, r(0x17E) == 0, r(0x17E) .. " " .. txt(6, 1)) end
local function next_is(name, t) tab(6, 1, function() check("NEXT: " .. name, txt(2, 1) == t, txt(2, 1)) end) end
local function scene(k, line) step(30, nil, nil); step(2, nil, function() check("the picture " .. k, r(0x259B) == 5 and r(0x23EE) == 5 and r(0x22F9) == k, r(0x259B) .. " " .. r(0x23EE) .. " " .. r(0x22F9))
  local t = {}; for i = 1, #line do t[i] = string.char(r(0x2728 + i) + 28) end; check("its words", table.concat(t) == line, table.concat(t)); snap() end) end

if not PART:match("^opening") then step(2, nil, function() quiet(); stands(8); setdate(100); keep(); w(REL, 0); check("a new voyage: the story not begun", r(ST) == 0, r(ST)) end) end
if PART == "story" then
  next_is("Oma", "NEXT: OMA BRISK, ONCE SHE TRUSTS YOU")
  talk(0, function() none("Oma, a stranger: nothing") end); untalk()
  step(1, nil, function() w(0x147, 14) end)
  talk(0, function() saw("the old ledger", "1. THE OLD LEDGER", "SIT. I LOOKED UP YOUR SHIP. THIS IS"); snap() end)
  untalk()
  step(1, nil, function() check("left half read: not done", stage() == 0, stage()) end)
  talk(0, function() saw("from the start again", "1. THE OLD LEDGER", "SIT. I LOOKED UP YOUR SHIP. THIS IS") end)
  fire(); step(2, nil, function() check("its second page", txt(9, 1) == "THAT'S OLD ENOUGH. TAKE IT TO SIX.", txt(9, 1)) end)
  fire(); step(2, nil, function() check("done, on to the job", stage() == 1 and r(0x17E) == 0, stage()) end)
  untalk()
  next_is("Six", "NEXT: THE LOGBOOK, TO TENDER SIX")
  talk(4, function() saw("the logbook", "THE LOGBOOK, DELIVERED", "THIS IS MY HANDWRITING.") end)
  fire(); step(2, nil, function() check("Six, a stranger: no more yet", stage() == 2 and r(0x17E) == 0, stage()) end); untalk()
  step(1, nil, function() w(0x14B, 14) end)
  talk(4, function() saw("what she remembers", "2. WHAT SHE REMEMBERS", "I HAVE READ IT NINE HUNDRED TIMES.") end)
  fire(); fire(); untalk()
  talk(6, function() saw("the memory", "THE MEMORY, DELIVERED", "SO. NOW I HAVE BOTH ENDS OF THE LINE,") end)
  fire(); fire(); untalk()
  talk(2, function() none("Quill, a stranger: nothing"); check("step 4", stage() == 4, stage()) end); untalk()
  step(1, nil, function() w(0x149, 14); keep(1, 1, 1, 1, 0, 1) end)
  talk(2, function() saw("two by two", "3. TWO BY TWO", "TWO BY TWO. THAT WAS HER LAW. SHE") end)
  fire(); fire(); step(2, nil, function() check("four kinds aren't five", stage() == 5 and r(0x17E) == 0, stage()); keep(1, 1, 1, 1, 1, 0) end); untalk()
  talk(2, function() saw("five berths", "FIVE BERTHS FILLED", "FIVE BERTHS, FIVE HEARTBEATS. I TAKE") end)
  fire(); fire(); untalk()
  step(1, nil, function() w(0x151, 2) end)
  talk(10, function() none("Wren, POOR: nothing"); w(0x151, 8) end); untalk()
  talk(10, function() saw("the last beacon", "4. THE LAST BEACON", "THEY TOOK HER BEACONS AND SOLD THEM.") end)
  fire(); fire(); step(2, nil, function() check("no relic yet", stage() == 7 and r(0x17E) == 0, stage()) end); untalk()
  next_is("the relic", "NEXT: THE RELIC, TO WREN ADAIR")
  step(1, nil, function() w(REL, 1) end)
  talk(10, function() saw("the relic brought", "THE RELIC, BROUGHT", "THERE SHE IS. OH, LOOK AT HER.") end)
  fire(); fire(); untalk()
  step(1, nil, function() w(0x14A, 2) end)
  talk(3, function() none("Zill, POOR: nothing"); w(0x14A, 8) end); untalk()
  talk(3, function() saw("a cabin with a window", "5. A CABIN WITH A WINDOW", "THIS OLD THING? GREAT-GRANDPAPA SOLD"); setcreds(9999) end)
  fire(); fire()
  step(2, nil, function() check("her deal: the lens", stage() == 9 and r(0x17E) == 7 and txt(9, 1) == "THE LENS: 10000 CREDITS" and txt(10, 1) == "LEFT: SELL HER THE RELIC, 10000" and txt(11, 1) == "FIRE: BUY IT   RIGHT: NOT NOW", rows(9, 11)); snap() end)
  fire(); step(2, nil, function() check("not enough", stage() == 9 and creds() == 9999 and txt(10, 1) == "NOT ENOUGH CREDITS", rows(9, 11)) end)
  step(14, "P1 Right", nil); step(2, nil, function() check("not now: her job", r(0x17E) == 0 and stage() == 9, r(0x17E)) end); untalk()
  step(1, nil, function() w(0x14A, 14) end)
  talk(3, function() check("trusted: half", txt(9, 1) == "THE LENS: 5000 CREDITS", txt(9, 1)) end)
  step(14, "P1 Left", nil); step(2, nil, function() check("sure?", txt(10, 1) == "SELL IT, SURE? LEFT: YES   RIGHT: NO" and r(REL) == 1, txt(10, 1)) end)
  step(14, "P1 Right", nil); step(2, nil, function() check("no", r(0x17E) == 7 and txt(10, 1) == "LEFT: SELL HER THE RELIC, 10000" and r(REL) == 1, txt(10, 1)) end)
  step(14, "P1 Left", nil); step(14, "P1 Left", nil)
  scene(2, "SHE LIGHTS IT AT NIGHT, IN A ROOM FULL")
  step(2, nil, function() check("sold to her", r(REL) == 2 and creds() == 19999 and r(ST) == 0x99, creds() .. " " .. r(ST)) end)
  fire(); step(6, nil, snap); fire()
  step(60, nil, nil)
  step(2, nil, function() check("back at her port", r(0x259B) == 0 and r(0x22FC) == 2 and r(0x27FB) == 0 and r(0x23EE) == 4 and stage() == 9, r(0x259B) .. " " .. r(0x22FC)); snap() end)
  next_is("she has it", "NEXT: LADY ZILL HAS THE RELIC")
  talk(3, function() check("the relic, 5000 more", r(0x17E) == 7 and txt(9, 1) == "THE RELIC: 15000 CREDITS" and txt(10, 1) == "", rows(6, 10)); snap() end)
  fire(); step(2, nil, function() check("bought back; and the lens", r(REL) == 1 and creds() == 4999 and r(0x17E) == 7 and txt(9, 1) == "THE LENS: 5000 CREDITS", creds() .. " " .. txt(9, 1)); w(0x14A, 24); setcreds(100) end)
  untalk()
  talk(3, function() check("a friend's: a gift", txt(9, 1) == "THE LENS: A GIFT", txt(9, 1)) end)
  fire(); step(2, nil, function() saw("the lens", "THE LENS", "TAKE IT, THEN. BEFORE I COUNT IT."); check("for nothing", creds() == 100 and stage() == 10, creds()) end)
  fire(); fire(); step(2, nil, function() check("the step's not moved twice", stage() == 10 and r(0x17E) == 0, stage()) end); untalk()
  talk(0, function() saw("light the lamp", "6. LIGHT THE LAMP", "YOU'VE A LAMP, A LENS AND A FULL SHIP?") end)
  fire(); untalk()
  next_is("home", "NEXT: PAIRS OF ALL SIX, THEN HOME")
  -- home, a berth short; then with them all
  local function dock() step(6, nil, function() at(0); w(0x22FC, 0); w(0x22FB, 0); w(0x259D, 0); w(0x27F7, 1) end); fire(); step(30, nil, nil) end
  step(1, nil, function() keep(2, 2, 2, 2, 2, 1) end)
  dock()
  step(1, nil, function() check("a berth short: only the port", r(0x259B) == 0 and r(0x22FC) == 2, r(0x259B)); keep(2, 2, 2, 2, 2, 2); stands(14); w(0x147 + 9, 2) end)
  dock()
  scene(0, "THE LENS TURNS. THE LAMP CATCHES.")
  fire(); step(4, nil, function() check("not done till it's over", stage() == 11, stage()) end); fire()
  local ORDER = {0, 1, 2, 4, 5, 6, 7, 8, 9, 10, 3}
  for i, p in ipairs(ORDER) do
    step(40, nil, nil)
    step(2, nil, function() local cast = {}; for l in io.lines(os.getenv("STORY")) do local a, b = l:match("^[%u ]+: (.+) | (.+)$"); if a and l:sub(1, 1) ~= "#" then cast[#cast + 1] = {a, b} end end
      check("aboard: " .. p, r(0x259B) == 4 and r(0x17E) == 9 and r(0x22F0) == p and txt(0, 1) == "" and (i == 11 and txt(7, 1) == "AM I LATE? ONE DOES LIKE TO BE ASKED." or i < 11 and txt(7, 1) == cast[i][p == 9 and 2 or 1]), r(0x22F0) .. " " .. rows(6, 8))
      if i == 1 or i == 9 or i == 11 then snap() end end)
    if i == 2 then step(14, "P1 Button 2", nil); step(2, nil, function() check("button 2: not a way out", r(0x259B) == 4 and r(0x22F0) == p, r(0x259B)) end) end
    fire()
  end
  scene(1, "OH, THIS? HE CAME WITH THE LENS. HE'S")
  fire(); step(6, nil, snap); fire()
  step(60, nil, nil)
  step(2, nil, function() check("the voyage goes on", stage() == 12 and r(REL) == 2 and r(ACH3) & 2 == 2 and r(0x259B) == 0 and r(0x22FC) == 2, stage() .. " " .. r(ACH3)) end)
  step(6, nil, function() w(0x22FC, 0); w(0x22FB, 0); w(0x259D, 0); w(0x27F7, 1) end)
  step(4, nil, function() check("THE ARK announced", txt(3, 1) == "ACHIEVEMENT: THE ARK", txt(3, 1)); w(0x259D, 0) end)
  dock()
  step(1, nil, function() check("only once", r(0x259B) == 0, r(0x259B)) end)
  step(6, nil, function() w(0x22FC, 0); w(0x22FB, 0); w(0x259D, 0); w(0x27F7, 1) end)
  for i = 1, 3 do step(30, "P1 Button 2", nil) end
  step(4, nil, function() w(0x22FB, 16); w(0x27F7, 1) end)
  step(14, "P1 Right", nil)
  step(6, nil, function() check("... and on its screen", r(0x22FB) == 17 and txt(10, 11) == "THE ARK" and txt(11, 1) == "LIGHT THE LAMP, AND GO HOME", rows(10, 11)); snap() end)
elseif PART:match("^opening") then
  -- a new voyage starts with it: every page in turn, or button 2 past it; then Oma Brisk, the same; then docked, at sector 1
  local pages, cur, new = {vault = {}, away = {}, papers = {}}, nil, false
  for l in io.lines(os.getenv("STORY")) do
    if l:match("^== ") then cur = pages[l:match("^== @?(%w+)") or ""]; new = true
    elseif l == "" then new = true
    elseif cur and l:sub(1, 1) ~= "#" then if new then cur[#cur + 1] = {}; new = false end; table.insert(cur[#cur], l) end
  end
  local function line(k) local t = {}; for i = 1, 38 do local c = r(0x2700 + k * 40 + i); t[i] = c >= 4 and c < 68 and string.char(c + 28) or " " end; return (table.concat(t):gsub("%s+$", "")) end
  local help
  for k, name in ipairs({"vault", "away"}) do
    check(name .. " has pages", #pages[name] > 1, #pages[name])
    for i, p in ipairs(pages[name]) do
      if PART == "opening" or i == 1 and k == 1 then
        step(20, nil, nil)
        step(2, nil, function()
          check("opening: " .. name .. " " .. i, r(0x259B) == 5 and r(0x22F9) == k + 2 and r(0x23EE) == k + 1 and r(0x22F7) == i - 1, r(0x259B) .. " " .. r(0x22F9) .. " " .. r(0x23EE) .. " " .. r(0x22F7))
          for j = 1, 4 do check("its line " .. j, line(j) == (p[j] or ""), line(j)) end
          snap() end)
        step(14, PART == "opening" and "P1 Button 1" or "P1 Button 2", nil)
      end
    end
  end
  step(60, nil, nil)
  check("papers has pages", #pages.papers > 1, #pages.papers)
  for i, p in ipairs(pages.papers) do
    if PART == "opening" or i == 1 then
      step(10, nil, nil)
      step(2, nil, function()
        check("Oma Brisk " .. i, r(0x259B) == 4 and r(0x17E) == 6 and r(0x22F0) == 0 and r(0x22F7) == i - 1 and txt(0, 1) == "" and txt(1, 10) == "OMA BRISK", r(0x259B) .. " " .. r(0x17E) .. " " .. r(0x22F0) .. " " .. r(0x22F7) .. " " .. rows(0, 1))
        for j = 1, 4 do check("her line " .. j, txt(6 + j, 1) == (p[j] or ""), txt(6 + j, 1)) end
        check("the help", txt(11, 1) == "FIRE: GO ON   BUTTON 2: SKIP", txt(11, 1))
        snap() end)
      step(14, PART == "opening" and "P1 Button 1" or "P1 Button 2", nil)
    end
  end
  step(40, nil, nil)
  step(2, nil, function() check("then docked, the first tab, a bank here", r(0x259B) == 0 and r(0x23EE) == 4 and r(ST) == 0 and r(0x22FC) == 2 and r(0x27FB) == 0 and r(0x259E) == 5 and r(0x2590) == 0, r(0x259B) .. " " .. r(0x23EE) .. " " .. r(ST) .. " " .. r(0x22FC) .. " " .. r(0x27FB) .. " " .. r(0x259E) .. " " .. r(0x2590)); snap() end)
  for i = 1, 3 do step(30, "P1 Button 2", nil) end                 -- TALK, by its tab: her job as ever, not this again
  step(40, nil, function() check("credits as they were", creds() == 500, creds()) end)
  step(2, nil, function() check("TALK, later", r(0x259B) == 4 and r(0x17E) == 0 and txt(6, 1) == "YOU SIGNED IN THE WRONG PLACE. SIGN" and txt(0, 1):match("TALK"), r(0x259B) .. " " .. r(0x17E) .. " " .. rows(0, 7)); snap() end)
  step(30, "P1 Button 2", nil)
  step(2, nil, function() check("and on to BANK", r(0x259B) == 0 and r(0x27FB) == 4, r(0x27FB)) end)
elseif PART == "sale" then
  -- the relic stays aboard, and a port buys it only if asked; what Lady Zill wants for it after that, and after 1.0's
  step(6, nil, function() w(REL, 1); w(0x25F5, r(0x25F5) & 0xBF); setcreds(100); at(6); w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1) end)
  fire(); step(30, nil, nil)
  step(2, nil, function() check("docked: still aboard, RELIC earned", r(REL) == 1 and creds() == 100 and r(0x25F5) & 64 == 64, r(REL) .. " " .. creds())
    check("its line", txt(6, 2) == "THE RELIC  01   BUYS  5000" and txt(7, 2) == "LEAVE PORT" or txt(6, 2):match("^THE RELIC"), txt(6, 2)); snap(); w(0x22FB, 3); w(0x27F7, 1) end)
  fire(); step(2, nil, function() check("sold", r(REL) == 2 and creds() == 5100 and r(ST) == 0x40 and r(0x22FB) == 0, creds() .. " " .. r(ST)); w(ST, 0x47); setcreds(20000); w(0x14A, 8) end)
  talk(3, function() check("from a port: 10000", r(0x17E) == 7 and txt(9, 1) == "THE RELIC: 10000 CREDITS", rows(6, 9)); w(ST, 0x07) end); untalk()
  talk(3, function() check("a 1.0 voyage's: 5000", txt(9, 1) == "THE RELIC: 5000 CREDITS", rows(6, 9)) end)
  fire(); step(2, nil, function() check("bought", r(REL) == 1 and creds() == 15000, creds()) end); untalk()
else                                                              -- her pirates: at step 7 with the relic; at 6, or without, or with the lens, not
  local s, rel, odds, want = tonumber(PART:match("(%d+)")), PART:match("r") and 1 or 0, nil, nil
  for i = 1, 40 do
    step(5, nil, function() if not odds then at(6); stands(8); w(ST, s); w(REL, rel); w(J, 0); quiet(); w(0x22FC, 0); w(0x22FB, 0); w(0x27F7, 1) end end)
    step(2, nil, function() if odds then return end
      for k = 0, r(0x22FA) - 1 do local d = r(0x22F0 + k); if d < 64 and tier(d) > 0 then w(0x22FB, k)
        want = ({30, 45, 60})[tier(d)] + (r(0x2680 + d) & 3 == 3 and 25 or 0) + (rel == 1 and s >= 7 and s < 10 and 30 or 0) end end end)
    for k = 1, 9 do step(1, k <= 5 and "P1 Button 1" or nil, function() if not odds and r(0x259B) == 1 then odds = r(0x27F4) end end) end
  end
  step(1, nil, function() check("her pirates, " .. PART, odds and odds == want, tostring(odds) .. ", not " .. tostring(want)); note = "odds " .. tostring(odds) .. "%, " end)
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
    print(string.format("story (%s): %s%d checks, %d wrong", PART, note, n, bad))
    print("result " .. ((bad == 0 and n > 0) and 1 or 0))
    manager:machine():exit()
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(held[name] and 1 or 0) end end
end)
