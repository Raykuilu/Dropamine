-- Dropamine 3.10.0 : aiguille GPS dans la goutte.
-- Tant qu'un point posé par Dropamine (Alt+clic SkillUp) est le point natif du jeu, la goutte
-- devient une aiguille qui pointe vers lui (vert devant, jaune sur le côté, rouge derrière).
-- Pas d'aiguille si TomTom ou Shortest Path est chargé (ils ont la leur), ni sans orientation
-- (donjon). À l'arrivée (~10 m) : toast « Arrivé » et le point est retiré. Alt+clic sur la goutte : retirer.
local ADDON, ns = ...
local Tr = ns.L
local Nd = {}
ns.Needle = Nd

Nd.ARRIVE = 10                 -- mètres (yards)
Nd.MAX_AGE = 30 * 60           -- garde-fou : 30 min
Nd.TEXTURE = "Interface\\Minimap\\MinimapArrow"
Nd.COLORS = { ahead = { 0.35, 1, 0.35 }, side = { 1, 0.85, 0.2 }, behind = { 1, 0.3, 0.25 } }

local function Call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if ok then return a, b, c end
end
local function Num(v) if type(v) == "number" and v == v and not (ns.IsSecret and ns.IsSecret(v)) then return v end end
local function Now() return Call(_G.GetTime) or 0 end

-- Réglage (dans la liste des états de la goutte)
Nd.OPTION = { type = "check", key = "needle", label = "Aiguille GPS dans la goutte", default = true, cmd = "Réglage de ce panneau",
  help = "Quand un point posé par Dropamine (Alt+clic SkillUp) est actif : la goutte pointe vers lui. Pas d'aiguille avec TomTom ou Shortest Path." }
