-- dev/room_tests.lua - THE ROUND TABLE (Room.lua), run from dev/tests.lua with its pretend client handed over.
local X = ...
local G, check, said, fire, strip, Frame = X.G, X.check, X.said, X.fire, X.strip, X.Frame
local R, Game = G.Room, G.Game
local from, runTimers = X.from, X.runTimers

-- A MODELSCENE AS FOREVER HAS IT: the lens half of what was asked, its pitch turned the other way, its own units (half ours)
local actors, TALL = {}, {}
for race, two in pairs(G.DISPLAY) do for sex, id in pairs(two) do TALL["display:" .. id] = ({ Tauren = sex == 2 and 3.43 or 2.9, Troll = 2.79, Scourge = 2.04 })[race] or 2.3 end end
function Frame:SetCameraFieldOfView(v) self.fov = v * 0.5 end
function Frame:SetCameraPosition(x, y, z) self.cam = { x, y, z } end
function Frame:SetCameraOrientationByYawPitchRoll(_, p) self.pitch = -p end
function Frame:Project3DPointTo2D(x, y, z)
  local c = self.cam
  local dx, dy, dz = x - c[1], y - c[2], z - c[3]
  local cp, sp = math.cos(self.pitch), math.sin(self.pitch)
  local f = dx * cp - dz * sp
  if f <= 0 then return nil end
  local w, h = self.parent.parent.w, self.parent.parent.h
  local k = (h / 2) / math.tan(self.fov / 2)
  return (w / 2 - k * dy / f) / 2, (h / 2 + k * (dx * sp + dz * cp) / f) / 2
