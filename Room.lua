--[[
  BiS Gamba :: Room.lua - THE ROOM: one round table seen from above, everybody at the round standing at it.

  Arn, 31 Dec 2026 (the sketch: https://claude.ai/artifact/6StUUNMYHM5XhEv4wwBpQ3):
    "the normal raid size is 20"                 up to 20 people stand at the table,
    "anyhting over 20 we go to cards"            more than that turns into cards by itself;
    "you need to type 1 to enter other wise people will see your roll and then wont join"
    "the chat serves as a record thats why"      the window says and types nothing of its own: every key here calls
                                                 the same Game function the chat and the slash commands do.

  ONE GOLD KEY = THE NEXT STEP (R.Next): open the table, call the rolls, roll, pay. What else is possible now stands
  beside it in plain keys (R.More): call the missing, end it, last call, sit out.
  A ROLL IS A DIE on the felt in front of whoever rolled. The best has gold light, the worst red. The gold in the
  middle grows with the gap between them and slides to the winner once it is paid.

  HOW IT IS DRAWN. Three layers in one frame: the floor and the table (pictures, dev/art.py) - the people (ONE
  ModelScene, the kit's Scene.lua: its lens is measured, never trusted) - dice, gold and words over them. Everything
  is placed through R.At, the scene's own camera in numbers, so a die lies where its player stands. A client with no
  ModelScene gets the cards.
  Nothing ticks unless something moves (R.Wake). The scene hides itself in a fight, and so does the window (db.combat).

  THE WINDOW FROM BEFORE IS STILL HERE: db.classic = true (options: "the window from before"). It goes only when Arn
  says so. The functions of UI this file stands in front of are at the foot, each asking R.On() first.
]]
local G = BiSGamba
local K, UI, Game, Ledger = G.Kit, G.UI, G.Game, G.Ledger
local ANIM = G.ANIM
local T = BiSTheme

local R = { dice = {}, names = {}, coins = {}, cards = {}, spots = {}, emotes = {}, lights = {}, tips = {}, tab = "TABLE" }
G.Room = R

R.W, R.H = 720, 504                     -- 1.43:1
R.STRIP = 24                              -- the switches, under the keys
R.FOOT = 52 + R.STRIP
R.CARDS_OVER = 20
R.ART = "Interface\\AddOns\\BiSGamba\\Art\\"
R.PITCH, R.FOV = 0.6, 0.35              -- looking down about 35 degrees, through a long lens: nobody at the back is small
-- up to n people: the ring they stand on (yards, across and deep) and how much room must be seen (yards, across and high)
R.TIERS = {
  { n = 5, a = 3.77, b = 3.16, w = 11.1, h = 6.5, z = 0.95 },   -- (z: how high the camera looks - room over the heads at the back)
  { n = 10, a = 5.05, b = 3.94, w = 12.8, h = 7.4, z = 0.66 },
  { n = 20, a = 5.5, b = 4.3, w = 13.4, h = 7.9, z = 0.76 },
}
R.TOP = 0.45                            -- the table's top over the floor (yards)
-- how tall they stand (yards): where a name goes
R.TALL = { Tauren = 2.55, Troll = 2.35, Orc = 2.15, Scourge = 1.95, Human = 2.0, NightElf = 2.35, Dwarf = 1.5, Gnome = 1.1 }
-- as tall as anybody stands here (yards): a bull Tauren is 3.4 with the horns, which hid the dice behind him and ran out at the top
R.MOST = 2.75
R.BETS = { 50, 100, 500, 1000 }
R.GOLD, R.RED, R.CREAM = { 1, 0.796, 0.247 }, { 0.88, 0.30, 0.20 }, { 0.961, 0.937, 0.863 }   -- art
R.DARK = { 0.11, 0.10, 0.07 }   -- art
R.MAXCOINS = 45
R.FLY, R.MOVE, R.SLIDE = 0.55, 0.35, 0.8   -- seconds: a die thrown, a person making room, the gold on its way

local function db() return K.DB() end
local function me() return K.MyName() end
local function now() return GetTime() end
local function mid(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function call(o, m, ...) if o and o[m] then return pcall(o[m], o, ...) end return false end
local function first(name) return (K.Bare(name):match("^%S+")) or name end

--- This window, or the one from before?
function R.On() return not db().classic and not R.lent and T ~= nil and T.Glass ~= nil end

--------------------------------------------------------------------
-- what is going on, in plain facts (no frame is asked here)
--------------------------------------------------------------------

--- Everybody in the round, you first when you are in it.
function R.People()
  local out, mine = {}, me()
  if Game.players[mine] then out[1] = Game.players[mine] end
  for _, name in ipairs(Game.order) do
    if name ~= mine and Game.players[name] then out[#out + 1] = Game.players[name] end
  end
  return out
end

function R.Cards(n) return n > R.CARDS_OVER or not R.sc end

--- The rolls so far, the best first. Somebody who never rolled counts as 0 once the round is over.
function R.Rolled()
  local out, worth = {}, Game.Worth
  for _, name in ipairs(Game.order) do
    local p = Game.players[name]
    if p and p.roll then out[#out + 1] = p end
  end
  table.sort(out, function(a, b)
    if a.roll ~= b.roll then return worth(a.roll) > worth(b.roll) end
    local x, y = worth(a.tieRoll) or -1, worth(b.tieRoll) or -1
    if x ~= y then return x > y end
    return a.name < b.name
  end)
  return out
end

--- Somebody else's game waits for your yes: the table shows THEIRS, not the question for a round of your own (1 Jan 2027).
function R.Offer() return not R.picking and G.Others.Asking() or nil end

--- Who is best and who is worst now, and the gold between them. When the round is settled the round itself says it.
function R.Ends()
  if R.Offer() then return nil end
  local r = Game.result
  if Game.state == "DONE" and r then return Game.players[r.winner], Game.players[r.loser], r.amount end
  local list = R.Rolled()
  if #list < 2 or list[1].roll == list[#list].roll then return nil end
  return list[1], list[#list], Game.Cost(list[1].roll, list[#list].roll)
end

--- What one still owes the other (Studio lends this door for its pretend rounds).
function R.Debt(from, to)
  for _, d in ipairs(db().debts) do if d.from == from and d.to == to then return d end end
end
--- The round is over and what it cost is paid.
function R.Paid()
  local r = Game.result
  return Game.state == "DONE" and r ~= nil and r.winner ~= nil and R.Debt(r.loser, r.winner) == nil
end

--- THE GOLD KEY: its word, whether it can be pressed, what it does.
--- Of a page (`page` = TABLE, DEATHROLL ...): the window asks for the one it shows, the phone and the others for theirs (Tell.lua).
function R.Next() return R.NextOf(R.tab) end
function R.NextOf(page)
  local s, mine = Game.state, me()
  if G.Trade.live then
    local who = K.TradePartner()
    local d = who and R.Debt(mine, who)
    if d then return "Put " .. K.Gold(d.amount) .. " in", true, function() G.Trade.Pay() end end
  end
  if page == "DEATHROLL" then return G.Duel.Next() end
  if G.Others.Asking() then return "Show it here", true, function() R.tab = "TABLE" G.Others.Take() end end
  if s == "JOIN" then
    if Game.IsHost() then
      return "Call the rolls", #Game.order >= 2, function() Game.StartRolls() end
    end
    if Game.Seated() then return "Waiting for the host", false end
    return "Join", true, function() Game.JoinMe() end
  end
  if s == "ROLL" or s == "TIE" then
    if Game.CanRoll() then return s == "TIE" and "Roll again" or "Roll", true, function() Game.RollMe() end end
    return #Game.Missing() == 0 and "Counting" or "Waiting for the rolls", false
  end
  local owes = Ledger.Owes(mine)
  local d = Game.result and R.Debt(mine, Game.result.winner) or owes[1]
  if d then return ("Pay %s %s"):format(first(d.to), K.Gold(d.amount)), true, function() G.Trade.Pay(d.to) end end
  if not (IsInGroup and IsInGroup()) then return "Join a group first", false end
  if R.picking or s == "IDLE" then return "Open the table", true, function() R.Open() end end
  return s == "DONE" and "Next round" or "Open a table", true, function() R.picking = true R.tab = "TABLE" R.Paint() end
end

--- What else can be done now, left of the gold key: { word, tip, fn, off }.
function R.More() return R.MoreOf(R.tab) end
function R.MoreOf(page)
  if page == "DEATHROLL" then return G.Duel.More() end
  local s, out = Game.state, {}
  local function add(word, tip, fn, off, small) out[#out + 1] = { word = word, tip = tip, fn = fn, off = off, small = small } end   -- small: on the one line too
  if s == "JOIN" then
    if Game.Seated() then add("Sit out", "Types -1 in the chat: out of this round", function() Game.JoinMe() end)
    elseif Game.IsHost() then add("Join", "Types 1 in the chat: you are in", function() Game.JoinMe() end) end
    if Game.IsHost() then
      local left, secs = Game.Countdown(), db().lastCall or 10
      add(left and ("Last call " .. math.ceil(left)) or "Last call", ("Tells the chat: %d seconds to type 1. Then the rolls start by themselves"):format(secs), function() Game.LastCall() end, left ~= nil, true)
      add("Call it off", "Nobody rolls, nobody owes anything", function() Game.End() end)
    end
  elseif (s == "ROLL" or s == "TIE") and Game.IsHost() then
    local n, rest = Game.Callable(), Game.CallRest()
    if n then add(rest and "Called" or ("Call the " .. n .. " missing"), "Names everybody who has not rolled, once, in the chat", function() Game.CallMissing() end, rest ~= nil, true) end
    add("End it", "Whoever has not rolled loses, and the chat says so", function() Game.End() end)
  elseif G.Others.Asking() then
    add("Not this one", "Their game stays in the chat, and you are not asked about it again", function() G.Others.No() end, nil, true)
  elseif R.picking then
    add("Back", "No new table", function() R.picking = nil R.Paint() end)
  elseif #Ledger.Owes(me()) > 0 then
    add("Open a table", "You can pay later: the debt stays in the list", function() R.picking = true R.tab = "TABLE" R.Paint() end)
  end
  if Game.theirs and Game.Active() then add("Not here", "Takes their game off your table. In the chat it goes on", function() G.Others.No() end) end
  return out
end

--- The line at the top: what is going on, in one short sentence.
--- In pieces, for the line that rolls (Glass.lua's G.Line; Arn, 1 Jan 2027, picked ROLLED: "waiting on ..."): only the piece that is different
--- moves, so what changes stands in a piece of its own. The same sentence as plain words, for the phone and the terminal: R.StatusOf.
--- `few` = there is little room (the one-line window): names only when one is missing.
function R.Line(few)
  if R.aside and now() < R.aside.till then return { { R.aside.text, R.aside.colour } } end
  local news = R.News()
  if news and (Game.state == "ROLL" or Game.state == "TIE") and R.tab ~= "DEATHROLL" then
    local best, worst = R.Ends()
    return { { first(news.name) == first(me()) and "you" or first(news.name) }, " rolled ", { news.roll, best and best.name == news.name and "good" or worst and worst.name == news.name and "warn" or "gold" } }
  end
  return R.LineOf(R.tab, few) or { "nobody is playing" }
end
--- nil = nothing is going on. Its second answer: good or bad for you, or something to wait for.
function R.LineOf(page, few)
  if page == "DEATHROLL" then return G.Duel.Line() end
  local s, n, mine = Game.state, #Game.order, me()
  local theirs = G.Others.Asking()
  if theirs then return { { first(theirs.host) }, few and " plays in chat, " or " runs a game in chat, ", { K.Gold(theirs.max), "gold" } }, "gold" end
  if s == "JOIN" then
    local left = Game.Countdown()
    if left then return { { n, "gold" }, " in, last call ", { math.ceil(left), "gold" } }, "gold" end
    return { K.Gold(Game.max) .. (Game.lohi and " Lo-Hi, " or " Hi-Lo, "), { n, "gold" }, " in" }
  elseif s == "ROLL" or s == "TIE" then
    local miss = Game.Missing()
    if #miss == 0 then return { "everybody rolled" } end
    local tie = s == "TIE" and "a tie, " or ""
    if #miss > (few and 1 or R.BYNAME) then return { tie == "" and "roll now, " or tie, { #miss, "gold" }, " to go" } end
    local who = {}
    for i, name in ipairs(miss) do who[i] = name == mine and "you" or first(name) end
    return { tie .. "waiting on ", { table.concat(who, ", "), "gold" } }
  elseif s == "DONE" and Game.result then
    local r, paid = Game.result, R.Paid()
    local loser, winner = r.loser == mine and "you" or first(r.loser), r.winner == mine and "you" or first(r.winner)
    if paid then return { loser .. " paid ", { K.Gold(r.amount), "good" } }, "good" end
    local tone = r.winner == mine and "good" or r.loser == mine and "warn" or nil
    return { loser .. (loser == "you" and " owe " or " owes ") .. winner .. " ", { K.Gold(r.amount), tone or "gold" } }, tone
  elseif s == "DONE" then return { Game.theirs and Game.theirs.why and "over, not written down" or "round over" } end
  local owes, owed = Ledger.Net(mine)
  if owes > 0 then return { "you owe ", { K.Gold(owes), "warn" } }, "warn" end
  if owed > 0 then return { "you get ", { K.Gold(owed), "good" } }, "good" end
end
R.BYNAME = 2                                               -- so few missing, and they are called by name
function R.StatusOf(page)
  local line, tone = R.LineOf(page)
  if not line then return "" end
  local out = {}
  for i, p in ipairs(line) do out[i] = tostring(type(p) == "table" and p[1] or p) end
  return (table.concat(out):gsub("^%l", string.upper)), tone
end

--- The kind of round, in words.
function R.Kind() return (Game.lohi and "Lo-Hi, lowest wins" or "Hi-Lo, highest wins") .. (Game.Gap() and "" or ", flat") end

--- The big words on the felt: the gold, and under it whose it is.
function R.Words()
  local s, o = Game.state, R.Offer()
  if o then return K.Gold(o.max), ("%s's game, %d in"):format(first(o.host), o.seats) end
  if s == "IDLE" or R.picking then return "", "" end
  local best, worst, gold = R.Ends()
  if not best then return K.Gold(Game.max), R.Kind() end
  if s ~= "DONE" then return K.Gold(gold), Game.lohi and "so far, lowest wins" or "so far" end
  local mine = me()
  local who = worst.name == mine and "You pay" or first(worst.name) .. (R.Paid() and " paid" or " pays")
  if worst.name == mine and R.Paid() then who = "You paid" end
  return K.Gold(gold), who .. " " .. (best.name == mine and "you" or first(best.name))
end

--- Open the table with what was picked.
function R.Open()
  local n = tonumber(db().wager) or 100
  R.picking = nil
  return Game.Open(n, db().lohi and "lohi" or "hilo")
end

--------------------------------------------------------------------
-- where things stand
--------------------------------------------------------------------
function R.Tier(n) for _, t in ipairs(R.TIERS) do if n <= t.n then return t end end return R.TIERS[#R.TIERS] end

--- The camera for this many people in a room of w x h units. Answers the units a yard has in the middle.
function R.Camera(n, w, h)
  local t, sc = R.Tier(n), R.sc
  local yard = math.min(h / t.h, w / t.w)
  if R.camOf and R.camOf[1] == t and R.camOf[2] == w and R.camOf[3] == h then return t, yard end
  R.camOf = { t, w, h }
  sc.want = R.FOV
  sc.cam.pitch, sc.cam.dist = R.PITCH, (h / yard) / (2 * math.tan(R.FOV / 2))
  sc.cam.tx, sc.cam.ty, sc.cam.tz = 0, 0, t.z
  T.Scene.Camera(sc)
  return t, yard
end

--- A point of the room (yards: x away from you, y to your left, z up) -> the room's frame, from its top left.
function R.At(x, y, z)
  local sc = R.sc
  local c = sc.cam
  local cp, sp = math.cos(c.pitch), math.sin(c.pitch)
  local rx, ry, rz = x - c.x, y - c.y, (z or 0) - c.z
  local f = rx * cp - rz * sp
  return sc.cx - sc.fx * ry / f, sc.h - (sc.cy + sc.fy * (rx * sp + rz * cp) / f)
end

--- Where number i of n stands: round the oval, the middle of the front left open, the first just left of it.
function R.Seat(i, n, t)
  local a = math.pi / 2 + math.pi / n + (i - 1) * 2 * math.pi / n
  return -t.b * math.sin(a), -t.a * math.cos(a), a
end

--- n spots on an oval (half width a, half height b), the same step from one to the next along its edge: dice by their
--- angle alone would bunch up at the two ends.
function R.Ring(n, a, b)
  local STEPS, pts, len = 360, {}, { [0] = 0 }
  for i = 0, STEPS do
    local t = math.pi / 2 + i * 2 * math.pi / STEPS
    pts[i] = { a * math.cos(t), b * math.sin(t) }
    if i > 0 then len[i] = len[i - 1] + math.sqrt((pts[i][1] - pts[i - 1][1]) ^ 2 + (pts[i][2] - pts[i - 1][2]) ^ 2) end
  end
  local out, j = {}, 0
  for i = 1, n do
    local want = len[STEPS] * (i - 0.5) / n
    while len[j] < want do j = j + 1 end
    out[i] = pts[j]
  end
  return out
end

--- Everything's place for the people there are: R.spots[name] = { x, y (yards), a, die = {x, y} }, and the table's own.
function R.Measure(people, w, h)
  local n = math.max(1, #people)
  local t, yard = R.Camera(n, w, h)
  local cx, cy = R.At(0, 0, R.TOP)
  local left = R.At(0, t.a, R.TOP)
  local _, back = R.At(t.b, 0, R.TOP)
  local rx, ry = cx - left, cy - back
  local die = yard * (n > 10 and 0.46 or 0.52)
  local m = { t = t, yard = yard, cx = cx, cy = cy, rx = rx, ry = ry, die = die }
  local top = cy - ry * 0.6
  local _, heads = R.At(-t.b * math.cos(math.pi / n), 0, 2.35)        -- the front row's heads: no die lies on them
  local bottom = math.max(cy + ry * 0.1, math.min(cy + ry * 0.62, heads - die * 0.7))
  if n <= 5 then m.my, m.mr = cy, ry * 0.5 else m.my, m.mr = (top + bottom) / 2, (bottom - top) / 2 end
  local ring = n > 5 and R.Ring(n, rx * 0.67, m.mr)
  local spots = {}
  for i, p in ipairs(people) do
    local x, y, a = R.Seat(i, n, t)
    local s = { x = x, y = y, a = a }
    if ring then s.die = { cx + ring[i][1], m.my + ring[i][2] }
    else
      local sx, sy = R.At(x, y, 0)
      s.die = { cx + (sx - cx) * 0.5, cy + (sy - cy) * 0.5 - yard * 0.1 }
    end
    spots[p.name] = s
  end
  R.spots, R.m = spots, m
  return m
end

--------------------------------------------------------------------
-- moving: one short list, and nothing ticks when it is empty
--------------------------------------------------------------------
R.moves = {}
R.gates = {}
--- `fn(k)` with k from 0 to 1 over `secs`, after `wait`. The same key replaces the one before. `even`: no slowing down.
function R.Move(key, secs, fn, wait, even)
  R.moves[key] = { at = now() + (wait or 0), secs = secs, fn = fn, even = even }
  R.Wake()
end

local function ease(k) return 1 - (1 - k) ^ 3 end

function R.Tick()
  local t, any = now(), false
  local ended
  for key, m in pairs(R.moves) do
    local k = (t - m.at) / m.secs
    if k >= 1 then ended = ended or {} ended[#ended + 1] = key m.fn(1)
    else any = true if k >= 0 then m.fn(m.even and k or ease(k)) end end
  end
  for _, key in ipairs(ended or {}) do
    local m = R.moves[key]
    if m and (t - m.at) / m.secs >= 1 then R.moves[key] = nil end
  end
  for name, e in pairs(R.emotes) do                       -- a cheer ends, they stand again
    if t >= e then
      R.emotes[name] = nil
      R.Pose(name, ANIM.stand)
    else any = true end
  end
  -- what counts down by itself: the last call, a key that rests, a word at the top
  local clock = Game.Countdown() or R.aside
  if clock then
    any = true
    local s = math.floor(t * 4)
    if s ~= R.beat then
      R.beat = s
      if R.aside and t >= R.aside.till then R.aside = nil end
      R.PaintHead()
    end
  end
  if not any and next(R.moves) == nil and R.ticker then R.ticker:SetScript("OnUpdate", nil) end
end

function R.Wake()
  if R.ticker and not R.ticker:GetScript("OnUpdate") then R.ticker:SetScript("OnUpdate", R.Tick) end
end

--------------------------------------------------------------------
-- the window
--------------------------------------------------------------------
local function own(o, rgb)                               -- a colour of the table's own, not of the look that is on
  T.Glass.worn[o] = nil
  return o, rgb[1], rgb[2], rgb[3]
end
function R.Edge() return { T.Glass.rgb("line", true) } end       -- the look's own line, for a plain edge
local function paintKey(b, on)
  if on then
    local o, r, g, bl = own(b.ground, R.GOLD) o:SetColorTexture(r, g, bl, 1) o:Show()
    o, r, g, bl = own(b.word, R.DARK) o:SetTextColor(r, g, bl)
  else
    b:Kind("card")
    T.Glass.Wear(b.word, "ink", "dim", nil, true)
  end
end

local function words(parent, size, name, how) return T.Glass.Text(parent, size, name or "ink", { how = how, night = true }) end

R.PaintKey, R.mid, R.Own, R.First = paintKey, mid, own, first

--- Opened: ask the group what is going on (a round, a deathroll) and for rounds we were not there for. Once in ten seconds.
function R.Hello()
  if R.lent or G.Studio and G.Studio.lent or (R.asked and now() - R.asked < 10) then return end
  R.asked = now()
  G.Witness.Asked()
  G.Comm.Send("HI")
  Game.Sync()
end

function R.Build()
  if R.f then return R.f end
  local GL = T.Glass
  local f = GL.Window{ name = "BiSGambaRoom", w = R.W, h = R.H, min = { 560, 400 }, title = "|cffffcb3fBiS>|r", says = true, night = true,
    place = function(p) db().room = p end,
    size = function() if R.f then R.camOf = nil R.Paint() end end,
    show = function() if R.f then R.Paint() end end }
  R.f = f
  tinsert(UISpecialFrames, "BiSGambaRoom")
  R.opt = GL.Key(f.head, { w = 64, h = 24, kind = "quiet", word = "Options", night = true, fn = function() UI:ToggleConfig() end })
  R.opt:SetPoint("RIGHT", f.x, "LEFT", -6, 0)
  R.less = GL.Key(f.head, { w = 54, h = 24, kind = "quiet", word = "Small", night = true, tip = { "Only one line", "For a raid: what is going on and the gold key. It stays small until you press the square on it." }, fn = function() R.Small(true) end })
  R.looks = GL.Key(f.head, { w = 54, h = 24, kind = "quiet", word = "Looks", night = true, tip = { "Looks", "Your die, your light, your portal: what you wear at the table, and how to get more" },
    fn = function() G.Looks.Toggle() end })
  R.looks:SetPoint("RIGHT", R.opt, "LEFT", -2, 0)
  R.less:SetPoint("RIGHT", R.looks, "LEFT", -2, 0)
  R.status = f.line                                        -- (it says what the game is doing; the words are R.Line's)
  R.status:ClearAllPoints()
  R.status:SetPoint("LEFT", f.title, "RIGHT", 6, 0)
  R.status:SetPoint("RIGHT", R.less, "LEFT", -6, 0)

  local room = CreateFrame("Frame", nil, f.body)
  R.room = room
  room:SetPoint("TOPLEFT", f.body, "TOPLEFT", 1, 0)
  room:SetPoint("BOTTOMRIGHT", f.body, "BOTTOMRIGHT", -1, R.FOOT)
  if room.SetClipsChildren then room:SetClipsChildren(true) end
  local lvl = (f.body:GetFrameLevel() or 1)
  room:SetFrameLevel(lvl + 1)
  local function pic(file, layer, sub, parent)
    local t = (parent or room):CreateTexture(nil, layer, nil, sub)
    t:SetTexture(R.ART .. file)
    return t
  end
  R.floor = pic("floor", "BACKGROUND", 0)
  R.floor:SetPoint("TOPLEFT") R.floor:SetPoint("BOTTOMRIGHT")
  R.felt = pic("table", "BORDER", 0)
  R.glowBest, R.glowWorst = pic("glow", "ARTWORK", 0), pic("glow", "ARTWORK", 1)
  R.glowBest:SetVertexColor(1, 0.84, 0.42, 0.75)   -- art
  R.glowWorst:SetVertexColor(1, 0.25, 0.15, 0.7)   -- art
  -- the people
  R.stage = CreateFrame("Frame", nil, room)
  R.stage:SetAllPoints(room)
  R.stage:SetFrameLevel(lvl + 3)
  R.sc = T.Scene and T.Scene.New(R.stage, { pitch = R.PITCH, fov = R.FOV, max = 40 }) or nil
  -- dice, gold, words: over everybody's body, never behind a shoulder
  local over = CreateFrame("Frame", nil, room)
  R.over = over
  over:SetAllPoints(room)
  over:SetFrameLevel(lvl + 12)
  R.big = words(over, 30, "gold", "CENTER")
  R.sub = words(over, 15, "ink", "CENTER")
  for _, s in ipairs({ R.big, R.sub }) do if s.SetShadowOffset then s:SetShadowOffset(1, -1) s:SetShadowColor(0, 0, 0, 0.9) end end

  -- the foot: the four pages left, the gold key right, what else can be done between them
  local foot = CreateFrame("Frame", nil, f.body)
  R.foot = foot
  foot:SetPoint("BOTTOMLEFT", f.body, "BOTTOMLEFT", 0, R.STRIP)
  foot:SetPoint("BOTTOMRIGHT", f.body, "BOTTOMRIGHT", 0, R.STRIP)
  foot:SetHeight(R.FOOT - R.STRIP)
  R.tabs = {}
  local x = 8
  for _, name in ipairs({ "TABLE", "DEATHROLL", "DEBTS", "BOARD" }) do
    local wide = name == "DEATHROLL" and 88 or 58
    local b = GL.Key(foot, { w = wide, h = 34, size = 12, kind = "quiet", word = name, night = true, fn = function() R.tab = name R.scroll = 0 R.Paint() end })
    b:SetPoint("LEFT", foot, "LEFT", x, 0)
    x = x + wide + 2
    R.tabs[name] = b
  end
  R.go = GL.Key(foot, { w = 148, h = 38, size = 15, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
  R.go:SetPoint("RIGHT", foot, "RIGHT", -10, 0)
  R.more = {}
  for i = 1, 3 do
    local b = GL.Key(foot, { w = 60, h = 32, size = 12, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
    b:SetPoint("RIGHT", i == 1 and R.go or R.more[i - 1], "LEFT", -6, 0)
    R.more[i] = b
  end

  -- the switches, in sight for who does not want it in the way (Arn, 1 Jan 2027: "the options at the bottom for people
  -- that dont want the window to auto open"). Small is not one of them: the key at the top is remembered by itself
  local strip = CreateFrame("Frame", nil, f.body)
  strip:SetPoint("BOTTOMLEFT", f.body, "BOTTOMLEFT", 0, 0)
  strip:SetPoint("BOTTOMRIGHT", f.body, "BOTTOMRIGHT", 0, 0)
  strip:SetHeight(R.STRIP)
  R.switches = {}
  local sx = 12
  for i, s in ipairs(R.SWITCHES) do
    local b = R.Switch(strip, s)
    b:SetPoint("TOPLEFT", strip, "TOPLEFT", sx, 2)
    sx = sx + b:GetWidth() + 10
    R.switches[i] = b
  end

  -- how much is this round?
  local bets = CreateFrame("Frame", nil, room)
  R.bets = bets
  bets:SetAllPoints(room)
  bets:SetFrameLevel(lvl + 20)
  bets:EnableMouse(true)
  local shade = bets:CreateTexture(nil, "BACKGROUND")
  shade:SetAllPoints(bets)
  shade:SetColorTexture(0, 0, 0, 0.72)
  local ask = words(bets, 16, "ink", "CENTER")
  ask:SetPoint("CENTER", bets, "CENTER", 0, 78)
  ask:SetText("How much is this round?")
  bets.keys = {}
  for i, v in ipairs(R.BETS) do
    local b = GL.Key(bets, { w = 84, h = 56, size = 17, word = K.Gold(v), night = true, fn = function() R.box:ClearFocus() db().wager = v R.Paint() end })
    b:SetPoint("CENTER", bets, "CENTER", (i - 3) * 92, 24)
    b.v = v
    bets.keys[i] = b
  end
  -- any other number
  local other = CreateFrame("Frame", nil, bets)
  other:SetSize(84, 56)
  other:SetPoint("CENTER", bets, "CENTER", 2 * 92, 24)
  other.edge = GL.Rounded(other, "BACKGROUND", GL.RADIUS.key, 0, 0)
  other.ground = GL.Wear(GL.Rounded(other, "BACKGROUND", GL.RADIUS.key, 1.5, 1), "ground", "ground", 1, true)
  R.other = other
  local cap = words(other, 11, "dim", "CENTER")
  cap:SetPoint("TOP", other, "TOP", 0, -7)
  cap:SetText("OTHER")
  local box = CreateFrame("EditBox", nil, other)
  R.box = box
  box:SetPoint("BOTTOMLEFT", other, "BOTTOMLEFT", 4, 6)
  box:SetSize(76, 26)
  box:SetAutoFocus(false)
  box:SetNumeric(true)
  box:SetMaxLetters(7)
  box:SetJustifyH("CENTER")
  box:SetFont(GL.FONT, 17, "")
  box:SetTextColor(1, 1, 1)
  local function take()
    local v = tonumber(box:GetText())
    if v and v >= 2 then db().wager = v end
    R.Paint()
  end
  box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  box:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() end)
  box:SetScript("OnEditFocusLost", take)
  bets.kinds = {}
  for i, k in ipairs({
    { "Hi-Lo", "The highest roll wins, the lowest pays", function() db().lohi = nil R.Paint() end },
    { "Lo-Hi", "The lowest roll wins, the highest pays", function() db().lohi = true R.Paint() end },
    { "Deathroll", "One on one: you and one other person roll down from a number. Whoever rolls 1 pays", function() R.picking = nil R.tab = "DEATHROLL" R.Paint() end },
  }) do
    local b = GL.Key(bets, { w = 112, h = 34, size = 13, word = k[1], tip = { k[1], k[2] }, night = true, fn = k[3] })
    b:SetPoint("CENTER", bets, "CENTER", (i - 2) * 120, -40)
    bets.kinds[i] = b
  end

  -- the two lists
  local list = CreateFrame("Frame", nil, room)
  R.list = list
  list:SetAllPoints(room)
  list:SetFrameLevel(lvl + 22)
  list:EnableMouse(true)
  list.ground = list:CreateTexture(nil, "BACKGROUND")
  list.ground:SetAllPoints(list)
  GL.Wear(list.ground, "ground", "ground", 1, true)
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(_, d) R.scroll = math.max(0, (R.scroll or 0) - d * 2) R.PaintList() end)
  list.rows = {}
  list.head = words(list, 12, "dim", "LEFT")
  list.head:SetPoint("TOPLEFT", list, "TOPLEFT", 16, -12)
  list.key = GL.Key(list, { w = 96, h = 24, size = 12, word = "", night = true, fn = function(self) if self.fn then self.fn() end end })
  list.key:SetPoint("TOPRIGHT", list, "TOPRIGHT", -14, -6)
  list.key2 = GL.Key(list, { w = 96, h = 24, size = 12, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
  list.key2:SetPoint("RIGHT", list.key, "LEFT", -6, 0)
  list.key3 = GL.Key(list, { w = 96, h = 24, size = 12, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
  list.key3:SetPoint("RIGHT", list.key2, "LEFT", -18, 0)

  R.ticker = CreateFrame("Frame", nil, f)
  f:Place(db().room)
  return f
end

R.SWITCHES = {
  { word = "Open when a game starts", tip = "When somebody opens a table. Off: it stays shut until you open it",
    get = function() return db().autoOpen ~= false and not db().neverOpen end,
    set = function(on) if on then G.Own.neveropen(false) end G.Own.popup(on) end },
  { word = "Sound", tip = "The bell, the coins and your turn to roll",
    get = function() return db().sound == true end, set = function(on) G.Own.sound(on) R.Paint() end },
}
--- A box with a tick, and its word; the whole of it takes the click.
function R.Switch(parent, s)
  local GL = T.Glass
  local b = CreateFrame("Button", nil, parent)
  local box = CreateFrame("Frame", nil, b)
  box:SetSize(14, 14)
  box:SetPoint("LEFT", b, "LEFT", 2, 0)
  b.edge = GL.Wear(GL.Rounded(box, "BACKGROUND", 3, 0, 0), "ground", "line2", 1, true)
  b.ground = GL.Rounded(box, "BACKGROUND", 2, 1, 1)
  b.word = words(b, 12, "dim", "LEFT")
  b.word:SetPoint("LEFT", b, "LEFT", 22, 0)
  b.word:SetText(s.word)
  b:SetSize(28 + math.ceil(b.word:GetStringWidth() or 0), 22)
  b.ticks = {}
  for i, p in ipairs({ { -4, 0, -1, -3 }, { -1, -3, 4, 4 } }) do
    local l = box:CreateLine(nil, "OVERLAY")
    l:SetTexture(GL.WHITE) l:SetThickness(2)
    GL.Wear(l, "tint", "ground", nil, true)
    l:SetStartPoint("CENTER", box, p[1], p[2]) l:SetEndPoint("CENTER", box, p[3], p[4])
    b.ticks[i] = l
  end
  function b:Paint()
    local on = s.get() and true or false
    if self.on == on then return end
    self.on = on
    GL.Wear(self.ground, "ground", on and "gold" or "ground", 1, true)
    GL.Wear(self.word, "ink", on and "ink" or "dim", nil, true)
    for _, l in ipairs(self.ticks) do if on then l:Show() else l:Hide() end end
  end
  b:SetScript("OnClick", function(self) s.set(not s.get()) self:Paint() end)
  b:SetScript("OnEnter", function(self)
    GL.Wear(self.edge, "ground", "ink", 1, true)
    GameTooltip:SetOwner(self, "ANCHOR_TOP") GameTooltip:AddLine(s.name or s.word) GameTooltip:AddLine(s.tip, 0.7, 0.7, 0.7, true) GameTooltip:Show()   -- art
  end)
  b:SetScript("OnLeave", function(self) GL.Wear(self.edge, "ground", "line2", 1, true) GameTooltip:Hide() end)
  return b
end

--- The one-line window for raids: what is going on, the gold key, and the one thing a host may need beside it.
function R.BuildBar()
  if R.bar then return R.bar end
  local GL = T.Glass
  local b = CreateFrame("Frame", "BiSGambaBar", UIParent)
  R.bar = b
  b:Hide()
  b:SetSize(470, 44)
  b:SetFrameStrata("MEDIUM")
  b:SetClampedToScreen(true) b:SetMovable(true) b:EnableMouse(true)
  b:RegisterForDrag("LeftButton")
  GL.Pane(b, "ground", 12, { rim = "line2", night = true })
  GL.Scaled(b, GL.Base, function() b.rim:Fit() b.ground:Fit() end)
  b:SetScale(GL.Base())
  local function drop(self)
    if not self.moving then return end
    self.moving = nil
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint(1)
    if p then db().bar = { p, rp or p, x, y } end
  end
  b:SetScript("OnDragStart", function(self) self.moving = true self:StartMoving() end)
  b:SetScript("OnDragStop", drop)
  b:SetScript("OnHide", drop)
  local p = db().bar
  if type(p) == "table" and p[1] then b:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else b:SetPoint("TOP", UIParent, "TOP", 0, -120) end
  b.x = GL.Sign(b, "x", function() b:Hide() end, { "Close" }, true)
  b.x:SetPoint("RIGHT", b, "RIGHT", -8, 0)
  b.max = GL.Sign(b, "max", function() R.Small(false) end, { "The whole table" }, true)
  b.max:SetPoint("RIGHT", b.x, "LEFT", -4, 0)
  b.go = GL.Key(b, { w = 110, h = 30, size = 13, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
  b.go:SetPoint("RIGHT", b.max, "LEFT", -6, 0)
  b.text = GL.Line(b, 13, { night = true })
  b.more = GL.Key(b, { w = 60, h = 28, size = 12, word = "", fit = true, night = true, fn = function(self) if self.fn then self.fn() end end })
  b.more:SetPoint("RIGHT", b.go, "LEFT", -6, 0)
  return b
end

function R.Small(on)
  db().small = on and true or nil
  if R.f then R.f:Hide() end
  if R.bar then R.bar:Hide() end
  R.Show()
end

--------------------------------------------------------------------
-- painting
--------------------------------------------------------------------
local function setKey(b, k, gold)
  b.fn = not k.off and k.fn or nil
  b.tip = k.tip and { k.word, k.tip } or nil
  b:Say(k.word)
  if gold then paintKey(b, not k.off)
  else
    b:Kind("card")
    T.Glass.Wear(b.word, "ink", k.off and "dim" or "ink", nil, true)
  end
  b:Show()
end

--- The words and keys: what may change without anybody moving.
function R.PaintHead()
  local word, on, fn = R.Next()
  local gold = { word = word, fn = fn, off = not on }
  if R.bar and R.bar:IsShown() then
    setKey(R.bar.go, gold, true)
    local one
    for _, k in ipairs(R.More()) do if k.small then one = one or k end end
    if one then setKey(R.bar.more, one) else R.bar.more:Hide() end
    R.bar.text:ClearAllPoints()
    R.bar.text:SetPoint("LEFT", R.bar, "LEFT", 14, 0)
    R.bar.text:SetPoint("RIGHT", one and R.bar.more or R.bar.go, "LEFT", -8, 0)
    R.bar.text:Say(R.Line(true))
  end
  if not (R.f and R.f:IsShown()) then return end
  for _, b in ipairs(R.switches) do b:Paint() end
  R.status:Say(R.Line())
  setKey(R.go, gold, true)
  local more = R.More()
  for i, b in ipairs(R.more) do if more[i] then setKey(b, more[i]) else b:Hide() end end
  -- a page where something goes on without you looking at it has a gold word
  R.opt:Kind(R.tab == "OPTIONS" and "card" or "quiet")
  R.looks:Kind(R.tab == "LOOKS" and "card" or "quiet")
  if G.Looks.Mine().new and R.tab ~= "LOOKS" then T.Glass.Wear(R.looks.word, "ink", "gold", nil, true) end        -- something new is yours
  local calls = { TABLE = Game.Active(), DEATHROLL = G.Duel.Live() }
  for name, b in pairs(R.tabs) do
    b:Kind(name == R.tab and "card" or "quiet")
    if calls[name] and name ~= R.tab then T.Glass.Wear(b.word, "ink", "gold", nil, true) end
  end
end

local function put(t, x, y, w, h)
  if w then t:SetSize(w, h) end
  t:ClearAllPoints()
  t:SetPoint("CENTER", R.room, "TOPLEFT", x, -y)
end

--- Everything, from the facts. Called at a change (UI:Refresh), never a frame.
function R.Paint()
  local can = Game.CanRoll()                             -- your turn: the one cue that matters, heard once
  if can and not R.could then G.Sound.Play("you") end
  R.could = can
  if Game.Active() then
    R.picking = nil
    if not R.active and R.tab == "DEATHROLL" and not G.Duel.Live() then R.tab = "TABLE" end    -- a new round, and nobody duels
  end
  R.active = Game.Active()
  R.PaintHead()
  if Game.Countdown() or R.aside then R.Wake() end
  if not (R.f and R.f:IsShown()) then return end
  local people = R.People()
  local w, h = R.room:GetWidth() or 0, R.room:GetHeight() or 0
  if w < 50 then w, h = R.W - 2, R.H - T.Glass.HEAD - R.FOOT end
  G.Setup.Paint()
  G.Looks.Paint(w, h)
  if R.tab == "DEATHROLL" then                             -- face to face (Duel.lua): it lies over all the rest
    R.list:Hide() R.bets:Hide()
    if R.sc and not R.sc.off then R.sc.off = true T.Scene.Guard(R.sc) end
    R.known = nil
    R.who = R.Roster()
    G.Duel.Paint(w, h)
    R.who = nil
    return
  end
  G.Duel.Hide()
  local asking = R.tab == "TABLE" and not Game.Active() and (R.picking or Game.state == "IDLE")
  if R.tab == "TABLE" or R.tab == "OPTIONS" or R.tab == "LOOKS" then R.list:Hide() else R.list:Show() R.PaintList() end
  local offer = R.tab == "TABLE" and R.Offer()
  if asking and not offer then R.PaintBets() R.bets:Show() else R.bets:Hide() end
  if (asking or offer) and Game.state == "DONE" then people = {} end  -- the last round leaves the table when the next is asked about
  local cards = R.Cards(#people)
  for _, o in ipairs({ R.floor, R.felt }) do if cards then o:Hide() else o:Show() end end
  if R.sc then
    local off = cards or R.tab ~= "TABLE"
    if (R.sc.off or false) ~= off then R.sc.off = off or nil T.Scene.Guard(R.sc) end
  end
  R.who = R.Roster()
  if cards then R.PaintCards(people, w, h) else R.PaintTable(people, w, h) end
  R.known = {}
  for _, p in ipairs(people) do R.known[p.name] = true end
  R.who = nil
end

-- the people -------------------------------------------------------------------------------------------------------------
--- Who stands where in the group, asked ONCE a paint: K.UnitFor walks the whole raid for every name, and twenty people
--- times forty places is a thousand questions. The same rule as UnitFor: the whole name, or a first name only one has.
function R.Roster()
  local who, firsts = {}, {}
  for _, u in ipairs(K.GroupUnits()) do
    local w = UnitExists(u) and K.Whole(u)
    if w and not who[w] then
      who[w] = u
      local f = w:match("^%S+")
      firsts[f] = firsts[f] == nil and u or false
    end
  end
  local me = K.Whole("player")
  if me then who[me] = "player" end
  for f, u in pairs(firsts) do if u and not who[f] then who[f] = u end end
  return who
end

local function unitOf(name)
  local u = (R.who or R.Roster())[name]
  if u and UnitIsVisible and K.Known(UnitIsVisible(u)) then return u end
end

--- Their own body when they are near enough to be seen, a townsperson of their race when not, a wisp when nothing is known.
function R.Dress(a, p)
  local u = unitOf(p.name)
  local stand = not u and p.race and G.DISPLAY[p.race] and G.DISPLAY[p.race][p.sex == 3 and 3 or 2]
  local key = u and "unit:" .. p.name or "display:" .. (stand or db().wisp or K.WISP)
  if a.scDress == key then return end
  a.scDress, a.scSize, a.scAnim = key, nil, nil
  R.tries = 0
  call(a, "ClearModel")
  if u then
    if not call(a, "SetModelByUnit", u, true, true, false, true) then a.scDress = nil end
  else call(a, "SetModelByCreatureDisplayID", stand or db().wisp or K.WISP) end
end

function R.Actor(name) return R.sc and R.sc.byKey[name] or nil end
function R.Pose(name, anim)
  local a = R.Actor(name)
  if a then T.Scene.Anim(a, anim) end
end
--- A short reaction: cheer, cry, laugh. Ends by itself.
function R.Emote(name, anim, secs)
  if not R.Actor(name) then return end
  R.Pose(name, anim)
  R.emotes[name] = now() + (secs or 3)
  R.Wake()
end

--- How big somebody is drawn, and how tall that makes them. Known once the body is there: measured at their own size, kept.
function R.Fit(a, race)
  if a.rmOf ~= a.scDress then a.rmOf, a.rmTall = a.scDress, nil end
  if not a.rmTall and (a.scScale or 1) == 1 then
    local _, _, _, _, _, z2 = T.Scene.Box(a)
    a.rmTall = z2
  end
  local tall = a.rmTall or R.TALL[race] or 2.1
  local k = a.rmTall and math.min(1, R.MOST / tall) or 1
  return k, math.max(0.8, tall * k), a.rmTall ~= nil
end

local function place(a, x, y)
  a.atX, a.atY = x, y
  local k = a.rmScale or 1                                 -- THE CLIENT MULTIPLIES THE PLACE BY THE SIZE (seen 31 Dec 2026: bulls at 0.8 stood a yard too near, on the dice)
  T.Scene.Place(R.sc, a, x / k, y / k, 0, math.atan2(-y, -x), k)               -- everybody looks at the middle
end

local function name(i)
  local s = R.names[i]
  if not s then
    s = words(R.over, 12, "ink", "CENTER")
    s:SetWordWrap(true)                                    -- (the title stands on a line of its own: without it the client cuts at the line's end, "Grizz...")
    if s.SetShadowOffset then s:SetShadowOffset(1, -1) s:SetShadowColor(0, 0, 0, 1) end
    R.names[i] = s
  end
  return s
end

function R.Die(parent)
  local d = CreateFrame("Frame", nil, parent)
  d.pic = d:CreateTexture(nil, "ARTWORK")
  d.pic:SetAllPoints(d)
  d.ring = d:CreateTexture(nil, "ARTWORK", nil, 1)
  d.ring:SetTexture(R.ART .. "ring")
  d.ring:SetPoint("TOPLEFT", d, "TOPLEFT", -2, 2) d.ring:SetPoint("BOTTOMRIGHT", d, "BOTTOMRIGHT", 2, -2)
  d.ring:Hide()
  d.n = words(d, 14, "ink", "CENTER")
  d.n:SetPoint("CENTER", d, "CENTER", 0, 2)
  return d
end
local function die(i)
  local d = R.dice[i]
  if not d then d = R.Die(R.over) R.dice[i] = d end
  return d
end

--- A die with a number on it. The plain one is all gold for the best and all red for the worst; a painted one (Looks.lua) keeps its paint and gets
--- a ring in that colour: what the round is about is never hidden by what somebody wears.
function R.DressDie(d, look, v, size, colour)
  d:SetSize(size, size)
  local art = look.art or "die"
  if d.art ~= art then d.art = art d.pic:SetTexture(R.ART .. art) end
  local c = look.art and { 1, 1, 1 } or colour or R.CREAM
  d.pic:SetVertexColor(c[1], c[2], c[3], 1)
  d.rim = look.art and colour or nil
  if d.rim then d.ring:SetVertexColor(d.rim[1], d.rim[2], d.rim[3], 1) else d.ring:Hide() end
  local font = math.max(11, math.floor((R.m and R.m.die or size) * 0.5))
  if d.px ~= size or d.font ~= font then d.px, d.font = size, font T.Glass.Size(d.n, font) end
  d.n:SetText(v == 0 and "-" or v)
  local _, r, g, b = own(d.n, (look.light or colour == R.RED and not look.art) and { 1, 1, 1 } or R.DARK)
  d.n:SetTextColor(r, g, b)
end

--- A crown as a little picture in a line of words. BESIDE THE NAME, NOT ON THE HEAD (Arn, 1 Jan 2027): a bull's head hangs where a human's belly is.
function R.Crown(o, size) return o and o.art and ("|T%s%s:%d:%d:0:0:128:128:0:128:24:122|t"):format(R.ART, o.art, math.floor(size * 0.77 + 0.5), size) or "" end
--- What stands with a name: the crown and the coins of a title before it, the win % after it; up to five people the title as a word under it.
function R.NameLine(e, n)
  local t, p = e.title, e.percent
  if e.word == "" then return R.Crown(e.crown, 18) end                          -- (at twenty: the crown alone)
  return (e.crown and R.Crown(e.crown, 18) .. " " or "") .. (e.coins and G.Titles.Coins(t, 11) .. " " or "") .. e.word .. (p and " |cffb9b6a8" .. p .. "%|r" or "") .. (n <= 5 and t and "\n|cffe0b84a" .. t.word .. "|r" or "")
end
--- Two that touch: the % goes first, then the coins, then the crown. The name is never cut for a look.
function R.Untouch(list, n)
  for _, what in ipairs({ "percent", "coins", "crown" }) do
    local hit = {}
    for i, a in ipairs(list) do
      for j = i + 1, #list do
        local b = list[j]
        if math.abs(a.y - b.y) < 14 and math.abs(a.x - b.x) < (a.fs:GetStringWidth() + b.fs:GetStringWidth()) / 2 + 6 then hit[a], hit[b] = true, true end
      end
    end
    for e in pairs(hit) do if e[what] then e[what] = nil e.fs:SetText(R.NameLine(e, n)) end end
  end
end

--- Who that is, under the mouse: at twenty only you, the best and the worst have their name in sight.
function R.Tip(i)
  local t = R.tips[i]
  if t then return t end
  t = CreateFrame("Frame", nil, R.over)
  t:EnableMouse(true)
  t:SetScript("OnEnter", function(self)
    local p = self.p
    if not p then return end
    local title, pc, won, paid = G.Titles.Shown(p.name), G.Titles.ShownPercent(p.name)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(p.name, K.ClassRGB(p.class))
    if title then GameTooltip:AddLine(title.word, 0.88, 0.72, 0.29) end   -- art
    if pc then GameTooltip:AddLine(("%d%%: %d won, %d paid, in the rounds your Gamba knows"):format(pc, won, paid), 0.7, 0.7, 0.7, true) end   -- art
    GameTooltip:Show()
  end)
  t:SetScript("OnLeave", function() GameTooltip:Hide() end)
  t:SetScript("OnHide", function() GameTooltip:Hide() end)
  R.tips[i] = t
  return t
end

--- A light flat on the floor, round somebody's feet.
function R.PaintLight(t, look, w, h)
  if not look.rgb then t:Hide() return end
  if t.art ~= look.art then t.art = look.art t:SetTexture(R.ART .. look.art) end
  local c, k = look.rgb, look.art == "rune" and 0.72 or 1          -- (the circle is drawn to its edge, the glow fades long before)
  t:SetVertexColor(c[1], c[2], c[3], c[4])
  t:SetSize(w * k, h * k)
  t:Show()
end

--- SOMEBODY TYPES 1 AND STEPS OUT OF A PORTAL (Arn, 31 Dec 2026: "when someone enters the game can we have them appear on
--- the table from a portal"). It opens where they will stand, they walk out of it, it shuts behind them. Only for who comes
--- while you look: a table that was already full when the window opens simply stands there.
R.GATE = 1.3
function R.Arrive(name)
  local SC, gate = T.Scene, nil
  for _, g in ipairs(R.gates) do if not g.of then gate = g break end end
  if not gate then
    gate = R.room:CreateTexture(nil, "ARTWORK", nil, 3)
    R.gates[#R.gates + 1] = gate
  end
  gate.of = name
  local look = G.Looks.Look(name, "portal")                            -- blue, or their own
  gate:SetTexture(R.ART .. look.art)
  local c = look.rgb or { 1, 1, 1, 1 }
  gate:SetVertexColor(c[1], c[2], c[3], c[4])
  local a = R.sc.byKey[name]
  a:SetAlpha(0)
  SC.Anim(a, ANIM.walk)
  R.Move("gate:" .. name, R.GATE, function(k)
    local s, body = R.spots[name], R.sc.byKey[name]
    if k >= 1 or not s or not body or R.Cards(#Game.order) then          -- shut, or they left before they were out
      gate.of = nil
      gate:Hide()
      if body then
        body:SetAlpha(1)
        if s then place(body, s.x, s.y) body.toX, body.toY = s.x, s.y end
        if body.scAnim == ANIM.walk then SC.Anim(body, ANIM.stand) end
      end
      return
    end
    local open = math.min(1, k / 0.28, (1 - k) / 0.24)                   -- opens, stands open, shuts
    local high = body.rmHigh or 2.1
    local x, y = R.At(s.x, s.y, high * 0.5)
    local size = high * 1.5 * R.m.yard * open * (2 - open)
    put(gate, x, y, math.max(1, size), math.max(1, size))
    if gate.SetRotation then gate:SetRotation(-k * 7) end
    gate:Show()
    local out = mid((k - 0.22) / 0.5, 0, 1)
    body:SetAlpha(math.min(1, out * 2))
    local back = 1 + 0.14 * (1 - out)
    place(body, s.x * back, s.y * back)
    if out >= 1 and body.scAnim == ANIM.walk then SC.Anim(body, ANIM.stand) end
  end, nil, true)
end

--- A body comes a moment after it is asked for. Painted again then, a few times at most (one that never comes is not waited for).
function R.Later()
  if R.waits or (R.tries or 0) >= 6 then return end
  R.waits, R.tries = true, (R.tries or 0) + 1
  K.After(0.35, function() R.waits = nil if R.Shown() then R.Paint() end end)
end

function R.PaintTable(people, w, h)
  for _, c in ipairs(R.cards) do c:Hide() end
  local SC = T.Scene
  local m = R.Measure(people, w, h)
  local n, mine = #people, me()
  -- the table and its rug: one picture, from the rug's own edges
  local l = R.At(0, m.t.a * 1.18, 0)
  local r = R.At(0, -m.t.a * 1.18, 0)
  local _, back = R.At(m.t.b * 1.21, 0, 0)
  local _, front = R.At(-m.t.b * 1.21, 0, 0)
  put(R.felt, (l + r) / 2, (back + front) / 2, r - l, front - back)
  local best, worst, gold = R.Ends()
  local done = Game.state == "DONE"
  local known = R.known                                    -- who stood here at the last paint; nil = the window just opened
  SC.Begin(R.sc)
  local lines = {}
  for i, p in ipairs(people) do
    local s = R.spots[p.name]
    local new = not R.sc.byKey[p.name]
    local a = SC.Take(R.sc, p.name)
    if a then
      if new then a.atX = nil end
      R.Dress(a, p)
      local there
      a.rmScale, a.rmHigh, there = R.Fit(a, p.race)
      if not there then R.Later() end
      SC.Anim(a, a.scAnim or ANIM.stand)
      if R.moves["gate:" .. p.name] then a.toX, a.toY = s.x, s.y          -- on the way out of the portal: it puts them there
      elseif a.atX and (math.abs(a.atX - s.x) > 0.01 or math.abs(a.atY - s.y) > 0.01) then    -- somebody came or went: they make room
        if a.toX ~= s.x or a.toY ~= s.y then
          local x0, y0 = a.atX, a.atY
          a.toX, a.toY = s.x, s.y
          R.Move("walk:" .. p.name, R.MOVE, function(k) place(a, x0 + (s.x - x0) * k, y0 + (s.y - y0) * k) end)
        end
      else a.toX, a.toY = s.x, s.y place(a, s.x, s.y) end
      if new and known and not known[p.name] and Game.state == "JOIN" and R.tab == "TABLE" then R.Arrive(p.name) end
    end
    local tip = R.Tip(i)
    tip.p = p
    local tx, ty = R.At(s.x, s.y, 1.05)
    tip:SetSize(m.yard * 0.8, m.yard * 2)
    tip:SetFrameLevel((R.over:GetFrameLevel() or 1) + 1 + math.floor((ty / h) * 8))          -- who stands in front is the one you point at
    tip:ClearAllPoints() tip:SetPoint("CENTER", R.room, "TOPLEFT", tx, -ty)
    tip:Show()
    -- the name: everybody's up to ten, above that only yours, the best and the worst (a crown stands there by itself)
    local top = p == best or p == worst or p.name == mine
    local fs = name(i)
    local crown = G.Looks.Look(p.name, "head")
    crown = crown.art and crown or nil
    if n <= 10 or top or crown then
      local e = { fs = fs, word = p.name == mine and "You" or first(p.name), title = G.Titles.Shown(p.name), percent = G.Titles.ShownPercent(p.name), crown = crown }
      if n > 10 and not top then e.word, e.title, e.percent = "", nil, nil end
      e.coins = e.title ~= nil
      fs:SetText(R.NameLine(e, n))
      local _, rr, gg, bb = own(fs, p == best and R.GOLD or p == worst and { 1, 0.5, 0.4 } or p.name == mine and { 1, 0.87, 0.5 } or { K.ClassRGB(p.class) })
      fs:SetTextColor(rr, gg, bb)
      local under = math.sin(s.a) > 0.25                       -- in front of the table: under the feet, where nobody stands
      local nx, ny = R.At(s.x, s.y, under and 0 or a and a.rmHigh or 2.1)
      local two = n <= 5 and e.title and 7 or 0                -- a second line: half of it further away
      local half = math.max(30, (fs:GetStringWidth() or 0) / 2 + 4)
      e.x, e.y = mid(nx, half, w - half), mid(ny + (under and 11 + two or -9 - two), 9 + two, h - 8 - two)
      put(fs, e.x, e.y)
      fs:Show()
      lines[#lines + 1] = e
    else fs:Hide() end
    R.PaintDie(i, p, s, best, worst)
    local t = R.lights[i]
    local light = p ~= best and p ~= worst and G.Looks.Look(p.name, "light") or {}        -- the gold and the red light go before anybody's own
    if light.rgb and not t then t = R.room:CreateTexture(nil, "ARTWORK", nil, -1) R.lights[i] = t end
    if t then
      R.PaintLight(t, light, m.yard * 3.6, m.yard * 2.2)
      local lx, ly = R.At(s.x, s.y, 0)
      put(t, lx, ly)
    end
  end
  R.Untouch(lines, n)
  for _, l in ipairs({ R.lights, R.tips }) do for i, t in pairs(l) do if i > n then t:Hide() end end end
  for i = n + 1, math.max(#R.names, #R.dice) do
    if R.names[i] then R.names[i]:Hide() end
    if R.dice[i] then R.dice[i]:Hide() R.dice[i].of = nil end
  end
  SC.End(R.sc)
  for _, g in ipairs({ { R.glowBest, best }, { R.glowWorst, worst } }) do
    local s = g[2] and R.spots[g[2].name]
    if s then
      local x, y = R.At(s.x, s.y, 0)
      put(g[1], x, y, m.yard * 3.6, m.yard * 2.2)
      g[1]:Show()
    else g[1]:Hide() end
  end
  R.PaintGold(best, gold)
  local big, sub = R.Words()
  R.big:SetText(big) R.sub:SetText(sub)
  local lies = R.pile.num > 0 and not R.pile.to               -- the gold lies in the middle: the words stand beside it, or over it
  local x, y = m.cx + (lies and n > 5 and m.yard * 0.62 or 0), m.my
  put(R.big, x, y - 11)
  put(R.sub, x, y + 14)
end

--- What a die shows: the roll, or the second roll while a tie is rolled off.
local function shows(p) return p.tieRoll and p.tieRoll > 0 and p.tieRoll or p.roll end

function R.PaintDie(i, p, s, best, worst)
  local d, v = die(i), shows(p)
  if not v then d:Hide() d.of = nil return end
  local size = R.m.die * (v > 999 and 1.45 or v > 99 and 1.16 or 1)
  R.DressDie(d, G.Looks.Look(p.name, "die"), v, size, p == best and R.GOLD or p == worst and R.RED or nil)
  d:Show()
  if d.rim and not R.moves["die" .. i] then d.ring:Show() end
  local of = p.name .. ":" .. v
  local x1, y1 = s.die[1], s.die[2]
  if d.of == of then if not R.moves["die" .. i] then put(d, x1, y1) end return end
  d.of = of                                              -- just rolled: thrown from the hand onto the felt
  local x0, y0 = R.At(s.x, s.y, 1.1)
  local arc = R.m.yard * 0.7
  put(d, x0, y0)
  d.n:Hide() d.ring:Hide()
  R.Move("die" .. i, R.FLY, function(k)
    put(d, x0 + (x1 - x0) * k, y0 + (y1 - y0) * k - arc * 4 * k * (1 - k))
    if d.pic.SetRotation then d.pic:SetRotation((1 - k) * 5) end
    if k >= 1 then d.n:Show() if d.rim then d.ring:Show() end end
  end)
end

--- The gold in the middle: as much as the gap is of the wager, and over to the winner when it is paid.
function R.PaintGold(best, gold)
  local m = R.m
  local num = 0
  if Game.state ~= "IDLE" and not R.picking then
    num = best and mid(math.floor(R.MAXCOINS * gold / math.max(1, Game.max) + 0.5), 5, R.MAXCOINS) or 0
  end
  local to = best and R.Paid() and R.spots[best.name]
  local few = #Game.order <= 5                             -- five at the table: room under the words; more: beside them
  local x1, y1 = m.cx - (few and 0 or m.yard * 1.05), m.my + m.yard * (few and 1.05 or 0.3)
  if to then
    local near = math.abs(to.die[1] - m.cx) < m.rx * 0.3
    x1 = m.cx + (to.die[1] - m.cx) * (near and 0.6 or 0.58)
    y1 = m.my + (to.die[2] - m.my) * (near and 0.4 or 0.2) + m.yard * 0.14
  end
  local size = m.yard * 0.26
  local SIDE = { 0, -1, 1, -0.5, 0.5 }
  local function lay(x, y)
    for i = 1, R.MAXCOINS do
      local c = R.coins[i]
      if i <= num then
        if not c then
          c = R.over:CreateTexture(nil, "BORDER", nil, (i - 1) % 9 - 1)
          c:SetTexture(R.ART .. "coin")
          R.coins[i] = c
        end
        local stack, up = SIDE[math.floor((i - 1) / 9) + 1], (i - 1) % 9
        put(c, x + stack * size * 1.1, y - up * size * 0.19 + (stack % 1 ~= 0 and size * 0.4 or 0), size, size)
        c:Show()
      elseif c then c:Hide() end
    end
  end
  local was = R.pile
  R.pile = { x = x1, y = y1, to = to and best.name or nil, num = num }
  if was and was.to == R.pile.to and R.moves.gold then return end
  if to and was and was.num > 0 and not was.to then
    G.Sound.Play("paid")
    R.Move("gold", R.SLIDE, function(k) lay(was.x + (x1 - was.x) * k, was.y + (y1 - was.y) * k) end)
  else R.moves.gold = nil lay(x1, y1) end
end

-- more than twenty: cards --------------------------------------------------------------------------------------------------
local function face(tex, p)
  local u = unitOf(p.name)
  local stand = p.race and G.DISPLAY[p.race] and G.DISPLAY[p.race][p.sex == 3 and 3 or 2]
  local key = u and "u" .. p.name or stand and "d" .. stand or "c" .. tostring(p.class)
  if tex.key == key then return end
  tex.key = key
  tex:SetTexCoord(0, 1, 0, 1)
  if u and SetPortraitTexture and pcall(SetPortraitTexture, tex, u) then return end
  if stand and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, tex, stand) then return end
  local c = p.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[p.class]
  tex:SetTexture(c and "Interface\\TargetingFrame\\UI-Classes-Circles" or "Interface\\Icons\\INV_Misc_QuestionMark")
  if c then tex:SetTexCoord(c[1], c[2], c[3], c[4]) end
end

local function card(i)
  local c = R.cards[i]
  if not c then
    c = CreateFrame("Frame", nil, R.over)
    c.edge = T.Glass.Rounded(c, "BACKGROUND", 8, 0, 0)
    c.ground = T.Glass.Wear(T.Glass.Rounded(c, "BACKGROUND", 8, 2, 1), "ground", "card", 1, true)
    c.face = c:CreateTexture(nil, "ARTWORK")
    c.name = words(c, 11, "ink", "CENTER")
    c.roll = words(c, 14, "ink", "CENTER")
    R.cards[i] = c
  end
  return c
end

function R.PaintCards(people, w, h)
  for _, list in ipairs({ R.names, R.dice, R.coins, R.lights, R.tips }) do for _, o in pairs(list) do o:Hide() end end
  for _, d in ipairs(R.dice) do d.of = nil end
  R.glowBest:Hide() R.glowWorst:Hide()
  R.pile = nil
  local best, worst = R.Ends()
  local mine = me()
  local function lay(i, p, x, y, cw, ch, edge, big)
    local c = card(i)
    c:SetSize(cw, ch)
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", R.room, "TOPLEFT", x, -y)
    local e = edge or R.Edge()
    own(c.edge, e):SetColorTexture(e[1], e[2], e[3], 1)
    c.edge:Fit() c.ground:Fit()
    local s = math.min(cw - 8, ch - (big and 84 or 38))
    c.face:SetSize(s, s)
    c.face:ClearAllPoints() c.face:SetPoint("TOP", c, "TOP", 0, -5)
    face(c.face, p)
    if c.big ~= big then c.big = big T.Glass.Size(c.roll, big and 40 or 14) end
    c.roll:ClearAllPoints() c.roll:SetPoint("BOTTOM", c, "BOTTOM", 0, big and 26 or 15)
    c.name:ClearAllPoints() c.name:SetPoint("BOTTOM", c, "BOTTOM", 0, big and 9 or 4)
    local word = p.name == mine and "You" or first(p.name)
    local size = big and 14 or #word > 7 and 10 or 11
    if c.size ~= size then c.size = size T.Glass.Size(c.name, size) end
    c.name:SetWidth(cw - 2)
    local t, crown = G.Titles.Shown(p.name), G.Looks.Look(p.name, "head")
    local free = cw - 4 - #word * size * 0.62                          -- the crown, then the coins, only where they fit
    crown = crown.art and free > 14 and R.Crown(crown, 14) or ""
    if crown ~= "" then free = free - 14 end
    c.name:SetText(crown .. (t and free > t.coins * 9 and G.Titles.Coins(t, 9) or "") .. word)
    local _, r, g, b = own(c.name, p.name == mine and { 1, 0.87, 0.5 } or { K.ClassRGB(p.class) })
    c.name:SetTextColor(r, g, b)
    local v = shows(p)
    c.roll:SetText(v == 0 and "-" or v or "")
    local _, r2, g2, b2 = own(c.roll, edge or { 1, 1, 1 })
    c.roll:SetTextColor(r2, g2, b2)
    c:Show()
  end
  local i = 0
  if best then
    lay(1, best, w * 0.015, h * 0.18, w * 0.16, h * 0.49, R.GOLD, true)
    lay(2, worst, w * 0.825, h * 0.18, w * 0.16, h * 0.49, { 1, 0.42, 0.33 }, true)
    i = 2
  end
  local rest = {}
  for _, p in ipairs(R.Rolled()) do if p ~= best and p ~= worst then rest[#rest + 1] = p end end
  for _, p in ipairs(people) do if not p.roll then rest[#rest + 1] = p end end
  local COLS = 8
  local cw, ch = w * 0.63 / COLS, h * 0.83 / math.max(3, math.ceil(#rest / COLS))
  ch = math.min(ch, cw * 1.5)
  for j, p in ipairs(rest) do
    lay(i + j, p, w * 0.185 + ((j - 1) % COLS) * cw + 2, h * 0.03 + math.floor((j - 1) / COLS) * ch, cw - 4, ch - 5)
  end
  for j = i + #rest + 1, #R.cards do R.cards[j]:Hide() end
  local big, sub = R.Words()
  R.big:SetText(big) R.sub:SetText(sub)
  local y = h * (#people == 0 and R.Offer() and 0.42 or 0.90)
  put(R.big, w / 2, y)
  put(R.sub, w / 2, y + 23)
end

-- the wager ------------------------------------------------------------------------------------------------------------------
function R.PaintBets()
  local v, hit = tonumber(db().wager) or 100, false
  for _, b in ipairs(R.bets.keys) do
    local on = b.v == v
    hit = hit or on
    if on then paintKey(b, true) else b:Kind("card") end
  end
  if not (R.box.HasFocus and R.box:HasFocus()) then R.box:SetText(hit and "" or tostring(v)) end
  local e = hit and R.Edge() or R.GOLD
  own(R.other.edge, e):SetColorTexture(e[1], e[2], e[3], 1)
  for i, b in ipairs(R.bets.kinds) do
    if i == (db().lohi and 2 or 1) then paintKey(b, true) else b:Kind("card") end
  end
end

-- the lists --------------------------------------------------------------------------------------------------------------------
R.ROW = 34
local function row(i)
  local r = R.list.rows[i]
  if not r then
    r = CreateFrame("Frame", nil, R.list)
    r:SetHeight(R.ROW)
    r:SetPoint("TOPLEFT", R.list, "TOPLEFT", 16, -36 - (i - 1) * R.ROW)
    r:SetPoint("RIGHT", R.list, "RIGHT", -16, 0)
    r.line = r:CreateTexture(nil, "BORDER")
    r.line:SetHeight(1)
    r.line:SetPoint("BOTTOMLEFT") r.line:SetPoint("BOTTOMRIGHT")
    r.line:SetColorTexture(1, 1, 1, 0.08)
    r.a = words(r, 14, "ink", "LEFT")
    r.a:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.key = T.Glass.Key(r, { w = 74, h = 26, size = 12, word = "", night = true, fn = function(self) if self.fn then self.fn() end end })
    r.key:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r.b = words(r, 15, "ink", "RIGHT")
    r.b:SetPoint("RIGHT", r, "RIGHT", -88, 0)
    r.c = words(r, 13, "dim", "RIGHT")
    r.c:SetPoint("RIGHT", r, "RIGHT", -190, 0)
    R.list.rows[i] = r
  end
  return r
end

--- The list's lines: { text, mid, gold, colour, dim, key = { word, tip, fn } }.
--- THE DEBTS AND THE BOARD, as what they are (the kit's Hub.lua says which words there are). This window writes them as lines (R.Lines), the
--- phone and every other device in its own way: one list for all.
function R.Things(page)
  local out, mine = {}, me()
  if page == "DEBTS" then
    for _, l in ipairs(UI:DebtLines()) do
      local d = l.debt
      if l.toggle then
        out[#out + 1] = { is = "line", word = ("%d between other people"):format(l.n), tone = "quiet", key = { word = UI.showOthers and "Hide" or "Show", looks = true,
          fn = function() UI.showOthers = not UI.showOthers UI:Refresh() end } }
      else
        local pay = d.from == mine
        out[#out + 1] = { is = "debt", from = d.from, to = d.to, gold = d.amount, you = pay and "owe" or d.to == mine and "get" or nil, quiet = l.other, note = l.honour and "on their honour" or nil,
          key = pay and { word = "Pay", why = "Opens a trade and puts the gold in", fn = function() G.Trade.Pay(d.to) end }
            or { word = "Paid", why = "Takes it off the list. Everybody with the addon hears it", fn = function() UI.MarkPaid(d) end } }
      end
    end
  else
    for i, e in ipairs(G.Board()) do
      local r = e.r
      out[#out + 1] = { is = "person", place = i, name = e.name, you = e.name == mine or nil, note = ("%d won, %d lost"):format(r.wins, r.losses) .. (G.Titles.Shown(e.name) and ", " .. G.Titles.Shown(e.name).word or ""), value = { change = r.net } }
    end
    if #out == 0 then out[1] = { is = "line", word = R.EMPTY.BOARD, tone = "quiet" } end
    local n = G.Witness.Waiting()
    if n > 0 then out[#out + 1] = { is = "line", tone = "quiet", word = n == 1 and "1 more round waits: only one person saw it" or n .. " more rounds wait: only one person saw them" } end
  end
  if #out == 0 then out[1] = { is = "line", word = R.EMPTY[page], tone = "quiet" } end
  return out
end
R.EMPTY = { DEBTS = "Nobody owes anybody", BOARD = "Nobody has played a round yet" }

function R.Lines()
  local out = {}
  for i, t in ipairs(R.Things(R.tab)) do
    local key = t.key and { word = t.key.word, tip = t.key.why, fn = t.key.fn }
    if t.is == "debt" then
      out[i] = { text = T.Hub.Owes(t), gold = K.Gold(t.gold), dim = t.quiet, colour = t.you == "owe" and "warn" or t.you == "get" and "good" or nil, mid = t.note, key = key }
    elseif t.is == "person" then
      local net = t.value.change
      out[i] = { text = t.place .. "   " .. (t.you and "You" or t.name), mid = t.note, gold = (net >= 0 and "+" or "-") .. K.Gold(math.abs(net)), colour = net >= 0 and "good" or "warn" }
    else out[i] = { text = t.word, dim = t.tone == "quiet", key = key } end
  end
  return out
end

function R.PaintList()
  local lines = R.Lines()
  local h = R.room:GetHeight() or 0
  if h < 50 then h = R.H - T.Glass.HEAD - R.FOOT end
  local fit = math.max(1, math.floor((h - 40) / R.ROW))
  R.scroll = mid(R.scroll or 0, 0, math.max(0, #lines - fit))
  for i = 1, math.max(fit, #R.list.rows) do
    local l = i <= fit and lines[i + R.scroll]
    if l then
      local r = row(i)
      r.a:SetText(l.text) r.b:SetText(l.gold or "") r.c:SetText(l.mid or "")
      T.Glass.Wear(r.a, "ink", l.dim and "dim" or "ink", nil, true)
      T.Glass.Wear(r.b, "ink", l.dim and "dim" or l.colour or "ink", nil, true)
      if l.key then setKey(r.key, l.key) else r.key:Hide() end
      r:Show()
    elseif R.list.rows[i] then R.list.rows[i]:Hide() end
  end
  local L = R.list
  if R.tab == "BOARD" then
    -- two boards side by side, the one you look at gold: PUG = everything, GUILD = only among guildmates
    local guild, name = G.Scope() == "guild", G.MyGuild()
    L.head:SetText(guild and "Only games inside your guild" or "Every round, whoever played")
    setKey(L.key, { word = "Pug", tip = "All of it: every round, whoever played", fn = function() G.Own.scope("all") R.scroll = 0 R.Paint() end })
    setKey(L.key2, { word = "Guild", tip = name and "Only games where both are in your guild" or "You are in no guild", off = not name,
      fn = function() G.Own.scope("guild") R.scroll = 0 R.Paint() end })
    paintKey(guild and L.key2 or L.key, true)
    setKey(L.key3, { word = "Ask the group", tip = "For rounds you were not there for. One counts when two different people who saw it say the same", fn = function() Game.Sync(true) R.Say("Asked the group", "good") end })
  else
    L.head:SetText("What is still owed")
    L.key:Hide() L.key2:Hide() L.key3:Hide()
  end
end

--------------------------------------------------------------------
-- what the game tells us
--------------------------------------------------------------------
--- A word at the top for a few seconds: for you alone.
function R.Say(text, colour)
  R.aside = { text = text, colour = colour, till = now() + 5 }
  R.PaintHead()
  R.Wake()
end

--- A roll is said at the top too, once its die has landed; rolls that come on top of each other: each for a moment, the newest stays.
R.NEWS = { least = 0.6, hold = 1.6 }
function R.News()
  local n, t = R.newsNext, now()
  if n and t >= n.from then R.news, R.newsNext = n, nil end
  return R.news and t >= R.news.from and t < R.news.till and R.news or nil
end
function R.OnRoll(name, roll)
  local wait = R.Cards(#Game.order) and 0 or R.FLY
  local at = R.news and math.max(now() + wait, R.news.from + R.NEWS.least) or now() + wait
  local one = { name = name, roll = roll, from = at, till = at + R.NEWS.hold }
  if R.news and now() < R.news.till then R.newsNext = one else R.news, R.newsNext = one, nil end
  for _, t in ipairs({ one.from, one.till }) do K.After(t - now() + 0.02, function() if R.news == one or R.newsNext == one then R.PaintHead() end end) end
  R.Paint()
  if R.Cards(#Game.order) then return end
  local worth = Game.Worth(roll)
  if worth == 1 or worth == Game.max then               -- the worst roll there is gets a laugh, the best one a cheer
    for _, p in ipairs(R.People()) do
      if p.name ~= name then R.Emote(p.name, worth == 1 and ANIM.laugh or ANIM.cheer, 3) end
    end
    R.Emote(name, worth == 1 and ANIM.cry or ANIM.flex, 3)
  end
end

function R.OnResult(winner, loser)
  R.Paint()
  local mine = me()
  G.Sound.Play(mine == winner and "win" or mine == loser and "lose" or "done")
  for _, p in ipairs(R.People()) do
    if p.name == winner then R.Emote(p.name, G.Looks.Look(p.name, "move").anim, 8)
    elseif p.name == loser then R.Emote(p.name, ANIM.cry, 8)
    else R.Emote(p.name, ANIM.applaud, 3) end
  end
end

--------------------------------------------------------------------
-- open and close
--------------------------------------------------------------------
function R.Frame() if db().small then return R.BuildBar() end return R.Build() end
function R.Shown() return (R.f and R.f:IsShown() or R.bar and R.bar:IsShown()) and true or false end

function R.Show()
  local f = R.Frame()
  if db().combat ~= false and InCombatLockdown and InCombatLockdown() then R.pending = true return end
  if UI.frame then UI.frame:Hide() end
  if not f:IsShown() then R.known = nil R.Hello() end
  f:Show()
  R.Paint()
end
function R.Hide()
  if R.f then R.f:Hide() end
  if R.bar then R.bar:Hide() end
end

-- IN FRONT OF THE WINDOW FROM BEFORE: everybody keeps calling UI, and UI asks which window is on.
local was = {}
for _, k in ipairs({ "Show", "Toggle", "Refresh", "CombatHide", "CombatShow", "OnRoll", "OnResult", "Event" }) do was[k] = UI[k] end
function UI:Show() if R.On() then return R.Show() end return was.Show(self) end
function UI:Toggle()
  if not R.On() then return was.Toggle(self) end
  if R.Shown() then R.Hide() else R.Show() end
end
function UI:Refresh()
  if R.On() then return R.Paint() end
  return was.Refresh(self)
end
function UI:CombatHide()
  if not R.On() then return was.CombatHide(self) end
  if db().combat == false or not R.Shown() then return end
  R.pending = true
  R.Hide()
end
function UI:CombatShow()
  if not R.On() then return was.CombatShow(self) end
  if not R.pending then return end
  R.pending = nil
  if db().combat ~= false and not db().neverOpen then R.Show() end
end
function UI:OnRoll(...) if R.On() then return R.OnRoll(...) end return was.OnRoll(self, ...) end
function UI:OnResult(...) if R.On() then return R.OnResult(...) end return was.OnResult(self, ...) end
--- `new` = something the room does not show by itself (a wrong roll, a 1 that came too late, a debt paid). Who won and who
--- opened a table stands on the felt already: nothing is said twice.
function UI:Event(text, colour, new)
  if R.On() then if new and R.Shown() then R.Say(text, colour) end return end
  return was.Event(self, text, colour)
end

--- This window, or the one from before (the options row and `/bisgamba classic`).
function R.Classic(on)
  local open = R.Shown() or (UI.frame and UI.frame:IsShown())
  R.Hide()
  if UI.frame then UI.frame:Hide() end
  db().classic = on and true or nil
  if open then UI:Show() end
end
G.Own.classic = R.Classic
