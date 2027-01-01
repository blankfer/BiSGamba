-- dev/looks_tests.lua - WHAT YOU EARN BY PLAYING WITH PEOPLE (Looks.lua), run from dev/tests.lua. The first half is attacks.
local X = ...
local G, check, fire, from, runTimers = X.G, X.check, X.fire, X.from, X.runTimers
local L, R, Game, W = G.Looks, G.Room, G.Game, G.Witness
local d = BiSGambaDB
local me, A, B, C = G.Kit.MyName(), "Dps1", "Dps2", X.group.raid3.name
local D = "Dps4"
X.group.raid5 = { name = D, class = "WARLOCK", race = "Orc", sex = 2, vis = true }
local lvl = {}
local levelWas = UnitLevel
_G.UnitLevel = function(u) local n = G.Kit.Whole(u) return lvl[n or ""] or 60 end
local serverWas = GetServerTime
local day = 20000
_G.GetServerTime = function() return day * 86400 + L.TURN + 100 end
local function later(s) _G.__now = GetTime() + s end
local function quiet() for _ = 1, 400 do if #G.Comm.queue == 0 then break end runTimers(1) end runTimers(1) end
local function sent(op) quiet() local l, n, last = X.addon(), 0 for i = 1, #l do if l[i]:find("^" .. op) then n, last = n + 1, l[i] end end return n, last end
local function fresh()
  SlashCmdList.BISGAMBA("reset")
  later(200)
  d.rounds, d.told, d.base, d.gbase, d.stats, d.debts, d.since, d.history, d.looks = {}, {}, {}, {}, {}, {}, nil, {}, nil
  W.ones, W.rolls, W.asks, W.no, W.answered, W.round, W.blind, W.asked = {}, {}, {}, {}, {}, nil, nil, nil
  L.of, L.late, L.heard, L.told, L.soon, L.sat, lvl = {}, {}, {}, nil, nil, nil, {}
end
d.classic, d.small = nil, nil
local function roll(name, n) fire("CHAT_MSG_SYSTEM", name .. " rolls " .. n .. " (1-100)") end
local id = 0
-- a table of B's: who = { { name, roll or nil }, ... }; everything stands in the chat unless `hide` is named
local function round(who, hide)
  id = id + 1
  from(B, "OPEN", "100", "-")
  for _, p in ipairs(who) do fire("CHAT_MSG_RAID", "1", p[1]) from(B, "JOIN", p[1]) end
  later(1) from(B, "GO") later(1)
  local hi, lo
  for _, p in ipairs(who) do
    if p[2] then if p[1] ~= hide then roll(p[1], p[2]) end from(B, "ROLL", p[1], tostring(p[2])) end
    if not hi or (p[2] or 0) > hi[2] then hi = { p[1], p[2] or 0 } end
    if not lo or (p[2] or 0) < lo[2] then lo = { p[1], p[2] or 0 } end
  end
  from(B, "DONE", hi[1], lo[1], tostring(hi[2] - lo[2]), tostring(hi[2]), tostring(lo[2]), B .. ":" .. (5000 + id), "-")
  later(60)
  return d.rounds[B .. ":" .. (5000 + id)]
end
local five = { { me, 40 }, { A, 90 }, { B, 50 }, { C, 20 }, { D, 60 } }

-- A ROUND THAT COUNTS
fresh()
local rd = round(five)
local h = L.Have()
check(rd and rd.s and rd.n == 5 and h.rounds == 1 and h.nights == 1 and h.people == 4, ("five who rolled: it counts, four different people, one day: %s %s %s %s"):format(tostring(rd and rd.n), h.rounds, h.nights, h.people))
check(L.Owns(L.BY.die.list[2]) and not L.Owns(L.BY.die.list[3]), "the Stone die is yours after the first one, Jade is not")
-- ROUNDS WITHOUT END
for _ = 1, 30 do round(five) end
h = L.Have()
check(h.nights == 1 and h.people == 4, "thirty more the same evening: one day, the same four people")
day = day - 3 round(five)
check(L.Have().nights == 1, "a clock set back counts no day twice")
day = day + 4 round(five)
check(L.Have().nights == 2, "the next day does count")