end
function Frame:CreateActor()
  if self.kind ~= "ModelScene" then return nil end
  local a = { dressed = 0, anims = {} }
  function a:SetAlpha(v) self.alpha = v end
  function a:Show() end
  function a:ClearModel() self.look = nil end
  function a:SetModelByUnit(u) self.look = "unit:" .. u self.dressed = self.dressed + 1 return true end
  function a:SetModelByCreatureDisplayID(d) assert(type(d) == "number", "a display id") self.look = "display:" .. d self.dressed = self.dressed + 1 end
  function a:SetPosition(x, y, z) self.x, self.y = x, y end
  function a:SetYaw(v) self.yaw = v end
  function a:SetScale(v) self.scale = v end
  -- as big as the client really says (measured live 31 Dec 2026): a bull Tauren 3.43 yards
  function a:GetActiveBoundingBox()
    local z = not self.look and 0 or self.look:find("^unit") and 2.08 or TALL[self.look] or 2.3
    return -0.5, -0.5, 0, 0.5, 0.5, z
  end
  function a:SetAnimation(v) self.anims[#self.anims + 1] = v self.anim = v end
  actors[#actors + 1] = a
  return a
end
-- the client sizes a frame by its anchors; here the room and its scene are told
local function sized(w, h)
  R.room.w, R.room.h = w, h
  R.sc.f.w, R.sc.f.h = w, h
  R.camOf = nil
end
local function saidLast() return said[#said] end
local function tick(secs)                                  -- time goes by, in frames
  for _ = 1, math.ceil(secs / 0.05) do
    _G.__now = GetTime() + 0.05
    local fn = R.ticker:GetScript("OnUpdate")
    if fn then fn(R.ticker, 0.05) end
  end
end
local function at(o) local p = o.points and o.points[#o.points] return p and p.x, p and -p.y end
local function shown(list) local n = 0 for _, o in ipairs(list) do if o.shown then n = n + 1 end end return n end

_G.__now = GetTime() + 100
BiSGambaDB.debts = {}
BiSGambaDB.view, BiSGambaDB.wager, BiSGambaDB.payDiff, BiSGambaDB.sound = "3d", 100, true, false
SlashCmdList.BISGAMBA("reset")
if G.UI.frame then G.UI.frame:Hide() end
BiSGambaDB.classic = nil
G.UI:Show()
check(R.f and R.f:IsShown() and not G.UI.frame:IsShown(), "the round table opens, the window from before stays shut")
check(math.abs(R.W / R.H - 1.43) < 0.01, "1.43:1")
sized(718, 420)
R.Paint()

-- NOTHING OPEN: how much is this round?
check(R.bets:IsShown() and R.go.said == "Open the table", "nothing open: the wager is asked, and the gold key opens it with one press - " .. tostring(R.go.said))
local n0 = #said
R.bets.keys[2].scripts.OnClick()
check(BiSGambaDB.wager == 100 and #said == n0, "a square picks the gold, nothing is said")
R.box:SetText("250") R.box.scripts.OnEditFocusLost(R.box)
check(BiSGambaDB.wager == 250, "any other number, typed")
R.bets.keys[2].scripts.OnClick()
R.go.scripts.OnClick(R.go)
check(Game.state == "JOIN" and said[#said - 1] == "RAID: Gamba 100g, Hi-Lo: type 1 to join" and saidLast() == "RAID: 1", "opened: the line and the host's own 1, both in the chat")
check(not R.bets:IsShown() and R.go.said == "Call the rolls" and R.go.fn == nil, "alone: the rolls cannot be called yet")
check(R.sc and R.Actor("Kumlust") and R.Actor("Kumlust").look == "unit:player", "you stand there, your own body: " .. tostring(R.Actor("Kumlust") and R.Actor("Kumlust").look))

-- PEOPLE COME
fire("CHAT_MSG_RAID", "1", "Dps2") fire("CHAT_MSG_RAID", "1", "Kumsecration") fire("CHAT_MSG_RAID", "1", "Dps1")
check(R.Actor("Kumsecration").look == "display:3434", "out of sight: a townsperson of their race")
check(R.status.said == "100g Hi-Lo, 4 in" and R.go.fn ~= nil, "4 in, and the rolls can be called: " .. tostring(R.status.said))
local function gates() local n = 0 for _, g in ipairs(R.gates) do if g.of then n = n + 1 end end return n end
check(gates() >= 3 and R.Actor("Dps1").alpha == 0, "three came while you look: three portals, nobody out of them yet - " .. gates())
tick(0.7)
check(R.gates[1]:IsShown() and R.Actor("Dps1").alpha > 0, "half way: the portal is open and they step out")
tick(1)
check(gates() == 0 and not R.gates[1]:IsShown() and R.Actor("Dps1").alpha == 1, "the portals are shut, everybody is there")
for _, p in ipairs(R.People()) do
  local a, s = R.Actor(p.name), R.spots[p.name]
  check(math.abs(a.x - s.x) < 0.01 and math.abs(a.y - s.y) < 0.01, p.name .. " stands at their own place once everybody made room")
  local toward = math.atan2(-a.y, -a.x)
  check(math.abs(a.yaw - toward) < 0.01, p.name .. " looks at the middle")
end
check(R.ticker:GetScript("OnUpdate") == nil, "nothing moves: nothing ticks")

-- THE ROLLS
local lines = #said
R.go.scripts.OnClick(R.go)
check(saidLast() == "RAID: 4 in: /roll 100 now" and #said == lines + 1 and R.go.said == "Roll", "called, and your key is Roll")
R.go.scripts.OnClick(R.go)
check(X.rolled[#X.rolled][2] == 100, "it rolls 1 to 100")
fire("CHAT_MSG_SYSTEM", "Kumlust rolls 62 (1-100)")
check(R.go.said == "Waiting for the rolls" and R.go.fn == nil, "rolled: the key waits")
check(R.more[1].said == "Call the 3 missing" and R.more[2].said == "End it", "the host's two keys: " .. tostring(R.more[1].said))
R.more[1].scripts.OnClick(R.more[1])
check(saidLast() == "RAID: Still to roll: Dps2, Kumsecration, Dps1" and R.more[1].said == "Called", "called by name, and the key rests: " .. saidLast())
local quiet = #said
R.more[1].scripts.OnClick(R.more[1])
check(#said == quiet, "resting: nothing more is said")
check(shown(R.dice) == 1, "one die on the felt")
check(R.dice[1].n.shown == false, "in the air it shows no number")
tick(1)
check(R.dice[1].n.shown and R.dice[1].n.text_ == 62, "it lands and says 62")
local dx, dy = at(R.dice[1])
check(math.abs(dx - R.spots.Kumlust.die[1]) < 0.5 and math.abs(dy - R.spots.Kumlust.die[2]) < 0.5, "in front of whoever rolled")
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 94 (1-100)") fire("CHAT_MSG_SYSTEM", "Kumsecration rolls 8 (1-100)")
check(R.big.text_ == "86g" and R.sub.text_ == "so far", "the gap so far: " .. tostring(R.big.text_))
check(R.glowBest.shown and R.glowWorst.shown and shown(R.coins) >= 30, "gold light, red light, a pile as big as the gap: " .. shown(R.coins))
-- THE TOP LINE: a roll is said once its die has landed, rolls on top of each other each for a moment, then who is waited for
check(R.status.said == "you rolled 62", "your roll stands at the top: " .. tostring(R.status.said))
tick(0.7) R.PaintHead()
check(R.status.said:find(" rolled 8$") and R.status.words[3][2] == "warn", "the newest one after it, red: the lowest so far - " .. tostring(R.status.said))
tick(3) R.PaintHead()
check(R.status.said == "waiting on Dps1" and R.status.words[2][1] == "Dps1", "then the last one by name: " .. tostring(R.status.said))
check(R.StatusOf("TABLE") == "Waiting on Dps1", "the phone says the same sentence")
check(R.f.title.text_:find("BiS>", 1, true) and not R.f.title.text_:find("Gamba", 1, true), "nothing but BiS> before it")
fire("CHAT_MSG_SYSTEM", "Dps1 rolls 50 (1-100)")
X.runTimers()
check(Game.state == "DONE" and R.big.text_ == "86g" and R.sub.text_ == "Kumsecration pays Dps2", "the words: " .. tostring(R.sub.text_))
check(R.Actor("Dps2").anim == G.ANIM.cheer and R.Actor("Kumsecration").anim == G.ANIM.cry, "one cheers, one cries")
check(R.pile.to == nil, "not paid: the gold waits in the middle")
check(R.go.said == "Next round", "somebody else's debt: your next step is the next round - " .. R.go.said)
tick(9)
check(R.Actor("Dps2").anim == G.ANIM.stand and R.ticker:GetScript("OnUpdate") == nil, "then everybody stands, and nothing ticks")
SlashCmdList.BISGAMBA("paid Kumsecration Dps2")
check(R.pile.to == "Dps2" and R.sub.text_ == "Kumsecration paid Dps2" and R.moves.gold, "paid: the gold slides to the winner")
tick(1.5)
check(R.ticker:GetScript("OnUpdate") == nil, "and lies there")

-- A 1 THAT CAME TOO LATE: the host's own line, for a few seconds
R.go.scripts.OnClick(R.go) R.go.scripts.OnClick(R.go) fire("CHAT_MSG_RAID", "1", "Dps2") R.go.scripts.OnClick(R.go)
local hushed = #said
fire("CHAT_MSG_RAID", "1", "Dps1")
check(R.status.said == "Dps1 came too late, the rolls are out" and #said == hushed, "a late 1: your own line, not the chat's - " .. tostring(R.status.said))
tick(6)
check(R.status.said == "waiting on you, Dps2" and R.ticker:GetScript("OnUpdate") == nil, "then the line says what is going on again: " .. tostring(R.status.said))
SlashCmdList.BISGAMBA("reset")

-- A LOSS OF YOUR OWN, AND A TIE
R.go.scripts.OnClick(R.go) R.go.scripts.OnClick(R.go)
fire("CHAT_MSG_RAID", "1", "Dps2") fire("CHAT_MSG_RAID", "1", "Dps1")
R.go.scripts.OnClick(R.go)
fire("CHAT_MSG_SYSTEM", "Kumlust rolls 5 (1-100)") fire("CHAT_MSG_SYSTEM", "Dps2 rolls 90 (1-100)") fire("CHAT_MSG_SYSTEM", "Dps1 rolls 90 (1-100)")
X.runTimers()
check(Game.state == "TIE" and R.go.said == "Waiting for the rolls" and R.more[1].said == "Call the 2 missing", "a tie: the two are missing again")
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 30 (1-100)") fire("CHAT_MSG_SYSTEM", "Dps1 rolls 70 (1-100)")
X.runTimers()
check(R.go.said == "Pay Dps1 85g" and R.status.said == "you owe Dps1 85g", "you lost: the gold key pays - " .. R.go.said .. " / " .. tostring(R.status.said))
check(R.sub.text_ == "You pay Dps1", "and the felt says it: " .. R.sub.text_)
local die
for i, p in ipairs(R.People()) do if p.name == "Dps1" then die = R.dice[i] end end
check(die.n.text_ == 70, "the die shows the second roll")
R.more[1].scripts.OnClick(R.more[1])
check(R.picking and R.go.said:find("^Pay"), "a debt never goes from the gold key")

-- THE LISTS
R.tabs.DEBTS.scripts.OnClick()
check(R.list:IsShown() and R.list.rows[1].a.text_ == "You owe Dps1" and R.list.rows[1].b.text_ == "85g" and R.list.rows[1].key.said == "Pay", "DEBTS: yours first, with its key")
check(R.sc.f.shown == false, "a list is open: no body shows through it")
R.tabs.BOARD.scripts.OnClick()
check(R.list.rows[1].a.text_:find("^1   ") and R.list.rows[1].c.text_:find("won"), "BOARD: who won the most: " .. tostring(R.list.rows[1].a.text_))
R.tabs.TABLE.scripts.OnClick()
check(not R.list:IsShown() and R.sc.f.shown, "and back at the table")
SlashCmdList.BISGAMBA("clear")
R.picking = nil

-- SOMEBODY ELSE'S TABLE: you join by typing 1
SlashCmdList.BISGAMBA("reset")
X.from("Dps2", "OPEN", "100")
X.from("Dps2", "JOIN", "Dps2")
check(R.go.said == "Join" and not R.more[1].shown, "somebody else's table: Join, and nothing of the host's - " .. tostring(R.go.said))
R.go.scripts.OnClick(R.go)
check(saidLast() == "RAID: 1", "it types the 1: the chat is the record")

-- EVERY SIZE: places inside the room, dice apart, cards above twenty
local ST = G.Studio
local function fields(n, rolled, mine)
  Game.Reset()
  Game.players, Game.order = ST.Crowd(n, rolled, mine)
  Game.state, Game.host, Game.max, Game.team = "ROLL", "Dps2", 100, nil
  R.Paint() tick(1)
end
for _, n in ipairs({ 2, 5, 6, 10, 11, 20 }) do
  fields(n, n - 1, 50)
  check(shown(R.dice) == n and shown(R.cards) == 0 and R.felt.shown, n .. " people: the table, " .. shown(R.dice) .. " dice")
  local bad, m = nil, R.m
  for i, p in ipairs(R.People()) do
    local s = R.spots[p.name]
    local a = R.Actor(p.name)
    if a.rmHigh > R.MOST + 0.01 or (a.scale or 1) > 1 then bad = p.name .. " is too tall: " .. a.rmHigh end
    local hx, hy = R.At(s.x, s.y, a.rmHigh)
    if math.sin(s.a) <= 0.25 then hy = hy - 15 end                  -- and the name over the head
    local fx, fy = R.At(s.x, s.y, 0)
    if hx < 12 or hx > 706 or hy < 0 or fy > 418 then bad = ("%s stands at %d,%d to %d"):format(p.name, hx, hy, fy) end
    local cx, cy = R.At(0, 0, R.TOP)
    if ((s.die[1] - cx) / (m.rx * 0.8)) ^ 2 + ((s.die[2] - cy) / (m.ry * 0.8)) ^ 2 > 1 then bad = "a die off the felt" end
    for j, q in ipairs(R.People()) do
      if j > i then
        local d = R.spots[q.name].die
        if math.sqrt((d[1] - s.die[1]) ^ 2 + (d[2] - s.die[2]) ^ 2) < m.die * 0.9 then bad = ("dice %d and %d on each other"):format(i, j) end
      end
    end
  end
  check(bad == nil, n .. " people: " .. tostring(bad))
  check(shown(R.names) == (n <= 10 and n or 3), n .. " people: names " .. shown(R.names))
end
-- our own camera in numbers says the same as the client's
local px, py = BiSTheme.Scene.Project(R.sc, 1, -3, 0.5)
local ax, ay = R.At(1, -3, 0.5)
check(math.abs(px - ax) < 1 and math.abs((420 - py) - ay) < 1, ("the camera: %.1f %.1f, the client %.1f %.1f"):format(ax, ay, px, 420 - py))
for _, n in ipairs({ 21, 40 }) do
  fields(n, n - 4, 50)
  check(shown(R.cards) == n and shown(R.dice) == 0 and not R.felt.shown and R.sc.f.shown == false, n .. " people: cards by itself, no bodies")
  local low = 0
  for i = 1, n do local _, y = at(R.cards[i]) low = math.max(low, y + R.cards[i].h) end
  check(low < 420 * 0.88, n .. " cards end above the words: " .. math.floor(low))
end
local made = #actors
for _ = 1, 3 do fields(20, 19, 50) fields(5, 4, 50) end
check(#actors == made and made <= 40, "the same bodies again and again: " .. #actors)

-- WHAT IT COSTS: twenty people, painted ten times (a paint comes on an event, never a frame), and a second of dice in the air
do
  local Cost = dofile("../_bisdev/dev/cost.lua")
  fields(20, 19, 50)
  local n, by = Cost.Count(function() for _ = 1, 10 do R.Paint() end end)
  print("room: ten paints of twenty people ask the client " .. n .. " things (" .. Cost.Top(by, 3) .. ")")
  check(n <= 1500, "ten paints of twenty people: at most 1500 client questions: " .. n .. " (" .. Cost.Top(by, 3) .. ")")
  check(R.ticker:GetScript("OnUpdate") == nil, "painting the same round again starts nothing moving")
end

do  -- the one look at the group finds the same people as the addon's own question
  local who = R.Roster()
  for _, n in ipairs({ "Kumlust", "Dps1", "Dps2", "Kumsecration", "Nobody" }) do
    check(who[n] == G.Kit.UnitFor(n), n .. ": " .. tostring(who[n]) .. " / " .. tostring(G.Kit.UnitFor(n)))
  end
end

-- A FIGHT, THE SMALL FORM, THE WINDOW FROM BEFORE
Game.Reset() R.Paint()
X.fight(true)
check(not R.f:IsShown(), "a fight: put away")
X.fight(false)
check(R.f:IsShown(), "after it: back")
SlashCmdList.BISGAMBA("small")
check(R.bar:IsShown() and not R.f:IsShown() and R.bar.text.said == "nobody is playing", "the one line: " .. tostring(R.bar.text.said))
X.from("Dps2", "OPEN", "100")
check(R.bar.go.said == "Join", "with the same gold key")
R.bar.max.scripts.OnClick()
check(R.f:IsShown() and not R.bar:IsShown(), "and back to the table")
-- THE SWITCHES AT THE BOTTOM
do
  local d, sw = BiSGambaDB, R.switches
  local auto, never, snd = d.autoOpen, d.neverOpen, d.sound
  local function press(i) sw[i].scripts.OnClick(sw[i]) end
  d.autoOpen, d.neverOpen = true, true R.Paint()
  check(not sw[1].on, "nothing may open: the first switch is off")
  press(1)
  check(sw[1].on and d.autoOpen and not d.neverOpen, "on: a game opens the window")
  press(1)
  check(not sw[1].on and d.autoOpen == false, "off: it does not")
  R.Hide() from("Dps2", "OPEN", "100", "-")
  check(not R.Shown(), "and a game really leaves it shut")
  SlashCmdList.BISGAMBA("reset") R.Hide()
  d.autoOpen = true
  G.UI:Show()
  R.less.scripts.OnClick(R.less)
  R.Hide() from("Dps2", "OPEN", "100", "-")
  check(R.bar:IsShown() and not R.f:IsShown(), "small once: the next game opens the one line too")
  SlashCmdList.BISGAMBA("reset")
  R.bar.max.scripts.OnClick()
  press(2) local one = d.sound press(2)
  check(one ~= d.sound, "sound: on and off")
  -- the host runs a whole round from the one line
  SlashCmdList.BISGAMBA("start 100") fire("CHAT_MSG_RAID", "1", "Dps2")
  R.Small(true)
  check(R.bar.more:IsShown() and R.bar.more.said == "Last call" and R.bar.go.said == "Call the rolls", "the host's last call is on the one line too")
  R.bar.more.scripts.OnClick(R.bar.more)
  check(saidLast() == "RAID: Last call: type 1 to join, rolls in 10 seconds" and R.bar.more.said == "Last call 10" and not R.bar.more.fn, "it counts on its key: " .. tostring(R.bar.more.said))
  _G.__now = GetTime() + 4 R.Paint()
  check(R.bar.more.said == "Last call 6" and R.bar.text.said == "2 in, last call 6", "six left: " .. R.bar.text.said)
  _G.__now = GetTime() + 6.1 runTimers()
  check(Game.state == "ROLL" and R.bar.more.said == "Call the 2 missing", "then the rolls, and the key calls the missing: " .. tostring(R.bar.more.said))
  SlashCmdList.BISGAMBA("reset")
  -- alone at the table
  SlashCmdList.BISGAMBA("start 100") Game.LastCall()
  _G.__now = GetTime() + 10.1 runTimers()
  check(Game.state == "JOIN" and not Game.Countdown() and R.bar.more.fn, "nobody came: the table stays open, and it can be called again")
  SlashCmdList.BISGAMBA("reset")
  R.Small(false)
  tick(2)
  d.autoOpen, d.neverOpen, d.sound = auto, never, snd
end
SlashCmdList.BISGAMBA("classic")
check(G.UI.frame:IsShown() and not R.f:IsShown(), "the window from before, one word away")
SlashCmdList.BISGAMBA("classic")
check(R.f:IsShown() and not G.UI.frame:IsShown(), "and back again")
-- a client with no 3D at all: cards
local sc = R.sc
R.sc = nil
fields(6, 3, nil)
check(shown(R.cards) == 6, "no 3D: cards, whatever the number")
R.sc = sc
SlashCmdList.BISGAMBA("reset")
R.Hide()
BiSGambaDB.classic = true

-- A PICTURE OF IT: GAMBA_DUMP=<file> writes where everything stands (dev/room_shot.py draws it)
local out = os.getenv("GAMBA_DUMP")
if out then
  local fh = io.open(out, "w")
  BiSGambaDB.classic = nil
  G.UI:Show()
  for _, k in ipairs({ { 5, 4, 50 }, { 10, 9, 58, true }, { 20, 13, nil }, { 40, 31, nil } }) do
    local n, done = k[1], k[4]
    fields(n, k[2], k[3])
    if done then
      local l = R.Rolled()
      Game.state = "DONE"
      Game.result = { winner = l[1].name, loser = l[#l].name, amount = l[1].roll - l[#l].roll }
      BiSGambaDB.debts = { { from = l[#l].name, to = l[1].name, amount = 1 } }
      R.Paint() tick(1)
    end
    fh:write(("room\t%d\t%s\t%s\t%s\n"):format(n, R.status.said, R.go.said, tostring(R.go.fn ~= nil)))
    local function o(kind, f, extra) local x, y = at(f) fh:write(("%s\t%.1f\t%.1f\t%.1f\t%.1f\t%s\n"):format(kind, x, y, f.w or 0, f.h or 0, extra or "")) end
    if R.felt.shown then
      o("felt", R.felt)
      for _, g in ipairs({ R.glowBest, R.glowWorst }) do if g.shown then o("glow", g, g == R.glowBest and "b" or "w") end end
      for _, p in ipairs(R.People()) do
        local a = R.Actor(p.name)
        local x, y = R.At(a.x, a.y, 0)
        local _, top = R.At(a.x, a.y, R.TALL[p.race] or 2)
        fh:write(("body\t%.1f\t%.1f\t%.1f\t%.3f\t%s\t%s\n"):format(x, y, y - top, a.yaw, p.race or "?", tostring(a.anim)))
      end
      for _, c in ipairs(R.coins) do if c.shown then o("coin", c) end end
      for i, d in ipairs(R.dice) do if d.shown then o("die", d, d.n.text_ .. "\t" .. table.concat({ d.pic.vertex and d.pic.vertex[1] or 1 }, ",")) end end
      for _, s in ipairs(R.names) do if s.shown then o("name", s, s.text_) end end
    else
      for i, c in ipairs(R.cards) do if c.shown then local x, y = at(c) fh:write(("card\t%.1f\t%.1f\t%.1f\t%.1f\t%s\t%s\n"):format(x, y, c.w, c.h, c.name.text_, tostring(c.roll.text_))) end end
    end
    o("big", R.big, R.big.text_) o("sub", R.sub, R.sub.text_)
    for _, b in ipairs(R.more) do if b.shown then fh:write(("more\t%s\n"):format(b.said)) end end
  end
  fh:close()
end
