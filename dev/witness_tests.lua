-- dev/witness_tests.lua - THE LEADERBOARD NO ONE PERSON CAN TAINT (Witness.lua), run from dev/tests.lua. Most of it is an attack.
local X = ...
local G, check, fire, from, runTimers = X.G, X.check, X.fire, X.from, X.runTimers
local W, Game = G.Witness, G.Game
local me, A, B, C = G.Kit.MyName(), "Dps1", "Dps2", X.group.raid3.name
local D = "Dps4"
X.group.raid5 = { name = D, class = "WARLOCK", race = "Orc", sex = 2, vis = true }
local guildWas = {}
for k, v in pairs(X.guildies) do guildWas[k] = v end
local function guild(...) for k in pairs(X.guildies) do X.guildies[k] = nil end for _, n in ipairs({ ... }) do X.guildies[n] = true end G.Rebuild() end
local function later(secs) _G.__now = GetTime() + secs end
local function quiet() for _ = 1, 400 do if #G.Comm.queue == 0 then break end runTimers(1) end runTimers(1) end
local function sent(op) quiet() local l = X.addon() for i = #l, 1, -1 do if l[i]:find("^" .. op) then return l[i] end end end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function fresh()
  SlashCmdList.BISGAMBA("reset")
  later(200)
  local db = BiSGambaDB
  db.rounds, db.told, db.base, db.gbase, db.stats, db.debts, db.since, db.history = {}, {}, {}, {}, {}, {}, nil, {}
  W.ones, W.rolls, W.asks, W.no, W.answered, W.round, W.blind, W.asked = {}, {}, {}, {}, {}, nil, nil, nil
  guild(me, A, B, C, D)
  SlashCmdList.BISGAMBA("scope guild")
end
BiSGambaDB.classic = nil
local function net(name) return (BiSGambaDB.stats[name] or { net = 0 }).net end
local function owed(a, b) for _, d in ipairs(BiSGambaDB.debts) do if d.from == a and d.to == b then return d.amount end end return 0 end
local function one(name) fire("CHAT_MSG_RAID", "1", name) end
local function roll(name, n, hi) fire("CHAT_MSG_SYSTEM", name .. " rolls " .. n .. " (1-" .. (hi or 100) .. ")") end
-- a table of B's; `said` = who typed 1, `seats` = whom B says is in
local function table_(said, seats, kind)
  from(B, "OPEN", "100", kind or "-")
  for _, n in ipairs(said) do one(n) end
  for _, n in ipairs(seats or said) do from(B, "JOIN", n) end
  later(1)
  from(B, "GO")
  later(1)
end
local function rolled(name, n, tie) roll(name, n) from(B, "ROLL", name, tostring(n), tie and "T" or nil) end
local function done(w, l, hi, lo, id) from(B, "DONE", w, l, tostring(math.abs(hi - lo)), tostring(hi), tostring(lo), id or B .. ":9", "-") end
local function round(id) return BiSGambaDB.rounds[id or B .. ":9"] end

-- WATCHED: everything stood in our chat
fresh() table_({ B, A, C }) rolled(B, 50) rolled(A, 90) rolled(C, 20) done(A, C, 90, 20)
check(round() and round().s and round().g == G.MyGuild() and net(A) == 70 and net(C) == -70, "a round we saw counts, on the guild's board too")

-- THE HOST LIES
fresh() table_({ B, A, C }) rolled(B, 50) rolled(C, 20) from(B, "ROLL", A, "99") done(A, C, 99, 20)
check(not round() and count(BiSGambaDB.told) == 0 and owed(C, A) == 0, "a roll nobody made: no round, no debt")
fresh() table_({ B, A, C }) roll(A, 30) from(B, "ROLL", A, "99") rolled(B, 50) rolled(C, 20) done(A, C, 99, 20)
check(not round() and owed(C, A) == 0, "another number than the one in chat: nothing")
fresh() table_({ B, A, C }) rolled(B, 50) rolled(A, 90) rolled(C, 20) done(B, C, 50, 20)
check(not round() and owed(C, B) == 0, "the middle roll does not win because the host says so")
fresh() table_({ B, A }, { B, A, me }) rolled(B, 50) rolled(A, 90) done(A, me, 90, 0)
check(owed(me, A) == 0 and not round(), "put in a round you never joined: you owe nothing")
fresh() table_({ B, A, C }, { B, A }) rolled(B, 50) rolled(A, 90) roll(C, 99) done(A, B, 90, 50)
check(not round() and count(BiSGambaDB.told) == 1, "somebody who joined and rolled is left out: the host's word alone, it waits")
fresh() table_({ B, A }) rolled(B, 50) rolled(A, 90) done(A, B, 90, 50, "Dps1:3")
check(not round("Dps1:3") and count(BiSGambaDB.rounds) == 1, "a host cannot write under somebody else's round number")

