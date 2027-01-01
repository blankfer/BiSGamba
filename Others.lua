--[[
  BiS Gamba :: Others.lua - SOMEBODY ELSE'S GAME ON OUR TABLE (1 Jan 2027).

  Arn: "what if we open this up to other gamba apps ... it'll read the party and raid chat and if someone is running a gamba game we detect
  the wording and ask if they want to use the gamba up for this game and learn how to make it work".

  WE READ CHAT AND NOTHING ELSE. No other addon's code or messages, and this file never writes a word in chat: the only thing that is ever
  typed is your own 1, when you press Join.

    1. NOTICE   somebody in the group asks for a 1 and names a number, and somebody types it
    2. ASK      once, in our own window: Show it here / Not this one
    3. FOLLOW   who sits there comes from the 1s, the dice are the game's own roll lines. A tie is rolled off the way their chat does it
    4. COMPARE  the rolls say who pays whom and how much. The host's last line has to say the same: then it is written down, and this
                wording comes to the table by itself from now on. If not, it was only shown: no debt, no board

  THE HOST'S WORD IS NEVER ENOUGH, and neither is our guess: it takes both, and every 1 and roll seen by this client (W.Verdict, the same
  judge as for our own tables). Somebody with their own gamba addon hears nothing from us.
]]
local G = BiSGamba
local K, Game, W, R, UI = G.Kit, G.Game, G.Witness, G.Room, G.UI
local O = { yes = {}, no = {}, last = {} }
G.Others = O
O.SETTLE = 1.5                          -- a Gamba of our own that opened says so within this: its table wins
O.NEAR = 15                             -- an opening in two lines: the number stood in the line before, or comes in the next
O.WAIT = 12                             -- seconds the host has to say who won
O.TTL = 150                             -- nothing heard for this long: that game is over
O.KEEP = 20                             -- wordings remembered

local function db() return K.DB() end
local function me() return K.MyName() end
local function now() return GetTime() end
local function set(...) local t = {} for _, k in ipairs({ ... }) do t[k] = true end return t end

--------------------------------------------------------------------
-- reading a line
--------------------------------------------------------------------

