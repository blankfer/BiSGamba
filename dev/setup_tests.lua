-- dev/setup_tests.lua - THE OPTIONS, a page of the window (Setup.lua), run from dev/tests.lua
local X = ...
local G, check, fire, runTimers = X.G, X.check, X.fire, X.runTimers
local R, P, UI, d = G.Room, G.Setup, G.UI, BiSGambaDB
local keep = {}
for k, v in pairs(d) do keep[k] = v end
d.classic, d.small = nil, nil
SlashCmdList.BISGAMBA("reset")
R.tab = "BOARD"
R.Show()
local function press(b) assert(b, "no such key") b.scripts.OnClick(b) end
local function find(word) for _, r in ipairs(P.lines) do if r.o[1] == word then return r end end end

press(R.opt)
check(P.On() and P.f:IsShown() and not R.list:IsShown(), "Options: a page in the window, over the one you were on")
check(not (UI.opt and UI.opt:IsShown()), "and no second window")
press(R.opt)
check(R.tab == "BOARD" and not P.f:IsShown() and R.list:IsShown(), "the same press: back on the page you were on")
press(R.opt)
-- every line: it fits, it says what it does, its keys do something
local MOST = { two = 36, step = 38, go = 44, on = 60 }       -- what fits beside its keys, measured with a wide font
for _, r in ipairs(P.lines) do
  check(type(r.o[2]) == "string" and #r.o[2] > 8 and #r.o[2] <= MOST[r.o[3]], r.o[1] .. ": says what it does, and fits beside its key")
  check(r:IsShown(), r.o[1] .. ": in sight without the wheel")
end
local low = 0
for _, r in ipairs(P.lines) do low = math.max(low, -r.points[#r.points].y + P.ROW) end
check(low <= R.H - BiSTheme.Glass.HEAD - R.FOOT + 1, "all of it fits at the usual size: " .. low)
-- A PICTURE OF IT: GAMBA_SETUP=<file> writes what stands where (to draw it)
local out = os.getenv("GAMBA_SETUP")
if out then
  local fh = io.open(out, "w")
  for _, h in ipairs(P.heads) do local p = h.fs.points[#h.fs.points] fh:write(("head\t%g\t%g\t%s\n"):format(p.x, -p.y, h.fs.text_)) end
  for _, r in ipairs(P.lines) do
    local p, o = r.points[#r.points], r.o
    local v = o[3] == "on" and (r.keys[1].on and "1" or "0") or o[3] == "step" and r.value.text_ or o[3] == "go" and o[4] or o[4][1][2] .. "|" .. o[4][2][2] .. "|" .. (o[5]() == o[4][1][1] and "1" or "2")
    fh:write(("line\t%g\t%g\t%g\t%s\t%s\t%s\t%s\n"):format(p.x, -p.y, r.w, o[1], o[2], o[3], v))
  end
  fh:close()
end
-- ticks
for word, key in pairs({ ["Away in a fight"] = "combat", ["Write in chat"] = "announce", ["Tell them what is left"] = "whisper", ["Amount ready to copy"] = "autoCopy", ["Never open anything"] = "neverOpen" }) do
  local b = find(word).keys[1]
  local was, on = d[key] and true or false, b.on
  press(b)
  check((d[key] and true or false) ~= was and b.on ~= on, word .. ": one press, the other way")
  press(b)
  check((d[key] and true or false) == was and b.on == on, word .. ": and back")
end
-- numbers
local call = find("Last call")
d.lastCall = 10 P.Paint()
press(call.keys[2])
check(d.lastCall == 11 and call.value.text_ == "11 s", "last call: one second more")
for _ = 1, 40 do press(call.keys[1]) end
check(d.lastCall == 3, "never under three")
d.lastCall = 10
local miss = find("Call the missing by itself")
d.remind = 0 P.Paint()
check(miss.value.text_ == "off", "off says off")
press(miss.keys[2])
check(d.remind == 5 and miss.value.text_ == "5 s", "then five at a time")
d.remind = 0
-- one of two
local pays = find("The loser pays")
d.payDiff = true P.Paint()
press(pays.keys[2])
check(d.payDiff == false, "the whole amount")
press(pays.keys[1])
check(d.payDiff == true, "the gap")
-- the middle again, and its size
d.room = { "TOPLEFT", "TOPLEFT", 5, -5, 900, 700 }
press(find("Back to the middle").keys[1])
check(d.room == nil or d.room[1] == "CENTER", "back to the middle")
-- narrow: one column and the wheel
local rw = R.room.GetWidth
R.room.GetWidth = function() return 558 end
P.Paint()
local x1 = P.lines[1].points[#P.lines[1].points].x
for _, r in ipairs(P.lines) do check(r.points[#r.points].x == x1, r.o[1] .. ": one column when it is narrow") end
local last = P.lines[#P.lines]
check(not last:IsShown(), "the last one is further down")
for _ = 1, 40 do P.f.scripts.OnMouseWheel(P.f, -1) end
check(last:IsShown() and not P.lines[1]:IsShown(), "and the wheel gets there")
R.room.GetWidth = rw
P.at = 0
-- from the one line: whole for the page, one line again after
press(R.opt)
R.Small(true)
UI:ToggleConfig()
check(P.On() and R.f:IsShown(), "from the one line: the page opens in the whole window")
UI:ToggleConfig()
check(R.bar:IsShown() and not R.f:IsShown(), "and after it the one line is back")
R.Small(false)
-- a tab leads away from it
press(R.opt) press(R.tabs.TABLE)
check(not P.On() and not P.f:IsShown(), "a tab: off the page")
-- the window from before keeps its own
press(R.opt)
press(find("The window from before").keys[1])
check(d.classic and UI.frame:IsShown(), "the window from before, one press")
UI:ToggleConfig()
check(UI.opt and UI.opt:IsShown(), "with its own options")
UI:ToggleConfig()
R.Classic(false)
R.Hide()
for k in pairs(d) do d[k] = nil end
for k, v in pairs(keep) do d[k] = v end
runTimers(1)
