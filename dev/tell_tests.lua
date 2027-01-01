-- dev/tell_tests.lua - WHAT GAMBA SAYS IT HAS (Tell.lua), heard by a made-up device, and by the real phone when BiSTheme lies beside this folder.
-- Run from dev/tests.lua.
local X = ...
local G, check, fire, from, runTimers, said, rolled = X.G, X.check, X.fire, X.from, X.runTimers, X.said, X.rolled
local R, S, V, D, Game, Hub, d = G.Room, G.Tell, G.Duel, G.Deathroll, G.Game, BiSTheme.Hub, BiSGambaDB
local keep = {}
for k, v in pairs(d) do keep[k] = v end
d.classic, d.small, d.lohi = nil, nil, nil
local was = X.raid(true)
local me = G.Kit.MyName()
local mate, other = X.mate or "Dps2", "Frank G"
Game.Reset() R.picking, D.pick, D.game, D.watch, V.own, V.gold, V.fun = nil, nil, nil, nil, nil, nil, nil
d.debts, d.stats = {}, {}

-- a device that has just come out, knows every kind, and never heard of Gamba
local app, told = nil, 0
local kinds = {}
for k in pairs(Hub.KINDS) do kinds[k] = true end
local dev = Hub.Listen{ key = "tablet", kinds = kinds, room = { word = 18, facts = 4, more = 3 }, take = function(a) if a.owner == "BiSGamba" then app = a end end, changed = function() told = told + 1 end }
check(app and app.key == "gamba", "a device that comes later still meets Gamba")
local function page(key) for _, p in ipairs(Hub.Pages(app)) do if p.key == key then return Hub.Meet(dev, app, p) end end end
local function find(list, word) for _, t in ipairs(list) do if t.word == word or t.name == word then return t end end end
local function words(list) local out = {} for i, t in ipairs(list) do out[i] = tostring(t.word or t.name) end return table.concat(out, ", ") end
local function ask() return Hub.Now(app).ask end

-- nobody plays
local p = page("TABLE")
check(ask() == nil and p.next.word == "Open the table" and find(p.things, "Who wins") and find(p.things, "How much"), "no table: who wins, how much, and open it: " .. words(p.things))
find(p.things, "How much").set(500) find(p.things, "Who wins").set(true)
check(d.wager == 500 and d.lohi == true, "a choice is the window's own setting")
find(p.things, "Who wins").set(false) find(p.things, "How much").set(100)
told = 0
page("TABLE").next.fn()
check(Game.state == "JOIN" and Game.IsHost() and told > 0 and ask() == "here", "opened from there: you sit, and every device is told")
-- ONE SOURCE: the keys are the window's, word for word
local function same(pg)
  local w, on = R.NextOf(pg)
  local m = page(pg)
  check((on and m.next and m.next.word or m.wait) == w, pg .. ": the next thing is the window's: " .. w)
  for _, k in ipairs(R.MoreOf(pg)) do if not k.off then check(find(m.more, k.word) or find(m.things, k.word), pg .. ": and its key is there: " .. k.word) end end
