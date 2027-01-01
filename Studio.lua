--[[
  BiS Gamba :: Studio.lua - THE STUDIO'S SHOT LIST (12 Dec 2026).

  Arn: "a level 1 character that always has only our addons on and I click a button and either we do all or only the
  ones that changed" - fresh pictures for the CurseForge gallery, and Claude sees each window in the real client.
  BiS Studio (a private addon in _bisdev/studio, never published) runs the list; this file only says WHAT to shoot and
  how to set each window up. Asked through BiSGambaAPI.StudioShots() (version 2) - the contract is
  _bisdev/studio/README.md.

  A STAGE IS PRETEND, AND ONLY FOR THE EYES. The studio character sits alone, so the people at the table are made up.
  What the windows READ is lent, never what is saved:
    - the round in play: the Game table's fields (in memory only, never saved) - kept here, put back by Clear;
    - the books: G.Stats (the board and the seats' crown and fire), G.Streak, Ledger.Net and
      UI.DebtLines - swapped for pretend ones, the saved BiSGambaDB never touched;
    - the look: G.View (3D seats, or the round table) - db.view stays what the player picked;
    - the deathroll: D.game (or D.watch), a pretend duel marked `pretend` - its button rolls nothing, a roll never books it.
  The pretend round's host is one of the pretend people, so a real roll mid-run is the host's to read, never ours:
  nothing settles, nothing is said in chat, no gold moves. Clear() puts every lent thing back, closes what was opened
  and leaves the panels as they were. A stage proves how a window LOOKS, never that a real round triggers it.

  Each shot: { id, title, caption, files (what draws it - the PC's "did this change?" check), wait (seconds for the
  models to draw), Stage() -> the frame to crop to (or nil, why), Clear() }.
]]
local G = BiSGamba
local K = G.Kit

local ST = {}
G.Studio = ST

ST.WAIT = 2.5            -- 3D models need a moment to draw

--- The made-up people at the table (Horde, as the guild plays): whole names, as Forever writes them.
ST.PEOPLE = {
  { name = "Brakka Stonefist", class = "WARRIOR", race = "Orc", sex = 2 },
  { name = "Lune Mistwalker", class = "PRIEST", race = "Scourge", sex = 3 },
  { name = "Odo Grimtusk", class = "MAGE", race = "Troll", sex = 2 },
  { name = "Vex Ashgrin", class = "ROGUE", race = "Scourge", sex = 2 },
  { name = "Saffi Dawnhoof", class = "DRUID", race = "Tauren", sex = 3 },
  { name = "Gorm Ironhide", class = "HUNTER", race = "Orc", sex = 2 },
  { name = "Ivy Sunbrew", class = "SHAMAN", race = "Tauren", sex = 3 },
  { name = "Pell Marrowind", class = "WARLOCK", race = "Scourge", sex = 2 },
  { name = "Zula Tuskrend", class = "MAGE", race = "Troll", sex = 3 },
}

local function me() return K.MyName() end
local function inFight() return InCombatLockdown and InCombatLockdown() end

--- You, as the table sees you.
local function mePerson()
  local class, race
  if UnitClass then local _, c = UnitClass("player") class = c end
  if UnitRace then local _, r = UnitRace("player") race = r end
  return { name = me(), class = class, race = race, sex = UnitSex and UnitSex("player") or 2 }
end

--- The people, by first name, with rolls: rolls = { Brakka = 64, ... } (a missing one has not rolled).
local function seat(names, rolls, withMe, myRoll)
  local players, order = {}, {}
  local function add(p, roll)
    local c = {}
    for k, v in pairs(p) do c[k] = v end
    c.roll = roll
    players[c.name] = c
    order[#order + 1] = c.name
  end
  if withMe then add(mePerson(), myRoll) end
  for _, first in ipairs(names) do
    for _, p in ipairs(ST.PEOPLE) do
      if p.name:match("^%S+") == first then add(p, rolls[first]) end
    end
  end
  return players, order
end

local function full(first)
  for _, p in ipairs(ST.PEOPLE) do if p.name:match("^%S+") == first then return p.name end end
end

--- The pretend round's fields for the Game table, made fresh each time, never kept.
---   "roll": Hi-Lo, half the table has rolled, your turn;
---   "room": a big Hi-Lo round around the table;           "won": the round settled - a big win, one big loss.
function ST.Round(kind)
  local host = full("Brakka")
  local r = { state = "ROLL", max = 100, host = host, lohi = false }
  if kind == "room" then
    r.players, r.order = seat({ "Brakka", "Lune", "Odo", "Vex", "Saffi", "Gorm", "Ivy", "Pell" },
      { Brakka = 64, Lune = 100, Odo = 23, Vex = 87, Saffi = 41, Ivy = 9 }, true, nil)
    return r
  end
  if kind == "won" then
    r.players, r.order = seat({ "Brakka", "Lune", "Odo", "Vex", "Saffi", "Pell" },
      { Brakka = 64, Lune = 41, Odo = 23, Vex = 97, Saffi = 72, Pell = 3 }, true, 58)
    r.state = "DONE"
    r.result = { winner = full("Vex"), loser = full("Pell"), amount = 94 }
    r.high, r.low, r.highName = 97, 3, full("Vex")
    return r
  end
  r.players, r.order = seat({ "Brakka", "Lune", "Odo", "Vex", "Saffi", "Gorm", "Ivy" },
    { Brakka = 64, Lune = 100, Odo = 23, Vex = 87 }, true, nil)
  return r
end

--- The pretend books: the board's records, the open debts, the streaks over the heads.
function ST.Book()
  local function rec(net, w, l, best, worst)
    return { net = net, wins = w, losses = l, games = w + l, best = best, worst = worst }
  end
  local stats = {
    [full("Vex")] = rec(1840, 23, 9, 340, 120), [full("Brakka")] = rec(920, 18, 12, 260, 150),
    [full("Lune")] = rec(410, 11, 8, 180, 90), [me()] = rec(265, 9, 7, 150, 110),
    [full("Saffi")] = rec(120, 6, 6, 90, 80), [full("Odo")] = rec(-85, 7, 9, 70, 95),
    [full("Gorm")] = rec(-330, 4, 9, 60, 140), [full("Ivy")] = rec(-610, 3, 10, 50, 200),
    [full("Pell")] = rec(-1270, 5, 17, 80, 310),
  }
  local debts = {
    { from = full("Pell"), to = full("Vex"), amount = 94 },
    { from = me(), to = full("Brakka"), amount = 120 },
    { from = full("Odo"), to = me(), amount = 260 },
    { from = full("Gorm"), to = full("Lune"), amount = 45, honour = true },
    { from = full("Ivy"), to = full("Brakka"), amount = 80 },
  }
  local streaks = { [full("Vex")] = { "win", 4 }, [full("Pell")] = { "lose", 3 } }
  return stats, debts, streaks
end

-- LEND: swap one function for the stage; the first lend of each keeps the real one, Clear puts it back
local function lend(t, k, fn)
  ST.lent = ST.lent or {}
  local have
  for _, l in ipairs(ST.lent) do if l.t == t and l.k == k then have = true end end
  if not have then ST.lent[#ST.lent + 1] = { t = t, k = k, real = t[k] } end
  t[k] = fn
end

--- How the real window stood, kept once whatever is staged first: one Clear puts it back after any number of stages.
local function keepRoom()
  local R = G.Room
  if not ST.realRoom then
    ST.realRoom = { shown = R.Shown(), could = R.could, picking = R.picking, tab = R.tab, small = K.DB().small }
  end
end

local function lendBooks(view)
  local stats, debts, streaks = ST.Book()
  lend(G, "View", function() return view end)
  lend(G, "Stats", function() return stats end)
  lend(G, "Streak", function(name)
    local s = streaks[name]
    if s then return s[1], s[2] end
    return nil, 0
  end)
  lend(G.Ledger, "Net", function(name)
    local owes, owed = 0, 0
    for _, d in ipairs(debts) do
      if d.from == name then owes = owes + d.amount end
      if d.to == name then owed = owed + d.amount end
    end
    return owes, owed
  end)
  -- the debts panel's lines, the way UI:DebtLines lays them out: yours first, then the rest under one line
  lend(G.UI, "DebtLines", function(self)
    local mine, others, who = {}, {}, me()
    for _, d in ipairs(debts) do
      if d.from == who or d.to == who then mine[#mine + 1] = d else others[#others + 1] = d end
    end
    local function big(a, b) return a.amount > b.amount end
    table.sort(mine, big)
    table.sort(others, big)
    local lines = {}
    for _, d in ipairs(mine) do lines[#lines + 1] = { debt = d } end
    if #others > 0 then
      lines[#lines + 1] = { toggle = true, n = #others }
      if self.showOthers then
        for _, d in ipairs(others) do lines[#lines + 1] = { debt = d, other = true, honour = d.honour } end
      end
    end
    return lines
  end)
end

-- the round in play: the Game table's own fields (memory only) kept once, the pretend ones put in
local function lendGame(fields)
  local Game = G.Game
  if not ST.realGame then
    local keep = {}
    for k, v in pairs(Game) do if type(v) ~= "function" then keep[k] = v end end
    ST.realGame = keep
  end
  for k, v in pairs(Game) do if type(v) ~= "function" then Game[k] = nil end end
  for k, v in pairs(fields) do Game[k] = v end
end

local function panel(UI, which, on)
  local p = which == "board" and UI.boardPanel or UI.debtPanel
  if p and p:IsShown() ~= on then
    if which == "board" then UI:ToggleBoard() else UI:ToggleDebts() end
  end
end

--- Set the table window up: `kind` of round, `view` ("3d" | "table"), the ledger panels on or off.
local function table_(kind, view, ledger)
  if inFight() then return nil, "in a fight" end
  local UI = G.UI
  if G.Room and not ST.realRoom then                                 -- the window from before, for its own picture
    keepRoom()
    G.Room.Hide()
    G.Room.lent = true
  end
  UI:Build()
  if not UI.frame then return nil, "no window" end
  if not ST.realUI then
    ST.realUI = { shown = UI.frame:IsShown(), board = UI.boardPanel:IsShown(), debts = UI.debtPanel:IsShown(),
                  showOthers = UI.showOthers, couldRoll = UI.couldRoll,
                  progWhat = UI.progWhat, progAt = UI.progAt, progFor = UI.progFor }
  end
  if G.Table and not ST.realDemo then ST.realDemo = { demo = G.Table.demo, rolls = G.Table.demoRolls } end
  if G.Table then G.Table.demo, G.Table.demoRolls = nil, nil end     -- the round's people, not the demo's
  lendBooks(view)
  lendGame(ST.Round(kind))
  UI.progWhat, UI.progAt, UI.progFor = nil, nil, nil
  UI.couldRoll = true                                                -- no "your turn" sound for a picture
  UI.showOthers = true
  UI:Show()
  if not UI.frame:IsShown() then return nil, "the table would not open" end
  panel(UI, "board", ledger)
  panel(UI, "debts", ledger)
  UI:Refresh()
  return UI.frame
end

--- The whole table reacts: whoever rolled the top cheers, the bottom cries (the window's own reactions).
local function react(top, bottom)
  local UI, A = G.UI, G.ANIM
  local function seatOf(name)
    if G.View() == "table" and G.Table then return G.Table.ActorOf(name) end
    for _, s in ipairs(UI.seats or {}) do if s.person and s.person.name == name then return s end end
  end
  local t = top and seatOf(full(top))
  local b = bottom and seatOf(full(bottom))
  if t then UI:Emote(t, A.cheer, 8) end
  if b then UI:Emote(b, A.cry, 8) end
end

--- A whole raid at the table: you and n - 1 made-up people (Table.lua's pretend names), `rolled` of them with a die out.
local CLASSES = { "WARRIOR", "PRIEST", "MAGE", "ROGUE", "DRUID", "HUNTER", "SHAMAN", "WARLOCK" }
local RACES = { "Orc", "Scourge", "Troll", "Tauren" }
function ST.Crowd(n, rolled, mine)
  local players, order = {}, {}
  local you = mePerson()
  you.roll = mine
  players[you.name], order[1] = you, you.name
  local names = G.Table.DEMO_NAMES
  for i = 1, n - 1 do
    local name = names[(i - 1) % #names + 1] .. (i > #names and " Emberfall" or "")
    players[name] = { name = name, class = CLASSES[(i * 3) % #CLASSES + 1], race = RACES[i % #RACES + 1], sex = i % 3 == 0 and 3 or 2,
      roll = i <= rolled and (i * 37) % 97 + 2 or nil }
    order[#order + 1] = name
  end
  return players, order
end

--- The round table with a crowd at it: `done` = the round is over and not paid yet.
local function room_(n, rolled, mine, done, lohi)
  if inFight() then return nil, "in a fight" end
  local R, Game = G.Room, G.Game
  if not (R and R.Build()) then return nil, "no round table" end
  keepRoom()
  K.DB().small = nil
  local fields = ST.Round("room")
  fields.players, fields.order = ST.Crowd(n, rolled, mine)
  fields.lohi = lohi or false
  lendBooks("3d")
  lendGame(fields)
  lend(R, "On", function() return true end)
  lend(R, "Debt", function(a, b) 
    local x = done and Game.result
    return x and a == x.loser and b == x.winner and { from = a, to = b, amount = x.amount } or nil
  end)
  if done then
    local list = R.Rolled()
    local top, low = list[1], list[#list]
    Game.state, Game.high, Game.low = "DONE", top.roll, low.roll
    Game.result = { winner = top.name, loser = low.name, amount = Game.Cost(top.roll, low.roll) }
  end
  R.could, R.picking, R.tab = true, nil, "TABLE"
  R.Show()
  if not R.f:IsShown() then return nil, "the table would not open" end
  if done and Game.result then
    R.Emote(Game.result.winner, G.ANIM.cheer, 8)
    R.Emote(Game.result.loser, G.ANIM.cry, 8)
  end
  return R.f
end

ST.Room = room_                       -- (the probe deck stages every size through it)

-- THE LOOKS: everybody wears something else (by the place they sit at), nothing of it earned, nothing said to the group
local function wearing()
  local L, H, order = G.Looks, G.Titles, {}
  for i, name in ipairs(G.Game.order) do order[name] = i end
  lend(L, "Look", function(name, key)
    local list, i = L.BY[key].list, order[name] or 1
    if key == "head" then return list[i % 3 + 1] end
    return list[(i + (key == "light" and 1 or 0)) % #list + 1]
  end)
  lend(H, "Shown", function(name) return H.LIST[(order[name] or 0) % 4] end)
  lend(H, "ShownPercent", function(name) return (order[name] or 0) % 3 == 1 and 58 or nil end)
end
--- The round table with the looks on.
function ST.Looks(n, rolled, mine, done)
  local f, why = room_(n, rolled, mine, done)
  if not f then return nil, why end
  wearing()
  G.Room.Paint()
  return f
end
--- Your own page: a good part earned, the rest under way.
function ST.LooksPage()
  local f, why = room_(5, 4, 50)
  if not f then return nil, why end
  local L, H = G.Looks, G.Titles
  local m = { people = {}, wears = { die = 4, light = 2, portal = 3, move = 2, head = 2 }, percent = true }
  local have = { rounds = 40, nights = 9, people = 21, points = 31, payers = 11, hosted = 6, table = 14 }
  lend(L, "Mine", function() return m end)
  lend(L, "Have", function() return have end)
  lend(L, "Tell", function() end)
  lend(H, "Have", function() return have end)
  lend(H, "Title", function() return H.LIST[1] end)
  lend(H, "Shown", function() return m.title ~= false and H.LIST[1] or nil end)
  lend(H, "Percent", function() return 58, 29, 21 end)
  lend(H, "ShownPercent", function() return m.percent and 58 or nil end)
  G.Room.tab = "LOOKS"
  G.Room.Paint()
  return f
end

-- THE DEATHROLL: a pretend duel, your turn; `how` = "watch" (two others play), "pick" (nobody picked yet), "won"
local function duel(how)
  if inFight() then return nil, "in a fight" end
  local D, R, V = G.Deathroll, G.Room, G.Duel
  if not (D and V and R and R.Build()) then return nil, "no deathroll" end
  keepRoom()
  if not ST.realDR then
    ST.realDR = { game = D.game, pick = D.pick, watch = D.watch, looks = D.looks, own = V.own, seen = V.seen, gold = V.gold, fun = V.fun }
  end
  K.DB().small = nil
  lendBooks("3d")
  lend(R, "On", function() return true end)
  local a, b, other = me(), full("Brakka"), full("Lune")
  if how == "watch" then a = other end
  lend(R, "Debt", function(from, to) return how == "won" and from == b and to == a and { from = from, to = to, amount = 500 } or nil end)
  D.looks = { [b] = { name = b, class = "WARRIOR", race = "Orc", sex = 2 }, [other] = { name = other, class = "MAGE", race = "Troll", sex = 3 } }
  D.pick, D.watch, D.game, V.own, V.fun = nil, nil, nil, nil, nil
  if how == "pick" then V.gold, V.own = 500, true
  else
    local g = { id = "studio", foe = b, start = 1000, wager = 500, max = 412, mine = true, first = a, state = "PLAY", turn = a, at = K.Now(), pretend = true,
      heard = GetTime(), watch = how == "watch" or nil,
      rolls = { { who = a, roll = 893, max = 1000 }, { who = b, roll = 640, max = 893 }, { who = a, roll = 597, max = 640 }, { who = b, roll = 412, max = 597 } } }
    if how == "won" then
      g.rolls[5], g.rolls[6] = { who = a, roll = 38, max = 412 }, { who = b, roll = 1, max = 38 }
      g.state, g.winner, g.loser, g.over, g.cheered = "DONE", a, b, GetTime(), true
    end
    if how == "watch" then D.watch = g else D.game = g end
    V.seen = g.id
  end
  R.could, R.picking, R.tab = true, nil, R.DUEL
  R.Show()
  if not R.f:IsShown() then return nil, "the window would not open" end
  return R.f
end
ST.Duel = duel                        -- (the probe deck too)

--- Everything back: the real functions, the real round, the panels as they were, windows shut that were shut.
function ST.Clear()
  if ST.lent then
    for i = #ST.lent, 1, -1 do local l = ST.lent[i] l.t[l.k] = l.real end
    ST.lent = nil
  end
  if ST.realGame then
    local Game = G.Game
    for k, v in pairs(Game) do if type(v) ~= "function" then Game[k] = nil end end
    for k, v in pairs(ST.realGame) do Game[k] = v end
    ST.realGame = nil
  end
  if ST.realDemo then
    if G.Table then G.Table.demo, G.Table.demoRolls = ST.realDemo.demo, ST.realDemo.rolls end
    ST.realDemo = nil
  end
  local UI, u = G.UI, ST.realUI
  if u and UI.frame then
    UI.showOthers, UI.couldRoll = u.showOthers, u.couldRoll
    UI.progWhat, UI.progAt, UI.progFor = u.progWhat, u.progAt, u.progFor
    panel(UI, "board", u.board)
    panel(UI, "debts", u.debts)
    if u.shown then UI:Refresh() else UI.frame:Hide() end
  end
  ST.realUI = nil
  local D, V, r = G.Deathroll, G.Duel, ST.realDR
  if r then D.game, D.pick, D.watch, D.looks, V.own, V.seen, V.gold, V.fun = r.game, r.pick, r.watch, r.looks, r.own, r.seen, r.gold, r.fun end
  local R, was = G.Room, ST.realRoom
  if R and was then
    R.lent = nil
    R.could, R.picking = was.could, was.picking
    R.tab = was.tab or R.tab
    if was.small then K.DB().small = true end
    R.Hide()
    if was.shown then R.Show() end
  end
  ST.realRoom = nil
  ST.realDR = nil
end

ST.SHOTS = {
  { id = "round-20", title = "Twenty at the table",
    caption = "A raid of twenty at the round table: every roll is a die on the felt, the best has gold light, the worst red, and the gold in the middle grows with the gap.",
    files = { "Room.lua" }, wait = ST.WAIT + 0.5, Stage = function() return room_(20, 13, nil) end },
  { id = "round-won", title = "Who pays whom",
    caption = "The round is over: what it cost and who pays, in big gold words. The gold slides to the winner once it is paid.",
    files = { "Room.lua" }, wait = ST.WAIT + 0.5, Stage = function() return room_(10, 9, 58, true) end },
  { id = "cards-40", title = "Forty people: cards",
    caption = "More than twenty people turn into cards: the best big on the left, the worst on the right, everybody else in order between them.",
    files = { "Room.lua" }, wait = ST.WAIT, Stage = function() return room_(40, 31, nil) end },
  { id = "table", title = "The table: a round of Hi-Lo",
    caption = "A round of Hi-Lo: you stand big on the left, everyone else at the table in 3D with their rolls. Only the button you need next is lit.",
    files = { "BiSGamba.lua" }, wait = ST.WAIT,
    Stage = function()
      local f, why = table_("roll", "3d", false)
      if f then react("Lune", nil) end
      return f, why
    end },
  { id = "lo-hi", title = "Lo-Hi: the lowest roll wins",
    caption = "The other way round: in a Lo-Hi round the lowest roll has the gold light, and the highest pays.",
    files = { "Room.lua" }, wait = ST.WAIT + 0.5, Stage = function() return room_(8, 6, nil, nil, true) end },
  { id = "table-room", title = "Around the round table",
    caption = "The round table: everyone at the round standing in 3D around one table, rolls over their heads. You stand at the front.",
    files = { "BiSGamba.lua", "Table.lua" }, wait = ST.WAIT + 0.5,
    Stage = function()
      local f, why = table_("room", "table", false)
      if f then react("Lune", "Ivy") end
      return f, why
    end },
  { id = "big-win", title = "The biggest win, and who owes who",
    caption = "A round settled: the winner cheers, the loser cries. Below, who owes who and the leaderboard - biggest winners on top.",
    files = { "BiSGamba.lua" }, wait = ST.WAIT,
    Stage = function()
      local f, why = table_("won", "3d", true)
      if f then react("Vex", "Pell") end
      return f, why
    end },
  { id = "looks-table", title = "Your own die, light and crown",
    caption = "Play with other people and you get things to wear at the table: painted dice, a light under your feet, a portal of your own, a title and a crown.",
    files = { "Looks.lua", "Titles.lua", "Room.lua" }, wait = ST.WAIT + 0.5, Stage = function() return ST.Looks(10, 9, 58, true) end },
  { id = "looks-page", title = "What you wear",
    caption = "The Looks page: pick what you have, and see how far the next thing is. Gold never counts, only playing with others does.",
    files = { "Looks.lua", "Titles.lua" }, wait = ST.WAIT + 0.5, Stage = function() return ST.LooksPage() end },
  { id = "deathroll", title = "Deathroll, face to face",
    caption = "Deathroll, one on one: face to face, the number to roll between you, every roll out of the last one. Whoever rolls the 1 pays.",
    files = { "Duel.lua", "Deathroll.lua" }, wait = ST.WAIT + 0.5, Stage = function() return duel() end },
  { id = "deathroll-watch", title = "Watching a deathroll",
    caption = "Two others play a deathroll: with the Gamba window open you watch every roll.",
    files = { "Duel.lua" }, wait = ST.WAIT + 0.5, Stage = function() return duel("watch") end },
  { id = "deathroll-won", title = "A deathroll, over",
    caption = "The 1 fell: the winner cheers, and the window says who pays whom.",
    files = { "Duel.lua" }, wait = ST.WAIT + 0.5, Stage = function() return duel("won") end },
}

--- The list for BiS Studio: copies of the words, the real functions (each Clear is ST.Clear).
function ST.Shots()
  local out = {}
  for _, s in ipairs(ST.SHOTS) do
    local files = {}
    for i, f in ipairs(s.files) do files[i] = f end
    out[#out + 1] = { id = s.id, title = s.title, caption = s.caption, files = files, wait = s.wait,
                      Stage = s.Stage, Clear = ST.Clear }
  end
  return out
end
