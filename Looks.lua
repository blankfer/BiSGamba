--[[
  BiS Gamba / Looks.lua - WHAT YOU EARN BY PLAYING WITH PEOPLE (1 Jan 2027).

  Arn: "little wallpaper type reward for people ... cool painted dice, auras, crown etc stuff that we can add to their 3d models". A painted die,
  a light on the floor, your own portal, a winner's move. They change nothing in the game, nothing is bought, gold never counts.

  WHAT COUNTS. A round counts when this Gamba saw all of it (Witness.lua: every 1 and every roll in our own chat) and four people or more of level
  20 really rolled: two accounts of your own are not four people. For you it counts twice over: who was with you (each person once, for ever) and
  which day it was (a day once, never "in a row"; a day turns over at 14:00 UTC, when no raid is on). Nothing runs out, nothing is taken away.
  Deathrolls never count. All of it is worked out when a round ends, never while painting.

  ON TRUST. Everybody's Gamba tells the others what they wear (LOOK), and theirs draws it. Somebody who edits their own file can show a die they did
  not earn: the price of it, and worth one coloured die (Arn: "dice on trust"). A number in the message only points into the lists here: it can name
  no picture and say no word of its own.

  THE LISTS ARE A LANGUAGE: a place in a list is what travels. Add at the end, never in the middle, never take one out.
]]
local G = BiSGamba
local T, K, R, UI, Comm, Game = BiSTheme, G.Kit, G.Room, G.UI, G.Comm, G.Game
local ANIM = G.ANIM
local L = { of = {}, late = {}, heard = {} }
G.Looks = L

L.PEOPLE, L.LEVEL, L.FULL = 4, 20, 20       -- who makes a round count; how many different people are ever asked for
L.TURN = 14 * 3600                          -- when a day turns over (UTC)
L.PACE, L.CALM, L.WAIT = 10, 5, 3           -- seconds: between two of ours; between two changes of theirs; before a hello is answered

L.ROWS = {
  { key = "die", word = "Die", {
    { word = "Bone", what = "The plain die" },
    { word = "Stone", say = "the Stone die", rounds = 1, art = "die_stone" },
    { word = "Jade", say = "the Jade die", people = 10, art = "die_jade" },
    { word = "Moonstone", say = "the Moonstone die", people = 20, art = "die_moon" },
    { word = "Ebony", say = "the Ebony die", nights = 10, people = 10, art = "die_ebony", light = true },     -- (light: its number is)
  } },
  { key = "light", word = "Light", {
    { word = "None", what = "Nothing on the floor" },
    { word = "Moonlight", say = "Moonlight", nights = 3, people = 10, art = "glow", rgb = { 0.45, 0.66, 1, 0.62 } },   -- art
    { word = "Fel light", say = "Fel light", nights = 15, people = 10, art = "glow", rgb = { 0.36, 1, 0.30, 0.55 } },   -- art
    { word = "Runes", say = "the Rune circle", nights = 10, people = 20, art = "rune", rgb = { 0.74, 0.50, 1, 0.95 } },   -- art
  } },
  { key = "portal", word = "Portal", {
    { word = "Blue", what = "The portal everybody comes out of", art = "portal" },
    { word = "Green", say = "the Green portal", nights = 5, people = 10, art = "gate", rgb = { 0.35, 1, 0.38, 1 } },   -- art
    { word = "Violet", say = "the Violet portal", nights = 5, people = 10, art = "gate", rgb = { 0.74, 0.42, 1, 1 } },   -- art
    { word = "White", say = "the White portal", nights = 5, people = 10, art = "gate", rgb = { 1, 1, 1, 1 } },   -- art
  } },
  { key = "move", word = "When I win", {
    { word = "Cheer", what = "What everybody does", anim = ANIM.cheer },
    { word = "Dance", say = "the Victory dance", nights = 3, people = 10, anim = ANIM.dance },
    { word = "Roar", say = "the Battle roar", nights = 10, people = 10, anim = ANIM.roar },
  } },
  { key = "head", word = "Crown", proof = true, {            -- (proof: their word is not enough, our own books have to say so - Titles.lua)
    { word = "None", what = "No crown by your name" },
    { word = "Silver", say = "the Silver crown", hosted = 5, table = 10, art = "crown_silver" },
    { word = "Gold", say = "the Gold crown", points = 50, payers = 10, art = "crown_gold" },
  } },
}
L.BY = {}
for _, row in ipairs(L.ROWS) do row.list, L.BY[row.key] = row[1], row end

