--[[
  BiS Gamba :: Duel.lua - THE DEATHROLL, FACE TO FACE: a page of the Gamba window (Room.lua).

  Arn, 31 Dec 2026: "we take off teams and remake deathroll too" - and on the sketch
  (https://claude.ai/artifact/1i8zB81zG2kVeCPUQzMSk4): "face to face, if people have the window open they can spectate".

  Both of them big, from the waist up, one left, one right, turned toward each other. Whoever has to roll is lit, the
  other one goes dark. Between them the number: what has to be rolled now, running down to the next one. Under it every
  roll so far. Before a game the right half is the people in your group, the middle is the gold.

  WATCHING: a duel in your group reaches every Gamba (D.Live, one message a roll). With the window open and no round going
  the page turns to it by itself; during a round its word at the foot turns gold, nothing is taken from you.

  The rules, the chat and the money are Deathroll.lua's. Nothing here rolls, books or says anything of its own.
]]
local G = BiSGamba
local K, R, D, Game = G.Kit, G.Room, G.Deathroll, G.Game
local ANIM = G.ANIM
local T = BiSTheme

local V = { chips = {}, rows = {} }
G.Duel = V
R.DUEL = "DEATHROLL"                    -- the page's name at the foot

V.FOV, V.PITCH = 0.5, 0.04
V.HIGH = 2.4                            -- as tall as everybody is drawn here (yards): a duel is eye to eye
V.SEE = 1.9                             -- how much of them is seen, top to bottom (yards)
V.ASIDE = 1.08                          -- how far from the middle they stand
V.TURN = 0.5                            -- how far they turn toward each other
V.ROW = 32
V.STALE = 300                           -- a duel nobody has heard of for so long is over

local function me() return K.MyName() end
local function mid(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function call(o, m, ...) if o and o[m] then return pcall(o[m], o, ...) end return false end
local function first(name) return (K.Bare(name):match("^%S+")) or name end
local function own(o) T.Glass.worn[o] = nil return o end
local function words(parent, size, name, how) return T.Glass.Text(parent, size, name or "ink", { how = how, night = true }) end

--------------------------------------------------------------------
-- what is going on, in plain facts
--------------------------------------------------------------------

--- The duel somebody else has, while there is news of it.
function V.Watch()
  local w = D.watch
  if w and GetTime() - w.heard < V.STALE then return w end
end
--- The one this page shows: yours before anybody else's. nil = nobody plays (or you are picking your own).
function V.Game() return D.game or (not V.own and V.Watch()) or nil end
--- Somebody plays right now.
function V.Live()
  local g = D.game or V.Watch()
  return g ~= nil and g.state ~= "DONE"
end
--- Left and right: you left when you play, the challenger left when you watch.
function V.Sides(g)
  if not g then return me(), D.pick end
  if g.watch then return g.first, g.foe end
  return me(), g.foe
end
function V.Number(g)
  if not g then return nil end
  local last = g.rolls[#g.rolls]
  return last and last.roll or g.start
end
function V.Stake(g) return g.wager > 0 and K.Gold(g.wager) or "for fun" end

--- The line under the number.
function V.Sub(g)
  local mine = me()
  if g.state == "ASKED" then return g.chat and first(g.foe) .. " has to type 1" or "waiting for " .. first(g.foe) end
  if g.state == "INVITED" then return first(g.foe) .. " challenges you" end
  if g.state == "PLAY" then return g.turn == mine and "your roll" or first(g.turn) .. " rolls" end
  if g.wager == 0 then return (g.loser == mine and "you" or first(g.loser)) .. " rolled the 1" end
  if V.Paid(g) then return "paid" end
  return ("%s %s %s"):format(g.loser == mine and "you pay" or first(g.loser) .. " pays", g.winner == mine and "you" or first(g.winner), K.Gold(g.wager))
end
--- Settled, as far as our own book knows: a duel we only watched is not in it.
function V.Paid(g) return not g.watch and g.state == "DONE" and g.wager > 0 and R.Debt(g.loser, g.winner) == nil end

--- The line at the top of the window.
function V.Line()
  local g = V.Game()
  if not g then return nil end
  if g.watch then return { first(g.first) .. " against " .. first(g.foe) .. ", ", { V.Stake(g), "gold" } } end
  return { "against " .. first(g.foe) .. ", ", { V.Stake(g), "gold" } }
end

function V.Ask(foe, start, wager)
  V.own = nil
  local ok, why = D.Challenge(foe, start, wager)
  if not ok then R.Say(why:gsub("^%l", string.upper), "warn") end
  R.Paint()
  return ok
end

--- THE GOLD KEY on this page.
function V.Next()
  local g, mine = V.Game(), me()
  if not g then
    if not D.pick then return "Pick somebody", false end
    if not V.gold and not V.fun then return "Pick the gold", false end
    local n = V.gold or 100
    return "Challenge " .. first(D.pick), true, function() V.Ask(D.pick, n, V.fun and 0 or n) end
  end
  if g.watch then
    if g.state == "DONE" then return "Your own", true, V.Own end
    return g.state == "PLAY" and first(g.turn) .. " rolls" or "Waiting for " .. first(g.foe), false
  end
  if g.state == "ASKED" then return "Waiting for " .. first(g.foe), false end
  if g.state == "INVITED" then return "Accept, " .. V.Stake(g), true, function() D.Answer(true) end end
  if g.state == "PLAY" then
    if g.turn ~= mine then return first(g.turn) .. " rolls", false end
    return "Roll " .. g.max, not g.rolled, function() D.Roll() end
  end
  local d = g.loser == mine and R.Debt(mine, g.winner)
  if d then return ("Pay %s %s"):format(first(d.to), K.Gold(d.amount)), true, function() G.Trade.Pay(d.to) end end
  return "Again", true, function() V.Ask(g.foe, g.start, g.wager) end
end

--- A duel of your own: the list and the gold, also while somebody else plays.
function V.Own()
  V.own, D.pick = true, nil
  R.Paint()
end
function V.More()
  local g, out = V.Game(), {}
  local function add(word, tip, fn) out[#out + 1] = { word = word, tip = tip, fn = fn } end
  if not g then
    if D.pick then add("Somebody else", "Back to the list", function() D.pick = nil R.Paint() end) end
    if V.Live() then add("Watch", "The deathroll that is going on", function() V.own = nil R.Paint() end) end
  elseif g.watch then
    if g.state ~= "DONE" then add("Your own", "Challenge somebody yourself", V.Own) end
  elseif g.state == "ASKED" then add("Take it back", "No deathroll", function() D.TakeBack() end)
  elseif g.state == "INVITED" then add("Decline", "No deathroll, nobody owes anything", function() D.Answer(false) end)
  elseif g.state == "PLAY" then
    if D.CanStop() then add("Call it off", first(g.foe) .. " has not rolled for a minute. Nobody owes anything", function() D.Stop() end) end
  else add("Somebody else", "Back to the list", function() D.game = nil V.Own() end) end
  return out
end

--------------------------------------------------------------------
-- the page
--------------------------------------------------------------------
function V.Build()
  if V.f then return V.f end
  local GL = T.Glass
  local room = R.room
  local f = CreateFrame("Frame", nil, room)
  V.f = f
  f:Hide()
  f:SetAllPoints(room)
  f:SetFrameLevel(room:GetFrameLevel() + 22)
  f:EnableMouse(true)
  local function pic(layer, sub)
    local t = f:CreateTexture(nil, layer, nil, sub)
    return t
  end
  V.floor = pic("BACKGROUND", 0)
  V.floor:SetAllPoints(f)
  V.floor:SetColorTexture(0.055, 0.043, 0.035, 1)   -- art
  V.warm = pic("BORDER", 0)
  V.warm:SetTexture(R.ART .. "glow")
  V.warm:SetVertexColor(0.42, 0.28, 0.16, 0.5)   -- art
  V.lit = pic("BORDER", 1)
  V.lit:SetTexture(R.ART .. "glow")
  V.lit:SetVertexColor(1, 0.72, 0.28, 0.6)   -- art
  V.stage = CreateFrame("Frame", nil, f)
  V.stage:SetAllPoints(f)
  V.stage:SetFrameLevel(f:GetFrameLevel() + 1)
  V.sc = T.Scene and T.Scene.New(V.stage, { pitch = V.PITCH, fov = V.FOV, max = 6 }) or nil
  local over = CreateFrame("Frame", nil, f)
  V.over = over
  over:SetAllPoints(f)
  over:SetFrameLevel(f:GetFrameLevel() + 8)
  local function dark(s) if s.SetShadowOffset then s:SetShadowOffset(1, -1) s:SetShadowColor(0, 0, 0, 1) end return s end
  V.spot = CreateFrame("Frame", nil, over)               -- where the number stands; what grows hangs in its middle, or it would wander
  V.spot:SetSize(10, 10)
  V.hold = CreateFrame("Frame", nil, V.spot)
  V.hold:SetSize(10, 10)
  V.hold:SetPoint("CENTER", V.spot, "CENTER", 0, 0)
  V.big = dark(words(V.hold, 64, "gold", "CENTER"))
  V.big:SetPoint("CENTER", V.hold, "CENTER", 0, 0)
  V.sub = dark(words(over, 17, "ink", "CENTER"))
  V.names = { dark(words(over, 16, "ink", "CENTER")), dark(words(over, 16, "ink", "CENTER")) }

  -- before a game: the gold in the middle, the people on the right
  local pick = CreateFrame("Frame", nil, over)
  V.pick = pick
  pick:SetAllPoints(over)
  V.ask = dark(words(pick, 16, "ink", "CENTER"))
  V.ask:SetPoint("CENTER", pick, "CENTER", 0, 104)
  V.ask:SetText("How much?")
  V.bets = {}
  for i, v in ipairs({ 50, 100, 500, 1000 }) do
    local b = GL.Key(pick, { w = 84, h = 46, size = 16, word = K.Gold(v), night = true, tip = { K.Gold(v), "The rolls start at " .. v },
      fn = function() V.box:ClearFocus() V.gold = v R.Paint() end })
    b:SetPoint("CENTER", pick, "CENTER", (i % 2 == 1) and -46 or 46, i <= 2 and 64 or 12)
    b.v = v
    V.bets[i] = b
  end
  local function edit(w, numeric, cap)
    local hold = CreateFrame("Frame", nil, pick)
    hold:SetSize(w, 46)
    hold.edge = GL.Rounded(hold, "BACKGROUND", GL.RADIUS.key, 0, 0)
    hold.ground = GL.Wear(GL.Rounded(hold, "BACKGROUND", GL.RADIUS.key, 1.5, 1), "ground", "ground", 1, true)
    hold.cap = words(hold, 11, "dim", "CENTER")
    hold.cap:SetPoint("TOP", hold, "TOP", 0, -5)
    hold.cap:SetText(cap)
    local box = CreateFrame("EditBox", nil, hold)
    box:SetPoint("BOTTOMLEFT", hold, "BOTTOMLEFT", 6, 4)
    box:SetSize(w - 12, 24)
    box:SetAutoFocus(false)
    if numeric then box:SetNumeric(true) box:SetMaxLetters(6) else box:SetMaxLetters(40) end
    box:SetJustifyH("CENTER")
    box:SetFont(GL.FONT, 15, "")
    box:SetTextColor(1, 1, 1)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() end)
    return hold, box
  end
  V.other, V.box = edit(84, true, "OTHER")
  V.other:SetPoint("CENTER", pick, "CENTER", -46, -40)
  V.box:SetScript("OnEditFocusLost", function()
    local v = tonumber(V.box:GetText())
    if v and v >= 2 then V.gold = math.min(v, D.MAX_WAGER) end
    R.Paint()
  end)
  V.free = GL.Key(pick, { w = 84, h = 46, size = 14, word = "For fun", night = true, tip = { "For fun", "Nobody owes anything" }, fn = function() V.fun = not V.fun or nil R.Paint() end })
  V.free:SetPoint("CENTER", pick, "CENTER", 46, -40)

  local list = CreateFrame("Frame", nil, pick)
  V.list = list
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(_, d) V.scroll = math.max(0, (V.scroll or 0) - d * 2) R.Paint() end)
  list.head = words(list, 14, "ink", "LEFT")
  list.head:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -4)
  list.head:SetText("Against whom?")
  V.mate, V.who = edit(200, false, "A GUILDMATE'S WHOLE NAME")
  V.mate:SetParent(list)
  V.mate:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", 0, 0)
  V.mate:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", 0, 0)
  V.who:SetScript("OnEditFocusLost", function()
    local n = V.who:GetText() or ""
    if n:find("%S") then
      n = K.Canon(K.Bare((n:gsub("^%s+", ""):gsub("%s+$", ""))))
      if D.CanReach(n) then D.pick = n V.who:SetText("") else R.Say("Nobody of that name in your group or guild", "warn") end
    end
    R.Paint()
  end)
  return f
end

local function put(t, x, y, w, h)
  if w then t:SetSize(w, h) end
  t:ClearAllPoints()
  t:SetPoint("CENTER", V.f, "TOPLEFT", x, -y)
end

--- Who somebody is, as far as the client says (Studio's made-up people stand in D.looks).
function V.Person(name)
  local p = D.looks and D.looks[name]
  if p then return p end
  p = { name = name }
  local u = (R.who or {})[name]
  if u then
    local _, class = UnitClass(u)
    local _, race = UnitRace(u)
    p.class, p.race, p.sex = class, race, UnitSex(u)
  end
  return p
end

--- One of the two: dressed, as tall as the other, turned toward the middle, dark while it is not their roll.
function V.Stand(name, side, dark, pose)
  local SC = T.Scene
  local a = SC.Take(V.sc, name)
  if not a then return end
  R.Dress(a, V.Person(name))
  if a.rmOf ~= a.scDress then a.rmOf, a.rmTall = a.scDress, nil end
  if not a.rmTall and (a.scScale or 1) == 1 then
    local _, _, _, _, _, z2 = SC.Box(a)
    a.rmTall = z2
  end
  if not a.rmTall then R.Later() end
  a.duScale = a.rmTall and mid(V.HIGH / a.rmTall, 0.6, 1.9) or 1
  SC.Place(V.sc, a, 0, side * V.ASIDE, 0, math.atan2(-side * V.TURN, -1), a.duScale)
  call(a, "SetAlpha", dark and 0.34 or 1)
  SC.Anim(a, pose or ANIM.stand)
  return a
end

function V.Camera(w, h)
  if V.camOf and V.camOf[1] == w and V.camOf[2] == h then return end
  V.camOf = { w, h }
  local see = math.max(V.SEE, 3.15 * h / w)
  local c = V.sc.cam
  c.dist, c.tx, c.ty, c.tz = see / (2 * math.tan(V.FOV / 2)), 0, 0, V.HIGH + 0.2 - see / 2
  T.Scene.Camera(V.sc)
end

--- The number runs down to what was rolled: fast first, then slower (a third of it is gone in every step alike).
function V.Count(g, value)
  local key = g.id .. ":" .. #g.rolls
  local red = g.state == "DONE"
  local function show(v, done)
    V.big:SetText(tostring(v))
    if red and done then local r, gg, b = T.Glass.rgb("warn", true) own(V.big):SetTextColor(r, gg, b)
    else T.Glass.Wear(V.big, "ink", "gold", nil, true) end
  end
  if V.counted == key then if not R.moves.count then show(value, true) end return end
  local from = V.counted and V.counted:match("^(.*):%d+$") == g.id and V.value or nil
  V.counted, V.value = key, value
  R.moves.count = nil                                    -- one still running down in the last game says nothing here
  if not from or from == value then V.hold:SetScale(1) return show(value, true) end
  local a, b = math.log(from), math.log(value)
  R.Move("count", 0.7, function(k)
    if k >= 1 then V.hold:SetScale(1) return show(value, true) end
    V.hold:SetScale(1 + 0.25 * (1 - k))
    show(math.floor(math.exp(a + (b - a) * k) + 0.5))
  end)
end

local function chip(i)
  local c = V.chips[i]
  if not c then
    c = CreateFrame("Frame", nil, V.over)
    c.ground = T.Glass.Wear(T.Glass.Rounded(c, "BACKGROUND", 6, 0, 0), "ground", "card", 0.9, true)
    c.n = words(c, 13, "ink", "CENTER")
    c.n:SetPoint("CENTER", c, "CENTER", 0, 0)
    V.chips[i] = c
  end
  return c
end

--- Every roll so far, in rows as wide as the middle: the left one's gold, the right one's plain, the 1 red.
function V.Chips(g, left, w, y)
  local n, x, line = 0, 0, {}
  local wide = w * 0.34
  local from = math.max(1, #g.rolls - 11)
  local function flush()
    local at = w / 2 - (x - 5) / 2
    for _, c in ipairs(line) do put(c, at + c.w / 2, y, c.w, 22) at = at + c.w + 5 end
    line, x, y = {}, 0, y + 27
  end
  for i = from, #g.rolls do
    local r = g.rolls[i]
    n = n + 1
    local c = chip(n)
    c.n:SetText(tostring(r.roll))
    c.w = 16 + 8 * #tostring(r.roll)
    T.Glass.Wear(c.n, "ink", r.roll == 1 and "warn" or r.who == left and "gold" or "ink", nil, true)
    if x + c.w > wide then flush() end
    line[#line + 1], x = c, x + c.w + 5
    c:Show()
  end
  if #line > 0 then flush() end
  for i = n + 1, #V.chips do V.chips[i]:Hide() end
end

local function gold(b, on)                               -- the picked one is gold, as at the table
  if on then R.PaintKey(b, true) else R.PaintKey(b, false) end
end

function V.PaintPick(w, h)
  local hit = false
  for _, b in ipairs(V.bets) do hit = hit or b.v == V.gold gold(b, b.v == V.gold) end
  gold(V.free, V.fun)
  if not (V.box.HasFocus and V.box:HasFocus()) then V.box:SetText(V.gold and not hit and tostring(V.gold) or "") end
  for hold, e in pairs({ [V.other] = V.gold and not hit and R.GOLD or R.Edge(), [V.mate] = R.Edge() }) do
    own(hold.edge):SetColorTexture(e[1], e[2], e[3], 1)
  end
  if D.pick then V.list:Hide() return end
  local lw = math.min(230, w * 0.31)
  V.list:SetSize(lw, h - 24)
  put(V.list, w - lw / 2 - 12, h / 2)
  local people = D.People()
  local fit = mid(math.floor((h - 24 - 26 - 54) / V.ROW), 1, 12)
  V.scroll = mid(V.scroll or 0, 0, math.max(0, #people - fit))
  for i = 1, math.max(fit, #V.rows) do
    local p = i <= fit and people[i + V.scroll] or nil
    local b = V.rows[i]
    if p and not b then
      b = T.Glass.Key(V.list, { w = lw, h = V.ROW - 4, size = 13, word = "", night = true, fn = function(self) if self.person then D.pick = self.person R.Paint() end end })
      b:SetPoint("TOPLEFT", V.list, "TOPLEFT", 0, -26 - (i - 1) * V.ROW)
      V.rows[i] = b
    end
    if p then
      b.person = p.online and p.name or nil
      b:SetWidth(lw)
      b:Say(p.online and p.name or p.name .. " (offline)")
      if p.online then own(b.word):SetTextColor(K.ClassRGB(p.class)) else T.Glass.Wear(b.word, "ink", "dim", nil, true) end
      b:Show()
    elseif b then b:Hide() end
  end
  V.list.head:SetText(#people == 0 and "Nobody in your group" or "Against whom?")
  V.list:Show()
end

function V.Paint(w, h)
  V.Build()
  local SC = T.Scene
  local g, mine = V.Game(), me()
  local left, right = V.Sides(g)
  V.f:Show()
  put(V.warm, w / 2, h * 0.45, w * 1.1, h * 1.3)
  local done = g and g.state == "DONE"
  local on = g and (g.state == "PLAY" and g.turn or done and g.winner) or nil
  if on then
    put(V.lit, on == left and w * 0.16 or w * 0.84, h * 0.5, w * 0.62, h * 1.25)
    V.lit:Show()
  else V.lit:Hide() end
  if V.sc then
    if V.sc.off then V.sc.off = nil SC.Guard(V.sc) end
    V.Camera(w, h)
    SC.Begin(V.sc)
    local cheer = done and GetTime() - (g.over or 0) < 8
    for i, name in ipairs({ left, right }) do
      V.Stand(name, i == 1 and 1 or -1, on ~= nil and name ~= on, cheer and (name == g.winner and ANIM.cheer or ANIM.cry) or nil)
    end
    SC.End(V.sc)
    if cheer and not g.cheered then g.cheered = true K.After(8.1, function() R.Paint() end) end    -- then they stand again
  end
  for i, name in ipairs({ left, right or false }) do
    local s = V.names[i]
    if name then
      s:SetText(name == mine and "You" or name)
      local r, gg, b = K.ClassRGB(V.Person(name).class)
      if name == mine then r, gg, b = 1, 0.87, 0.5 end   -- art
      own(s):SetTextColor(r, gg, b)
      put(s, i == 1 and w * 0.17 or w * 0.83, 18)
      s:Show()
    else s:Hide() end
  end
  if g then
    V.pick:Hide()
    put(V.spot, w / 2, h * 0.36)
    put(V.sub, w / 2, h * 0.36 + 50)
    if g.state == "ASKED" or g.state == "INVITED" then
      V.counted, R.moves.count = nil, nil
      V.hold:SetScale(1)
      V.big:SetText(g.wager > 0 and K.Gold(g.wager) or "fun")
      T.Glass.Wear(V.big, "ink", "gold", nil, true)
    else V.Count(g, V.Number(g)) end
    V.sub:SetText(V.Sub(g))
    V.spot:Show() V.sub:Show()
    V.Chips(g, left, w, h * 0.36 + 88)
  else
    V.spot:Hide() V.sub:Hide()
    for _, c in ipairs(V.chips) do c:Hide() end
    V.pick:Show()
    V.PaintPick(w, h)
  end
end

function V.Hide()
  if not V.f then return end
  V.f:Hide()
  if V.sc and not V.sc.off then V.sc.off = true T.Scene.Guard(V.sc) end
end

--- Something happened in a deathroll, yours or one we watch (D.Refresh): turn to the page when it may, and paint.
function V.Changed()
  local g = D.game or V.Watch()
  local key = g and g.id
  if key and key ~= V.seen then
    if not g.watch then V.own = nil R.tab = R.DUEL
    elseif R.tab ~= R.DUEL then
      V.own = nil
      if R.Shown() and R.tab == "TABLE" and not Game.Active() and not R.picking then R.tab = R.DUEL end
    end
  end
  V.seen = key
  R.Paint()
end

--- Opened by hand (/bisgamba dr, the right-click line, the phone, the key on the table): `name` already picked.
function V.Show(name)
  if name and name ~= "" and not D.Active() then
    D.game, D.pick = nil, name
  end
  if not D.Active() and not D.pick and UnitIsPlayer and UnitIsPlayer("target") then
    local t = K.Whole("target")
    if t and t ~= me() and K.InGroup(t) then D.pick = t end
  end
  if D.pick and not D.game then V.own = true end
  R.tab = R.DUEL
  R.Show()
end
function V.Toggle()
  if R.Shown() and R.tab == R.DUEL then R.Hide() else V.Show() end
end
