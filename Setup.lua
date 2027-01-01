--[[
  BiS Gamba / Setup.lua - THE OPTIONS, a page of the window itself (1 Jan 2027).

  Arn, of the old options window: "need to remake this in the new style too". Same settings, same setters (G.Own), said in
  plain words with what each one does under it. It opens where the word Options was pressed and the same press takes it away.

  NOT HERE, on purpose: what the new window has in sight already (the amount and the kind of round when you open a table, the
  board's Guild / Pug, sound and opening by itself at the bottom), what only the window from before knows (portraits, 3d zoom,
  its scale: its own options window still has them), and "seat anyone who rolls" (typing 1 is how people get in).
]]
local G = BiSGamba
local T, R, UI, Own = BiSTheme, G.Room, G.UI, G.Own
local P = {}
G.Setup = P

P.ROW, P.TOP = 37, 22
local function db() return G.Kit.DB() end
local function words(parent, size, name, how) return T.Glass.Text(parent, size, name or "ink", { how = how, night = true }) end
local function secs(v) return v == 0 and "off" or v .. " s" end

--- { word, what it does, kind, ... } in two columns. kinds: on (a tick), step (- value +), two (one of two), go (a key).
function P.Groups()
  local sound = {
    { "Loudness follows", "Which volume slider it listens to", "two", { { "SFX", "Effects" }, { "Master", "Master" } },
      function() return db().soundChannel == "Master" and "Master" or "SFX" end, function(v) Own.channel(v) end },
  }
  if _G.FojjiCore and _G.FojjiCore.voicePackOrder then
    sound[#sound + 1] = { "Voice", "Somebody says it out loud", "step", function() return G.VoiceShort(db().voice) end, function(d)
      local l, at = G.VoiceList(), 2
      for i, n in ipairs(l) do if n == (db().voice or "auto") then at = i end end
      Own.voice(at + d)
    end }
  end
  sound[#sound + 1] = { "Hear them all", "Eleven sounds, one after the other", "go", "Play", function() G.TestSounds() end }
  local window = {
    { "Away in a fight", "It hides when combat starts and comes back after", "on", function() return db().combat ~= false end, Own.combat },
    { "Never open anything", "Nothing comes up by itself, not even a question from others", "on", function() return db().neverOpen == true end, Own.neveropen },
    { "Button at the minimap", "Left opens Gamba, right opens this page", "on", function() return db().minimap ~= false end, Own.minimap },
  }
  if _G.LibBiSComm then
    window[#window + 1] = { "BiS channel", "Talks to other people's BiS addons", "on", function() return _G.LibBiSComm:Enabled() and true or false end, Own.comm }
  end
  window[#window + 1] = { "Back to the middle", "If you lost it, or it got too big", "go", "Reset", function() P.Middle() end }
  window[#window + 1] = { "The window from before", "The purple one. Back: /bisgamba classic", "go", "Show it", function() R.tab = "TABLE" R.Classic(true) end }
  return {
    { { "THE ROUND", {
        { "The loser pays", "High roll minus low, or everything", "two", { { true, "The gap" }, { false, "All of it" } },
          function() return db().payDiff and true or false end, function(v) Own.flat(not v) end },
        { "Last call", "How long people get to type 1", "step", function() return secs(db().lastCall or 10) end, function(d) Own.lastCall(R.mid((db().lastCall or 10) + d, 3, 30)) end },
        { "Wait after the last roll", "Before it says who won", "step", function() return secs(db().grace or 3) end, function(d) Own.grace(R.mid((db().grace or 3) + d, 0, 10)) end },
        { "Call the missing by itself", "Their names in chat, after this long", "step", function() return secs(db().remind or 0) end, function(d) Own.remind(R.mid((db().remind or 0) + d * 5, 0, 120)) end },
        { "Other people's games", "Somebody runs one in chat without Gamba: it asks to show it", "on", function() return db().others ~= false end, Own.others },
        { "Write in chat", "Without it, people who do not have Gamba cannot play", "on", function() return db().announce ~= false end, Own.announce },
      } },
      { "SOUND", sound } },
    { { "THE GOLD", {
        { "Tell them what is left", "A whisper after a payment, if they have no Gamba", "on", function() return db().whisper ~= false end, Own.whisper },
        { "Amount ready to copy", "Marked for you when you trade to pay", "on", function() return db().autoCopy ~= false end, Own.autocopy },
        { "Empty my board", "Only yours, and it asks first. Debts stay", "go", "Empty", function() G.AskToWipe() end },
      } },
      { "THE WINDOW", window } },
  }
end

--- Where it was when new, and its size.
function P.Middle()
  local d = db()
  d.room, d.bar = nil, nil
  if R.f then R.f:SetSize(R.W, R.H) R.f:ClearAllPoints() R.f:SetPoint("CENTER") end
  if R.bar then R.bar:ClearAllPoints() R.bar:SetPoint("TOP", UIParent, "TOP", 0, -120) end
  Own.recenter()
  R.camOf = nil
  R.Paint()
end

local function line(parent, o)
  local GL = T.Glass
  local r = CreateFrame("Frame", nil, parent)
  r.o = o
  r.word = words(r, 13, "ink", "LEFT")
  r.word:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -3)
  r.word:SetText(o[1])
  r.what = words(r, 11, "dim", "LEFT")
  r.what:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -19)
  r.what:SetText(o[2])
  local kind = o[3]
  local function key(w, word, fn) return GL.Key(r, { w = w, h = 24, size = 12, word = word, night = true, fn = fn }) end
  if kind == "on" then
    local s = R.Switch(r, { word = "", tip = o[2], name = o[1], get = o[4], set = function(v) o[5](v) P.Paint() end })
    s:SetPoint("RIGHT", r, "RIGHT", 12, 0)                  -- (the box itself ends where the keys end)
    r.keys = { s }
  elseif kind == "go" then
    r.keys = { key(74, o[4], o[5]) }
    r.keys[1]:SetPoint("RIGHT", r, "RIGHT", 0, 0)
  elseif kind == "two" then
    r.keys = {}
    for i = 2, 1, -1 do
      local c = o[4][i]
      r.keys[i] = key(64, c[2], function() o[6](c[1]) P.Paint() end)
      if i == 2 then r.keys[i]:SetPoint("RIGHT", r, "RIGHT", 0, 0) else r.keys[i]:SetPoint("RIGHT", r.keys[2], "LEFT", -4, 0) end
    end
  else
    local more = key(26, "+", function() o[5](1) P.Paint() end)
    more:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r.value = words(r, 13, "gold", "CENTER")
    r.value:SetWidth(54)
    r.value:SetPoint("RIGHT", more, "LEFT", -2, 0)
    local less = key(26, "-", function() o[5](-1) P.Paint() end)
    less:SetPoint("RIGHT", r.value, "LEFT", -2, 0)
    r.keys = { less, more }
  end
  r.what:SetPoint("RIGHT", kind == "on" and r.keys[1] or r.keys[1], "LEFT", -6, 0)
  return r
end

function P.Build()
  if P.f then return P.f end
  local f = CreateFrame("Frame", nil, R.room)
  P.f = f
  f:Hide()
  f:SetAllPoints(R.room)
  f:SetFrameLevel((R.room:GetFrameLevel() or 1) + 40)
  f:EnableMouse(true)
  f.ground = f:CreateTexture(nil, "BACKGROUND")
  f.ground:SetAllPoints(f)
  T.Glass.Wear(f.ground, "ground", "ground", 1, true)
  f:EnableMouseWheel(true)
  f:SetScript("OnMouseWheel", function(_, d) P.at = math.max(0, (P.at or 0) - d * P.ROW) P.Paint() end)
  P.heads, P.lines = {}, {}
  for c, col in ipairs(P.Groups()) do
    for _, g in ipairs(col) do
      local h = words(f, 12, "gold", "LEFT")
      h:SetText(g[1])
      P.heads[#P.heads + 1] = { fs = h, col = c }
      for _, o in ipairs(g[2]) do
        local r = line(f, o)
        r.col, r.head = c, #P.heads
        P.lines[#P.lines + 1] = r
      end
    end
  end
  return f
end

--- Two columns, or one when the window is narrow; the wheel when it does not all fit.
function P.Paint()
  if not P.On() then if P.f then P.f:Hide() end return end
  local f = P.Build()
  local w, h = R.room:GetWidth() or 0, R.room:GetHeight() or 0
  if w < 50 then w, h = R.W - 2, R.H - T.Glass.HEAD - R.FOOT end
  local two = w >= 660
  local cw = two and (w - 52) / 2 or w - 32
  local tall = { 0, 0 }
  local function put(measure)
    local y, head = { 8 - (P.at or 0), 8 - (P.at or 0) }, 0
    for _, r in ipairs(P.lines) do
      local c = two and r.col or 1
      local x = 16 + (c - 1) * (cw + 20)
      if r.head ~= head then
        head = r.head
        local fs = P.heads[head].fs
        if not measure then
          fs:ClearAllPoints() fs:SetPoint("TOPLEFT", f, "TOPLEFT", x, -y[c] - 4)
          if y[c] >= 0 and y[c] + P.TOP <= h then fs:Show() else fs:Hide() end
        end
        y[c] = y[c] + P.TOP
      end
      if not measure then
        r:SetSize(cw, P.ROW) r:ClearAllPoints() r:SetPoint("TOPLEFT", f, "TOPLEFT", x, -y[c])
        if y[c] >= 0 and y[c] + P.ROW <= h + 1 then r:Show() else r:Hide() end
      end
      y[c] = y[c] + P.ROW
    end
    return math.max(y[1], y[2]) + (P.at or 0)
  end
  P.at = R.mid(P.at or 0, 0, math.max(0, math.ceil((put(true) - h) / P.ROW) * P.ROW))
  put()
  for _, r in ipairs(P.lines) do
    local o = r.o
    if o[3] == "on" then r.keys[1]:Paint()
    elseif o[3] == "step" then r.value:SetText(o[4]())
    elseif o[3] == "two" then for i, c in ipairs(o[4]) do R.PaintKey(r.keys[i], o[5]() == c[1]) end end
  end
  f:Show()
end

function P.On() return R.tab == "OPTIONS" end
--- The word Options, `/bisgamba options`, the minimap's right button: there, and away again to the page you were on.
function P.Toggle(want)
  local on = P.On() and R.f and R.f:IsShown() and true or false
  if want == nil then want = not on end
  if want == on then return end
  if want then
    R.back, P.small = R.tabs and R.tabs[R.tab] and R.tab or R.back or "TABLE", db().small
    R.tab, P.at = "OPTIONS", 0
    if db().small then R.Small(false) else R.Show() end
  else
    R.tab = R.back or "TABLE"
    if P.small then P.small = nil R.Small(true) else R.Paint() end
  end
end

-- the window from before keeps its own
local wasOpen, wasToggle = UI.OpenConfig, UI.ToggleConfig
function UI:OpenConfig() if R.On() then return P.Toggle(true) end return wasOpen(self) end
function UI:ToggleConfig() if R.On() then return P.Toggle() end return wasToggle(self) end