local function db() return K.DB() end
local mine                                  -- (asked once: a paint asks for it a hundred times)
local function me() mine = mine or K.MyName() return mine end
L.Me = me
local function now() return GetTime() end
local function whole(v) v = tonumber(v) return v and v == v and v > 0 and v < 1e9 and math.floor(v) or 0 end

--------------------------------------------------------------------
-- the count
--------------------------------------------------------------------
--- What is on file about you: { rounds, nights, day = the last one, people = { [name] = true }, wears = { die = 3 }, others, new }.
function L.Mine()
  local d = db()
  if type(d.looks) ~= "table" then d.looks = {} end
  local m = d.looks
  if type(m.people) ~= "table" then m.people = {} end
  if type(m.wears) ~= "table" then m.wears = {} end
  return m
end
function L.Day(at) return math.floor(((at or K.Now()) - L.TURN) / 86400) end

--- How far you are: rounds, days, different people; and what the books say of you (Titles.lua).
function L.Have()
  local m, n, h = L.Mine(), 0, G.Titles.Have(me())
  for _ in pairs(m.people) do n = n + 1 end
  h.rounds, h.nights, h.people = whole(m.rounds), whole(m.nights), math.min(n, L.FULL)
  return h
end

--- Everybody in this round who really rolled and is no fresh alt: what makes a round count.
function L.Rolled()
  local out, who = {}, R.Roster()
  for _, name in ipairs(Game.order) do
    local p, u = Game.players[name], who[name]
    if p and p.roll and p.roll > 0 and u then
      local lvl = UnitLevel and tonumber(K.Known(UnitLevel(u)))
      if lvl and (lvl >= L.LEVEL or lvl == -1) then out[#out + 1] = name end        -- (-1: far above you)
    end
  end
  return out
end

local ASKS = { "rounds", "nights", "people", "hosted", "table", "points", "payers" }
local function need(o, have)
  for _, k in ipairs(ASKS) do if o[k] and (have[k] or 0) < o[k] then return false end end
  return true
end
function L.Owns(o, have) return need(o, have or L.Have()) end

--- What is still missing, short ("7/10 people") and in full. Nothing when it is yours.
local WORD = { rounds = { "round", "rounds" }, nights = { "day", "days" }, people = { "different person", "different people" },
  hosted = { "day as the host", "days as the host" }, table = { "person", "people at your table" }, points = { "win", "wins" }, payers = { "payer", "different payers" } }
local SHORT = { nights = "days", hosted = "days", table = "people", points = "wins" }
function L.Missing(o, have)
  have = have or L.Have()
  local short, full, far = nil, {}, 2
  for _, k in ipairs(ASKS) do
    if o[k] and have[k] < o[k] then
      full[#full + 1] = ("%d of %d %s"):format(have[k], o[k], WORD[k][o[k] == 1 and 1 or 2])
      local part = have[k] / o[k]
      if part < far then far, short = part, ("%d/%d %s"):format(have[k], o[k], SHORT[k] or k) end
    end
  end
  if not short then return nil end
  return short, table.concat(full, " and "), far
end

--- Everything that is not yours yet, the nearest first: { { word = "Fel light", short = "4/15 days", full = "4 of 15 days", part = 0.27 } }.
function L.Left()
  local out, have = {}, L.Have()
  local function look(list, kind)
    for _, o in ipairs(list) do
      local short, full, part = L.Missing(o, have)
      if short then
        local w = (o.say or o.word):gsub("^the ", "")
        out[#out + 1] = { word = w:sub(1, 1):upper() .. w:sub(2), kind = kind, short = short, full = full, part = part, n = #out }
      end
    end
  end
  for _, row in ipairs(L.ROWS) do look(row.list) end
  look(G.Titles.LIST, "title")
  table.sort(out, function(a, b) if a.part ~= b.part then return a.part > b.part end return a.n < b.n end)
  return out
end

--- A round we saw is over. `rolled` = L.Rolled(), `before` = L.Have(), both asked before it went into the books.
function L.Count(rolled, before)
  if #rolled < L.PEOPLE then return end
  local mine = false
  for _, n in ipairs(rolled) do if n == me() then mine = true end end
  if not mine then return end
  local m = L.Mine()
  m.rounds = before.rounds + 1
  local day = L.Day()
  if day > (tonumber(m.day) or -1) then m.day, m.nights = day, before.nights + 1 end     -- (only forward: a clock set back counts nothing twice)
  local n = before.people
  for _, name in ipairs(rolled) do
    if n >= L.FULL then break end
    if name ~= me() and not m.people[name] then m.people[name], n = true, n + 1 end
  end
  L.Won(before, L.Have())
end

--- Something new is yours: one line in the window a moment after the round, a gold word at the top until you looked. Never in chat, no sound.
function L.Won(before, after)
  local new = {}
  local function look(list) for _, o in ipairs(list) do if o.say and not need(o, before) and need(o, after) then new[#new + 1] = o.say end end end
  for _, row in ipairs(L.ROWS) do look(row.list) end
  look(G.Titles.LIST)
  if #new == 0 then return end
  L.Mine().new = true
  K.After(6, function()
    if InCombatLockdown and InCombatLockdown() or not R.Shown() then return end
    R.Say(("You got %s%s: see Looks"):format(new[1], #new > 1 and " and " .. #new - 1 .. " more" or ""), "gold")
  end)
end

--------------------------------------------------------------------
-- what somebody wears
--------------------------------------------------------------------
--- The number of it: yours only while it is yours, theirs as they said. 1 = plain.
function L.Wears(name, key)
  local list = L.BY[key].list
  if name == me() then
    local i = whole(L.Mine().wears[key])
    return list[i] and need(list[i], L.Have()) and i or 1
  end
  if L.Mine().others == false then return 1 end
  local o = L.of[name]
  local i = o and o[key] or 1
  if not list[i] or L.BY[key].proof and not need(list[i], G.Titles.Have(name)) then return 1 end
  return i
end
--- The thing itself, out of the list.
function L.Look(name, key) return L.BY[key].list[L.Wears(name, key)] end

--- Put it on. False when it is not yours yet.
function L.Wear(key, i)
  local o = L.BY[key] and L.BY[key].list[i]
  if not o or not need(o, L.Have()) then return false end
  L.Mine().wears[key] = i > 1 and i or nil
  L.Tell()
  UI:Refresh()
  return true
end

--------------------------------------------------------------------
-- telling the others, and hearing them
--------------------------------------------------------------------
local function word()
  local m = L.Mine()
  local out, plain = { "LOOK", 1, m.title == false and 0 or 1, m.percent == true and 1 or 0 }, m.title ~= false and m.percent ~= true
  for i, row in ipairs(L.ROWS) do
    local n = L.Wears(me(), row.key)
    out[i + 4] = n                                         -- (the rows last: one more of them moves nothing)
    if n > 1 then plain = false end
  end
  return out, plain
end

--- To the group: what I wear. Somebody who never wore anything says nothing.
function L.Tell()
  if not K.Channel() then return end
  local w, plain = word()
  if plain and not L.told then return end
  local left = L.told and L.told + L.PACE - now() or 0
  if left > 0 then                                       -- a moment ago already: once, when it is time, whatever is worn then
    if not L.soon then L.soon = true K.After(left + 0.1, function() L.soon = nil L.Tell() end) end
    return
  end
  L.told = now()
  L.heard = R.Roster()
  Comm.Send(unpack(w))
end

--- You sat down: said to the group when somebody is here who has not heard it.
function L.Seat()
  local on = Game.state == "JOIN" and Game.Seated()
  if on == (L.sat or false) then return end
  L.sat = on
  if not on then return end
  for name in pairs(R.Roster()) do if not L.heard[name] and name ~= me() then return L.Tell() end end
end

--- Somebody opened their window and said hello. Not all twenty at once.
function L.Hello(who)
  local _, plain = word()
  if plain or L.late[who] then return end
  L.late[who] = true
  K.After(math.random() * L.WAIT, function()
    L.late[who] = nil
    if K.InGroup(who) then Comm.SendTo(who, unpack((word()))) end
  end)
end

local function paintSoon()
  if L.paint then return end
  L.paint = true
  K.After(0.3, function() L.paint = nil if L.Mine().others ~= false and R.Shown() then R.Paint() end end)
end

--- Heard: somebody in the group (Game.OnComm asked) says what they wear. A number that is not in the list is the plain one. Once in five
--- seconds a person: the last word counts, when its time has come.
function L.OnComm(who, parts)
  local said = {}
  for i, row in ipairs(L.ROWS) do
    local n = (parts[i + 4] or ""):match("^%d%d?$")
    n = tonumber(n) or 1
    said[row.key] = row.list[n] and n or 1
  end
  said.title, said.percent = parts[3] ~= "0", parts[4] == "1"
  local was = L.of[who]
  if was and now() - was.at < L.CALM then
    if not was.next then K.After(L.CALM - (now() - was.at) + 0.1, function()
      local o = L.of[who]
      if o == was and o.next then local n = o.next n.at = now() L.of[who] = n paintSoon() end
    end) end
    was.next = said
    return
  end
  said.at = now()
  L.of[who] = said
  paintSoon()
end

--- Alone again: nobody has heard anything, nobody wears anything.
function L.Roster()
  if K.Channel() then return end
  L.of, L.heard, L.told = {}, {}, nil
end

local refresh = UI.Refresh
function UI:Refresh(...)
  L.Seat()
  return refresh(self, ...)
end

--------------------------------------------------------------------
-- THE PAGE: you in 3D on the left, as the others see you; what there is on the right
--------------------------------------------------------------------
L.SEE, L.PITCH, L.FOV = 3.1, 0.22, 0.4         -- how much is seen, top to bottom (yards); the camera
local function words(parent, size, name, how) return T.Glass.Text(parent, size, name or "ink", { how = how, night = true }) end

L.SWITCHES = {
  { word = "My title", tip = "Lucky, Golden Hand, The House. By your name, at 10, 50 and 100 wins: a table for 100 counts as two, over 150 as three. Whoever saw your rounds sees it",
    get = function() return L.Mine().title ~= false end, set = function(on) if on then L.Mine().title = nil else L.Mine().title = false end L.Tell() R.Paint() end },
  { word = "My win %", tip = "Of the rounds you won or paid. By your name, from ten such rounds on, and only if you want it",
    get = function() return L.Mine().percent == true end, set = function(on) L.Mine().percent = on and true or nil L.Tell() R.Paint() end },
  { word = "What others wear", tip = "Off: everybody has the plain things. Only on your screen",
    get = function() return L.Mine().others ~= false end, set = function(on) if on then L.Mine().others = nil else L.Mine().others = false end R.Paint() end },
}

--- One square: its picture, its name, and what is missing while it is not yours.
local function square(f, row, i)
  local o = row.list[i]
  local b = T.Glass.Key(f, { w = 70, h = 52, word = "", night = true, fn = function() L.Press(row, i) end })
  b.row, b.i, b.o = row, i, o
  b.inner = T.Glass.Wear(T.Glass.Rounded(b, "BACKGROUND", T.Glass.RADIUS.key - 2, 2, 2), "ground", "card", 1, true)
  if o.art then
    b.pic = b:CreateTexture(nil, "ARTWORK")
    b.pic:SetTexture(R.ART .. o.art)
  elseif row.key == "die" then
    b.pic = b:CreateTexture(nil, "ARTWORK")
    b.pic:SetTexture(R.ART .. "die")
    b.pic:SetVertexColor(R.CREAM[1], R.CREAM[2], R.CREAM[3], 1)
  end
  b.name = words(b, 11, "ink", "CENTER")
  b.name:SetText(o.word)
  b.left = words(b, 11, "dim", "CENTER")
  b:HookScript("OnEnter", function() L.over = b L.PaintLine() end)
  b:HookScript("OnLeave", function() if L.over == b then L.over = nil L.PaintLine() end end)
  return b
end

function L.Press(row, i)
  L.pressed = row.list[i]
  if L.Wear(row.key, i) then
    if row.key == "move" then L.Act(row.list[i].anim) elseif row.key == "portal" then L.Gate() end
  end
  L.PaintLine()
end

function L.Act(anim)
  local a = L.sc and L.sc.byKey.me
  if not a then return end
  T.Scene.Anim(a, anim)
  L.acts = (L.acts or 0) + 1
  local n = L.acts
  K.After(4, function() if L.acts == n and L.sc.byKey.me then T.Scene.Anim(L.sc.byKey.me, ANIM.stand) end end)
end

--- Your portal opens behind you and shuts.
--- How wide the portal may be: from you to the nearer of the window's edge and the rows' names.
L.UNDER = 44                                               -- where your name and the title under it end
function L.GateRoom() return 2 * (math.min(L.spot[1], (L.rowsAt or 1000) - L.spot[1]) - 6) end
function L.Gate()
  local x, y, yard = L.spot[1], L.spot[2], L.spot[3]
  local most = math.min(3 * yard, 2 * (y - 1.05 * yard - L.UNDER))      -- (never over your name: seen 1 Jan 2027)
  R.Move("looksgate", 2.2, function(k)
    if k >= 1 then return L.gate:Hide() end
    local open = math.min(1, k / 0.2, (1 - k) / 0.2)
    local s = math.max(1, most * open * (2 - open))
    L.gate:SetSize(math.min(s, L.GateRoom()), s)           -- (as tall as you, and no wider than the place beside the rows)
    L.gate:ClearAllPoints()
    L.gate:SetPoint("CENTER", L.f, "TOPLEFT", x, -(y - 1.05 * yard))
    if L.gate.SetRotation then L.gate:SetRotation(s <= L.GateRoom() and -k * 9 or 0) end      -- (round it turns; an oval stands)
    L.gate:Show()
  end, nil, true)
end

function L.Build()
  if L.f then return L.f end
  local f = CreateFrame("Frame", nil, R.room)
  L.f = f
  f:Hide()
  f:SetAllPoints(R.room)
  f:SetFrameLevel((R.room:GetFrameLevel() or 1) + 40)
  f:EnableMouse(true)
  f.ground = f:CreateTexture(nil, "BACKGROUND")
  f.ground:SetAllPoints(f)
  T.Glass.Wear(f.ground, "ground", "ground", 1, true)
  L.light = f:CreateTexture(nil, "BORDER", nil, 1)
  L.gate = f:CreateTexture(nil, "BORDER", nil, 2)
  L.gate:Hide()
  L.stage = CreateFrame("Frame", nil, f)
  L.stage:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  L.stage:SetPoint("BOTTOM", f, "BOTTOM", 0, 0)
  L.stage:SetFrameLevel(f:GetFrameLevel() + 1)
  L.sc = T.Scene and T.Scene.New(L.stage, { pitch = L.PITCH, fov = L.FOV, max = 2 }) or nil
  local over = CreateFrame("Frame", nil, f)
  over:SetAllPoints(f)
  over:SetFrameLevel(f:GetFrameLevel() + 6)
  L.die = R.Die(over)
  L.name = words(over, 13, "ink", "CENTER")
  L.name:SetWordWrap(true)                                 -- (two lines: see `name` in Room.lua)
  L.heads, L.squares = {}, {}
  for r, row in ipairs(L.ROWS) do
    L.heads[r] = words(over, 12, "gold", "LEFT")
    L.heads[r]:SetText(row.word)
    L.squares[r] = {}
    for i in ipairs(row.list) do L.squares[r][i] = square(over, row, i) end
  end
  L.line = words(over, 12, "ink", "LEFT")
  L.rule = words(over, 11, "dim", "LEFT")
  L.switches = {}
  for i, s in ipairs(L.SWITCHES) do L.switches[i] = R.Switch(over, s) end
  return f
end

--- The line under the squares: what the one under the mouse (or the last one pressed) is, or how far you are.
function L.PaintLine()
  if not L.f then return end
  local o = L.over and L.over.o or L.pressed
  local have = L.Have()
  if o then
    local _, missing = L.Missing(o, have)
    local say = (o.say or o.word):gsub("^the ", ""):gsub("^%l", string.upper)
    L.line:SetText(missing and say .. ": " .. missing or say .. ": " .. (o.what or "yours"))
  else L.line:SetText(("So far: %d different %s, %d %s"):format(have.people, have.people == 1 and "person" or "people", have.nights, have.nights == 1 and "day" or "days")) end
end

--- Your title and your win %, as your own books have them.
function L.Books()
  local t, p, won, paid = G.Titles.Title(me()), G.Titles.Percent(me())
  local have, nxt = G.Titles.Have(me()), nil
  for i = #G.Titles.LIST, 1, -1 do if not need(G.Titles.LIST[i], have) then nxt = G.Titles.LIST[i] end end
  local a = (t and t.word .. ". " or "") .. (nxt and ("%s: %s"):format(nxt.word, (select(2, L.Missing(nxt, L.Have())))) or "")
  return a .. (p and (".  %d%% won"):format(p) or (".  %d won, %d paid"):format(won, paid))
end

function L.Paint(w, h)
  if not L.On() then if L.f then L.f:Hide() end return end
  local f = L.Build()
  L.Mine().new = nil
  local n = #L.ROWS
  local sw = R.mid((w - 72 - 236) / 5, 64, 80)
  local left = w - 72 - 5 * sw - 8                          -- where the squares' words begin; you stand before that
  local foot = 64
  local rh = R.mid((h - foot - 10) / n, 46, 74)
  local have, mine = L.Have(), me()
  for r, row in ipairs(L.ROWS) do
    local y = 10 + (r - 1) * rh
    L.heads[r]:ClearAllPoints()
    L.heads[r]:SetPoint("LEFT", f, "TOPLEFT", left, -(y + (rh - 6) / 2))
    local on = L.Wears(mine, row.key)
    for i, b in ipairs(L.squares[r]) do
      local o, short = b.o, L.Missing(b.o, have)
      b:SetSize(sw - 5, rh - 6)
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", f, "TOPLEFT", left + 72 + (i - 1) * sw, -y)
      R.PaintKey(b, i == on)                                 -- the one you wear: a gold edge (gold all behind it would change what it looks like)
      if i == on then b.inner:Fit() b.inner:Show() else b.inner:Hide() end
      T.Glass.Wear(b.name, "ink", i == on and "gold" or short and "dim" or "ink", nil, true)
      b.left:SetText(short or "")
      local low = short and 15 or 2
      b.left:ClearAllPoints() b.left:SetPoint("BOTTOM", b, "BOTTOM", 0, 2)
      b.name:ClearAllPoints()
      if b.pic then
        b.name:SetPoint("BOTTOM", b, "BOTTOM", 0, low)
        local free = rh - 6 - low - 15
        local wide = (row.key == "light") and math.min(sw - 14, free * 2) or free
        b.pic:SetSize(wide, free)
        b.pic:ClearAllPoints() b.pic:SetPoint("TOP", b, "TOP", 0, -3)
        local c = o.rgb
        if c then b.pic:SetVertexColor(c[1], c[2], c[3], 1) end
        b.pic:SetAlpha(short and 0.45 or 1)
      else b.name:SetPoint("CENTER", b, "CENTER", 0, short and 7 or 0) end
    end
  end
  local y = 10 + n * rh
  L.line:ClearAllPoints() L.line:SetPoint("TOPLEFT", f, "TOPLEFT", left, -(y + 2))
  L.rule:ClearAllPoints() L.rule:SetPoint("TOPLEFT", f, "TOPLEFT", left, -(y + 19))
  L.rule:SetText(L.Books())
  L.PaintLine()
  local x = left - 4
  for _, s in ipairs(L.switches) do s:ClearAllPoints() s:SetPoint("TOPLEFT", f, "TOPLEFT", x, -(y + 36)) s:Paint() x = x + s:GetWidth() + 8 end
  f:Show()
  L.rowsAt = left
  L.PaintMe(math.max(80, left - 10), h)
end

--- You, with everything on.
function L.PaintMe(w, h)
  L.stage:SetWidth(w)
  local mine = me()
  local yard = h / L.SEE
  local x, y = w / 2, h * 0.5 + yard * (L.SEE / 2 - 0.62)           -- where your feet are
  L.spot = { x, y, yard }
  local light = L.Look(mine, "light")
  R.PaintLight(L.light, light, yard * 2.5, yard * 0.66)
  L.light:ClearAllPoints() L.light:SetPoint("CENTER", L.f, "TOPLEFT", x, -y)
  local gate = L.Look(mine, "portal")
  L.gate:SetTexture(R.ART .. gate.art)
  local c = gate.rgb or { 1, 1, 1, 1 }
  L.gate:SetVertexColor(c[1], c[2], c[3], c[4])
  R.DressDie(L.die, L.Look(mine, "die"), 76, 42)
  L.die:ClearAllPoints() L.die:SetPoint("CENTER", L.f, "TOPLEFT", x + yard * 0.62, -(y + 4))
  L.die:Show()
  -- your name as the others read it
  local crown, title = L.Look(mine, "head"), G.Titles.Shown(mine)
  L.name:SetText(R.NameLine({ word = R.First(mine), crown = crown.art and crown, title = title, coins = title ~= nil, percent = G.Titles.ShownPercent(mine) }, 1))
  L.name:ClearAllPoints() L.name:SetPoint("TOP", L.f, "TOPLEFT", x, -10)
  local SC = T.Scene
  if not L.sc then return end
  if not L.camOf or L.camOf[1] ~= w or L.camOf[2] ~= h then
    L.camOf = { w, h }
    local cam = L.sc.cam
    cam.dist, cam.tx, cam.ty, cam.tz = L.SEE / (2 * math.tan(L.FOV / 2)), 0, 0, L.SEE / 2 - 0.62
    SC.Camera(L.sc)
  end
  SC.Begin(L.sc)
  local a = SC.Take(L.sc, "me")
  if a then
    R.Dress(a, G.Duel.Person(mine))
    local p = G.Duel.Person(mine)
    local k, _, there = R.Fit(a, p.race)
    if not there then R.Later() end
    SC.Place(L.sc, a, 0, 0, 0, math.pi - 0.18, k)
    SC.Anim(a, a.scAnim or ANIM.stand)
  end
  SC.End(L.sc)
end

function L.On() return R.tab == "LOOKS" end
--- The word Looks at the top, `/bisgamba looks`: there, and away again to the page you were on.
function L.Toggle(want)
  local on = L.On() and R.f and R.f:IsShown() and true or false
  if want == nil then want = not on end
  if want == on then return end
  if want then
    R.back, L.small = R.tabs and R.tabs[R.tab] and R.tab or R.back or "TABLE", db().small
    R.tab, L.pressed = "LOOKS", nil
    if db().small then R.Small(false) else R.Show() end
  else
    R.tab = R.back or "TABLE"
    if L.small then L.small = nil R.Small(true) else R.Paint() end
  end
end
