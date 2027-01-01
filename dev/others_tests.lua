-- dev/others_tests.lua - SOMEBODY ELSE'S GAME ON OUR TABLE (Others.lua), run from dev/tests.lua. Attacks first. Every wording in here is made up.
local X = ...
local G, check, fire, from, runTimers = X.G, X.check, X.fire, X.from, X.runTimers
local O, W, Game, R, K = G.Others, G.Witness, G.Game, G.Room, G.Kit
local me, H, A, B = K.MyName(), "Dps1", "Dps2", X.group.raid3.name
local C = "Dps4"
X.group.raid5 = { name = C, class = "WARLOCK", race = "Orc", sex = 2, vis = true }
X.raid(true)
BiSGambaDB.classic = nil
local function later(secs) _G.__now = GetTime() + secs end
local function say(name, text) fire("CHAT_MSG_RAID", text, name) end
local function one(...) for _, n in ipairs({ ... }) do say(n, "1") end end
local function roll(name, n, hi) later(0.2) fire("CHAT_MSG_SYSTEM", name .. " rolls " .. n .. " (1-" .. (hi or 100) .. ")") end
local function owed(a, b) for _, d in ipairs(BiSGambaDB.debts) do if d.from == a and d.to == b then return d.amount end end return 0 end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function rounds() return count(BiSGambaDB.rounds) end
local function fresh(keep)
  SlashCmdList.BISGAMBA("reset")
  later(400)
  local db = BiSGambaDB
  db.rounds, db.told, db.base, db.gbase, db.stats, db.debts, db.since, db.history, db.others = {}, {}, {}, {}, {}, {}, nil, {}, nil
  if not keep then db.wording = nil O.yes, O.no = {}, {} end
  W.ones, W.rolls, W.asks, W.no, W.answered, W.round, W.blind, W.asked = {}, {}, {}, {}, {}, nil, nil, nil
  O.g, O.told, O.last, O.own, R.picking, R.tab = nil, nil, {}, nil, nil, "TABLE"
  db.payDiff = true
end
local OPEN = "New game! Roll 1-100. Type 1 to join, -1 to leave"
local function wait(secs) later(secs) runTimers(secs) end
local function open(text, ...) say(H, text or OPEN) one(...) wait(2) end
local sentBefore
local function wrote() return #X.said() end

-- READING A LINE --------------------------------------------------------------------------------------------------------------------
local function inv(t) return O.Invites(t) end
for t, want in pairs({
  ["New game! Roll 1-100. Type 1 to join, -1 to leave"] = 100,
  ["|cffff0000[Lucky]|r gamble for 1,000g, press '1' to play"] = 1000,
  ["Wager 5k gold. type 1 in chat!"] = 5000,
  ["Hi-Lo for 250g, say 1"] = 250,
  ["Roll 1-500, stake is 5000 gold, type 1 to join"] = 500,
  ["{star} GAMBA 1,500,000? no, 20000g, type (1) to enter {star}"] = 20000,
  ["Gambling time, enter 1 if you want in, 300g, 20 seconds"] = 300,
}) do local i = inv(t) check(i and i.max == want, "an opening: " .. t .. " -> " .. tostring(i and i.max)) end
for _, t in ipairs({
  "type 1 if you need a summon", "need 5 more for Stratholme, type 1", "1", "100", "roll 1-100 for the sword", "I have 100g on me", "type 100 to roll",
  "pull in 10 seconds, type 1 when ready", "Deathroll 500g, Brakka: type 1 to accept", "gold 1 to 10 each", "type 1.5k gold", "", "|TInterface\\Icons\\x:0|t",
}) do check(inv(t) == nil, "not an opening: " .. t) end
check(inv("Lo-Hi 100g, type 1").lohi and inv("roll 100, lowest roll wins, type 1 to join").lohi and not inv("Hi-Lo 100g, type 1").lohi, "the lowest wins: it says so")
check(inv("Gamba? type 1 to join").max == nil, "an opening without a number")
local seats = { A, B, H }
local function read(t, l) local r = O.Read(t, l or seats) return r and ((r.win or "-") .. ">" .. (r.lose or "-") .. ">" .. tostring(r.owed)) or nil end
for t, want in pairs({
  [B .. " owes " .. A .. " 78 gold!"] = A .. ">" .. B .. ">78",
  [A .. " rolled 90 and " .. B .. " rolled 12. " .. B .. " owes " .. A .. " 78g"] = A .. ">" .. B .. ">78",
  ["Winner: " .. A .. " Loser: " .. B .. " (78g)"] = A .. ">" .. B .. ">nil",
  ["Loser: " .. B .. " - Winner: " .. A] = A .. ">" .. B .. ">nil",
  [A .. " wins 78 gold from " .. B] = A .. ">" .. B .. ">nil",
  [B .. " pays 1,078 to " .. A:upper()] = A .. ">" .. B .. ">1078",
  [A .. " wins!"] = A .. ">-" .. ">nil",
}) do check(read(t) == want, "the last line: " .. t .. " -> " .. tostring(read(t))) end
for _, t in ipairs({ A .. " and " .. B .. " tied, roll again", "Still to roll: " .. A .. ", " .. B, A .. " rolled 90", "gz", A .. " owes " .. B .. " and " .. B .. " owes " .. A, A .. "x owes " .. B .. "y 5" }) do
  check(read(t) == nil, "says nobody pays: " .. t .. " -> " .. tostring(read(t))) end
