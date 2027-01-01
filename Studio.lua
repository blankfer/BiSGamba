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
    - the books: G.Stats (the board and the seats' crown and fire), G.Streak, G.BestLedger, Ledger.Net and
      UI.DebtLines - swapped for pretend ones, the saved BiSGambaDB never touched;
    - the look: G.View (3D seats, or the round table) - db.view stays what the player picked;
    - the deathroll: D.game, a pretend duel marked `pretend` - its button rolls nothing, a roll never books it.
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
---   "roll": high/low, half the table has rolled, your turn;   "team": a team game mid-roll, you on team A;
---   "room": a big high/low round around the table;           "won": the round settled - a big win, one big loss.
function ST.Round(kind)
  local host = full("Brakka")
  local r = { state = "ROLL", max = 100, host = host, team = false, teamOf = {}, teamList = { A = {}, B = {} } }
  if kind == "team" then
    local A = { "Brakka", "Lune", "Odo" }
    local B = { "Vex", "Saffi", "Gorm", "Ivy" }
    local rolls = { Brakka = 19, Lune = 22, Odo = 7, Vex = 24, Saffi = 11, Gorm = 16 }
    local names = {}
    for _, n in ipairs(A) do names[#names + 1] = n end
    for _, n in ipairs(B) do names[#names + 1] = n end
    r.players, r.order = seat(names, rolls, true, nil)
    r.team, r.teamWager, r.max = true, 100, 25            -- 100 shared four ways a side: everyone /roll 25
    r.teamList = { A = { me() }, B = {} }
    r.teamOf = { [me()] = "A" }
    for _, n in ipairs(A) do local w = full(n) r.teamList.A[#r.teamList.A + 1] = w r.teamOf[w] = "A" end
    for _, n in ipairs(B) do local w = full(n) r.teamList.B[#r.teamList.B + 1] = w r.teamOf[w] = "B" end
    return r
  end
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

local function lendBooks(view)
  local stats, debts, streaks = ST.Book()
  lend(G, "View", function() return view end)
  lend(G, "Stats", function() return stats end)
  lend(G, "Streak", function(name)
    local s = streaks[name]
    if s then return s[1], s[2] end
    return nil, 0
  end)
  lend(G, "BestLedger", function() return nil, 0 end)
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
    ST.realRoom = { shown = G.Room.Shown() }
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
local function room_(n, rolled, mine, done)
  if inFight() then return nil, "in a fight" end
  local R, Game = G.Room, G.Game
  if not (R and R.Build()) then return nil, "no round table" end
  if not ST.realRoom then
    ST.realRoom = { shown = R.Shown(), could = R.could, picking = R.picking, tab = R.tab, small = K.DB().small, place = true }
  end
  K.DB().small = nil
  local fields = ST.Round("room")
  fields.players, fields.order = ST.Crowd(n, rolled, mine)
  lendBooks("3d")
  lendGame(fields)
  lend(R, "On", function() return true end)
  lend(R, "Debt", function(a, b) return done and a ~= b and { from = a, to = b, amount = Game.result.amount } or nil end)
  if done then
    local list = R.Rolled()
    local top, low = list[1], list[#list]
    Game.state, Game.high, Game.low = "DONE", top.roll, low.roll
    Game.result = { winner = top.name, loser = low.name, amount = top.roll - low.roll }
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

-- THE DEATHROLL: a pretend duel, your turn
local function duel()
  if inFight() then return nil, "in a fight" end
  local D = G.Deathroll
  if not (D and D.Build) then return nil, "no deathroll" end
  local f = D.Build()
  if not ST.realDR then
    ST.realDR = { game = D.game, pick = D.pick, scroll = D.scroll, shown = f:IsShown() }
  end
  local who, foe = me(), full("Brakka")
  D.game = { id = "studio", foe = foe, start = 1000, wager = 500, max = 412, mine = true, first = who,
             state = "PLAY", turn = who, at = K.Now(), pretend = true,
             rolls = { { who = who, roll = 893, max = 1000 }, { who = foe, roll = 640, max = 893 },
                       { who = who, roll = 597, max = 640 }, { who = foe, roll = 412, max = 597 } } }
  D.pick = nil
  D.Refresh()
  D.Place()
  f:Show()
  -- the foe is nobody the client can draw: their race's stand-in (the table's checked display ids)
  local m, id = f.them, G.DISPLAY and G.DISPLAY.Orc and G.DISPLAY.Orc[2]
  if m and id then
    pcall(m.ClearModel, m)
    pcall(m.SetDisplayInfo, m, id)
    if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end
    pcall(m.SetFacing, m, -(D.FACE or 0))
    pcall(m.SetAnimation, m, G.ANIM.stand)
  end
  return f
end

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
  local R, was = G.Room, ST.realRoom
  if R and was then
    R.lent = nil
    R.could, R.picking = was.could, was.picking
    R.tab = was.tab or R.tab
    if was.small then K.DB().small = true end
    if was.place then R.Hide() if was.shown then R.Show() end elseif was.shown then R.Show() end
  end
  ST.realRoom = nil
  local D, r = G.Deathroll, ST.realDR
  if D and r then
    D.game, D.pick, D.scroll = r.game, r.pick, r.scroll
    local f = D.frame
    if f then
      if f.them then f.them.who = nil end        -- the stand-in goes: the next look wears the real one
      if r.shown then D.Refresh() else f:Hide() end
    end
  end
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
  { id = "table", title = "The table: a round of high/low",
    caption = "A round of high/low: you stand big on the left, everyone else at the table in 3D with their rolls. Only the button you need next is lit.",
    files = { "BiSGamba.lua" }, wait = ST.WAIT,
    Stage = function()
      local f, why = table_("roll", "3d", false)
      if f then react("Lune", nil) end
      return f, why
    end },
  { id = "team-game", title = "The team game",
    caption = "The team game: the sides dealt at random, each side's rolls added up over it, your team against theirs.",
    files = { "BiSGamba.lua" }, wait = ST.WAIT,
    Stage = function() return table_("team", "3d", false) end },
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
  { id = "deathroll", title = "Deathroll",
    caption = "Deathroll, one on one: you on the left, your opponent on the right, every roll out of the last one. Whoever rolls a 1 pays.",
    files = { "Deathroll.lua" }, wait = ST.WAIT,
    Stage = duel },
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
