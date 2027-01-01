--[[
  BiS Gamba / Titles.lua - WHAT STANDS OVER A HEAD, ON PROOF (1 Jan 2027).

  Arn: "suff like 10 wins 50wins 100 wins titles, win % over their head" and "a 100 roll minimum counts as 2 games, under counts as 1, 3 games for
  anything over 150". So: a won round is worth 1 win, from a roll of 100 on 2, from 150 on 3.

  A TITLE, A CROWN AND A WIN % ARE NEVER TAKEN ON SOMEBODY'S WORD. Every Gamba works them out from the rounds in its own books (Witness.lua), for
  everybody, also for people who do not have the addon. Somebody who edits their own file changes their own screen and nobody else's. What counts:
    - rounds in which four people or more of level 20 really rolled (rd.n, written since 1 Jan 2027: older rounds do not say, so they do not count);
    - that this client saw, or that two people told the same about WHO ARE NOT THE ONE IT IS GOOD FOR: nobody is a witness to their own win;
    - three won rounds a day at most, and from enough different people: luck, not a night of swapping wins.
  A screen that has seen less of you may show less. It never shows more.

  Worked out when the books change (G.Rebuild), never while painting.
]]
local G = BiSGamba
local K = G.Kit
local H = {}
G.Titles = H

H.PEOPLE, H.DAILY, H.DECIDED = 4, 3, 10
H.LIST = {
  { word = "Lucky", say = "the title Lucky", points = 10, payers = 5, coins = 1 },
  { word = "Golden Hand", say = "the title Golden Hand", points = 50, payers = 10, coins = 2 },
  { word = "The House", say = "the title The House", points = 100, payers = 15, coins = 3 },
}
H.PAYERS, H.TABLE = 15, 10                  -- the most different names anything asks for: no more are kept
H.of = {}

local function db() return K.DB() end
local function whole(v) v = tonumber(v) return v and v == v and v > 0 and v < 1e9 and math.floor(v) or 0 end

function H.Worth(max) max = tonumber(max) or 0 return max >= 150 and 3 or max >= 100 and 2 or 1 end

--- May this round speak for `who`? Our own eyes, or two others.
local function honest(rd, who)
  if rd.s then return true end
  local n = 0
  for name in pairs(rd.w or {}) do if name ~= who then n = n + 1 end end
  return n >= 2
end

local function blank() return { points = 0, day = -1, today = 0, payers = {}, won = 0, paid = 0, hosted = 0, hostday = -1, table = {} } end
local function rec(out, name)
  local r = out[name]
  if not r then r = blank() out[name] = r end
  return r
end
local function note(set, name, most)
  if set[name] then return end
  local n = 0
  for _ in pairs(set) do n = n + 1 end
  if n < most then set[name] = true end
end

--- One round more in the sum. They come oldest first: the day's three are its first three.
local function add(out, rd)
  if whole(rd.n) < H.PEOPLE or rd.mode == "dr" or not rd.winner or not rd.loser then return end
  local day = G.Looks.Day(tonumber(rd.at) or 0)
  if honest(rd, rd.winner) then
    local r = rec(out, rd.winner)
    r.won = r.won + 1
    if r.day ~= day then r.day, r.today = day, 0 end
    if r.today < H.DAILY then
      r.today, r.points = r.today + 1, r.points + H.Worth(rd.max)
      note(r.payers, rd.loser, H.PAYERS)
    end
  end
  if honest(rd, rd.loser) then local r = rec(out, rd.loser) r.paid = r.paid + 1 end
  local host = rd.host
  if host and host ~= "?" and honest(rd, host) then
    local r = rec(out, host)
    if r.hostday ~= day then r.hostday, r.hosted = day, r.hosted + 1 end
    for _, n in ipairs({ rd.winner, rd.loser }) do if n ~= host then note(r.table, n, H.TABLE) end end
  end
end
local function byAge(a, b)
  local x, y = tonumber(a.at) or 0, tonumber(b.at) or 0
  if x ~= y then return x < y end
  return tostring(a.winner) .. tostring(a.loser) < tostring(b.winner) .. tostring(b.loser)
end
local function copy(r)
  local o = blank()
  for k, v in pairs(o) do
    if type(v) == "table" then if type(r[k]) == "table" then for n in pairs(r[k]) do v[n] = true end end
    else o[k] = tonumber(r[k]) or v end
  end
  return o
end

function H.Rebuild()
  local out, list = {}, {}
  for name, r in pairs(type(db().heads) == "table" and db().heads or {}) do if type(r) == "table" then out[name] = copy(r) end end
  for _, rd in pairs(db().rounds or {}) do if rd.n then list[#list + 1] = rd end end
  table.sort(list, byAge)
  for _, rd in ipairs(list) do add(out, rd) end
  H.of = out
end

--- These rounds leave the books (too many to keep one by one): they are added up here first.
function H.Fold(list)
  if type(db().heads) ~= "table" then db().heads = {} end
  table.sort(list, byAge)
  for _, rd in ipairs(list) do add(db().heads, rd) end
end

local function count(set) local n = 0 for _ in pairs(set) do n = n + 1 end return n end
local NOBODY = blank()
--- How far somebody is, in the words the lists ask with.
function H.Have(name)
  local r = H.of[name] or NOBODY
  return { points = r.points, payers = count(r.payers), hosted = r.hosted, table = count(r.table) }
end

--- The highest title these books give somebody, or nil.
function H.Title(name)
  local r = H.of[name]
  if not r then return nil end
  local best, n = nil, count(r.payers)
  for _, t in ipairs(H.LIST) do if r.points >= t.points and n >= t.payers then best = t end end
  return best
end
--- Won out of won and paid, in percent, or nil before ten of them. Who rolled in the middle neither won nor paid.
function H.Percent(name)
  local r = H.of[name]
  local all = r and r.won + r.paid or 0
  if all < H.DECIDED then return nil, r and r.won or 0, r and r.paid or 0 end
  return math.floor(100 * r.won / all + 0.5), r.won, r.paid
end

-- what is shown ------------------------------------------------------------------------------------------------------------------
--- The title goes off when they say so, the win % only ever on when they say so.
local function says(name, key)
  local L = G.Looks
  if name == L.Me() then return L.Mine()[key] end
  if L.Mine().others == false then return false end
  local o = L.of[name]
  return o and o[key]
end
function H.Shown(name) if says(name, "title") ~= false then return H.Title(name) end end
function H.ShownPercent(name) if says(name, "percent") == true then return H.Percent(name) end end

--- "|T..|t" as often as the title has coins: a picture inside the words.
function H.Coins(t, size)
  if not t then return "" end
  return ("|T" .. G.Room.ART .. "coin:" .. size .. ":" .. size .. "|t"):rep(t.coins)
end
