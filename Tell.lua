--[[
  BiS Gamba :: Tell.lua - WHAT GAMBA HAS, SAID ONCE, FOR EVERYBODY (1 Jan 2027).

  Arn: "gamba tell the other addons hey this is what i have i want you to put it here" - "almost no or nothing that we would ever have to touch the
  bis os ourselves". So no phone in here, no rows, no colours: each thing is called what it is, with the words of the kit's Hub.lua, and the phone
  (or Shell, or a device nobody has thought of yet) lays it out its own way. It took the place of DeckApp.lua, the phone's page written by hand.

  ONE SOURCE: the keys are R.NextOf / R.MoreOf, the line is R.StatusOf, debts and board are R.Things, the options are Setup.lua's P.Groups. A key
  added for the window is on the phone the same minute. What is only here is what the window draws instead of says: who sits there, what they rolled.

  Nothing here moves gold: Pay opens the trade, the gold is yours to put in.
]]
local G = BiSGamba
local T = BiSTheme
local K, R, D, V, Game = G.Kit, G.Room, G.Deathroll, G.Duel, G.Game
local S = {}
G.Tell = S

local function db() return K.DB() end
local function me() return K.MyName() end
local function grouped() return IsInGroup and IsInGroup() and true or false end
local function sum(list) local n = 0 for _, d in ipairs(list) do n = n + (tonumber(d.amount) or 0) end return n end
local TONE = { warn = "bad", good = "good", gold = "wait", dim = "quiet" }      -- the window's colours, as what they mean

local function nextOf(page)
  local word, on, fn = R.NextOf(page)
  return word and { word = word, fn = fn, off = not on } or nil
end
local function moreOf(page)
  local out = {}
  for i, k in ipairs(R.MoreOf(page)) do out[i] = { word = k.word, why = k.tip, fn = k.fn, off = k.off } end
  return out
end

-- now --------------------------------------------------------------------------------------------------------------------------
--- What is asked of you this second.
function S.Ask()
  if Game.CanRoll() then return "turn" end
  if Game.state == "JOIN" then return Game.Seated() and "here" or "invite" end
  if Game.Active() then return nil end
  for _, d in ipairs(G.Ledger.Owes(me())) do if K.InGroup(d.to) then return "debt" end end