-- NOBODY SPOILS IT FOR THE REST
fresh() table_({ B, A }) one(C) roll(C, 77) rolled(B, 50) rolled(A, 90) done(A, B, 90, 50)
check(round() and round().s, "a 1 and a roll that came too late change nothing")
fresh() from(B, "OPEN", "100", "-") one(B) one(A) roll(A, 5) from(B, "JOIN", B) from(B, "JOIN", A) later(1) from(B, "GO") later(1)
rolled(A, 90) rolled(B, 50) done(A, B, 90, 50)
check(round() and round().s, "a roll before the rolls were called does not spoil it")
fresh() table_({ B, A }) rolled(A, 90) roll(A, 12) rolled(B, 50) done(A, B, 90, 50)
check(round() and round().s, "rolling twice neither: the first counts")

-- NEVER ROLLED, LO-HI, TIES
fresh() table_({ B, A, C }) rolled(B, 50) rolled(A, 90) done(A, C, 90, 0)
check(round() and round().s and owed(C, A) == 90, "never rolled: seen, and owed")
fresh() table_({ B, A }, nil, "L") rolled(B, 50) rolled(A, 90) from(B, "DONE", B, A, "40", "50", "90", B .. ":9", "-")
check(round() and round().s and net(B) == 40, "Lo-Hi: seen")
fresh() table_({ B, A, C }) rolled(B, 90) rolled(A, 90) rolled(C, 20)
from(B, "TIE", "high") from(B, "TIED", B) from(B, "TIED", A) rolled(B, 10, true) rolled(A, 60, true) done(A, C, 90, 20)
check(round() and round().s, "a tie, rolled again in chat: seen")
fresh() table_({ B, A, C }) rolled(B, 90) rolled(A, 90) rolled(C, 20)
from(B, "TIE", "high") from(B, "TIED", B) from(B, "TIED", A) rolled(B, 10, true) rolled(A, 60, true) done(B, C, 90, 20)
check(not round(), "the host takes the tie it lost: that waits for a second witness")
fresh() table_({ B, A, C }) rolled(B, 50) rolled(A, 50) rolled(C, 50) later(1) from(B, "REDO") later(1)
rolled(B, 10) rolled(A, 60) rolled(C, 30) done(A, B, 60, 10)
check(round() and round().s and net(A) == 50, "everybody again: the second rolls are the ones")

-- WE SAW ONLY HALF OF IT: the host's word, one person
fresh() W.Asked() from(B, "OPEN", "100", "-") from(B, "JOIN", B) from(B, "JOIN", A) from(B, "GO")
from(B, "ROLL", B, "50") from(B, "ROLL", A, "90") done(A, B, 90, 50)
check(not round() and W.Waiting() == 1 and owed(B, A) == 40 and net(A) == 0, "came in half way: the debt is booked, the board waits")
-- a second one who saw it
local at = BiSGambaDB.told[B .. ":9"][1].at
local function fact(id, w, l, amount, when) return ("%s|%d|100|%s|%s|%d|%s|-|"):format(id, when or at, w, l, amount, B) end
from(A, "SAW", B .. ":9")
check(sent("NEED") == "NEED\t" .. B .. ":9", "we ask the second one: " .. tostring(sent("NEED")))
from(A, "ROUND", fact(B .. ":9", A, B, 40))
check(round() and not round().s and net(A) == 40 and W.Waiting() == 0, "two say the same: it counts")
from(C, "SYNC", "300")
runTimers(1)
check(not (sent("SAW") or ""):find(B .. ":9", 1, true), "but what we only heard is not passed on as seen")