check(read("Mail Oak owes Mail Ash 5", { "Mail Oak", "Mail Ash" }) == "Mail Ash>Mail Oak>5" and read("Mail owes Brak 5", { "Mail Oak", "Mail Ash", "Brak Elm" }) == nil, "two people with one first name: only the whole name tells them apart")
check(O.Shape("Game for 1,000g by " .. H .. ", type 1") == O.Shape("game for 50g by " .. A .. "! type 1."), "names and numbers are not the wording")

-- ATTACKS: THE HOST LIES ----------------------------------------------------------------------------------------------------------------
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12)
say(H, H .. " wins, " .. B .. " owes " .. H .. " 78") wait(15)
check(rounds() == 0 and #BiSGambaDB.debts == 0 and not BiSGambaDB.wording[O.Shape(OPEN)], "the host names himself the winner: nothing is written, nothing learned")
fresh() open(nil, H, A, B) O.Take() roll(H, 12) roll(A, 90) roll(B, 50) say(H, A .. " owes " .. H .. " 78") wait(15)
check(#BiSGambaDB.debts == 0 and rounds() == 0 and not BiSGambaDB.wording[O.Shape(OPEN)] and tostring(O.g.why):find("lowest"), "the host rolled the lowest and says the lowest wins, after the rolls: nothing (1 Jan 2027, the probe found it)")
fresh() open("Lo-Hi 100g, type 1", H, A, B) O.Take() roll(H, 90) roll(A, 12) roll(B, 50) say(H, A .. " owes " .. H .. " 78") wait(15)
check(#BiSGambaDB.debts == 0 and rounds() == 0, "and the other way round: the lowest wins there, the host rolled the highest")
fresh() open(nil, H, A, B) O.Take() roll(H, 12) say(H, "lowest wins by the way") roll(A, 90) roll(B, 50) say(H, A .. " owes " .. H .. " 78") wait(15)
check(#BiSGambaDB.debts == 0 and not Game.lohi, "said after the first roll: too late")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 78") check(owed(B, A) == 78, "a round that pays the gap")
wait(60) open(nil, H, A, B) roll(A, 50) roll(H, 90) roll(B, 12) say(H, B .. " owes " .. H .. " 100") wait(15)
check(owed(B, H) == 0 and rounds() == 1, "the same game wants all of it this time: only shown")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 99999") wait(15)
check(#BiSGambaDB.debts == 0 and Game.state == "DONE", "the right people and a made-up amount: nothing")
fresh() open(nil, H, A, B) O.Take() say(H, me .. " owes " .. A .. " 5000") wait(20)
check(owed(me, A) == 0 and rounds() == 0, "you owe nothing because somebody says so")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12) say(C, B .. " owes " .. A .. " 78")
check(#BiSGambaDB.debts == 0, "somebody else than the host says it: not enough") say(H, B .. " owes " .. A .. " 78")
check(owed(B, A) == 78 and rounds() == 1, "the host says it too: written down")
say(H, B .. " owes " .. A .. " 78") say(H, B .. " owes " .. A .. " 78") wait(20) check(owed(B, A) == 78 and rounds() == 1, "said three times: once in the books")
fresh() open(nil, H, A, B) O.Take() say("Stranger", "1") roll("Stranger", 1) roll(H, 50) roll(A, 90) roll(B, 12)
check(not Game.players.Stranger and O.g.ready, "somebody outside the group sits nowhere")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(C, 99) one(C) roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 78")
check(not Game.players[C] and owed(B, A) == 78, "a 1 after the first roll is no seat")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) W.Blind() roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 78")
check(rounds() == 0 and #BiSGambaDB.debts == 0 and O.g.why, "the game hid a line from us: only shown")
fresh() say(me, OPEN) one(A, B) wait(2) check(not O.g, "you run it yourself with another addon: we keep quiet")
fresh() fire("CHAT_MSG_SAY", OPEN, H) one(A, B) wait(2) check(not O.g, "out loud in town is not the group")

-- IT ASKS, ONCE ------------------------------------------------------------------------------------------------------------------------------
fresh() sentBefore = wrote()
say(H, OPEN) wait(2) check(O.g and not O.Asking(), "an opening nobody answers: no question")
one(H) check(O.Asking() == O.g and Game.state ~= "JOIN", "a 1 came: it asks, and the table is still yours")
local word, can, fn = R.NextOf("TABLE") check(word == "Show it here" and can, "the gold key: " .. tostring(word))
check(R.MoreOf("TABLE")[1].word == "Not this one" and R.StatusOf("TABLE"):find("runs a game in chat, 100g"), "the other key and the line: " .. R.StatusOf("TABLE"))
R.Show() R.Paint() check(not R.bets:IsShown() and R.big.text_ == "100g" and R.sub.text_ == "Dps1's game, 1 in", "the middle shows their game, not the question for yours: " .. tostring(R.sub.text_))
one(A) check(R.sub.text_ == "Dps1's game, 2 in", "and counts along: " .. tostring(R.sub.text_)) fn()
check(Game.state == "JOIN" and Game.host == H and #Game.order == 2 and not Game.IsHost(), "yes: who was in already sits there")
check(R.NextOf("TABLE") == "Join", "and you can join") one(B) check(#Game.order == 3, "the next 1 sits down") say(B, "-1") check(#Game.order == 2, "-1 gets up") one(B)
check(wrote() == sentBefore, "not one word in chat from us")
Game.JoinMe() check(wrote() == sentBefore + 1 and X.said()[#X.said()]:find("1"), "Join types your 1, nothing else")
one(me) check(R.NextOf("TABLE") == "Waiting for the host", "you are in")
say(H, "Last call, rolls in 10 seconds, type 1 to join") check(Game.state == "JOIN", "a last call does not shut the door") one(C)
say(H, "5 in, /roll now!") check(Game.state == "ROLL" and Game.CanRoll(), "roll now: your key lights")
check(R.MoreOf("TABLE")[1].word == "Not here", "and it can be sent away")
R.MoreOf("TABLE")[1].fn() check(not Game.Active() and not O.Asking() and Game.host == nil, "sent away") wait(2) one(C) check(not O.Asking(), "and it stays away")
later(300) local quiet = #X.print() O.told = nil open(nil, H, A) check(not O.Asking() and not O.g.asked and #X.print() == quiet, "the next one of theirs does not ask either, and says nothing")
R.Paint() check(R.bets:IsShown() and R.big.text_ == "", "sent away: the question for a round of your own is back") SlashCmdList.BISGAMBA("follow") check(Game.theirs and Game.host == H, "until you say follow")
fresh() open(nil, H, A) local asked = #X.print() O.Consider(O.g) one(B, C) wait(5) check(#X.print() == asked, "it is said once")
fresh() open(nil, H, A) wait(200) check(not O.Asking() and O.g == nil, "nobody rolled for minutes: the question is gone")
fresh() BiSGambaDB.others = false open(nil, H, A) check(not O.g, "switched off: nothing") BiSGambaDB.others = nil
fresh() _G.C_AddOns = { GetNumAddOns = function() return 1 end, GetAddOnInfo = function() return "SomeCasino", "Some Casino" end, IsAddOnLoaded = function() return true end }
open(nil, H, A) check(not O.g, "you have a gamba addon of another kind: it keeps quiet") _G.C_AddOns = nil

-- A GAMBA OF OUR OWN ------------------------------------------------------------------------------------------------------------------------
fresh() say(H, "Gamba 100g, Hi-Lo: type 1 to join") from(H, "OPEN", "100", "-", "G") one(H, A) from(H, "JOIN", H) from(H, "JOIN", A) wait(3)
check(Game.state == "JOIN" and Game.theirs == nil and not O.g and #Game.order == 2, "a Gamba's own table: no question, it speaks for itself")
say(A, OPEN) check(not O.g, "and nothing else is noticed while it runs")
fresh() Game.Open(100) say(H, OPEN) one(A) wait(2) check(not O.g and Game.IsHost(), "nor while you run one")

-- A WHOLE ROUND, LEARNED ---------------------------------------------------------------------------------------------------------------------
fresh() open(nil, H, A, B) O.Take() say(H, "All in! Good luck.") roll(H, 50) check(Game.state == "ROLL", "the first roll starts it") roll(A, 90)
roll(A, 99) check(Game.players[A].roll == 90, "the first roll counts") roll(B, 12)
check(select(1, R.StatusOf("TABLE")) == "Everybody rolled" and #BiSGambaDB.debts == 0, "everybody rolled, and it waits for the host's line")
say(H, B .. " owes " .. A .. " 78 gold!")
check(Game.state == "DONE" and owed(B, A) == 78 and rounds() == 1 and R.StatusOf("TABLE"):find("78g"), "rolls and line agree: " .. R.StatusOf("TABLE"))
local id, rd = next(BiSGambaDB.rounds) check(rd.s and rd.host == H and rd.max == 100 and not id:find("[|\t]"), "seen with our own eyes, on the board")
local k = BiSGambaDB.wording[O.Shape(OPEN)] check(k and k.n == 1 and k.go == O.Shape("All in! Good luck."), "the wording is remembered, and the line before the rolls")
later(30) say(H, "New game! Roll 1-250. Type 1 to join, -1 to leave") one(H, A) wait(2)
check(Game.theirs and Game.max == 250 and not O.Asking(), "the same wording for other gold: it is on the table by itself")
say(H, "All in! Good luck.") check(Game.state == "ROLL", "and its own words for roll now are known")
roll(H, 200, 250) roll(A, 30, 250) say(H, A .. " owes " .. H .. " 170") check(owed(A, H) == 170, "booked again: " .. owed(A, H))
fresh(true) BiSGambaDB.wording = { [O.Shape(OPEN)] = { n = 3, at = 1 } } say(A, OPEN) one(A, B) wait(2) check(Game.theirs and Game.host == A, "somebody else with the same wording: known too")

-- FLAT, LOWEST WINS, ANOTHER NUMBER ------------------------------------------------------------------------------------------------------------
fresh() open("Casino! 1000g a head, /roll 100, type 1 to play", H, A, B) O.Take() check(Game.max == 100, "what is rolled, not what is paid")
roll(H, 50) roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 1000g") check(owed(B, A) == 1000, "the whole stake")
fresh() open("roll 100 gamble, type 1 to play", H, A, B) O.Take() say(H, "low roll wins!") roll(H, 50) roll(A, 90) roll(B, 12) say(H, "Winner: " .. B .. ". " .. A .. " pays " .. B .. " 78")
check(owed(A, B) == 78 and Game.lohi, "there the lowest wins: they said so before the rolls")
fresh() open("Gamble for 100g, type 1", H, A, B) O.Take() roll(H, 50, 1000) check(Game.state == "JOIN", "one other number: a mistake") roll(A, 900, 1000) check(Game.max == 1000 and Game.state == "ROLL", "two people: theirs is right")
roll(B, 20, 1000) say(H, B .. " owes " .. A .. " 880") check(owed(B, A) == 880, "and it counts")
fresh() say(H, "Gamble time, 400g") later(3) open("Type 1 to roll", H, A) check(O.g.max == 400 and O.Asking(), "the number stood in the line before")
fresh() say(H, "Gamble! type 1 to join") one(A) say(H, "We play for 600 gold") wait(2) check(O.Asking() and O.g.max == 600, "or comes in the next")

-- TIES --------------------------------------------------------------------------------------------------------------------------------------------
fresh() open(nil, H, A, B, C) O.Take() roll(H, 90) roll(A, 90) roll(B, 12) roll(C, 40) check(Game.state == "TIE" and Game.tied[H] and Game.tied[A] and not Game.tied[B], "two on top: they roll again")
roll(H, 20) roll(A, 70) say(H, B .. " owes " .. A .. " 78") check(owed(B, A) == 78, "the tie is settled: " .. tostring(O.g.why))
fresh() open(nil, H, A, B, C) O.Take() roll(H, 90) roll(A, 90) roll(B, 12) roll(C, 12) roll(B, 5) check(Game.tieKind == "low" and Game.tied[B] and Game.tied[C], "two ends tied: their chat does the bottom first")
roll(C, 50) check(Game.tieKind == "high", "then the top") roll(H, 20) roll(A, 70) say(H, B .. " owes " .. A .. " 78") check(owed(B, A) == 78, "both settled: " .. tostring(O.g.why))
fresh() open(nil, H, A, B, C) O.Take() roll(H, 90) roll(A, 90) roll(B, 12) roll(C, 12) roll(H, 20) roll(B, 5) roll(A, 70) roll(C, 50) say(H, B .. " owes " .. A .. " 78") check(owed(B, A) == 78, "both at the same time: " .. tostring(O.g.why))
fresh() open(nil, H, A, B) O.Take() roll(H, 90) roll(A, 90) roll(B, 12) roll(H, 33) roll(A, 33) check(Game.state == "TIE" and not O.g.ready, "tied again") roll(H, 44) roll(A, 2) say(H, B .. " owes " .. H .. " 78") check(owed(B, H) == 78, "and again: " .. tostring(O.g.why))
fresh() open(nil, H, A) O.Take() roll(H, 50) roll(A, 50) check(Game.state == "ROLL" and not Game.players[H].roll, "all the same: everybody again") roll(H, 60) roll(A, 40) say(H, A .. " owes " .. H .. " 20") check(owed(A, H) == 20, "and the second time counts: " .. tostring(O.g.why))

-- AFTER A ROUND: its people, its gold and its light make room for the question
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12) say(H, B .. " owes " .. A .. " 78") check(Game.state == "DONE" and R.glowBest:IsShown(), "a finished round lies on the table")
wait(60) O.yes = {} BiSGambaDB.wording = {} open("Gamble for 100g, type 1", C, H) check(O.Asking() and R.sub.text_ == "Dps1's game, 2 in" and not R.glowBest:IsShown() and not R.glowWorst:IsShown() and not R.bets:IsShown(), "asked about the next one: an empty table with theirs on it: " .. tostring(R.sub.text_))

-- LATE, UNFINISHED, CALLED OFF ------------------------------------------------------------------------------------------------------------------
fresh() open(nil, H, A, B) roll(H, 50) roll(A, 90) check(O.Asking(), "it still asks when the rolls have begun") O.Take() check(Game.players[A].roll == 90 and Game.state == "ROLL", "and brings the rolls along")
roll(B, 12) say(H, B .. " owes " .. A .. " 78") check(owed(B, A) == 78, "a yes in the middle of it: all of it was heard, it counts: " .. tostring(O.g.why))
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) say(H, B .. " owes " .. A .. " 90") wait(15) check(Game.state == "DONE" and #BiSGambaDB.debts == 0, "somebody never rolled and they ended it: shown, not written")
check(R.StatusOf("TABLE") == "Over, not written down", "and it says so: " .. R.StatusOf("TABLE"))
fresh() open(nil, H, A, B) O.Take() say(H, "Game cancelled, sorry") check(not Game.Active() and not O.Asking(), "called off")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12) wait(15) check(Game.state == "DONE" and #BiSGambaDB.debts == 0 and O.g.why, "the host says nothing: shown, not written")
fresh() open(nil, H, A, B) O.Take() roll(H, 50) later(5) say(H, "New game! Roll 1-50. Type 1 to join, -1 to leave") one(H, A) wait(2) check(Game.max == 50 and #Game.order == 2 and Game.state == "JOIN", "a new one takes the place of the old one")
fresh() open(nil, H, A) O.Take() SlashCmdList.BISGAMBA("reset") check(not O.g and not Game.theirs, "reset throws it away")

-- TWO WHO SAW IT SPEAK OF THE SAME ROUND ---------------------------------------------------------------------------------------------------------
fresh() open(nil, H, A, B) O.Take() roll(H, 50) roll(A, 90) roll(B, 12)
local one_, two = O.Id(O.g), nil Game.order = { B, A, H } two = O.Id(O.g) check(one_ == two, "the order they sat down in does not matter") BiSGambaDB.rounds[one_] = {} check(O.Id(O.g) ~= one_, "the same rolls twice in ten minutes: two rounds")

-- FLAT AT OUR OWN TABLES: the table says it, not your setting ------------------------------------------------------------------------------------
fresh() from(H, "OPEN", "100", "-", "F") one(H, A) from(H, "JOIN", H) from(H, "JOIN", A) later(1) from(H, "GO") roll(H, 50) from(H, "ROLL", H, "50") roll(A, 90) from(H, "ROLL", A, "90")
from(H, "DONE", A, H, "100", "90", "50", H .. ":77", "-") check(owed(H, A) == 100, "a flat table, and you play for the gap: the host's sum is right")
fresh() from(H, "OPEN", "100", "-", "G") one(H, A) from(H, "JOIN", H) from(H, "JOIN", A) later(1) from(H, "GO") roll(H, 50) from(H, "ROLL", H, "50") roll(A, 90) from(H, "ROLL", A, "90")
from(H, "DONE", A, H, "100", "90", "50", H .. ":78", "-") check(owed(H, A) == 0, "a table for the gap, and the host asks for all of it: no")

-- WHAT IT COSTS -----------------------------------------------------------------------------------------------------------------------------------
fresh() local n, clock = 0, os.clock() for i = 1, 5000 do O.Chat("lfm need tank and healer for the big one, whisper me " .. i, A, "CHAT_MSG_RAID") n = n + 1 end
print(("   others: %d lines of chat in %.0f ms"):format(n, (os.clock() - clock) * 1000))
fresh() X.group.raid5 = nil