end
function S.Now()
  local words, colour = R.StatusOf("TABLE")
  local s, out = Game.state, { ask = S.Ask(), next = nextOf("TABLE"), more = moreOf("TABLE"), words = words ~= "" and words or nil, tone = TONE[colour or ""] }
  out.id = Game.host and (Game.host .. "|" .. tostring(Game.max) .. "|" .. tostring(S.round or 0)) or nil
  if Game.Active() then
    out.value = { gold = Game.max }
    local left = Game.Countdown()
    if left then out.facts = { { word = "Rolls in", value = { secs = left } } } else out.facts = {} end
    out.facts[#out.facts + 1] = { word = "In", value = #Game.order }
    out.facts[#out.facts + 1] = { word = "Roll", value = "1-" .. Game.max }
    if out.ask == "invite" then out.words = Game.host == me() and "Your table is open" or K.Bare(Game.host) .. " opened a table" end
  else
    out.facts = { { word = "You get", value = { gold = sum(G.Ledger.OwedTo(me())) } }, { word = "You owe", value = { gold = sum(G.Ledger.Owes(me())) } } }
  end
  return out
end

-- the pages --------------------------------------------------------------------------------------------------------------------
--- Somebody's own page: what they won, what is between you, a deathroll with them.
function S.Person(name)
  return function()
    return { title = name, under = name == me() and "you" or "a player",
      facts = function()
        local s = G.Stats()[name] or {}
        return { { word = "Total", value = { change = s.net or 0 } }, { word = "Won", value = s.wins or 0 }, { word = "Lost", value = s.losses or 0 }, { word = "Worst", value = s.worst and { gold = s.worst } or "-" } }
      end,
      things = function()
        local out, s = {}, G.Stats()[name] or {}
        local kind, len = G.Streak(name)
        if len and len > 1 then out[1] = { is = "line", word = "In a row", value = len .. (kind == "win" and " won" or " lost"), tone = kind == "win" and "good" or "bad" } end
        if s.best then out[#out + 1] = { is = "line", word = "Biggest win", value = { gold = s.best } } end
        for _, t in ipairs(R.Things("DEBTS")) do if t.is == "debt" and (t.you == "owe" and t.to == name or t.you == "get" and t.from == name) then out[#out + 1] = t end end
        return out
      end,
      empty = "Nothing between you two yet",
      next = function()
        if name == me() or not D.CanReach(name) then return nil end
        return { word = "Deathroll", why = "You two, one against one", go = "DEATHROLL", fn = function() D.pick = name V.own = true R.Paint() end }
      end }
  end
end

local function amount(list, get, set)
  local out = {}
  for i, v in ipairs(list) do out[i] = { v, K.Gold(v) } end
  return { is = "choice", word = "How much", choices = out, get = get, set = set }
end
local function asking() return not Game.Active() and grouped() and (R.picking or Game.state == "IDLE") end

function S.Table()
  local out = {}
  if asking() then
    out[1] = { is = "choice", word = "Who wins", choices = { { false, "Hi-Lo" }, { true, "Lo-Hi" } }, get = function() return db().lohi and true or false end, set = function(v) db().lohi = v or nil R.Paint() end }
    out[2] = amount(R.BETS, function() return tonumber(db().wager) or 100 end, function(v) db().wager = v R.Paint() end)
    return out
  end
  local res = Game.result
  for _, name in ipairs(Game.order) do
    local p = Game.players[name] or {}
    local roll = p.tieRoll and p.tieRoll > 0 and p.tieRoll or p.roll
    out[#out + 1] = { is = "person", name = name, class = p.class, you = name == me() or nil, won = res and name == res.winner or nil, lost = res and name == res.loser or nil,
      value = roll or (Game.state == "JOIN" and "in" or "rolling"), tone = roll and "wait" or nil, opens = S.Person(name) }
  end
  if res and res.winner and res.loser then out[#out + 1] = { is = "head", word = K.Bare(res.loser) .. " pays " .. K.Bare(res.winner), value = { gold = res.amount } } end
  return out
end

function S.Duel()
  local g, out = V.Game(), {}
  if not g then
    local bets = amount({ 50, 100, 500, 1000 }, function() return V.fun and "fun" or V.gold end, function(v) V.fun = v == "fun" or nil if v ~= "fun" then V.gold = v end R.Paint() end)
    bets.choices[#bets.choices + 1] = { "fun", "Fun" }
    out[1] = bets
    if D.pick then out[2] = { is = "person", name = D.pick, note = "against you", tone = "you" } return out end
    for _, p in ipairs(D.People()) do
      out[#out + 1] = { is = "person", name = p.name, class = p.class, note = not p.online and "offline" or nil, key = p.online and { word = "Pick", looks = true, fn = function() D.pick = p.name R.Paint() end } or nil }
    end
    return out
  end
  local left, right = V.Sides(g)
  for _, n in ipairs({ left, right }) do
    out[#out + 1] = { is = "person", name = n, you = n == me() or nil, won = g.winner == n or nil, lost = g.loser == n or nil, value = g.state == "PLAY" and g.turn == n and "rolls" or nil, tone = "wait" }
  end
  if #g.rolls > 0 then out[#out + 1] = { is = "head", word = "Every roll", value = tostring(#g.rolls) } end
  for i = #g.rolls, 1, -1 do out[#out + 1] = { is = "line", word = g.rolls[i].who, value = tostring(g.rolls[i].roll), tone = g.rolls[i].roll == 1 and "bad" or nil } end
  return out
end

--- What you wear (only where there is something to pick), the switches, and what is still to come, the nearest first.
function S.Looks()
  local L, out = G.Looks, {}
  local have = L.Have()
  for _, row in ipairs(L.ROWS) do
    local c = {}
    for i, o in ipairs(row.list) do if L.Owns(o, have) then c[#c + 1] = { i, o.word } end end
    if #c > 1 then out[#out + 1] = { is = "choice", word = row.word, choices = c, get = function() return L.Wears(me(), row.key) end, set = function(i) L.Wear(row.key, i) end } end
  end
  for _, s in ipairs(L.SWITCHES) do out[#out + 1] = { is = "switch", word = s.word, what = s.tip, get = s.get, set = s.set } end
  local left = L.Left()
  if #left > 0 then out[#out + 1] = { is = "head", word = "Still to come", value = #left } end
  for _, o in ipairs(left) do out[#out + 1] = { is = "line", word = o.word, note = o.kind or nil, value = o.short, why = o.full } end
  return out
end

local function listed(page)                                -- a name on the board or in the debts opens to their page
  return function()
    local out = R.Things(page)
    if page == "BOARD" then
      table.insert(out, 1, { is = "choice", word = "Whose rounds", choices = { { "all", "Pug" }, { "guild", "Guild" } }, get = G.Scope, set = function(v) G.Own.scope(v) R.Paint() end })
    end
    for _, t in ipairs(out) do
      if t.is == "person" then t.opens = S.Person(t.name) elseif t.is == "debt" and t.you == "get" then t.opens = S.Person(t.from) end
    end
    return out
  end
end

S.PAGES = {
  { key = "TABLE", name = "Table", now = true, things = S.Table, under = function() return Game.Active() and (Game.host == me() and "your table" or K.Bare(Game.host) .. "'s table") or "high and low" end,
    empty = function() return grouped() and "No table open" or "Everybody who types 1 stands here" end },
  { key = "DEATHROLL", name = "Deathroll", short = "Duel", things = S.Duel, under = "one against one", next = function() return nextOf("DEATHROLL") end, more = function() return moreOf("DEATHROLL") end,
    words = function() local w, c = R.StatusOf("DEATHROLL") return w ~= "" and w or nil, TONE[c or ""] end,
    facts = function()
      local g = V.Game()
      return g and { { word = "Roll", value = "1-" .. tostring(V.Number(g)) }, { word = "For", value = g.wager > 0 and { gold = g.wager } or "fun" } } or {}
    end, empty = "Nobody in your group" },
  { key = "DEBTS", name = "Debts", things = listed("DEBTS"), under = "who owes whom",
    facts = function() return { { word = "You get", value = { gold = sum(G.Ledger.OwedTo(me())) }, tone = "good" }, { word = "You owe", value = { gold = sum(G.Ledger.Owes(me())) }, tone = sum(G.Ledger.Owes(me())) > 0 and "bad" or "quiet" } } end },
  { key = "BOARD", name = "Board", things = listed("BOARD"), under = function() return G.Scope() == "guild" and "your guild" or "everybody" end,
    facts = function()
      local s = G.Stats()[me()] or {}
      local kind, len = G.Streak(me())
      return { { word = "You", value = { change = s.net or 0 } }, { word = "In a row", value = len and len > 1 and len .. (kind == "win" and " won" or " lost") or "-", tone = kind == "win" and "good" or "bad" }, { word = "Rounds", value = s.games or 0 } }
    end },
  { key = "LOOKS", name = "Looks", things = S.Looks, under = "what you wear at the table",
    facts = function()
      local h, t, pc = G.Looks.Have(), G.Titles.Title(me()), G.Titles.Percent(me())
      return { { word = "Title", value = t and t.word or "-", tone = t and "wait" or "quiet" }, { word = "Days", value = h.nights }, { word = "People", value = h.people }, { word = "Won", value = pc and pc .. "%" or "-" } }
    end },
}

-- the options: Setup.lua's page, the same rows -----------------------------------------------------------------------------------
function S.Settings()
  local out = {}
  local own = { name = "Gamba", things = {} }
  for _, s in ipairs(R.SWITCHES) do own.things[#own.things + 1] = { is = "switch", word = s.word, what = s.tip, get = s.get, set = s.set } end
  out[1] = own
  for _, column in ipairs(G.Setup.Groups()) do
    for _, g in ipairs(column) do
      local o = { name = g[1], things = {} }
      for _, r in ipairs(g[2]) do
        local kind, t = r[3], { word = r[1], what = r[2] }
        if kind == "on" then t.is, t.get, t.set = "switch", r[4], r[5]
        elseif kind == "step" then t.is, t.get, t.set = "step", r[4], r[5]
        elseif kind == "two" then t.is, t.choices, t.get, t.set = "choice", r[4], r[5], r[6]
        else t.is, t.key = "deed", { word = r[4], why = r[2], fn = r[5] } end
        o.things[#o.things + 1] = t
      end
      out[#out + 1] = o
    end
  end
  return out
end

-- said, and said again when something changes -----------------------------------------------------------------------------------
function S.Changed() if S.told then S.told.Changed() end end
if T and T.Hub then
  S.told = T.Hub.Tell{ owner = "BiSGamba", key = "gamba", name = "Gamba", icon = "Ga", order = 40, about = "Rolls for gold with your group: the table, deathrolls, who owes whom, the board.",
    now = S.Now, pages = S.PAGES, settings = S.Settings,
    window = { word = "3D room", why = "Everybody around the table, in 3D", fn = function() R.tab = "TABLE" G.UI:Show() end } }
  local refresh = G.UI.Refresh
  function G.UI:Refresh(...)
    local a = refresh(self, ...)
    S.Changed()
    return a
  end
  local paint = R.Paint
  function R.Paint(...) paint(...) S.Changed() end
  local open = Game.Open
  function Game.Open(...) S.round = (S.round or 0) + 1 return open(...) end
end