-- ONE PERSON, MADE-UP ROUNDS
fresh() at = G.Kit.Now() - 50
local function tell(who, id, w, l, amount, when) from(who, "SAW", id) from(who, "ROUND", fact(id, w, l, amount, when)) end
tell(B, B .. ":70", B, me, 99999)
check(net(B) == 0 and count(BiSGambaDB.rounds) == 0, "a made-up round counts nowhere")
tell(B, B .. ":70", B, me, 99999) from(B, "SAW", B .. ":70") from(B, "ROUND", fact(B .. ":70", B, me, 99999))
check(net(B) == 0, "however often it is said")
tell(A, B .. ":70", B, me, 5)
check(net(B) == 0 and #BiSGambaDB.told[B .. ":70"] == 2, "another story about the same round: neither counts")
tell(C, B .. ":70", B, me, 5)
check(net(B) == 5, "the one two people tell counts, the lie is gone")
from(A, "ROUND", fact(B .. ":71", B, me, 100)) from(C, "ROUND", fact(B .. ":71", B, me, 100))
check(net(B) == 5, "what nobody was asked for is not heard")
tell(A, B .. ":72", B, me, 100, G.Kit.Now() + 9999) tell(C, B .. ":72", B, me, 100, G.Kit.Now() + 9999)
tell(A, B .. ":73", B, B, 100) tell(C, B .. ":73", B, B, 100)
tell(A, B .. ":74", B, me, -5) tell(C, B .. ":74", B, me, -5)
check(net(B) == 5, "from the future, against oneself, less than nothing: no")
for i = 1, 400 do tell(B, B .. ":f" .. i, B, me, 1) later(0.01) end
check(W.Waiting() <= W.ALONE, "a flood from one person stops: " .. W.Waiting())
tell(A, A .. ":1", A, C, 8) tell(C, A .. ":1", A, C, 8)
check(net(A) == 8, "and keeps nobody else out")

-- ONE PERSON, EVERYTHING GONE
fresh() G.AddRound(me .. ":1", { at = at, max = 100, winner = me, loser = A, amount = 30, host = me, s = true, g = G.MyGuild() })
X.popup(false)
for _, op in ipairs({ "WIPE", "ALL", "ALLEND", "GIVEALL", "IDS", "SIZE" }) do from(B, op, B .. ":1|20|100|" .. B .. "|" .. me .. "|11|" .. B .. "|-") end
check(net(me) == 30 and not X.popup(), "nobody empties it or swaps it for theirs, and nobody is asked")
tell(A, me .. ":1", A, me, 500) tell(B, me .. ":1", A, me, 500)
check(net(me) == 30, "and two who say otherwise do not beat what we saw ourselves")

-- THE GUILD'S BOARD: both players in it, and both witnesses
fresh() guild(me, A, B)
tell(C, B .. ":80", A, B, 60) tell(D, B .. ":80", A, B, 60)
check(net(A) == 0 and count(BiSGambaDB.rounds) == 1, "two strangers about two guildmates: not on the guild's board")
SlashCmdList.BISGAMBA("scope pug")
check(net(A) == 60, "on the pug board it is")
SlashCmdList.BISGAMBA("scope guild")
tell(A, B .. ":80", A, B, 60)
check(net(A) == 0, "one guildmate is not enough")
tell(B, B .. ":80", A, B, 60)
check(net(A) == 60, "two are")
tell(A, A .. ":81", A, C, 60) tell(B, A .. ":81", A, C, 60)
check(net(A) == 60 and count(BiSGambaDB.rounds) == 2, "a game against somebody from outside stays off it")
-- who left the guild is off the list
local names = { me, A }
local num, info = GetNumGuildMembers, GetGuildRosterInfo
GetNumGuildMembers, GetGuildRosterInfo = function() return #names, 1 end, function(i) return names[i] end
G.roster = nil
guild(me, A)
local there = {}
for _, e in ipairs(G.Board()) do there[e.name] = true end
check(there[A] and not there[B], "who left the guild is not on the guild's board any more")
names = { me, nil, A }
GetNumGuildMembers = function() return 3, 1 end
G.roster = nil
there = {}
for _, e in ipairs(G.Board()) do there[e.name] = true end
check(there[B], "a roster that is not all there takes nobody off")
GetNumGuildMembers, GetGuildRosterInfo, G.roster = num, info, nil

-- ALL OF IT: the oldest are added up, never lost
fresh() guild(me, A)
SlashCmdList.BISGAMBA("scope pug")
local realRebuild, t0 = G.Rebuild, os.clock()
for i = 1, 2001 do BiSGambaDB.rounds[me .. ":x" .. i] = { at = i, max = 100, winner = me, loser = i % 2 == 0 and A or C, amount = 1, host = me, s = true, g = i % 2 == 0 and G.MyGuild() or nil } end
G.AddRound(me .. ":last", { at = 5000, max = 100, winner = me, loser = A, amount = 1, host = me, s = true, g = G.MyGuild() })
check(count(BiSGambaDB.rounds) == 1800 and net(me) == 2002 and G.Stats()[me].games == 2002, "2002 rounds: 1800 kept one by one, all of them counted: " .. net(me))
SlashCmdList.BISGAMBA("scope guild")
check(net(me) == 1001 and net(C) == 0, "on the guild's board too, only the guild's: " .. net(me))
tell(A, "Dps1:old", A, me, 50, 3) tell(B, "Dps1:old", A, me, 50, 3)
check(net(me) == 1001, "what was added up is not taken a second time")
check(os.clock() - t0 < 3, "and quick")

-- EMPTYING OUR OWN: it asks, it is ours alone, and the others do not fill it again
X.popup(false)
G.AskToWipe()
check(X.popup() and X.popup().text:find("Only yours") and net(me) == 1001, "it asks first")
quiet()
local nsent = #X.addon()
X.accept() quiet()
check(count(BiSGambaDB.rounds) == 0 and #G.Board() == 0 and #X.addon() == nsent, "then ours is empty, and nobody is told")
tell(A, "Dps1:5", A, me, 50, G.Kit.Now() - 100) tell(B, "Dps1:5", A, me, 50, G.Kit.Now() - 100)
check(count(BiSGambaDB.rounds) == 0, "what was before does not come back")

-- TELLING: only what we saw, and not twice in a row
fresh() G.AddRound(me .. ":1", { at = at, max = 100, winner = me, loser = A, amount = 30, host = me, s = true })
G.AddRound(me .. ":2", { at = at, max = 100, winner = me, loser = A, amount = 30, host = me })
from(B, "SYNC")
check(sent("SAW") == "SAW\t" .. me .. ":1", "only the one we saw: " .. tostring(sent("SAW")))
local c = #X.addon() from(B, "SYNC") runTimers(1)
check(#X.addon() == c, "asked again right away: no answer")
from(B, "NEED", me .. ":1", me .. ":2")
check(sent("ROUND"):find(me .. ":1|", 1, true), "and its facts")
-- the page
fresh() tell(B, B .. ":90", B, me, 10)
G.Room.tab = "BOARD"
G.UI:Show() G.Room.Paint()
local last = G.Room.Lines()
check(last[#last].text:find("only one person saw it"), "the board says what waits: " .. last[#last].text)
local L = G.Room.list
check(L.key.said == "Pug" and L.key2.said == "Guild" and L.key3.said == "Ask the group", "two boards, side by side")
L.key.scripts.OnClick(L.key)
check(G.Scope() == "all", "Pug: all of it")
L.key2.scripts.OnClick(L.key2)
check(G.Scope() == "guild", "Guild: only the guild")
G.Room.tab = "TABLE"
G.Room.Hide()

X.group.raid5 = nil
for k in pairs(X.guildies) do X.guildies[k] = nil end
for k, v in pairs(guildWas) do X.guildies[k] = v end
fresh = nil
BiSGambaDB.rounds, BiSGambaDB.told, BiSGambaDB.debts, BiSGambaDB.since, BiSGambaDB.base, BiSGambaDB.gbase = {}, {}, {}, nil, {}, {}
W.ones, W.rolls, W.round = {}, {}, nil
SlashCmdList.BISGAMBA("reset")
G.Rebuild()
BiSGambaDB.classic = true