-- TOO FEW, TOO LOW, NOT THERE
fresh() rd = round({ { me, 40 }, { A, 90 }, { B, 50 } })
check(rd and rd.n == 3 and L.Have().rounds == 0, "three people: on the board, but it earns nothing")
fresh() rd = round({ { me, 40 }, { A, 90 }, { B, 50 }, { C } })
check(rd and rd.n == 3 and L.Have().rounds == 0, "a fourth who never rolled is no fourth")
fresh() lvl[C] = 19 lvl[D] = 1 rd = round(five)
check(rd and rd.n == 3 and L.Have().rounds == 0, "fresh alts under level 20 do not make a round")
fresh() lvl[D] = 1 round(five)
check(L.Have().people == 3 and not L.Mine().people[D], "a fresh alt among real people is nobody new")
fresh() lvl[D] = -1 round(five)
check(L.Have().people == 4, "far above you (the game says -1) is no fresh alt")
fresh() lvl[D] = 0 rd = round(five)
check(rd.n == 4, "somebody whose level is not known does not count")
fresh() round({ { A, 90 }, { B, 50 }, { C, 20 }, { D, 60 } })
check(L.Have().rounds == 0 and L.Have().people == 0, "you only watched: nothing for you")
fresh() round({ { me }, { A, 90 }, { B, 50 }, { C, 20 }, { D, 60 } })
check(L.Have().rounds == 0, "you sat there and did not roll: nothing either")
-- THE HOST MAKES IT UP
fresh() rd = round(five, A)
check(not rd and L.Have().rounds == 0, "a roll that never stood in the chat: no round, nothing earned")
-- THE BOARD EMPTIED
fresh() round(five) G.WipeStats()
check(L.Have().people == 4 and L.Owns(L.BY.die.list[2]), "emptying your board does not take your dice")
-- A FILE FULL OF RUBBISH
d.looks = { people = "many", rounds = "x", nights = 0 / 0, wears = { die = "gold", light = 99, portal = -3, move = 1.5 } }
h = L.Have()
check(h.people == 0 and h.rounds == 0 and h.nights == 0 and L.Wears(me, "die") == 1 and L.Wears(me, "light") == 1 and L.Wears(me, "portal") == 1 and L.Wears(me, "move") == 1, "a broken file: plain, and no error")
d.looks = 7 check(L.Have().people == 0, "not even a list: starts anew")

-- WHAT IS PUT ON
fresh()
check(not L.Wear("die", 3) and L.Wears(me, "die") == 1 and not L.Wear("hat", 2) and not L.Wear("die", 77), "not yours: it stays off")
local T = G.Titles
-- books in which `name` won `wins` rounds of `max` from that many payers, hosted by `host`, three a day
local function books(name, wins, max, payers, host)
  for i = 1, wins do
    d.rounds["T:" .. name .. i] = { at = (day - 200 + math.floor((i - 1) / 3)) * 86400 + L.TURN + i * 60, max = max, winner = name, loser = "Payer" .. (i % payers), amount = 5, host = host, s = true, n = 5 }
  end
  G.Rebuild()
end
local function grown(rounds, nights, people) d.looks = { rounds = rounds, nights = nights, people = {} } for i = 1, people do d.looks.people["P" .. i] = true end end
grown(50, 15, 20)
books(me, 50, 50, 10, me)
for _, row in ipairs(L.ROWS) do for i in ipairs(row.list) do check(L.Wear(row.key, i) and L.Wears(me, row.key) == i, row.word .. " " .. i .. ": on") end end
d.looks.nights = 2 d.rounds = {} G.Rebuild()
check(L.Wears(me, "light") == 1 and L.Wears(me, "die") == 1 and L.Wears(me, "head") == 1, "a count that is no longer there takes the picture off again")

