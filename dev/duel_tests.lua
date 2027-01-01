-- dev/duel_tests.lua - THE DEATHROLL, FACE TO FACE (Duel.lua, Deathroll.lua), run from dev/tests.lua after the round table's tests.
local X = ...
local G, check, said, fire, from, rolled, runTimers = X.G, X.check, X.said, X.fire, X.from, X.rolled, X.runTimers
local R, V, D, Game = G.Room, G.Duel, G.Deathroll, G.Game
local me, third = G.Kit.MyName(), X.group.raid3.name
local function last() return said[#said] end
local function tick(secs)
  for _ = 1, math.ceil(secs / 0.05) do
    _G.__now = GetTime() + 0.05
    local fn = R.ticker:GetScript("OnUpdate")
    if fn then fn(R.ticker, 0.05) end
  end
end
local function heard(op) runTimers(1) local l = X.addon() for i = #l, 1, -1 do if l[i]:find("^" .. op) then return l[i] end end return "" end
local function press() R.go.scripts.OnClick(R.go) end
local function more(word) for _, b in ipairs(R.more) do if b.shown and b.said == word then return b end end end
local function T_(x, y, z)                                 -- a world point on the page, from its top left
  local px, py = BiSTheme.Scene.Project(V.sc, x, y, z)
  return px or 0, (V.sc.h or 420) - (py or 0)
end
local function owed(a, b) for _, d in ipairs(BiSGambaDB.debts) do if d.from == a and d.to == b then return d.amount end end return 0 end
local function clean()
  SlashCmdList.BISGAMBA("reset")
  D.game, D.watch, D.pick, V.own, V.gold, V.fun, V.seen = nil, nil, nil, nil, nil, nil, nil
  R.tab, R.picking, BiSGambaDB.debts = "TABLE", nil, {}
end
BiSGambaDB.classic, BiSGambaDB.small, BiSGambaDB.announce, BiSGambaDB.sound = nil, nil, true, false
clean()
R.Hide()
R.asked = nil
local n0 = #X.addon()
G.UI:Show()
runTimers(1)
check(heard("HI") == "HI" and heard("SYNC") == "SYNC\t60" and #X.addon() > n0, "opened: it asks the group what is going on")
R.f:SetSize(720, 504)

-- PICKING: the key on the table, the gold, somebody
R.bets.kinds[3].scripts.OnClick(R.bets.kinds[3])
check(R.tab == R.DUEL and V.f.shown and not R.bets:IsShown(), "Deathroll on the table turns to its page")
check(R.go.said == "Pick somebody" and R.go.fn == nil and V.pick.shown, "first somebody: " .. R.go.said)
local who
for _, b in ipairs(V.rows) do if b.shown and b.person == "Dps2" then who = b end end
check(who ~= nil, "your group is the list")
who.scripts.OnClick(who)
check(D.pick == "Dps2" and not V.list.shown and R.go.said == "Pick the gold", "picked: they stand across from you, no gold is filled in: " .. R.go.said)
V.bets[3].scripts.OnClick(V.bets[3])
check(R.go.said == "Challenge Dps2" and R.go.fn, "500: the gold key challenges - " .. R.go.said)
press()
check(last() == "RAID: Deathroll 500g, Dps2: type 1 to accept. I roll first, /roll 500", "the challenge stands in the chat: " .. last())
check(#last() < 200 and D.game.state == "ASKED" and R.go.said == "Waiting for Dps2" and more("Take it back"), "and waits")
check(heard("DRASK"):find("\t500\t500$") and heard("DRLIVE"):find("\tDps2\t500\t500\tA\t%-$"), "their Gamba and everybody's hear of it")

-- NOBODY NEEDS THE ADDON: a 1 in chat
SlashCmdList.BISGAMBA("start 100")
check(Game.state ~= "JOIN", "no table opens while a 1 would answer the challenge")
fire("CHAT_MSG_RAID", "1", "Dps1")
check(D.game.state == "ASKED", "somebody else's 1 is not the answer")
fire("CHAT_MSG_RAID", "1", "Dps2")
check(D.game.state == "PLAY" and D.game.turn == me and R.go.said == "Roll 500" and R.go.fn, "their 1: you roll first - " .. R.go.said)
local nr, ns = #rolled, #said
press()
check(rolled[#rolled][2] == 500 and #rolled == nr + 1, "a real /roll 500")
fire("CHAT_MSG_SYSTEM", me .. " rolls 312 (1-500)")
tick(1)
check(V.big.text_ == "312" and V.sub.text_ == "Dps2 rolls" and R.go.fn == nil, "312, their turn: " .. V.big.text_ .. ", " .. V.sub.text_)
check(heard("DRLIVE"):find("\tP\t312$"), "and whoever watches sees it: " .. heard("DRLIVE"))
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 207 (1-312)") fire("CHAT_MSG_SYSTEM", me .. " rolls 4 (1-207)")
check(not more("Call it off"), "nobody calls it off while the other one may still roll")
tick(61) R.Paint()
check(more("Call it off"), "a minute without a roll: it can be called off")
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 1 (1-4)")
tick(1)
check(#said == ns + 1 and last() == "RAID: Dps2 rolled the 1: Dps2 owes " .. me .. " 500g", "one line at the end: " .. last())
check(owed("Dps2", me) == 500 and V.big.text_ == "1" and V.sub.text_ == "Dps2 pays you 500g", "in the books, and big between you: " .. V.sub.text_)
check(heard("DRLIVE"):find("\tD\t312,207,4,1$"), "watchers see the end: " .. heard("DRLIVE"))
check(R.go.said == "Again" and more("Somebody else"), "then again, or somebody else")
local anim = {}
for _, n in ipairs({ me, "Dps2" }) do anim[n] = V.sc and V.sc.byKey[n] and V.sc.byKey[n].anim end
check(anim[me] == G.ANIM.cheer and anim.Dps2 == G.ANIM.cry, "the winner cheers, the loser cries")

-- CHALLENGED: the key types the 1
clean()
from("Dps2", "DRASK", "Dps2:dr9", "100", "100")
check(R.tab == R.DUEL and R.go.said == "Accept, 100g" and more("Decline"), "challenged: the page asks - " .. R.go.said)
press()
check(last() == "RAID: 1" and D.game.state == "PLAY" and heard("DRYES") == "DRYES\tDps2:dr9", "accepted: the 1 stands in the chat")
fire("CHAT_MSG_RAID", "1", me)
check(D.game.state == "PLAY" and D.game.turn == "Dps2", "the line coming back changes nothing")
ns = #said
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 50 (1-100)") fire("CHAT_MSG_SYSTEM", me .. " rolls 1 (1-50)")
check(#said == ns and owed(me, "Dps2") == 100 and R.go.said == "Pay Dps2 100g", "only whoever challenged writes the end; your next step is to pay: " .. R.go.said)
clean()
from("Dps2", "DRASK", "Dps2:dr10", "100", "0")
fire("CHAT_MSG_RAID", "1", me)
check(D.game.state == "PLAY" and heard("DRYES") == "DRYES\tDps2:dr10", "typed by hand works the same")
from("Dps2", "DRBYE", "Dps2:dr10")
check(D.game ~= nil, "not called off while it is their own roll that is missing")
fire("CHAT_MSG_SYSTEM", "Dps2 rolls 50 (1-100)")
from("Dps2", "DRBYE", "Dps2:dr10")
check(D.game == nil and #BiSGambaDB.debts == 0, "you did not roll: they may call it off, nobody owes anything")

-- CALLED OFF by you
clean()
D.Challenge("Dps2", 100, 100) fire("CHAT_MSG_RAID", "1", "Dps2") fire("CHAT_MSG_SYSTEM", me .. " rolls 60 (1-100)")
check(not D.Stop(), "not right away")
tick(61) R.Paint()
more("Call it off").scripts.OnClick(more("Call it off"))
check(D.game == nil and last() == "RAID: " .. D.OFF and heard("DRLIVE"):find("\tX\t60$"), "called off, and the record says so: " .. last())

-- WATCHING
clean()
R.Paint()
local debts = #BiSGambaDB.debts
from("Dps2", "DRLIVE", "Dps2:dr20", "Dps1", "500", "500", "A", "-")
check(R.tab == R.DUEL and R.status.text_ == "Dps2 against Dps1, 500g" and V.sub.text_ == "waiting for Dps1", "window open, nothing going on: it turns to the duel - " .. R.status.text_)
check(R.go.fn == nil and more("Your own"), "nothing to press but a duel of your own")
from("Dps2", "DRLIVE", "Dps2:dr20", "Dps1", "500", "500", "P", "312,207")
tick(1)
check(V.big.text_ == "207" and V.sub.text_ == "Dps2 rolls" and V.names[1].text_ == "Dps2" and V.names[2].text_ == "Dps1", "two rolls in: " .. V.big.text_ .. ", " .. V.sub.text_)
check(V.sc.byKey.Dps2.alpha == 1 and V.sc.byKey.Dps1.alpha < 0.5, "whoever rolls is lit, the other one dark")
from("Dps2", "DRLIVE", "Dps2:dr20", "Dps1", "500", "500", "P", "312,407")
check(#D.watch.rolls == 2 and D.watch.max == 207, "rolls that cannot be are not shown")
from("Dps1", "DRLIVE", "Dps1:dr3", third, "100", "100", "P", "50")
check(D.watch.id == "Dps2:dr20", "one at a time: the one you watch stays")
more("Your own").scripts.OnClick(more("Your own"))
check(V.pick.shown and more("Watch"), "your own meanwhile, and back with Watch")
more("Watch").scripts.OnClick(more("Watch"))
from("Dps2", "DRLIVE", "Dps2:dr20", "Dps1", "500", "500", "D", "312,207,1")
tick(1)
check(V.sub.text_ == "Dps2 pays Dps1 500g" and #BiSGambaDB.debts == debts, "the end, and nothing of it in your books: " .. V.sub.text_)
check(R.go.said == "Your own", "then one of your own")
-- a long one is cut to fit a message, and still begins with the challenger's roll
clean()
D.Challenge("Dps2", 100000, 10) fire("CHAT_MSG_RAID", "1", "Dps2")
for i = 1, 40 do fire("CHAT_MSG_SYSTEM", (i % 2 == 1 and me or "Dps2") .. (" rolls %d (1-%d)"):format(99000 - i, i == 1 and 100000 or 99001 - i)) end
local long = heard("DRLIVE")
check(#long < 240 and #D.game.rolls == 40, "forty rolls: the message still fits, " .. #long)
local f1 = tonumber(long:match("\tP\t(%d+)"))
check((99000 - f1) % 2 == 1, "and starts with one of the challenger's: " .. f1)
-- the next game while the last number still runs down
clean()
D.Challenge("Dps2", 300, 10) fire("CHAT_MSG_RAID", "1", "Dps2") R.Paint()
tick(1)
check(V.big.text_ == "300", "a new game starts at its own number: " .. V.big.text_)
-- a round at the table comes first
clean()
R.Paint()
from("Dps2", "OPEN", "100", "-") from("Dps2", "JOIN", "Dps2")
from("Dps1", "DRLIVE", "Dps1:dr4", third, "100", "100", "A", "-")
check(R.tab == "TABLE", "a round going on: you stay at the table")
fire("CHAT_MSG_RAID", "1", third)
check(R.tab == "TABLE" and V.Live(), "the word at the foot says there is a duel")
clean()
SlashCmdList.BISGAMBA("start 100")
local ok, why = D.Challenge("Dps2", 100, 100)
check(not ok and why:find("joining a table"), "no challenge in chat while a 1 means the table: " .. tostring(why))
SlashCmdList.BISGAMBA("reset")
clean()
from("Dps1", "DRLIVE", "Dps1:dr5", third, "100", "100", "A", "-")
check(D.Claims(third) and not D.Claims("Dps2"), "a 1 that answers a duel elsewhere is no seat at a table here")
-- small, and both keys at the foot beside the tabs
clean()
D.Challenge("Dps2", 500, 500) fire("CHAT_MSG_RAID", "1", "Dps2")
R.Small(true)
check(R.bar.go.said == "Roll 500" and R.bar.text.text_ == "Against Dps2, 500g", "in one line too: " .. R.bar.go.said)
R.Small(false)
-- a fresh opener is told
local c0 = #X.addon()
from("Dps1", "HI")
check(heard("DRLIVE"):find("\tP\t%-$") and #X.addon() > c0, "who opens the window half way is told where it stands")
-- every size of the window: nothing runs out, the people list stays inside
for _, s in ipairs({ { 560, 400 }, { 720, 504 }, { 1000, 700 } }) do
  clean()
  V.camOf = nil
  R.room.w, R.room.h = s[1] - 2, s[2] - 84
  R.tab = R.DUEL
  R.Paint()
  check(V.list.w < s[1] * 0.34 and V.list.h < R.room.h, s[1] .. " wide: the list fits")
end
-- A PICTURE OF IT: GAMBA_DUEL=<file>, drawn by duel_shot.py
local out = os.getenv("GAMBA_DUEL")
if out then
  local fh = io.open(out, "w")
  R.room.w, R.room.h = 718, 420
  for _, how in ipairs({ "play", "watch", "won", "pick", "list" }) do
    G.Studio.Clear()
    V.camOf = nil
    V.f.w, V.f.h, V.sc.f.w, V.sc.f.h, V.stage.w, V.stage.h = 718, 420, 718, 420, 718, 420
    G.Studio.Duel(how == "list" and "pick" or how)
    if how == "pick" then D.pick = "Brakka Emberfall" end
    if how == "list" then
      V.gold = nil
      G.Studio.lent[#G.Studio.lent + 1] = { t = D, k = "People", real = D.People }
      D.People = function() local l = {} for i, n in ipairs(G.Table.DEMO_NAMES) do l[i] = { name = n .. " Emberfall", class = "MAGE", online = i ~= 3 } end return l end
    end
    R.Paint() tick(1)
    fh:write(("page\t%s\t%s\t%s\t%s\n"):format(how, tostring(R.status.text_), R.go.said, tostring(R.go.fn ~= nil)))
    for _, b in ipairs(R.more) do if b.shown then fh:write(("more\t%s\n"):format(b.said)) end end
    local function o(kind, f, ...) local p = f.points and f.points[#f.points] if f.shown ~= false and p then fh:write(table.concat({ kind, p.x or 0, -(p.y or 0), f.w or 0, f.h or 0, ... }, "\t") .. "\n") end end
    o("lit", V.lit)
    for _, n in ipairs({ "left", "right" }) do
      local a = V.sc.byKey[({ V.Sides(V.Game()) })[n == "left" and 1 or 2]]
      if a then
        local fx, fy = T_(a.x, a.y, 0)
        local tx, ty = T_(a.x, a.y, V.HIGH)
        fh:write(("body\t%.1f\t%.1f\t%.1f\t%.2f\t%s\n"):format(fx, fy, fy - ty, a.alpha or 1, n))
      end
    end
    for i = 1, 2 do if V.names[i].shown ~= false then o("name", V.names[i], V.names[i].text_) end end
    if V.Game() then
      o("big", V.spot, V.big.text_) o("sub", V.sub, V.sub.text_)
      for _, c in ipairs(V.chips) do if c.shown then o("chip", c, c.n.text_) end end
    else
      local function k(f, word) local p = f.points[#f.points] fh:write(("key\t%s\t%s\t%s\t%s\t%s\n"):format(359 + (p.x or 0), 210 - (p.y or 0), f.w, f.h, word)) end
      k({ points = { { x = 0, y = 104 } }, w = 0, h = 0 }, "How much?")
      for _, b in ipairs(V.bets) do k(b, b.said) end
      k(V.other, "OTHER") k(V.free, "For fun")
      if V.list.shown ~= false then
        o("list", V.list)
        for i, b in ipairs(V.rows) do if b.shown then fh:write(("row\t%d\t%s\n"):format(i, b.said)) end end
      end
    end
  end
  fh:close()
  G.Studio.Clear()
end
clean()
R.Hide()
BiSGambaDB.classic = true