end
same("TABLE")
fire("CHAT_MSG_RAID", "1", mate .. "-Dreamscythe")
same("TABLE")
p = page("TABLE")
check(find(p.things, me) and find(p.things, mate) and find(p.things, mate).say == "in", "who sits: " .. words(p.things))
page("TABLE").next.fn()
check(Game.state == "ROLL" and ask() == "turn", "the rolls are called: it is your turn")
same("TABLE")
fire("CHAT_MSG_SYSTEM", me .. " rolls 70 (1-" .. Game.max .. ")")
same("TABLE")
check(ask() == nil and find(page("TABLE").things, me).say == "70", "rolled: nothing asked of you, your number stands there")
fire("CHAT_MSG_SYSTEM", mate .. " rolls 20 (1-" .. Game.max .. ")")
runTimers(30)
p = page("TABLE")
check(find(p.things, me).won and find(p.things, mate).lost and find(p.things, mate .. " pays " .. me).say == "50g", "who won, who pays, how much: " .. words(p.things))
-- somebody else's
Game.Reset()
from(mate, "OPEN", 100, "-")
local id = Hub.Now(app).id
check(ask() == "invite" and id and page("TABLE").next.word == "Join", "another one's table: you are asked")
-- the books
Game.Reset()
d.debts = { { from = me, to = mate, amount = 40, at = 1 }, { from = other, to = me, amount = 120, at = 1 } }
d.stats = { [me] = { net = 1420, wins = 9, losses = 3, games = 12, best = 200, worst = 40 }, [mate] = { net = -420, wins = 3, losses = 9, games = 12, best = 40, worst = 200 } }
p = page("DEBTS")
check(#p.things == 2 and p.things[1].from == other and p.things[1].key.word == "Paid" and p.things[2].key.word == "Pay" and p.facts[1].value == "120g" and p.facts[2].value == "40g", "the debts, each with its key")
check(ask() == "debt" and page("TABLE").next.word:find("^Pay"), "you owe somebody in the group: that is what is asked")
p = page("BOARD")
check(p.things[1].word == "Whose rounds" and p.things[2].name == me and p.things[2].say == "+1,420g" and p.things[3].say == "-420g" and p.things[3].own == "bad", "the board: " .. words(p.things))
local own = Hub.Meet(dev, app, p.things[3].opens())
check(own.title == mate and own.facts[1].value == "-420g" and own.next and own.next.word == "Deathroll" and #own.things > 0, "a name opens to its page: " .. words(own.things))
own.next.fn()
p = page("DEATHROLL")
check(D.pick == mate and p.wait == "Pick the gold" and find(p.things, mate), "a deathroll with them: the gold is missing")
find(p.things, "How much").set(50)
check(page("DEATHROLL").next.word == "Challenge " .. mate, "gold picked: challenge")
same("DEATHROLL")
D.pick, V.gold, V.own = nil, nil, nil
check(#page("DEATHROLL").things > 1 and page("DEATHROLL").wait == "Pick somebody", "nobody picked: the people in the group")
-- the options: every row of the window's page
local n, have = 0, 0
for _, column in ipairs(G.Setup.Groups()) do for _, g in ipairs(column) do n = n + #g[2] end end
-- what stands beside a switch on the phone: its first sentence, whole (seen 1 Jan 2027: "by your na..."); it has two lines for that, 62 letters
local function besides(things) for _, t in ipairs(things) do if t.is == "switch" or t.is == "step" then
  local one = (t.what or ""):match("^(.-)[%.%?!]%s") or t.what or "" check(#one <= 62, "it fits beside the switch on the phone: " .. one .. " (" .. #one .. ")") end end end
for _, g in ipairs(Hub.Settings(app)) do besides(g.things) end besides(page("LOOKS").things)
for _, g in ipairs(Hub.Settings(app)) do have = have + #g.things for _, t in ipairs(g.things) do check(Hub.KINDS[t.is] and t.word and t.what, "said in full: " .. tostring(t.word)) end end
check(have == n + #R.SWITCHES, "every option is told: " .. have)
-- a device that knows nothing but lines
local old = { key = "old", kinds = { line = true }, room = Hub.ROOM, take = function() end, met = {} }
for _, pg in ipairs(Hub.Pages(app)) do
  local m = Hub.Meet(old, app, pg)
  for _, t in ipairs(m.things) do check(t.is == "line" and t.word ~= "", "an old device: plain lines on " .. pg.key .. ": " .. tostring(t.word)) end
end

-- THE LOOKS: what you can wear, what is still to come. Nothing to pick where you have only the plain one
do
  local L, lw, rw = G.Looks, d.looks, d.rounds
  d.looks, d.rounds = nil, {} G.Rebuild()
  p = page("LOOKS")
  check(not find(p.things, "Die") and find(p.things, "My title") and find(p.things, "Jade die"), "a new player: no row to pick in, the switches, what is to come: " .. words(p.things))
  d.looks = { rounds = 12, nights = 5, people = {} } for i = 1, 11 do d.looks.people["P" .. i] = true end
  p = page("LOOKS")
  local die, left = find(p.things, "Die"), find(p.things, "Moonstone die")
  check(die and #die.choices == 3 and die.get() == 1, "three dice are yours")
  die.set(3) check(L.Wears(me, "die") == 3 and find(page("LOOKS").things, "Die").get() == 3, "picked there: worn at the table")
  check(left and left.say == "11/20 people", "and how far the next one is: " .. tostring(left and left.say))
  local o = L.Left() local ok = true for i = 2, #o do if o[i].part > o[i - 1].part then ok = false end end
  check(ok and #o > 3, "the nearest first")
  find(p.things, "What others wear").set(false) check(L.Mine().others == false, "the switch is the window's own")
  d.looks, d.rounds = lw, rw G.Rebuild()
end

-- GAMBA_TELL=<file>: what it says, frozen, to draw a picture of it with BiSTheme/dev/picture.lua (made-up people only)
local dump = os.getenv("GAMBA_TELL")
if dump then
  local out = {}
  local function w(v, seen)
    if type(v) == "table" then
      local s = {}
      for k, x in pairs(v) do s[#s + 1] = "[" .. w(k) .. "]=" .. w(x) end
      return "{" .. table.concat(s, ",") .. "}"
    elseif type(v) == "function" then return "function() end"
    elseif type(v) == "string" then return ("%q"):format((v:gsub(me, "Yourself"))) end
    return tostring(v)
  end
  local function frozen(list)
    for _, t in ipairs(list) do
      if t.get then local v = t.get() t.get = nil t.was = v end
      t.opens = t.opens and true or nil
    end
    return list
  end
  local function shot(name, key, pages)
    local p
    for _, x in ipairs(Hub.Pages(app)) do if x.key == key then p = x end end
    local function v(k) local f = p[k] if type(f) == "function" then return f() end return f end
    local n = Hub.Now(app)
    out[#out + 1] = w({ name = name, page = { key = key, name = p.name, title = v("title"), under = v("under"), words = v("words") or p.now and n.words, facts = v("facts") or p.now and n.facts, next = v("next") or p.now and n.next,
      more = v("more") or p.now and n.more, things = frozen(v("things")), empty = v("empty") }, window = p.now and app.window or nil })
  end
  Game.Reset() d.debts, d.stats = {}, {}
  shot("Nobody plays", "TABLE")
  Game.Open(100)
  local class = { Ann = "MAGE", Bram = "WARRIOR", Cora = "PRIEST", Dirk = "ROGUE", Edda = "SHAMAN" }
  for _, x in ipairs({ "Ann", "Bram", "Cora", "Dirk", "Edda" }) do Game.Add(x, true) Game.players[x].class = class[x] end
  if Game.players[me] then Game.players[me].class = "SHAMAN" end
  Game.StartRolls()
  Game.players.Ann.roll, Game.players.Bram.roll, Game.players.Cora.roll = 76, 12, 91
  shot("The rolls", "TABLE")
  Game.state, Game.result = "DONE", { winner = "Cora", loser = "Bram", amount = 79 }
  for k, v in pairs({ Dirk = 40, Edda = 55, [me] = 63 }) do Game.players[k].roll = v end
  shot("Who pays", "TABLE")
  Game.Reset()
  d.debts = { { from = me, to = "Ann", amount = 40, at = 1 }, { from = "Dirk", to = me, amount = 120, at = 1 }, { from = "Edda", to = "Bram", amount = 15, at = 1 } }
  d.stats = { [me] = { net = 1420, wins = 9, losses = 3, games = 41 }, Cora = { net = 310, wins = 5, losses = 4, games = 30 }, Bram = { net = -420, wins = 3, losses = 9, games = 38 }, Dirk = { net = -1310, wins = 2, losses = 11, games = 44 } }
  shot("Debts", "DEBTS") shot("Board", "BOARD")
  local lw = d.looks
  d.looks = { rounds = 12, nights = 5, people = {} , wears = { die = 3 } } for i = 1, 11 do d.looks.people["P" .. i] = true end
  shot("Looks", "LOOKS")
  d.looks = lw
  D.game = { foe = "Ann", first = me, state = "PLAY", start = 100, max = 8, wager = 100, turn = me, rolls = { { who = me, roll = 61 }, { who = "Ann", roll = 23 }, { who = me, roll = 11 }, { who = "Ann", roll = 8 } } }
  shot("Deathroll", "DEATHROLL")
  D.game = nil
  local sets = Hub.Settings(app)
  for _, g in ipairs(sets) do frozen(g.things) end
  out[#out + 1] = w({ name = "Settings", settings = sets })
  local f = assert(io.open(dump, "w")) f:write("return {" .. table.concat(out, ",\n") .. "}") f:close()
  d.debts, d.stats = {}, {} Game.Reset()
end

-- THE REAL PHONE, every button of every page pressed
local hub, press = io.open("../BiSTheme/DeckHub.lua"), io.open("../_bisdev/dev/phone.lua")
if hub and press then
  hub:close() press:close()
  local Phone = dofile("../_bisdev/dev/phone.lua")
  local P = Phone.New()
  local T = BiSTheme
  local d0, r0, m0 = T.Deck, T.DECK_READY, T.DECKHUB_MINOR
  T.Deck, T.DECK_READY, T.DECKHUB_MINOR = P.Deck, true, nil
  assert(loadfile("../BiSTheme/DeckHub.lua"))()
  local function books()
    d.debts = { { from = me, to = mate, amount = 40, at = 1 }, { from = other, to = me, amount = 120, at = 1 } }
    d.stats = { [me] = { net = 1420, wins = 9, losses = 3, games = 12, best = 200, worst = 40 }, [mate] = { net = -420, wins = 3, losses = 9, games = 12, best = 40, worst = 200 } }
  end
  local stages = {
    { "nobody plays", function() d.debts, d.stats = {}, {} end }, { "debts", books },
    { "your table", function() d.debts = {} Game.Open(100) fire("CHAT_MSG_RAID", "1", mate .. "-Dreamscythe") end },
    { "another's table", function() d.debts = {} from(mate, "OPEN", 100, "-") end },
    { "the rolls", function() d.debts = {} Game.Open(100) fire("CHAT_MSG_RAID", "1", mate .. "-Dreamscythe") Game.StartRolls() end },
    { "a deathroll picked", function() books() D.pick, V.gold = mate, 50 end },
  }
  local pressed = 0
  for _, st in ipairs(stages) do
    local def = P.defs["BiSGamba:gamba"]
    local r = P:Press("BiSGamba:gamba", { fresh = function()
      Game.Reset() R.picking, D.pick, D.game, D.watch, V.own, V.gold, V.fun, d.wager, d.lohi = nil, nil, nil, nil, nil, nil, nil, 100, nil
      G.Trade.live = nil
      local rows = def.page.rows(1)
      while rows[1] and rows[1].text == "Back" do rows[1].act.fn() rows = def.page.rows(1) end
      st[2]()
    end })
    pressed = pressed + r.pressed
    check(#r.wrong == 0, "the phone, " .. st[1] .. ": " .. table.concat(r.wrong, "; "))
  end
  check(pressed > 60, "buttons pressed on the phone: " .. pressed)
  print("phone: " .. pressed .. " buttons pressed")
  T.Deck, T.DECK_READY, T.DECKHUB_MINOR = d0, r0, m0
  Hub.devices.phone = nil
end
Hub.devices.tablet = nil
Game.Reset()
R.picking, D.pick, D.game, V.own, V.gold, V.fun = nil, nil, nil, nil, nil, nil
X.raid(was)
for k in pairs(d) do d[k] = nil end
for k, v in pairs(keep) do d[k] = v end
