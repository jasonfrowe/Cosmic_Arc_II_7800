-- Creatures' nerve by the shuttle's height. A creature on the ground, the
-- shuttle hovering straight over it, many times over:
--   a walker: how often it takes fright (its turn timer cut short): 75%
--     above the band's lowest 16 lines, nearly all at its foot (148)
--   a runner: up high, one that takes fright sprints off (cr_fast); right
--     down low it dodges to and fro instead (its turn timer cut short)
--   a walker under the beam: up high it's taken; low, a frightened one
--     dodges the beam (darts off, cr_fast) 12 in 256 a line into the
--     band: about a third at line 140, three quarters at 148
-- tools/test_nerve.sh
local fields = {}
for tag, port in pairs(manager:machine():ioport().ports) do
  for name, field in pairs(port.fields) do fields[name] = field end
end
local function mem() return manager:machine().devices[":maincpu"].spaces["program"] end
local N = 150
local TRIALS = {                   -- kind (cr_t: kind + 1), the shuttle's line, the beam on
  {1, 110}, {1, 132}, {1, 140}, {1, 148}, {3, 110}, {3, 148},
  {1, 110, true}, {1, 140, true}, {1, 148, true}}
local f, t0, ti, trial, phase = 0, 0, 1, 0, "boot"
local cnt, res, nums = {}, {}, {}
local function place(m)
  local k, h = TRIALS[ti][1], TRIALS[ti][2]
  for i = 1, 3 do m:write_u8(0x2720 + i, 0) end          -- the others gone
  m:write_u8(0x2720, k); m:write_u8(0x2740, 0); m:write_u8(0x2748, 0)
  m:write_u8(0x2724, 0x00); m:write_u8(0x2728, 1); m:write_u8(0x2730, 152)
  m:write_u8(0x2744, 200)                                  -- cr_tm: far off
  m:write_u8(0x2758, 0)                                    -- cr_fast
  m:write_u8(0x27E4, 0)                                    -- cr_react: a new pass
  m:write_u8(0x2700, 0x00); m:write_u8(0x2701, 1)          -- the shuttle over it
  m:write_u8(0x2703, 0); m:write_u8(0x2704, 0)
  m:write_u8(0x2709, 1); m:write_u8(0x2707, h); m:write_u8(0x270C, 0)
  m:write_u8(0x270A, 0)                                    -- pl_hold: nothing aboard
end
emu.register_frame_done(function()
  f = f + 1
  local m = mem()
  local hold = {}
  if phase == "boot" then
    if f >= 302 and f <= 306 then hold["P1 Button 1"] = true end      -- New Game
    if f == 405 then m:write_u8(0x2680, 2); m:write_u8(0x25D5, 0); m:write_u8(0x22FB, 0); m:write_u8(0x27F7, 1) end
    if f >= 447 and f <= 451 then hold["P1 Button 1"] = true end      -- land
    if f == 720 then phase = "run"; t0 = f; cnt = {fright = 0, sprint = 0, dodge = 0}; place(m) end
  else
    -- (no storm, the clock and the Ark's energy held, nothing caught: it goes on)
    m:write_u8(0x27D2, 0); m:write_u8(0x2716, 0); m:write_u8(0x2712, 40); m:write_u8(0x2386, 100)
    m:write_u8(0x2707, TRIALS[ti][2]); m:write_u8(0x2700, 0); m:write_u8(0x2701, 1); m:write_u8(0x2709, 1)
    if TRIALS[ti][3] then hold["P1 Button 1"] = true end
    if f - t0 == 3 then
      local short, fast = m:read_u8(0x2744) < 24, m:read_u8(0x2758) ~= 0
      if TRIALS[ti][3] then                                -- the beam: taken, or dodged
        local st = m:read_u8(0x2740)
        if st == 2 or st == 3 then cnt.sprint = cnt.sprint + 1 elseif fast then cnt.dodge = cnt.dodge + 1 end
        cnt.fright = cnt.sprint + cnt.dodge
      else
      if short or fast then cnt.fright = cnt.fright + 1 end
      if fast then cnt.sprint = cnt.sprint + 1 end
      if short and not fast then cnt.dodge = cnt.dodge + 1 end
      end
      trial = trial + 1
      if trial == N then
        local k, h = TRIALS[ti][1], TRIALS[ti][2]
        local p = function(n) return math.floor(100 * n / N + 0.5) end
        if TRIALS[ti][3] then
          res[#res + 1] = string.format("walker under the beam at line %d: taken %d%%, dodged %d%%", h, p(cnt.sprint), p(cnt.dodge))
        else
          res[#res + 1] = string.format("%s at line %d: fright %d%% (sprint %d%%, dodge %d%%)",
            k == 1 and "walker" or "runner", h, p(cnt.fright), p(cnt.sprint), p(cnt.dodge))
        end
        nums[#nums + 1] = string.format("%d %d %d", p(cnt.fright), p(cnt.sprint), p(cnt.dodge))
        ti = ti + 1; trial = 0; cnt = {fright = 0, sprint = 0, dodge = 0}
        if not TRIALS[ti] then
          for _, r in ipairs(res) do print("nerve: " .. r) end
          print("rates " .. table.concat(nums, " "))
          manager:machine():exit()
          return
        end
      end
      t0 = f
      place(m)
    end
  end
  for name, field in pairs(fields) do if name:match("^P1 ") then field:set_value(hold[name] and 1 or 0) end end
end)