-- TELLING THE OTHERS
fresh() sent("LOOK") local n0 = sent("LOOK")
from(B, "OPEN", "100", "-") fire("CHAT_MSG_RAID", "1", me) from(B, "JOIN", me)
check(Game.Seated() and sent("LOOK") == n0, "nothing on: nothing is said")
fresh() grown(5, 5, 20) L.Wear("die", 3)
local n1, msg = sent("LOOK")
check(n1 == n0 + 1 and msg == "LOOK\t1\t1\t0\t3\t1\t1\t1\t1" and #msg < 30, "put on: said once, in numbers: " .. tostring(msg))
L.Wear("die", 2) L.Wear("die", 4) L.Wear("light", 2)
check(sent("LOOK") == n1, "three changes in a row: not three messages")
later(11) runTimers(11) local n2, last = sent("LOOK")
check(n2 == n1 + 1 and last == "LOOK\t1\t1\t0\t4\t2\t1\t1\t1", "one, ten seconds later, with what is on by then: " .. tostring(last))
later(60)
from(B, "OPEN", "100", "-") fire("CHAT_MSG_RAID", "1", me) from(B, "JOIN", me)
check(sent("LOOK") == n2, "you sit down among people who have heard it: nothing")
SlashCmdList.BISGAMBA("reset") later(60)
L.heard[C] = nil
from(B, "OPEN", "100", "-") fire("CHAT_MSG_RAID", "1", me) from(B, "JOIN", me)
check(sent("LOOK") == n2 + 1, "somebody new is here: once more")
from(A, "HI") from(A, "HI") from(A, "HI")
local n3 = sent("LOOK") runTimers(4)
check(sent("LOOK") <= n2 + 2, "three hellos from one person: one answer")
runTimers(4) check(sent("LOOK") == n2 + 2, "and that one comes")
L.Wear("die", 1) L.Wear("light", 1) later(11) runTimers(11)
local _, off = sent("LOOK")
check(off == "LOOK\t1\t1\t0\t1\t1\t1\t1\t1", "taken off: that is said too, or they would see it for ever")

-- HEARING THEM
fresh()
from(A, "LOOK", "1", "1", "0", "3", "2", "1", "2")
check(L.Wears(A, "die") == 3 and L.Look(A, "light").word == "Moonlight" and L.Look(A, "move").word == "Dance", "what they wear, out of the list")
from(C, "LOOK", "1", "1", "0", "99", "-4", "x|cffff0000", "2.5")
check(L.Wears(C, "die") == 1 and L.Wears(C, "light") == 1 and L.Wears(C, "portal") == 1 and L.Wears(C, "move") == 1, "numbers that are in no list: plain")
from(C, "LOOK") from(D, "LOOK", "9", "1", "0", "2", "2", "2", "2", "1", "7", "7")
check(L.Wears(D, "die") == 2, "a newer Gamba with more to say: what we know of it")
from(A, "LOOK", "1", "1", "0", "5", "1", "1", "1") from(A, "LOOK", "1", "1", "0", "2", "1", "1", "1") from(A, "LOOK", "1", "1", "0", "4", "1", "1", "1")
check(L.Wears(A, "die") == 3, "changing every moment: not on our table")
later(6) runTimers(6)
check(L.Wears(A, "die") == 4, "the last word counts, when its time has come")
from("Stranger", "LOOK", "1", "1", "0", "5", "1", "1", "1")
check(L.of.Stranger == nil, "somebody who is not in the group: not heard")
from(A, "LOOK", "1", "1", "0", "1", "1", "1", "1")
check(L.Wears(me, "die") == 1, "and nobody says what you wear")
L.Mine().others = false
check(L.Wears(A, "die") == 1 and L.Look(A, "light").rgb == nil, "show what others wear, off: a plain table")
L.Mine().others = nil
-- an older Gamba's words, and ours to it: nothing breaks
from(A, "LOOKS", "1")

-- ON THE TABLE
fresh() R.tab = "TABLE" R.Show()
L.of[A] = { die = 5, light = 2, portal = 3, move = 2, at = 0 } L.of[C] = { die = 3, light = 4, portal = 1, move = 3, at = 0 }
from(B, "OPEN", "100", "-")
for _, n in ipairs({ me, A, B, C }) do fire("CHAT_MSG_RAID", "1", n) from(B, "JOIN", n) end
local gate for _, g in ipairs(R.gates) do if g.of == A then gate = g end end
check(gate and tostring(gate.tex or gate.texture):find("gate") and gate.vertex[1] == L.BY.portal.list[3].rgb[1], "they step out of their own portal")
later(1) from(B, "GO") later(1)
roll(A, 90) from(B, "ROLL", A, "90") roll(C, 50) from(B, "ROLL", C, "50") roll(B, 20) from(B, "ROLL", B, "20")
later(2) for _ = 1, 4 do R.Tick() end
R.Paint()
local function dieOf(name) for i, p in ipairs(R.People()) do if p.name == name then return R.dice[i], R.lights[i] end end end
local da, la = dieOf(A) local dc, lc = dieOf(C) local db_ = dieOf(B)
check(da.art == "die_ebony" and da.ring.shown and da.ring.vertex[1] == R.GOLD[1] and da.pic.vertex[1] == 1, "the best keeps the painted die, in a gold ring")
check(not (la and la.shown), "and the gold light takes the place of their own")
check(dc.art == "die_jade" and not dc.ring.shown and lc and lc.shown and lc.art == "rune", "in the middle: the painted die, no ring, their light")
check(db_.art == "die" and not db_.ring.shown and db_.pic.vertex[1] == R.RED[1], "a plain die that is the worst: red as ever")
check(da.n.text_ == 90 or da.n.text_ == "90", "the number stands on it")
local pose = {}
local poseWas = R.Pose R.Pose = function(n, a) pose[n] = a end
roll(me, 40) from(B, "ROLL", me, "40")
from(B, "DONE", A, B, "70", "90", "20", B .. ":9001", "-")
check(pose[A] == G.ANIM.dance, "the winner dances, if that is what they picked")
R.Pose = poseWas
L.Mine().others = false R.Paint()
check(dieOf(A).art == "die" and not dieOf(A).ring.shown, "switched off: every die is plain again")
L.Mine().others = nil

-- TITLES, WIN %, CROWNS: OUT OF OUR OWN BOOKS, NEVER ON SOMEBODY'S WORD
fresh() check(T.Worth(99) == 1 and T.Worth(100) == 2 and T.Worth(149) == 2 and T.Worth(150) == 3, "a roll under 100 is one win, 100 to 149 two, 150 and up three")
books(A, 9, 50, 9) check(not T.Title(A), "nine wins: not yet")
books(A, 10, 50, 9) check(T.Title(A).word == "Lucky", "ten: Lucky")
fresh() books(A, 5, 100, 5) check(T.Title(A).word == "Lucky", "five wins at a roll of 100: ten")
fresh() books(A, 40, 200, 4) check(not T.Title(A), "forty wins, four payers: a few friends give nobody a title")
fresh() books(A, 50, 50, 10) check(T.Title(A).word == "Golden Hand" and L.BY.head.list[3].points == 50, "fifty from ten: Golden Hand")
books(A, 100, 50, 15) check(T.Title(A).word == "The House", "a hundred from fifteen: The House")
fresh() for i = 1, 60 do d.rounds["N" .. i] = { at = day * 86400 + L.TURN + i, max = 50, winner = A, loser = "P" .. i, amount = 5, s = true, n = 6 } end G.Rebuild()
check(T.Have(A).points == 3 and not T.Title(A), "sixty wins in one day count three: " .. T.Have(A).points)
-- what does not count
local function single(rd) fresh() for i = 1, 30 do local c = {} for k, v in pairs(rd) do c[k] = v end c.at, c.loser, c.max, c.amount, c.winner = (day - i) * 86400 + L.TURN, "P" .. i, 50, 5, A d.rounds["X" .. i] = c end G.Rebuild() return T.Title(A) end
check(not single({ s = true }), "rounds from before, that do not say how many rolled")
check(not single({ s = true, n = 3 }), "rounds of three") check(not single({ s = true, n = 9, mode = "dr" }), "deathrolls")
check(not single({ n = 9, w = { [A] = "-", [B] = "-" } }), "told by the winner and one other: the winner is no witness")
check(single({ n = 9, w = { [C] = "-", [B] = "-" } }), "told by two others: that counts")
check(single({ n = 9, w = { [A] = "-", [C] = "-", [B] = "-" } }), "by the winner and two others too")
-- two people tell different numbers
fresh() d.rounds, d.told = {}, {}
local function told(n1, n2)
  local function r(n, host) return { at = G.Kit.Now(), max = 100, winner = A, loser = C, amount = 30, host = host or B, n = n } end
  W.Told("Z:1", r(n1), B) W.Told("Z:1", r(n2, D), D)
  local x = d.rounds["Z:1"] d.rounds["Z:1"] = nil return x
end
check(told(9, 4).n == 4 and told(4, 9).n == 4 and told(9, nil).n == 0 and told(nil, 9).n == 0, "two numbers: the lower one; one who does not say: none")
check(told(5, 5).host == "?", "two hosts: it is nobody's table")
-- the host
fresh() for i = 1, 12 do d.rounds["H" .. i] = { at = (day - i % 4) * 86400 + L.TURN + i, max = 50, winner = "W" .. i, loser = "P" .. i, amount = 5, host = B, s = true, n = 6 } end G.Rebuild()
check(T.Have(B).hosted == 4 and T.Have(B).table == 10, "twelve rounds on four days: four days as the host")
L.of[B] = { head = 2, at = 0 } check(L.Wears(B, "head") == 1, "says he has the silver crown: our books do not, so no crown")
d.rounds.H13 = { at = (day - 9) * 86400 + L.TURN, max = 50, winner = "W1", loser = "P1", amount = 5, host = B, s = true, n = 6 } G.Rebuild()
check(L.Wears(B, "head") == 2, "a fifth day: there it is")
L.of[B] = { head = 3, at = 0 } check(L.Wears(B, "head") == 1, "but not the gold one")
-- shown, and not
fresh() books(A, 10, 50, 9) for i = 1, 5 do d.rounds["L" .. i] = { at = day * 86400 + L.TURN + i, max = 50, winner = C, loser = A, amount = 5, s = true, n = 5 } end G.Rebuild()
check(T.Shown(A).word == "Lucky" and T.ShownPercent(A) == nil, "somebody without the addon: the title, never the win %")
from(A, "LOOK", "1", "1", "1", "1", "1")
check(T.ShownPercent(A) == 67, "switched on: 10 of 15 is 67 %: " .. tostring(T.ShownPercent(A)))
later(6) from(A, "LOOK", "1", "0", "0", "1", "1") check(not T.Shown(A) and not T.ShownPercent(A), "both off: neither")
check(T.Percent(C) == nil, "five rounds: too few for a %")
-- emptied, and full
local t0 = T.Have(A).points
G.WipeStats() check(not T.Title(A) and T.Have(A).points == 0, "an empty board has no titles")
fresh() books(A, 100, 50, 15)
for i = 1, 1995 do d.rounds["F" .. i] = { at = day * 86400 + i, max = 50, winner = "F1", loser = "F2", amount = 1, s = true } end
local was = T.Have(A)
G.AddRound("F:last", { at = day * 86400 + 5000, max = 50, winner = "F1", loser = "F2", amount = 1, s = true }) G.Rebuild()
local is = T.Have(A)
check(d.heads and d.heads[A] and not d.rounds["T:" .. A .. "1"], "past two thousand the oldest leave the books")
check(is.points == was.points and is.payers == was.payers and T.Title(A).word == "The House" and T.Percent(A) == 100, ("and nobody's title shrinks: %d, %d"):format(is.points, is.payers))
d.heads = { [A] = { points = "x", payers = 7 }, [B] = 3 } check(pcall(G.Rebuild), "rubbish in the file: no error")

-- OVER THE HEADS
fresh() R.tab = "TABLE" R.Show() books(A, 50, 50, 10, A) books(C, 10, 50, 5)
L.of[A] = { head = 3, percent = true, at = 0 }
local function sit(names)
  SlashCmdList.BISGAMBA("reset") from(B, "OPEN", "100", "-")
  for _, n in ipairs(names) do fire("CHAT_MSG_RAID", "1", n) from(B, "JOIN", n) end
  later(3) for _ = 1, 4 do R.Tick() end R.Paint()
end
sit({ me, A, B, C })
local function nameOf(name) for i, p in ipairs(R.People()) do if p.name == name then return R.names[i].text_, R.names[i] end end end
local txt = nameOf(A)
check(select(2, txt:gsub("|T", "")) == 3 and txt:find("crown_gold") and txt:find("100%%") and txt:find("Golden Hand"), "the crown, two coins, the name, the %, the title under it: " .. txt)
txt = nameOf(C) check(select(2, txt:gsub("|T", "")) == 1 and not txt:find("%%"), "Lucky: one coin, no %: " .. txt)
txt = nameOf(B) check(txt == "Dps2", "nothing earned: the plain name: " .. txt)
local tip for i, p in ipairs(R.People()) do if p.name == A then tip = R.tips[i] end end
check(tip.shown and tip.p.name == A and pcall(tip.scripts.OnEnter, tip), "under the mouse: who that is")
-- two names that would touch
local wide = { GetStringWidth = function() return 80 end, SetText = function(s, v) s.v = v end }
local l = {} for i = 1, 2 do local f = {} for k, v in pairs(wide) do f[k] = v end l[i] = { fs = f, x = i * 60, y = 50, word = "N" .. i, title = T.LIST[1], coins = true, crown = L.BY.head.list[2], percent = 60 } end
R.Untouch(l, 8) check(l[1].percent == nil and l[1].coins == nil and l[1].fs.v:gsub("%s", "") == "N1", "two names that touch: first the %, then the coins, then the crown go, never the name")
l[2].x, l[1].percent, l[2].percent = 300, 60, 60 R.Untouch(l, 8) check(l[1].percent == 60, "far apart: nothing goes")

-- SOMETHING NEW
fresh() R.Show() round(five)
check(L.Mine().new == true, "the first die: kept in mind until you looked")
later(7) runTimers(7)
check(R.aside and R.aside.text == "You got the Stone die: see Looks", "one line in the window: " .. tostring(R.aside and R.aside.text))
local lines = #X.said()
check(lines == #X.said(), "and not a word of it in the chat")
grown(9, 9, 9) local b4 = L.Have() grown(9, 10, 20) L.Won(b4, L.Have())
later(7) runTimers(7)
check(R.aside.text:find(" and %d+ more: see Looks$"), "several at once: one line all the same: " .. R.aside.text)

-- THE PAGE
local function press(b) assert(b, "no such key") b.scripts.OnClick(b) end
grown(12, 4, 11) R.tab = "BOARD" R.Show()
press(R.looks)
check(L.On() and L.f:IsShown() and not R.list:IsShown() and not L.Mine().new, "Looks: a page in the window, and the gold on the word is gone")
press(R.looks) check(R.tab == "BOARD" and not L.f:IsShown(), "the same press: back")
press(R.looks) press(R.opt)
check(R.tab == "OPTIONS" and not L.f:IsShown() and G.Setup.f:IsShown(), "Options from there: one page at a time")
press(R.opt) check(R.tab == "BOARD", "and back to the page before both")
press(R.looks)
local low, wide, W0 = 0, 0, R.W - 2
for r, row in ipairs(L.ROWS) do
  for i, b in ipairs(L.squares[r]) do
    local p = b.points[#b.points]
    low, wide = math.max(low, -p.y + b.h), math.max(wide, p.x + b.w)
    local short, long = L.Missing(b.o)
    check((short or "") == (b.left.text_ or "") and #(short or "") <= 12, b.o.word .. ": says what is missing, short: " .. (short or "yours"))
    press(b)
    check((L.Wears(me, row.key) == i) == (short == nil), b.o.word .. (short and ": pressed, and it stays off" or ": pressed and worn"))
    check(L.line.text_:find(short and long or (b.o.what or "yours"), 1, true), b.o.word .. ": the line says it in full: " .. L.line.text_)
    check(#L.line.text_ <= 70, b.o.word .. ": and that fits: " .. #L.line.text_)
  end
end
check(wide <= W0 and low <= R.room:GetHeight() - 60, ("all the squares fit: %g wide, %g low of %g"):format(wide, low, R.room:GetHeight()))
local s = L.switches[3]
press(s) check(L.Mine().others == false and not s.on, "the switch at the foot") press(s) check(L.Mine().others == nil, "and back")
-- A PICTURE OF IT: GAMBA_LOOKS=<file>
local out = os.getenv("GAMBA_LOOKS")
if out then
  books(me, 50, 50, 10, me) L.Mine().title, L.Mine().percent = true, true L.Wear("head", 3)
  L.Wear("die", 3) L.Wear("light", 2) L.Wear("portal", 1) L.Wear("move", 2) L.pressed, L.over = nil, nil R.Paint()
  local fh = io.open(out, "w")
  local function at(o) local p = o.points[#o.points] return p.x, -p.y end
  for r, row in ipairs(L.ROWS) do
    local x, y = at(L.heads[r]) fh:write(("head\t%g\t%g\t%s\n"):format(x, y, row.word)) if r == 1 then fh:write(("page\t%g\t%g\n"):format(R.room:GetWidth(), L.f:GetHeight() or 0)) end
    for i, b in ipairs(L.squares[r]) do
      local bx, by = at(b)
      fh:write(("sq\t%g\t%g\t%g\t%g\t%s\t%s\t%s\t%s\t%g\t%g\t%s\n"):format(bx, by, b.w, b.h, b.o.word, b.left.text_ or "", L.Wears(me, row.key) == i and "1" or "0",
        b.pic and (b.o.art or (row.key == "die" and "die")) or "-", b.pic and b.pic.w or 0, b.pic and b.pic.h or 0, b.o.rgb and table.concat(b.o.rgb, ",") or (row.key == "die" and i == 1 and "0.961,0.937,0.863,1") or "1,1,1,1"))
    end
  end
  for _, o in ipairs({ L.line, L.rule }) do local x, y = at(o) fh:write(("text\t%g\t%g\t%s\n"):format(x, y, o.text_)) end
  for _, o in ipairs(L.switches) do local x, y = at(o) fh:write(("switch\t%g\t%g\t%s\t%s\n"):format(x, y, o.word.text_, tostring(o.on))) end
  fh:write(("name\t%g\t%g\t%s\n"):format(L.name.points[#L.name.points].x, -L.name.points[#L.name.points].y, (L.name.text_:gsub("\n", "~"))))
  fh:write(("me\t%g\t%g\t%g\n"):format(L.spot[1], L.spot[2], L.spot[3]))
  local x, y = at(L.die) fh:write(("die\t%g\t%g\t%g\t%s\n"):format(x, y, L.die.w, L.die.art))
  x, y = at(L.light) fh:write(("light\t%g\t%g\t%g\t%g\t%s\t%s\n"):format(x, y, L.light.w, L.light.h, L.light.art, table.concat(L.light.vertex, ",")))
  fh:close()
end
-- THE STUDIO'S TWO PICTURES: lent, never written, all back after it
do
  local look, mineWas, have, shown = L.Look, L.Mine, L.Have, T.Shown
  local function frozen(v) if type(v) ~= "table" then return tostring(v) end local k = {} for a, b in pairs(v) do k[#k + 1] = tostring(a) .. "=" .. frozen(b) end table.sort(k) return "{" .. table.concat(k, ",") .. "}" end
  local a, b, h = frozen(d.looks), frozen(d.heads), frozen(d.rounds)
  check(G.Studio.Looks(10, 9, 58, true) == R.f and R.dice[2].shown, "the table with looks on stands")
  local crowns = 0 for _, n in ipairs(R.names) do if n.shown and n.text_:find("crown_") then crowns = crowns + 1 end end
  check(crowns > 3, crowns .. " of ten with a crown by their name")
  check(G.Studio.LooksPage() == R.f and L.f.shown and not L.squares[1][5].pic.desat, "and the page")
  L.Press(L.ROWS[1], 1) check(frozen(d.looks) == a, "a press on the pretend page writes nothing")
  G.Studio.Clear()
  check(L.Look == look and L.Mine == mineWas and L.Have == have and T.Shown == shown, "everything lent is back")
  check(frozen(d.looks) == a and frozen(d.heads) == b and frozen(d.rounds) == h, "nothing of it was saved")
  R.tab = "LOOKS" R.Show()
end
-- THE TABLE WITH LOOKS ON, as a picture: GAMBA_WORN=<file>. Studio's made-up people, everybody as tall as the model files say
out = os.getenv("GAMBA_WORN")
if out then
  local TOP = { Human = { 2.10, 1.97 }, Orc = { 2.44, 2.29 }, Dwarf = { 1.76, 1.61 }, NightElf = { 2.56, 2.34 }, Scourge = { 2.06, 2.04 }, Tauren = { 3.43, 2.79 }, Gnome = { 1.52, 1.34 }, Troll = { 2.69, 2.67 } }
  local fitWas = R.Fit
  local sexes = {}
  R.Fit = function(a, race) local z = (TOP[race] or { 2.06, 2.06 })[(sexes[a.scKey] == 3) and 2 or 1] local k = math.min(1, R.MOST / z) return k, z * k, true end
  local fh = io.open(out, "w")
  for _, k in ipairs({ { 5, 4, 50 }, { 10, 9, 58, true }, { 20, 13, nil } }) do
    G.Studio.Looks(k[1], k[2], k[3], k[4])
    for _, p in ipairs(R.People()) do sexes[p.name] = p.sex end
    R.emotes = {} R.Paint() later(2) for _ = 1, 4 do R.Tick() end R.emotes = {} R.Paint()
    fh:write(("room\t%d\t%.0f\t%.0f\n"):format(k[1], R.room:GetWidth(), R.room:GetHeight()))
    local function at(o) local p = o.points[#o.points] return p.x, -p.y end
    local function o(kind, t, extra) local x, y = at(t) fh:write(("%s\t%.1f\t%.1f\t%.1f\t%.1f\t%s\n"):format(kind, x, y, t.w or 0, t.h or 0, extra or "")) end
    local function rgb(t) return table.concat({ t[1], t[2], t[3], t[4] or 1 }, ",") end
    o("felt", R.felt)
    for i, p in ipairs(R.People()) do
      if R.lights[i] and R.lights[i].shown then o("light", R.lights[i], R.lights[i].art .. "\t" .. rgb(R.lights[i].vertex)) end
      local a = R.Actor(p.name)
      local x, y = R.At(a.atX, a.atY, 0) local hx, hy = R.At(a.atX, a.atY, a.rmHigh * 0.9)
      fh:write(("body\t%.1f\t%.1f\t%.1f\t%.1f\t%s\n"):format(x, y, hx, hy, p.race or "?"))
      if R.names[i].shown then o("name", R.names[i], (R.names[i].text_:gsub("\n", "~")) .. "\t" .. R.m.yard) end
      local d = R.dice[i] if d and d.shown then o("die", d, d.art .. "\t" .. rgb(d.pic.vertex) .. "\t" .. tostring(d.n.text_) .. "\t" .. (d.rim and rgb(d.rim) or "-")) end
    end
    o("big", R.big, R.big.text_) o("sub", R.sub, R.sub.text_)
    G.Studio.Clear()
  end
  fh:close()
  R.Fit = fitWas
  R.tab = "LOOKS" R.Show()
end
-- SEEN IN THE GAME, 1 Jan 2027: the title's line was gone and the name ended in dots (a text without word wrap is ONE line), the portal lay over the rows
do
  check(G.Studio.Looks(5, 4, 50), "five with their looks on")
  local two = 0
  for i = 1, 5 do local n = R.names[i] if n.shown and n.text_:find("\n") then two = two + 1 check(n.wrap, "a name with its title under it may have two lines") end end
  check(two > 0, "somebody has a title")
  G.Studio.Clear()
  check(G.Studio.LooksPage(), "the Looks page") check(L.name.wrap and L.name.text_:find("\n"), "your own name too")
  check(L.rowsAt and L.GateRoom() > 60 and L.spot[1] + L.GateRoom() / 2 < L.rowsAt and L.GateRoom() / 2 < L.spot[1], "the portal stays between the edge and the rows: " .. L.GateRoom())
  G.Studio.Clear()
end
R.tab = "TABLE"
SlashCmdList.BISGAMBA("looks") check(L.On(), "/bisgamba looks") SlashCmdList.BISGAMBA("looks") check(R.tab == "TABLE", "and again: away")
fresh()
_G.UnitLevel, _G.GetServerTime = levelWas, serverWas
X.group.raid5 = nil
R.Hide()