--- Plain small letters: no colours, no icons, no quotes, 1,000 is 1000.
function O.Plain(text)
  text = tostring(text or ""):gsub("|c[nN].-:", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", " "):gsub("{.-}", " ")
  text = text:lower():gsub("[\"'`%*%[%]%(%)<>!%?:;=_|~#]", " ")
  text = text:gsub("(%d),(%d%d%d)%f[%D]", "%1%2"):gsub("(%d),(%d%d%d)%f[%D]", "%1%2")
  text = text:gsub("[%.,]+%s", " "):gsub("[%.,]+$", ""):gsub("%s+", " ")
  return (text:gsub("^ ", ""):gsub(" $", ""))
end

local TIME = set("s", "sec", "secs", "second", "seconds", "min", "mins", "minute", "minutes", "am", "pm", "h", "x")
--- The numbers in a plain line that could be gold or a roll: { n, at }. Seconds are not, nor is the 1 that is asked for, nor a number in a name.
function O.Numbers(low)
  local out = {}
  for at, num, stop in low:gmatch("()(%d+%.?%d*)()") do
    local unit, v = low:sub(stop):match("^ ?(%a*)") or "", tonumber(num)
    local k = low:sub(stop):match("^(%a*)")
    if k == "k" then v = v and v * 1000 end
    local before = at > 1 and low:sub(at - 1, at - 1) or " "
    if v and v >= 2 and v <= G.MAX_ROLL and v == math.floor(v) and not TIME[unit] and not before:find("[%a\128-\255%.]") then out[#out + 1] = { n = v, at = at } end
  end
  return out
end

local VERBS = { "type", "press", "enter", "say", "put", "write", "send", "hit", "post" }
local PLAY = { "gamb", "roll", "wager", "bet", "gold", "casino", "hi%-?lo", "high%-?low", "lo%-?hi", "stake" }
--- The lowest wins: only when somebody says so in words.
local function lowWins(low) return (low:find("lo%-?hi%f[%A]") or low:find("%f[%a]low%a* %a*%s?wins?%f[%A]")) and true or nil end
--- Does this line ask people to type a 1 for a game? Answers { max, stakes, lohi } (max nil = it names no number).
function O.Invites(text)
  if not tostring(text or ""):find("1", 1, true) then return nil end                        -- nearly every line of a raid's chat ends here
  local low = O.Plain(text)
  if low:find("death ?roll") then return nil end                                          -- one against one: that has a page of its own
  local asks = low:find("%f[%d%+%-]%+?1 to [jpeg]%a+")
  for _, v in ipairs(VERBS) do asks = asks or low:find("%f[%a]" .. v .. "[%a ]? ?%a? ?%a? ?%+?1%f[^%d%.,k%-]") or low:find("%f[%a]" .. v .. " %a%a%a?%a? %+?1%f[^%d%.,k%-]") end
  if not asks then return nil end
  local play = false
  for _, w in ipairs(PLAY) do if low:find("%f[%a]" .. w) then play = true end end
  local nums = O.Numbers(low)
  if not play and not low:find("%dg%f[%A]") then return nil end
  local best, stakes = nil, {}
  for _, e in ipairs(nums) do stakes[e.n] = true if not best or e.n > best then best = e.n end end
  local range = low:match("%f[%d]1 ?%- ?(%d+)") or low:match("roll (%d+)")                  -- what is rolled beats what is paid
  range = tonumber(range)
  if range and stakes[range] then best = range end
  return { max = best, stakes = stakes, lohi = lowWins(low) }
end

local LOSE = set("owes", "owe", "pays", "pay", "loses", "lost", "loser")
local WIN = set("wins", "won", "win", "beats", "beat", "collects", "receives", "gets", "winner")
local OWE = set("owes", "owe", "pays", "pay")
local LABEL = { winner = "win", loser = "lose" }
--- Who won and who pays, as a line of chat says it: { win, lose, owed, nums }. `names` = who sits there. Nothing is guessed: no word for it, no answer.
function O.Read(text, names)
  local low = " " .. O.Plain(text) .. " "
  local firsts, hits = {}, {}
  for _, n in ipairs(names) do local f = n:lower():match("^%S+") firsts[f] = (firsts[f] or 0) + 1 end
  for _, n in ipairs(names) do
    local whole = n:lower()
    local f = whole:match("^%S+")
    local look, from = firsts[f] == 1 and f or whole, 1
    while true do
      local a, b = low:find(look, from, true)
      if not a then break end
      if low:sub(a, a + #whole - 1) == whole then b = a + #whole - 1 end
      if not low:sub(a - 1, a - 1):find("[%w\128-\255]") and not low:sub(b + 1, b + 1):find("[%w\128-\255]") then hits[#hits + 1] = { name = n, a = a, b = b } end
      from = b + 1
    end
  end
  if #hits == 0 then return nil end
  table.sort(hits, function(x, y) return x.a < y.a end)
  local said, bad = {}, false
  local function put(kind, name) if said[kind] and said[kind] ~= name then bad = true end said[kind] = name end
  local owed
  for i, h in ipairs(hits) do
    local nxt = hits[i + 1]
    local words = {}
    for at, w in low:sub(h.b + 1, nxt and nxt.a - 1 or -1):gmatch("()(%a+)") do words[#words + 1] = { w = w, at = h.b + at } end
    local last = words[#words]
    if nxt and last and LABEL[last.w] then put(LABEL[last.w], nxt.name) words[#words] = nil end       -- "winner: A"
    if i == 1 then local w = low:sub(1, h.a - 1):match("(%a+)[ %-]*$") if w and LABEL[w] then put(LABEL[w], h.name) end end
    for _, e in ipairs(words) do
      if LOSE[e.w] or WIN[e.w] then
        put(LOSE[e.w] and "lose" or "win", h.name)
        if OWE[e.w] and not owed then for _, v in ipairs(O.Numbers(low)) do if v.at > e.at then owed = v.n break end end end
        break
      end
    end
  end
  local others, n = {}, 0
  for _, h in ipairs(hits) do if not others[h.name] then others[h.name] = true n = n + 1 end end
  if n == 2 and (said.win == nil) ~= (said.lose == nil) then
    for name in pairs(others) do if name ~= (said.win or said.lose) then said[said.win and "lose" or "win"] = name end end
  end
  if bad or said.win == nil and said.lose == nil or said.win == said.lose then return nil end
  said.owed, said.nums = owed, {}
  for _, e in ipairs(O.Numbers(low)) do said.nums[e.n] = true end
  return said
end

--- The line without what changes from round to round: names and numbers.
function O.Shape(text)
  local low = " " .. O.Plain(text) .. " "
  for _, u in ipairs(K.GroupUnits()) do
    local n = UnitExists(u) and K.Whole(u)
    if n then
      for _, w in ipairs({ n:lower(), n:lower():match("^%S+") }) do
        low = low:gsub("([^%w\128-\255])" .. w:gsub("%p", "%%%0") .. "%f[^%w\128-\255]", "%1@")
      end
    end
  end
  return (low:gsub("%d+%.?%d*k?", "#"):gsub("[%p]+", function(p) return p:find("[@#]") and p or " " end):gsub("%s+", " "):sub(1, 120))
end

--- An addon for this of your own: then you have your window, and we keep quiet.
function O.Own()
  if O.own ~= nil then return O.own end
  O.own = false
  local A = C_AddOns or _G
  if not (A.GetNumAddOns and A.GetAddOnInfo and A.IsAddOnLoaded) then return false end
  for i = 1, A.GetNumAddOns() do
    local ok, name, title = pcall(A.GetAddOnInfo, i)
    local low = ok and ((K.Plain(name) or "") .. " " .. (K.Plain(title) or "")):lower() or ""
    if (low:find("gambl") or low:find("gamba") or low:find("casino") or low:find("hilo") or low:find("deathroll")) and not low:find("^bis") and A.IsAddOnLoaded(i) then O.own = true end
  end
  return O.own
end

--------------------------------------------------------------------
-- notice and ask
--------------------------------------------------------------------
local function wording() local d = db() d.wording = type(d.wording) == "table" and d.wording or {} return d.wording end
local function on(g) return g ~= nil and Game.theirs == g end

--- It is theirs, it is on, and nobody here runs or plays anything else.
local function free() return not Game.Active() and not (G.Deathroll and G.Deathroll.Waiting()) end
--- A game is waiting for your yes.
function O.Asking()
  local g = O.g
  return g ~= nil and g.asked and not g.over and not O.no[g.host] and Game.theirs ~= g and free() and g or nil
end

local function watch(g)
  K.After(60, function()
    if O.g ~= g or g.over then return end
    if now() - g.touched > O.TTL then O.Close(g) else watch(g) end
  end)
end

local function begin(host, text, inv)
  local old = O.g
  if old and on(old) and not old.over then O.Close(old) end
  local before = O.last[host]
  local g = { host = host, at = now(), touched = now(), max = inv.max, stakes = inv.stakes, lohi = inv.lohi, log = {}, seat = {}, seats = 0, shape = O.Shape(text) }
  if not g.max and before and now() - before.at <= O.NEAR then g.max, g.stakes, g.lohi = before.max, before.stakes, g.lohi or before.lohi end
  g.known = wording()[g.shape]
  if g.known then g.flat = g.known.flat end                                                -- that the lowest wins has to be said every time
  O.g = g
  W.Open()                                                                                 -- what the judge has seen starts here
  watch(g)
  K.After(O.SETTLE + 0.1, function() O.Consider(g) end)
end

--- Enough to ask? It has a number, somebody is in, and no Gamba of ours is behind it.
function O.Consider(g)
  if O.g ~= g or g.over or g.asked or on(g) or not g.max or g.seats == 0 or now() - g.at < O.SETTLE or O.no[g.host] or not free() then return end
  g.asked = true
  if (g.known or O.yes[g.host]) and not R.picking then return O.Take(true) end
  if not O.told or O.told ~= g.host then
    O.told = g.host
    K.Print(("%s runs a game in chat, /roll %d. /bisgamba follow shows it on your table"):format(g.host, g.max))
  end
  UI:AutoShow()
  UI:Refresh()
end

--- Yes: everything heard so far is laid on the table, then it goes on live.
function O.Take(itself)
  local g = O.g
  if not g or g.over or not g.max or on(g) or not free() then return false end
  O.yes[g.host], O.no[g.host] = true, nil
  R.picking = nil
  K.Fresh(g.max)
  Game.host, Game.state, Game.theirs = g.host, "JOIN", g
  Game.lohi, Game.flat = g.lohi or false, g.flat or false
  O.still = true                                                                           -- what is past is not played again, die by die
  for _, e in ipairs(g.log) do O.Do(g, e) end
  O.still = nil
  if itself then G.Sound.Play("open") UI:AutoShow() end
  UI:Refresh()
  return true
end

--- No, or not any more. Their chat goes on without us, and this wording is asked about again another day.
function O.No()
  local g = O.g
  if not g then return end
  O.no[g.host], O.yes[g.host] = true, nil
  wording()[g.shape] = nil
  O.Close(g, true)
end

function O.Close(g, keep)
  if on(g) and Game.Active() then
    Game.state, Game.host = "IDLE", nil
    K.Fresh(Game.max)
  end
  if not keep then g.over = true if O.g == g then O.g = nil end end
  UI:Refresh()
end
--- A table of our own kind was opened: that one tells us everything itself.
function O.Real() if O.g then O.Close(O.g) end end

--------------------------------------------------------------------
-- what comes in
--------------------------------------------------------------------
local function push(g, kind, a, b, c)
  g.touched = now()
  local e = { kind, a, b, c, at = now() }
  if on(g) then return O.Do(g, e) end
  if #g.log < 400 then g.log[#g.log + 1] = e end
end

--- A line in party or raid chat.
function O.Chat(text, sender, where)
  if db().others == false or where == "CHAT_MSG_SAY" then return end
  if Game.Active() and not Game.theirs then return end
  local who = K.Canon(K.Bare(sender))
  if not who then return end
  local short = (text or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
  local one = (short == "1" or short == "+1" or short == "in") and "seat" or (short == "-1" or short == "out") and "out" or nil
  local g = O.g
  if g and not g.over and now() - g.touched > O.TTL then O.Close(g) g = nil end
  if one then
    if not g or g.over or (G.Deathroll and G.Deathroll.Claims(who)) or not K.InGroup(who) then return end
    if one == "seat" and not g.seat[who] then g.seat[who], g.seats = true, g.seats + 1
    elseif one == "out" and g.seat[who] then g.seat[who], g.seats = nil, g.seats - 1 end
    push(g, one, who)
    if O.Asking() == g then return UI:Refresh() end                                        -- the table counts along while it asks
    return O.Consider(g)
  end
  if who == me() or not text:find("%a") or not K.InGroup(who) then return end
  local ours = g and not g.over and g.host == who
  local inv = O.Invites(text)
  if inv and not (ours and (g.rolled and not inv.max or not g.rolled and (not inv.max or not g.max or inv.max == g.max))) then
    if (ours or not g or g.over or not on(g) and g.seats == 0) and not O.Own() and not (G.Deathroll and G.Deathroll.Waiting()) then begin(who, text, inv) end
    return
  end
  if not ours then
    if not text:find("%d") then return end
    local low = O.Plain(text)
    for _, w in ipairs(PLAY) do
      if low:find("%f[%a]" .. w) then
        local nums = O.Numbers(low)
        if #nums > 0 then
          local top, stakes = 0, {}
          for _, e in ipairs(nums) do stakes[e.n] = true top = math.max(top, e.n) end
          O.last[who] = { at = now(), max = top, stakes = stakes, lohi = lowWins(low) }
        end
        break
      end
    end
    return
  end
  if not g.max and now() - g.at <= O.NEAR then                                             -- the number comes in the next line
    for _, e in ipairs(O.Numbers(O.Plain(text))) do g.stakes[e.n] = true g.max = math.max(g.max or 0, e.n) end
    O.Consider(g)
  end
  push(g, "host", text)
end

--- A roll line of the game.
function O.Roll(name, roll, lo, hi)
  local g = O.g
  if not g or g.over or lo ~= 1 or not g.seat[name] then return end
  if hi == g.max then g.rolled = true end
  push(g, "roll", name, roll, hi)
end

--------------------------------------------------------------------
-- follow
--------------------------------------------------------------------
function O.Do(g, e)
  local kind, a, b, c = e[1], e[2], e[3], e[4]
  if kind == "seat" then
    if not (Game.state == "JOIN" or Game.state == "ROLL" and not g.first) or Game.players[a] then return end
    K.Player(a)
    W.ones[a] = W.ones[a] or e.at
    if not O.still then UI:Refresh() UI:Seated(a) end
  elseif kind == "out" then
    if g.first or not Game.players[a] then return end
    K.Drop(a)
    W.ones[a] = nil
    if not O.still then UI:Refresh() end
  elseif kind == "roll" then O.OnRoll(g, a, b, c, e.at)
  else O.HostSaid(g, a, e.at) end
end

local function go(g, at)
  if Game.state ~= "JOIN" or #Game.order < 2 then return false end
  Game.state = "ROLL"
  if W.round then W.round.go = at end
  if not O.still then if not Game.CanRoll() then G.Sound.Play("go") end UI:Refresh() end
  return true
end

local LATER = { "second", "sec", "secs", "soon", "last", "wait", "until", "before", "when", "will", "minute", "join", "starting" }
function O.HostSaid(g, text, at)
  if g.over then return end
  local low, shape = O.Plain(text), O.Shape(text)
  if not g.first and not Game.lohi and lowWins(low) then Game.lohi, g.lohi = true, true if not O.still then UI:Refresh() end end      -- a rule counts before the first roll, never after it
  if not g.ready and (low:find("cancel") or low:find("call%a* off") or low:find("abort")) then return O.Close(g) end
  if Game.state == "JOIN" then
    local now_ = g.known and g.known.go and g.known.go == shape
    if not now_ and low:find("%f[%a]roll") and not O.Invites(text) then
      now_ = true
      for _, w in ipairs(LATER) do if low:find("%f[%a]" .. w .. "%a*") then now_ = false end end
    end
    g.line = shape
    if now_ and go(g, at) then g.go = shape end
    return
  end
  local said = O.Read(text, Game.order)
  if not said then return end
  if not g.ready then                                                                       -- somebody never rolled, or we missed it: the chat has an end, we do not
    g.told = at
    K.After(O.WAIT, function() if O.g == g and not g.ready and not g.over and (g.heard or 0) <= at then O.End(g, "not everybody rolled") end end)
    return
  end
  g.said = g.said or { nums = {} }
  for _, k in ipairs({ "win", "lose", "owed" }) do
    if said[k] then if g.said[k] and g.said[k] ~= said[k] then g.said.bad = true end g.said[k] = said[k] end
  end
  for n in pairs(said.nums) do g.said.nums[n] = true end
  O.Try(g)
end

function O.OnRoll(g, name, roll, hi, at)
  local p = Game.players[name]
  if not p or g.ready or g.over then return end
  if hi ~= Game.max then
    -- two people roll another number than we took for it: theirs is right
    if g.first then return end
    g.other = g.other or {}
    local l = g.other[hi] or {}
    g.other[hi] = l
    l[#l + 1] = { name, roll, at }
    if l[1][1] == name then return end
    g.stakes[Game.max] = true
    Game.max, g.max, g.other = hi, hi, nil
    g.rolled = true
    for _, r in ipairs(l) do O.OnRoll(g, r[1], r[2], hi, r[3]) end
    return
  end
  if Game.state == "JOIN" then
    if not go(g, at) then return end
    g.go = g.line
  end
  if Game.state == "ROLL" then
    if p.roll then return end
    p.roll, g.first = roll, true
  elseif Game.state == "TIE" then
    if not Game.tied[name] then
      local other = Game.tieKind == "high" and g.bottom or g.top
      local theirs, begun = false, false
      for _, n in ipairs(other) do if n == name and #other > 1 then theirs = true end end
      for n in pairs(Game.tied) do if Game.players[n].tieRoll then begun = true end end
      if not theirs then return end
      if begun then g.spare[name] = g.spare[name] or roll return end
      Game.tieKind, Game.tied = Game.tieKind == "high" and "low" or "high", {}              -- their chat settles the other end first
      for _, n in ipairs(other) do Game.tied[n] = true end
    end
    if p.tieRoll then return end
    p.tieRoll = roll
  else return end
  g.heard = at
  if not O.still then UI:OnRoll(name, roll) end
  O.Count(g, at)
end

local function tie(g, kind, names, at)
  if Game.state == "TIE" then W.TieOver() end                                               -- the one before it
  Game.state, Game.tieKind, Game.tied, g.tie = "TIE", kind, {}, true
  for _, n in ipairs(names) do Game.tied[n] = true Game.players[n].tieRoll = nil end
  for _, n in ipairs(names) do if g.spare[n] then Game.players[n].tieRoll, g.spare[n] = g.spare[n], nil end end
  if not O.still then if Game.tied[me()] then G.Sound.Play("tie") end UI:Refresh() end
  return O.Count(g, at)
end

--- Everybody has rolled: who is on top, who is at the bottom, and who has to roll again.
function O.Count(g, at)
  if #Game.Missing() > 0 or #Game.order < 2 then return end
  if Game.state == "ROLL" then
    local list = Game.Sorted("roll")
    local high, low = list[1].roll, list[#list].roll
    if high == low then                                                                    -- all the same: everybody again
      for _, p in ipairs(list) do p.roll, p.tieRoll = nil, nil end
      local w = W.round
      if w then w.go, w.high, w.low, w.set, w.left, w.broken = at + 0.001, nil, nil, nil, nil, nil end
      if not O.still then UI:Refresh() end
      return
    end
    Game.high, Game.low, g.top, g.bottom, g.spare = high, low, {}, {}, {}
    for _, p in ipairs(list) do
      if p.roll == high then g.top[#g.top + 1] = p.name end
      if p.roll == low then g.bottom[#g.bottom + 1] = p.name end
    end
  else
    local best, same = nil, {}
    for n in pairs(Game.tied) do
      local v = Game.Worth(Game.players[n].tieRoll)
      if not best or Game.tieKind == "high" and v > best or Game.tieKind == "low" and v < best then best, same = v, {} end
      if v == best then same[#same + 1] = n end
    end
    if #same > 1 then return tie(g, Game.tieKind, same, at) end
    g[Game.tieKind == "high" and "top" or "bottom"] = same
  end
  if #g.top > 1 then return tie(g, "high", g.top, at) end
  if #g.bottom > 1 then return tie(g, "low", g.bottom, at) end
  g.ready = { win = g.top[1], lose = g.bottom[1] }
  if not O.still then UI:Refresh() end
  K.After(O.WAIT, function() if O.g == g and not g.over then O.End(g, "the last line in chat did not say it the way the rolls do") end end)
end

--------------------------------------------------------------------
-- compare, and only then write it down
--------------------------------------------------------------------

--- One number for one round, the same on everybody's computer, so two people who saw it speak of the same one.
function O.Id(g)
  local parts = { g.host, tostring(Game.max) }
  local names = {}
  for i, n in ipairs(Game.order) do names[i] = n end
  table.sort(names)
  for _, n in ipairs(names) do parts[#parts + 1] = n .. tostring(Game.players[n].roll) .. "." .. tostring(Game.players[n].tieRoll) end
  local a, b = 7, 11
  for c in table.concat(parts, "/"):gmatch(".") do a, b = (a * 131 + c:byte()) % 16777213, (b * 257 + c:byte()) % 16777199 end
  local id = ("o%06x%06x%x"):format(a, b, math.floor(K.Now() / 600))
  while db().rounds[id] do id = id .. "b" end
  return id
end

function O.Try(g)
  local s, r = g.said, g.ready
  if g.over or not (s and r and s.win and s.lose) or s.bad then return end
  -- the exact opposite is NEVER read as "then the lowest wins here": a host who rolled the lowest would only have to say so (the probe found it, 1 Jan 2027)
  if s.win == r.lose and s.lose == r.win then return O.End(g, Game.lohi and "the lowest wins there, and the last line says the opposite" or "the last line says the lowest won, and nobody had said so before the rolls") end
  if s.win ~= r.win or s.lose ~= r.lose then return end
  local gap, flat = math.abs(Game.high - Game.low), nil
  local amount
  if s.owed then
    if s.owed == gap then amount = gap elseif g.stakes[s.owed] or s.owed == Game.max then amount, flat = s.owed, true end
  elseif s.nums[gap] and gap ~= Game.high and gap ~= Game.low then amount = gap
  else for n in pairs(s.nums) do if (g.stakes[n] or n == Game.max) and n ~= Game.high and n ~= Game.low then amount, flat = n, true end end end
  if not amount then return end
  if g.known and (g.known.flat or false) ~= (flat or false) then return O.End(g, "it pays another way than the last time") end
  if W.Verdict(r.win, r.lose) ~= "seen" then return O.End(g, "part of it was missed") end
  g.over = true
  Game.flat = flat or false
  local new = not wording()[g.shape]
  O.Learn(g, flat)
  K.Book(O.Id(g), r.win, r.lose, amount, true)
  if new then K.Print(("got it: games like %s's come to your table by themselves now"):format(g.host)) end
end

--- This wording was right once more.
function O.Learn(g, flat)
  local all, n, oldest = wording(), 0, nil
  local k = all[g.shape] or { n = 0 }
  k.n, k.at, k.flat, k.go = k.n + 1, K.Now(), flat or nil, g.go or k.go
  all[g.shape] = k
  for shape, v in pairs(all) do n = n + 1 if not oldest or (v.at or 0) < (all[oldest].at or 0) then oldest = shape end end
  if n > O.KEEP then all[oldest] = nil end
end

--- Over, and only shown: the dice stay on the table, nobody owes anything by us.
function O.End(g, why)
  g.over, g.why = true, why
  if not on(g) then return end
  Game.state, Game.result = "DONE", nil
  K.Print(("%s's round was only shown, nothing is written down: %s"):format(g.host, why))
  UI:Refresh()
end

local reset = Game.Reset
function Game.Reset(...) if Game.theirs and O.g then O.g.over = true O.g = nil end return reset(...) end
function G.Own.others(yes) db().others = not yes and false or nil if not yes and O.g then O.Close(O.g) end UI:Refresh() end
