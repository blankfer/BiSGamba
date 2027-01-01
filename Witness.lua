--[[
  BiS Gamba :: Witness.lua - WHO SAW IT: the leaderboard no one person can taint.

  Arn, 31 Dec 2026: "i want a robust leaderboard , no one person can taint it, pug where its all history , and guild where it
  only tracks guild members".

  A ROUND COUNTS ONLY WHEN
    1. this Gamba saw it: every 1 and every /roll stood in this client's own chat (the roll lines are the game's, nobody can
       type one) and the result follows from them (W.Verdict) - rd.s; or
    2. TWO different people who saw it that way say the same: same id, winner, loser, gold and roll range - rd.w. One person's
       word, the host's too, waits in db.told and counts nowhere.
  Nobody passes on what somebody else said: only rounds we saw ourselves are ever told (SAW, ROUND). Who says it is the
  sender the game names, never a name inside the message.
  The guild's board: both players in the guild, and both witnesses too. Which guild is decided here, never by a message.

  WHAT WENT OUT WITH IT: taking somebody's whole ledger in place of ours, and one person asking everybody to wipe.
  Rounds on file from before (no s, no w) stay on this PC's board, and are never told to anybody.

    SYNC n        "what did you see?"           SAW id id id    what I saw, newest first
    NEED id id    tell me about these           ROUND facts..   id|at|max|winner|loser|gold|host|guild|mode
]]
local G = BiSGamba
local K, Game, Comm = G.Kit, G.Game, G.Comm

local W = { ones = {}, rolls = {}, asks = {}, no = {}, answered = {} }
G.Witness = W
W.NEED = 2                              -- this many people have to say the same
W.KEEP, W.MOST = 60, 300                -- rounds told when somebody opens the window / asks for everything
W.TTL = 120                             -- seconds somebody we asked has to answer
W.ALONE = 150                           -- rounds waiting on one person's word alone: more than that is not a memory, it is a flood
W.WAITING = 600

local function db() return K.DB() end
local function now() return GetTime() end
local function me() return K.MyName() end

--------------------------------------------------------------------
-- what this client saw with its own eyes
--------------------------------------------------------------------