local O = ns.Options
if O then
  O.EXTRA_HOME = O.EXTRA_HOME or {}
  O.EXTRA[#O.EXTRA + 1] = Nd.OPTION
  O.EXTRA_HOME.needle = "prof"
  if O.GROUPS and O.GROUPS.grpSkillUp then
    local items = O.GROUPS.grpSkillUp.items
    items[#items + 1] = { "needle", "Aiguille GPS dans la goutte" }
  end
end

-- 3.17.0 : flèche d'EZpex dans la goutte (pont provisoire, puis EZpexAPI quand elle existera)
Nd.OPTION_EZ = { type = "check", key = "ezarrow", label = "Flèche EZpex dans la goutte", default = true, cmd = "Réglage de ce panneau",
  help = "Si EZpex est chargé : la goutte devient la flèche de guidage d'EZpex (sa propre flèche est rendue transparente). Sans EZpex, ou avec TomTom / Shortest Path, rien ne change." }
if O then
  O.EXTRA[#O.EXTRA + 1] = Nd.OPTION_EZ
  O.EXTRA_HOME.ezarrow = "prof"
  if O.GROUPS and O.GROUPS.grpSkillUp then
    local items = O.GROUPS.grpSkillUp.items
    items[#items + 1] = { "ezarrow", "Flèche EZpex dans la goutte" }
  end
end

-- Une autre flèche est déjà là : on s'efface
function Nd.OtherArrow()
  if type(rawget(_G, "TomTom")) == "table" then return true end
  local sp = rawget(_G, "ShortestPathForever")
  if type(sp) == "table" then return true end
  return false
end

-- Cap relatif (radians, sens anti-horaire, 0 = devant) et distance, en coordonnées du monde :
-- X vers le nord, Y vers l'ouest ; l'orientation du joueur vaut 0 au nord, croît vers l'ouest.
function Nd.Bearing(px, py, tx, ty, facing)
  local dx, dy = tx - px, ty - py
  local dist = math.sqrt(dx * dx + dy * dy)
  local bearing = math.atan2 and math.atan2(dy, dx) or math.atan(dy, dx)
  local rel = bearing - facing
  rel = (rel + math.pi) % (2 * math.pi) - math.pi
  return rel, dist
end
function Nd.ColorFor(rel)
  local a = math.abs(rel)
  if a <= math.rad(30) then return Nd.COLORS.ahead, "ahead" end
  if a <= math.rad(100) then return Nd.COLORS.side, "side" end
  return Nd.COLORS.behind, "behind"
end

-- Pont EZpex -------------------------------------------------------------------------
-- Lecture seule : on ne touche ni au plan, ni aux routes, ni aux réglages d'EZpex. Seul son cadre de flèche
-- est rendu transparent (SetAlpha(0), jamais Hide) et sans souris, puis remis comme avant à l'arrêt.
Nd.EZ_POLL = 0.1               -- au plus 10 lectures par seconde
local function EzLoaded()
  local fn = (type(_G.C_AddOns) == "table" and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  return Call(fn, "EZpex") and true or false
end
function Nd.EzUsable()
  return ns.Opt("ezarrow") and not Nd.OtherArrow() and (EzLoaded() or type(rawget(_G, "EZpexAPI")) == "table")
end
local function EzApi()
  local api = rawget(_G, "EZpexAPI")
  if type(api) == "table" and type(api.version) == "number" and api.version >= 1 and type(api.Guide) == "function" then return api end
end
-- Les trois régions du cadre d'EZpex, dans l'ordre où arrow.lua les crée : flèche, distance, légende.
local function EzRegions(f)
  local c = Nd._ezRegions
  if c and c.f == f then return c end
  if type(f.GetRegions) ~= "function" then return nil end
  local tex, fs = nil, {}
  local okR, list = pcall(function() return { f:GetRegions() } end)
  if not okR then return nil end
  for _, r in ipairs(list) do
    local kind = Call(r.GetObjectType, r)
    if kind == "Texture" and not tex then tex = r
    elseif kind == "FontString" then fs[#fs + 1] = r end
  end
  if not (tex and fs[1]) then return nil end
  c = { f = f, tex = tex, dist = fs[1], cap = fs[2] }
  Nd._ezRegions = c
  return c
end
local function Norm(rel) return (rel + math.pi) % (2 * math.pi) - math.pi end
local function EzFromFrame()
  local f = rawget(_G, "EZpexArrowFrame")
  if type(f) ~= "table" or not Call(f.IsShown, f) then return nil, f end
  local r = EzRegions(f)
  if not r then return nil, f end
  local st = { ez = true, via = "frame", text = Call(r.dist.GetText, r.dist), label = r.cap and Call(r.cap.GetText, r.cap) }
  -- la rotation de la flèche n'est valable que si elle est affichée (sinon : arrivé, ou orientation cachée)
  if Call(r.tex.IsShown, r.tex) then
    local rot = Num(Call(r.tex.GetRotation, r.tex))
    if not rot then return nil, f end        -- rotation illisible (client sans GetRotation) : on laisse EZpex afficher sa flèche
    st.rel = Norm(rot)
  end
  return st, f
end
local function EzFromApi(api)
  local g = Call(api.Guide)
  if type(g) ~= "table" then return nil end
  local st = { ez = true, via = "api", label = g.label, detail = g.detail, next = g.nextTitle, arrived = g.arrived and true or nil }
  st.dist = Num(g.remaining)
  local facing = Num(Call(_G.GetPlayerFacing))
  local hx, hy, ax, ay = Num(g.headX), Num(g.headY), Num(g.aimX), Num(g.aimY)
  if facing and hx and hy and ax and ay and not g.arrived and not (hx == ax and hy == ay) then
    st.rel = Nd.Bearing(hx, hy, ax, ay, facing)
  end
  if st.dist then st.text = string.format(Tr["Distance : %d m"], math.floor(st.dist + 0.5)) end
  return st
end
-- Rend le cadre d'EZpex transparent tant que la goutte affiche son guidage ; le remet sinon.
local function EzBridgeHide(f, on)
  if on and f and f.SetAlpha then
    local saved = Nd._ezSaved
    if not saved or saved.f ~= f then
      saved = { f = f, alpha = Call(f.GetAlpha, f) or 1, mouse = Call(f.IsMouseEnabled, f) }
      Nd._ezSaved = saved
    end
    pcall(f.SetAlpha, f, 0)
    if f.EnableMouse then pcall(f.EnableMouse, f, false) end
  else
    local saved = Nd._ezSaved
    if saved then
      Nd._ezSaved = nil
      if saved.f.SetAlpha then pcall(saved.f.SetAlpha, saved.f, saved.alpha or 1) end
      if saved.f.EnableMouse and saved.mouse ~= nil then pcall(saved.f.EnableMouse, saved.f, saved.mouse) end
    end
  end
end
local function EzHost(on)
  local api = rawget(_G, "EZpexAPI")
  if type(api) == "table" and type(api.SetArrowHost) == "function" and (Nd._ezHost or false) ~= on then
    Nd._ezHost = on
    pcall(api.SetArrowHost, on and "Dropamine" or nil)
  end
end
-- Lecture (au plus 10 fois par seconde) ; renvoie l'état EZpex, ou nil. À appeler souvent, sans risque.
function Nd.EzPoll(force)
  local t = Now()
  if not force and Nd._ezAt and t - Nd._ezAt >= 0 and t - Nd._ezAt < Nd.EZ_POLL then return Nd._ez end
  Nd._ezAt = t
  local st, f
  if Nd.EzUsable() then
    local api = EzApi()
    if api then st = EzFromApi(api) else st, f = EzFromFrame() end
    if st and st.rel then st.color, st.side = Nd.ColorFor(st.rel) end
  else
    f = rawget(_G, "EZpexArrowFrame")
  end
  if st and st.via == "frame" then EzBridgeHide(f, true) else EzBridgeHide(f, false) end
  EzHost(st ~= nil and st.via == "api")
  Nd._ez = st
  return st
end
-- Restaure tout (désactivation, déconnexion)
function Nd.EzRelease()
  Nd._ez = nil
  EzBridgeHide(nil, false)
  EzHost(false)
end
-- Surveille l'apparition et la fin du guidage pour réveiller la goutte (le pilote visuel peut dormir)
function Nd.EzStart()
  if Nd._ezTicker or not (_G.C_Timer and C_Timer.NewTicker) then return end
  Nd._ezTicker = C_Timer.NewTicker(0.2, function()
    local before = Nd._ez ~= nil
    local ok, st = pcall(Nd.EzPoll, true)
    if not ok then return end
    if (st ~= nil) ~= before then
      local S = ns.Slot
      if S and S.NeedsDriver and S.StartDriver and S.NeedsDriver() then pcall(S.StartDriver) end
      if S and S.ApplyTotal then pcall(S.ApplyTotal) end
    end
  end)
end
if ns.On then
  ns.On("PLAYER_ENTERING_WORLD", function() pcall(Nd.EzStart) end)
  ns.On("PLAYER_LOGOUT", function() pcall(Nd.EzRelease) end)
end

-- Point suivi ----------------------------------------------------------------------
Nd.target = nil   -- { map, x, y, label, at }
local function UserWaypoint()
  local M = _G.C_Map
  if not (M and Call(M.HasUserWaypoint)) then return nil end
  local p = Call(M.GetUserWaypoint)
  if type(p) ~= "table" or not p.uiMapID or not p.position then return nil end
  local x, y = Num(p.position.x), Num(p.position.y)
  if not (x and y) then return nil end
  return p.uiMapID, x, y, p
end
-- À appeler juste après que Dropamine a fait poser un point (Alt+clic SkillUp)
function Nd.Track(label)
  local map, x, y = UserWaypoint()
  if not map then Nd.target = nil return false end
  Nd.target = { map = map, x = x, y = y, label = label, at = Now() }
  local S = ns.Slot
  if S and S.NeedsDriver and S.StartDriver and S.NeedsDriver() then pcall(S.StartDriver) end
  if S and S.ApplyTotal then pcall(S.ApplyTotal) end
  return true
end
function Nd.Clear(silent)
  local tg = Nd.target
  Nd.target = nil
  local M = _G.C_Map
  if tg and M and M.ClearUserWaypoint then
    local map, x, y = UserWaypoint()
    if map == tg.map and x and math.abs(x - tg.x) < 0.001 and math.abs(y - tg.y) < 0.001 then Call(M.ClearUserWaypoint) end
  end
  if tg and not silent then ns.Print(Tr["Point retiré."]) end
  local S = ns.Slot
  if S and S.ApplyTotal then pcall(S.ApplyTotal) end
  return tg ~= nil
end

-- État courant : nil (pas d'aiguille) ou { rel, dist, color, label }
function Nd.State()
  -- 3.17.0 : EZpex passe avant le point natif de SkillUp
  local okE, ez = pcall(Nd.EzPoll)
  if okE and ez then return ez end
  local tg = Nd.target
  if not tg or not ns.Opt("needle") or Nd.OtherArrow() then return nil end
  -- le point a été retiré ou remplacé par le joueur : on arrête de le suivre
  local map, x, y, point = UserWaypoint()
  if map ~= tg.map or not x or math.abs(x - tg.x) > 0.001 or math.abs(y - tg.y) > 0.001 then Nd.target = nil return nil end
  if Now() - (tg.at or 0) > Nd.MAX_AGE then Nd.target = nil return nil end
  local M = _G.C_Map
  local facing = Num(Call(_G.GetPlayerFacing))
  if not facing then return nil end                       -- donjon / orientation cachée
  local pmap = Call(M.GetBestMapForUnit, "player")
  local ppos = pmap and Call(M.GetPlayerMapPosition, pmap, "player")
  if not ppos then return nil end
  local pc, pw = Call(M.GetWorldPosFromMapPos, pmap, ppos)
  local tc, tw = Call(M.GetWorldPosFromMapPos, tg.map, point.position)
  if not (pc and tc and pw and tw) then return nil end
  if pc ~= tc then return { other = true, label = tg.label } end
  local px, py, tx, ty = Num(pw.x), Num(pw.y), Num(tw.x), Num(tw.y)
  if not (px and py and tx and ty) then return nil end
  local rel, dist = Nd.Bearing(px, py, tx, ty, facing)
  local color, side = Nd.ColorFor(rel)
  return { rel = rel, dist = dist, color = color, side = side, label = tg.label }
end
function Nd.Active()
  local st = Nd.State()
  return st ~= nil and not st.other
end

-- Arrivée : toast puis point retiré
function Nd.CheckArrival(st)
  if not (st and st.dist and not st.ez and st.dist <= Nd.ARRIVE) then return false end
  local label = st.label
  Nd.Clear(true)
  local ui = ns.UI
  if ui and ui.SpawnDrop then
    pcall(ui.SpawnDrop, ui, "Interface\\Icons\\INV_Misc_Map_01", Tr["Arrivé"], label or Tr["Point atteint"], nil, nil, nil, { kind = "qol" })
  end
  return true
end

-- Dessin dans la goutte -------------------------------------------------------------
function Nd.Hide(t)
  local tex = t and t._needle
  if tex and tex.Hide then tex:Hide() end
end
function Nd.Apply(t)
  local S = ns.Slot
  if not (t and S and S.PlaceIconClip) then return nil end
  local st = Nd.State()
  if not st or st.other then Nd.Hide(t) return nil end
  if st.ez and not st.rel then Nd.Hide(t) return nil end      -- EZpex : arrivé ou orientation cachée
  if Nd.CheckArrival(st) then Nd.Hide(t) return nil end
  local clip, content, w, h = S.PlaceIconClip(t)
  local parent = content or clip
  if not parent or type(parent.CreateTexture) ~= "function" then return nil end
  local tex = t._needle
  if not tex then
    tex = parent:CreateTexture(nil, "OVERLAY", nil, 6)
    if not tex then return nil end
    pcall(tex.SetTexture, tex, Nd.TEXTURE)
    t._needle = tex
  elseif tex.GetParent and tex:GetParent() ~= parent and tex.SetParent then
    pcall(tex.SetParent, tex, parent)
  end
  w, h = w or 16, h or 16
  local side = math.max(8, math.min(w, h) - 2)
  if tex.ClearAllPoints then tex:ClearAllPoints() end
  if tex.SetSize then tex:SetSize(side, side) end
  if tex.SetPoint then tex:SetPoint("CENTER", parent, "CENTER", 0, 0) end
  if tex.SetRotation then pcall(tex.SetRotation, tex, st.rel) end
  local c = st.color
  if tex.SetVertexColor then pcall(tex.SetVertexColor, tex, c[1], c[2], c[3], 1) end
  if tex.Show then tex:Show() end
  if t.icon and t.icon.Hide then t.icon:Hide() end
  return tex
end

-- Infobulle de la goutte en mode aiguille
function Nd.FillTip(tt)
  local st = Nd.State()
  if not (tt and st) then return false end
  if st.ez then
    pcall(tt.SetText, tt, Tr["Guidage : EZpex"], 1, 0.82, 0)
    if st.label and st.label ~= "" then pcall(tt.AddLine, tt, tostring(st.label), 1, 1, 1, true) end
    if st.text and st.text ~= "" then pcall(tt.AddLine, tt, tostring(st.text), 0.9, 0.9, 0.9, true) end
    if st.detail and st.detail ~= "" then pcall(tt.AddLine, tt, tostring(st.detail), 0.8, 0.8, 0.8, true) end
    if st.next and st.next ~= "" then pcall(tt.AddLine, tt, Tr["Ensuite : "] .. tostring(st.next), 0.6, 0.6, 0.6, true) end
    return true
  end
  pcall(tt.SetText, tt, Tr["Point en cours"], 1, 0.82, 0)
  if st.label then pcall(tt.AddLine, tt, tostring(st.label), 1, 1, 1, true) end
  if st.other then
    pcall(tt.AddLine, tt, Tr["Sur un autre continent."], 0.8, 0.8, 0.8, true)
  elseif st.dist then
    pcall(tt.AddLine, tt, string.format(Tr["Distance : %d m"], math.floor(st.dist + 0.5)), 0.9, 0.9, 0.9, true)
  end
  pcall(tt.AddLine, tt, Tr["Alt+clic : retirer le point"], 0.6, 0.6, 0.6, true)
  return true
end