--- A 1 or a -1 somebody typed. Nobody takes theirs back once the rolls are out.
function W.Chat(text, sender)
  local name = K.Canon(K.Bare(sender))
  if not name then return end
  text = (text or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
  if Game.state == "ROLL" or Game.state == "TIE" then return end      -- too late to change anything: nobody spoils a round by typing now
  if text == "1" or text == "+1" or text == "in" then W.ones[name] = W.ones[name] or now()
  elseif text == "-1" or text == "out" then W.ones[name] = nil end
end

function W.Roll(name, roll, lo, hi)
  if lo ~= 1 then return end
  local l = W.rolls[name]
  if not l then l = {} W.rolls[name] = l end
  l[#l + 1] = { roll = roll, hi = hi, at = now() }
  if #l > 12 then table.remove(l, 1) end
end
--- The game hid a line from us: what we saw of this round has a hole.
function W.Blind() W.blind = now() end
--- We asked the host where the table stands: what comes now is told, not seen.
function W.Asked() W.asked = now() end

local function prune(from)
  for name, l in pairs(W.rolls) do
    for i = #l, 1, -1 do if l[i].at < from then table.remove(l, i) end end
    if #l == 0 then W.rolls[name] = nil end
  end
end
--- Somebody opened a table. A 1 may be faster than the addon's message, so the last three seconds belong to it.
function W.Open()
  local from = now() - 3
  prune(from)
  for name, at in pairs(W.ones) do if at < from then W.ones[name] = nil end end
  W.round = { from = from, live = now() - (W.asked or -99) > 15 }
end
function W.Redo()
  prune(now())
  if W.round then W.round.high, W.round.low, W.round.set, W.round.left, W.round.broken = nil, nil, nil, nil, nil end
end

--- "Roll now". A roll from before it does not count, whoever made it.
function W.Go() if W.round then W.round.go = now() end end

local function heard(name, from)
  local out = {}
  for _, r in ipairs(W.rolls[name] or {}) do if r.hi == Game.max and r.at >= (from or 0) then out[#out + 1] = r.roll end end
  return out
end
local function has(list, v, from) for i = from or 1, #list do if list[i] == v then return true end end return false end
local function same(a, b)
  for k in pairs(a) do if not b[k] then return false end end
  for k in pairs(b) do if not a[k] then return false end end
  return true
end
--- Of these people, everybody with the best (`high`) or the worst number.
local function ends(list, high)
  local out, want
  for _, e in ipairs(list) do
    local v = Game.Worth(e.roll)
    if not want or (high and v > want) or (not high and v < want) then out, want = {}, v end
    if v == want then out[e.name] = true end
  end
  return out or {}, want
end
local function only(set)
  local one, n = nil, 0
  for name in pairs(set) do n = n + 1 if not one or name < one then one = name end end
  return one, n
end

--- A tiebreak is over (the next one starts, or the result is here): who is left of it.
function W.TieOver()
  local w, tied = W.round, Game.tied
  if not w or Game.state ~= "TIE" or not tied then return end
  local kind = Game.tieKind == "low" and "low" or "high"
  w.set, w.left = w.set or {}, w.left or {}
  local now_ = {}
  for name in pairs(tied) do now_[name] = true end
  if not w.set[kind] then w.set[kind] = now_ elseif not same(w.left[kind], now_) then w.broken = true end
  local list = {}
  for name in pairs(tied) do
    local roll = Game.players[name] and Game.players[name].tieRoll or 0
    if roll > 0 and not has(heard(name), roll, 2) then w.broken = true end
    list[#list + 1] = { name = name, roll = roll }
  end
  local left, worth = ends(list, kind == "high")
  w.left[kind] = left
  local one, n = only(left)
  w[kind] = (n == 1 or worth == 0) and one or nil           -- nobody rolled again and the host ended it: the first by name
end

--- The host says how it ended. "seen" = it follows from what stood in our own chat; "no" = our chat says otherwise, or it puts
--- us in a round we never joined; nil = we did not see all of it, so it is the host's word alone.
function W.Verdict(winner, loser)
  local w = W.round
  if not w then return nil end
  W.TieOver()
  local clear = not (W.blind and W.blind >= w.from)
  if loser == me() and clear and w.live and not W.ones[loser] and #heard(loser) == 0 then return "no" end
  local full, wrong, seated, list = clear, false, {}, {}
  for _, name in ipairs(Game.order) do
    seated[name] = true
    local roll, all, mine = Game.players[name].roll or 0, heard(name), heard(name, w.go)
    list[#list + 1] = { name = name, roll = roll }
    if not W.ones[name] then full = false
    elseif roll > 0 then
      if not has(all, roll) then wrong = true elseif mine[1] ~= roll then full = false end
    elseif #mine > 0 then full = false end
  end
  for name in pairs(W.ones) do if not seated[name] and #heard(name) > 0 then full = false end end
  if wrong and clear then return "no" end
  if not full then return nil end
  local tops, bottoms = ends(list, true), nil
  local low
  bottoms, low = ends(list, false)
  if not tops[winner] or not bottoms[loser] then return "no" end
  local _, a = only(tops)
  local first, b = only(bottoms)
  if a > 1 and (w.broken or w.high ~= winner or not same(w.set.high, tops)) then return nil end
  if b > 1 then
    if low == 0 then if first ~= loser then return nil end
    elseif w.broken or w.low ~= loser or not same(w.set.low, bottoms) then return nil end
  end
  return "seen"
end

--------------------------------------------------------------------
-- what others say they saw
--------------------------------------------------------------------
local function agree(a, b)
  return a.winner == b.winner and a.loser == b.loser and a.amount == b.amount and (a.max or 0) == (b.max or 0)
    and math.abs((a.at or 0) - (b.at or 0)) <= 600
end
--- How many say so, and how many of them are in our guild.
local function votes(rd)
  local n, ours, mine = 0, 0, G.MyGuild()
  for _, g in pairs(rd.w or {}) do n = n + 1 if mine and g == mine then ours = ours + 1 end end
  return n, ours
end

--- `voter` says this is how it went. True when the board changed.
function W.Told(id, rd, voter)
  if not id or id == "" or not voter or not rd.winner or not rd.loser or rd.winner == rd.loser then return false end
  if not rd.amount or rd.amount <= 0 or rd.amount > G.MAX_ROLL or rd.amount ~= math.floor(rd.amount) then return false end
  local at = tonumber(rd.at) or 0
  if at > K.Now() + 600 or at <= (db().since or 0) then W.no[id] = true return false end
  local mark = G.InGuild(voter) and G.MyGuild() or true
  local have = db().rounds[id]
  if have then
    -- on the board already: a second guildmate who saw it puts it on the guild's board too
    if have.s or not have.w or have.g or not agree(have, rd) then return false end
    have.w[voter] = mark
    local _, ours = votes(have)
    if ours < W.NEED then return false end
    have.g = G.GuildFor(have.winner, have.loser)
    if have.g then G.Rebuild() end
    return have.g ~= nil
  end
  local told = db().told
  local list = told[id]
  if not list then
    local alone, all, oldest = 0, 0, nil
    for other, l in pairs(told) do
      all = all + 1
      if #l == 1 and l[1].w[voter] and votes(l[1]) == 1 then alone = alone + 1 end
      if not oldest or (l[1].got or 0) < (told[oldest][1].got or 0) then oldest = other end
    end
    if alone >= W.ALONE then return false end
    if all >= W.WAITING then told[oldest] = nil end
    list = {}
    told[id] = list
  end
  local mineIs
  for i = #list, 1, -1 do                                -- one person, one story
    local v = list[i]
    if agree(v, rd) then
      mineIs = v
      v.n = math.min(v.n or 0, rd.n or 0)                -- they count differently, or one does not say: the lower one
      if v.host ~= rd.host then v.host = "?" end         -- whose table it was helps nobody then
    else v.w[voter] = nil if next(v.w) == nil then table.remove(list, i) end end
  end
  if not mineIs then
    mineIs = { at = at, max = rd.max, winner = rd.winner, loser = rd.loser, amount = rd.amount, host = rd.host, mode = rd.mode, n = rd.n, w = {}, got = K.Now() }
    list[#list + 1] = mineIs
  end
  mineIs.w[voter] = mark
  local n, ours = votes(mineIs)
  if n < W.NEED then return false end
  told[id] = nil
  mineIs.got = nil
  mineIs.g = ours >= W.NEED and G.GuildFor(mineIs.winner, mineIs.loser) or nil
  return G.AddRound(id, mineIs) == true
end

--- Rounds only one person spoke for, so far.
function W.Waiting()
  local n = 0
  for _ in pairs(db().told or {}) do n = n + 1 end
  return n
end

--------------------------------------------------------------------
-- asking and telling
--------------------------------------------------------------------
function W.Ask(all) Comm.Send("SYNC", all and W.MOST or W.KEEP) end

local function sendIDs(op, ids, to)
  local chunk, size = {}, #op
  local function flush()
    if #chunk > 0 then Comm.SendTo(to, op, unpack(chunk)) end
    chunk, size = {}, #op
  end
  for _, id in ipairs(ids) do
    if size + #id + 1 > 230 or #chunk >= 20 then flush() end
    chunk[#chunk + 1], size = id, size + #id + 1
  end
  flush()
end

local function mySeen(most)
  local list, out = {}, {}
  for id, rd in pairs(db().rounds) do if rd.s then list[#list + 1] = { id = id, at = rd.at or 0 } end end
  table.sort(list, function(a, b) if a.at == b.at then return a.id < b.id end return a.at > b.at end)
  for i = 1, math.min(most, #list) do out[i] = list[i].id end
  return out
end

--- Would another word on this one change anything?
local function want(id, sender)
  if W.no[id] then return false end
  local guildie, pending, ours, t = G.InGuild(sender), 0, 0, now()
  for who, at in pairs(W.asks[id] or {}) do
    if t - at > W.TTL then W.asks[id][who] = nil
    else
      if who == sender then return false end
      pending = pending + 1
      if G.InGuild(who) then ours = ours + 1 end
    end
  end
  local function short(rd)
    local n, g = votes(rd)
    return n + pending < W.NEED or (guildie and g + ours < W.NEED and G.GuildFor(rd.winner, rd.loser) ~= nil)
  end
  local have = db().rounds[id]
  if have then return not have.s and have.w ~= nil and not have.g and not have.w[sender] and guildie and short(have) end
  local list = db().told[id]
  if not list then return pending < W.NEED or (guildie and ours < W.NEED) end
  local best = true
  for _, v in ipairs(list) do
    if v.w[sender] then return false end
    if not short(v) then best = false end
  end
  return best
end

local function payload(id, rd)
  return ("%s|%d|%d|%s|%s|%d|%s|-|%s|%d"):format(id, rd.at or 0, rd.max or 0, rd.winner, rd.loser, rd.amount, rd.host or "?", rd.mode or "", rd.n or 0)
end
local function parse(s)
  local f = {}
  for piece in (tostring(s) .. "|"):gmatch("(.-)|") do f[#f + 1] = piece end
  local amount = tonumber(f[6])
  if not f[1] or f[1] == "" or (f[4] or "") == "" or (f[5] or "") == "" or not amount then return nil end
  return f[1], { at = tonumber(f[2]) or 0, max = tonumber(f[3]) or 0, winner = f[4], loser = f[5], amount = amount, host = f[7],
    mode = f[9] == "dr" and "dr" or nil, n = tonumber((f[10] or ""):match("^%d%d?$")) }        -- (n: how many real people rolled; an older Gamba says nothing)
end

--- A message about the board. True when it was one (older ones too: they are heard and nothing more).
function W.OnComm(op, sender, parts)
  if op == "SYNC" then
    local most = math.max(1, math.min(W.MOST, math.floor(tonumber(parts[2]) or W.KEEP)))
    local was = W.answered[sender]
    if was and now() - was.at < 8 and was.most >= most then return true end
    W.answered[sender] = { at = now(), most = most }
    sendIDs("SAW", mySeen(most), sender)
  elseif op == "SAW" then
    local ask = {}
    for i = 2, #parts do
      local id = parts[i]
      if id ~= "" and want(id, sender) then
        W.asks[id] = W.asks[id] or {}
        W.asks[id][sender] = now()
        ask[#ask + 1] = id
      end
    end
    if #ask > 0 then sendIDs("NEED", ask, sender) end
  elseif op == "NEED" then
    for i = 2, #parts do
      local rd = db().rounds[parts[i]]
      if rd and rd.s then Comm.SendTo(sender, "ROUND", payload(parts[i], rd)) end
    end
  elseif op == "ROUND" then
    local gained = 0
    for i = 2, #parts do
      local id, rd = parse(parts[i])
      local a = id and W.asks[id]
      if a and a[sender] and now() - a[sender] <= W.TTL then          -- only what we asked this very person for
        a[sender] = nil
        if next(a) == nil then W.asks[id] = nil end
        if W.Told(id, rd, sender) then gained = gained + 1 end
      end
    end
    if gained > 0 then W.Gained(gained) end
    G.UI:Refresh()
  elseif not (op == "IDS" or op == "SIZE" or op == "GIVEALL" or op == "ALL" or op == "ALLEND" or op == "WIPE") then return false end
  return true
end

--- One line for a whole night's worth, not one a round.
function W.Gained(n)
  local first = not W.gained
  W.gained = (W.gained or 0) + n
  if not first then return end
  K.After(3, function()
    K.Print(("leaderboard: %d round%s more, each told by two people who saw it"):format(W.gained, W.gained == 1 and "" or "s"))
    W.gained = nil
    G.UI:Refresh()
  end)
end
