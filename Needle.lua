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
Nd.COLORS = { ahead = { 0.35, 1, 0.35 }, side = { 1, 0.85, 0.2 }, behind = { 1, 0.3, 0.25 } }

local function Call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if ok then return a, b, c end
end
local function Num(v) if type(v) == "number" and v == v and not (ns.IsSecret and ns.IsSecret(v)) then return v end end
local function Now() return Call(_G.GetTime) or 0 end

-- Réglages (Affichage > Flèche de guidage ; 3.17.0 : plus dans le groupe SkillUp, c'est un réglage d'affichage)
Nd.OPTION = { type = "check", key = "needle", label = "Flèche de guidage dans la goutte", default = true, cmd = "Réglage de ce panneau",
  help = "La goutte devient une flèche vers ton objectif : le guidage d'EZpex, de Zygor, de Polestar, de RestedXP ou de Lodestar s'ils sont chargés (leur propre flèche est alors rendue transparente), sinon le point posé depuis SkillUp (Alt+clic). Rien ne change avec TomTom ou Shortest Path." }
Nd.GROUP_TITLE = "Flèche de guidage"
local O = ns.Options
if O then
  O.EXTRA_HOME = O.EXTRA_HOME or {}
  O.EXTRA[#O.EXTRA + 1] = Nd.OPTION
  O.EXTRA_HOME.needle = "display"
end

-- 3.17.0 : flèche d'EZpex dans la goutte (pont provisoire, puis EZpexAPI quand elle existera) ; même case que le point SkillUp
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
  return ns.Opt("needle") and not Nd.OtherArrow()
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
  if type(f) ~= "table" then return nil, f end
  -- EZpex cache son cadre (flèche décochée, plus de guidage) : on ne garde aucune valeur lue avant
  local seen = f.IsVisible or f.IsShown
  if not Call(seen, f) then Nd._ezRegions = nil return nil, f end
  local r = EzRegions(f)
  if not r then return nil, f end
  local st = { ez = true, via = "frame", text = Call(r.dist.GetText, r.dist), label = r.cap and Call(r.cap.GetText, r.cap) }
  -- la rotation de la flèche n'est valable que si elle est affichée (sinon : arrivé, ou orientation cachée)
  if Call(r.tex.IsShown, r.tex) then
    local rot = Num(Call(r.tex.GetRotation, r.tex))
    if not rot then return nil, f end        -- rotation illisible (client sans GetRotation) : on laisse EZpex afficher sa flèche
    -- cap absolu = rotation d'EZpex + orientation du joueur, lues au même instant ; la flèche suit ensuite le regard à chaque image
    local facing = Num(Call(_G.GetPlayerFacing))
    if not facing then return nil, f end     -- orientation cachée : on vide l'état
    st.rel = Norm(rot)
    st.cap = rot + facing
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
    st.cap = st.rel + facing
  end
  if st.dist then st.text = string.format(Tr["Distance : %d m"], math.floor(st.dist + 0.5)) end
  return st
end
-- Zygor Guides Viewer (3.17.0) : lecture seule de ses données publiques, pas de son dessin. Sa flèche est faite
-- de sprites, pas de rotation à lire : on prend la cible en cours (ZGV.Pointer.ArrowFrame.waypoint : carte, x, y),
-- la position du joueur (LibRover) et le calcul de cap de Zygor (ZGV.MapCoords.Mangle, cap anti-horaire depuis
-- le nord, comme l'orientation du joueur). Zygor garde son affichage dès qu'il montre autre chose qu'une direction
-- (arrivé, escaliers, bateau, icône de sort, autre continent).
local function ZgFromGame()
  local ZGV = rawget(_G, "ZGV")
  if type(ZGV) ~= "table" then return nil end
  local P = ZGV.Pointer
  local f = type(P) == "table" and P.ArrowFrame
  if type(f) ~= "table" then return nil end
  if not Call(f.IsVisible or f.IsShown, f) then return nil, f end
  local arrow = f.arrow
  if type(arrow) ~= "table" or not Call(arrow.IsShown, arrow) or f.specialmode then return nil, f end
  local wp = f.waypoint
  local LR = ZGV.LibRover
  local MC = ZGV.MapCoords
  if type(wp) ~= "table" or type(LR) ~= "table" or type(MC) ~= "table" or type(MC.Mangle) ~= "function" then return nil, f end
  local px, py, pm = Call(LR.GetPlayerPosition, LR)
  local wm, wx, wy = Num(wp.m), Num(wp.x), Num(wp.y)
  px, py, pm = Num(px), Num(py), Num(pm)
  if not (px and py and pm and wm and wx and wy) or pm == 0 then return nil, f end
  local angle, dist = Call(MC.Mangle, pm, px, py, wm, wx, wy)
  angle, dist = Num(angle), Num(dist)
  local facing = Num(Call(_G.GetPlayerFacing))
  if not (angle and dist and facing) then return nil, f end     -- autre continent, position inconnue, orientation cachée
  local title = type(f.title) == "table" and Call(f.title.GetText, f.title) or nil
  local st = { ez = true, via = "zygor", source = "Zygor", dist = dist, label = title or wp.title, cap = angle,
    rel = Norm(angle - facing) }
  st.text = string.format(Tr["%d m"], math.floor(dist + 0.5))
  return st, f
end
-- Polestar (3.17.0) : pas d'API de cible, mais sa flèche expose Polestar.Nav.arrow (mode, rotation affichée = cap
-- moins orientation). On ne prend la main qu'en mode « travel » (flèche pointée), sinon Polestar garde son affichage.
local function PsFromGame()
  local P = rawget(_G, "Polestar")
  local A = type(P) == "table" and type(P.Nav) == "table" and P.Nav.arrow
  if type(A) ~= "table" or type(A.GetMode) ~= "function" or type(A.GetAngle) ~= "function" then return nil end
  local f = A.frame
  if Call(A.GetMode) ~= "travel" then return nil, f end
  local rot = Num(Call(A.GetAngle))
  local facing = Num(Call(_G.GetPlayerFacing))
  if not (rot and facing) then return nil, f end
  local st = { ez = true, via = "polestar", source = "Polestar", cap = rot + facing, rel = Norm(rot) }
  local d, l = type(A.distText) == "table" and A.distText, type(A.labelText) == "table" and A.labelText
  st.text = d and Call(d.GetText, d) or nil
  st.label = l and Call(l.GetText, l) or nil
  return st, f
end
-- RestedXP (RXPGuides, 3.17.0) : son cadre RXPG_ARROW garde la cible (element) et la rotation affichée (orientation,
-- cap moins orientation) ; sa distance est en mètres/yards. « ~ » = autre continent : RXP garde son affichage.
local function RxFromGame()
  local f = rawget(_G, "RXPG_ARROW")
  if type(f) ~= "table" or not Call(f.IsVisible or f.IsShown, f) then return nil, f end
  if f.wrongContinent or type(f.element) ~= "table" or f.alpha == 0 then return nil, f end
  local rot, dist = Num(f.orientation), Num(f.distance)
  local facing = Num(Call(_G.GetPlayerFacing))
  if not (rot and dist and facing) then return nil, f end
  local label = type(f.text) == "table" and Call(f.text.GetText, f.text) or nil
  if type(label) == "string" then
    label = label:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^([^\n]*)\n") or nil
  end
  local st = { ez = true, via = "rxp", source = "RestedXP", dist = dist, label = label, cap = rot + facing, rel = Norm(rot) }
  st.text = string.format(Tr["%d m"], math.floor(dist + 0.5))
  return st, f
end
-- Lodestar (3.17.0) : son cadre LodestarArrow garde la rotation affichée de la flèche (cap moins orientation, relue à
-- son rythme de 0,1 s), la distance et la légende. Il garde son affichage tant qu'il montre autre chose qu'une
-- direction (icône de pierre ou de bateau, attente, voyage vers une autre zone, vol).
local function LsFromGame()
  local f = rawget(_G, "LodestarArrow")
  if type(f) ~= "table" or not Call(f.IsVisible or f.IsShown, f) then return nil, f end
  local tex = f.tex
  if type(tex) ~= "table" or not Call(tex.IsShown, tex) then return nil, f end
  if type(f.icon) == "table" and Call(f.icon.IsShown, f.icon) then return nil, f end
  if type(f.wait) == "table" and Call(f.wait.IsShown, f.wait) then return nil, f end
  local rot = Num(Call(tex.GetRotation, tex))
  local facing = Num(Call(_G.GetPlayerFacing))
  if not (rot and facing) then return nil, f end
  local st = { ez = true, via = "lodestar", source = "Lodestar", cap = rot + facing, rel = Norm(rot) }
  local d, l = type(f.dist) == "table" and f.dist, type(f.name) == "table" and f.name
  st.text = d and Call(d.GetText, d) or nil
  st.label = l and Call(l.GetText, l) or nil
  return st, f
end

-- Rend un cadre de flèche transparent tant que la goutte affiche son guidage ; le remet sinon. Un enregistrement par
-- cadre (EZpex, Zygor). Le cadre de Zygor est protégé : en combat on ne touche pas à la souris, on la remet après.
local function InCombat() return Call(_G.InCombatLockdown) and true or false end
local function BridgeHide(f)
  if not (f and f.SetAlpha) then return end
  Nd._saved = Nd._saved or {}
  local rec = Nd._saved[f]
  if not rec then
    rec = { alpha = Call(f.GetAlpha, f) or 1, mouse = Call(f.IsMouseEnabled, f) }
    Nd._saved[f] = rec
  end
  rec.alphaBack = nil
  pcall(f.SetAlpha, f, 0)
  if f.EnableMouse and not InCombat() then pcall(f.EnableMouse, f, false) end
end
local function BridgeRestore(f)
  local rec = Nd._saved and Nd._saved[f]
  if not rec then return end
  if f.SetAlpha and not rec.alphaBack then pcall(f.SetAlpha, f, rec.alpha or 1) rec.alphaBack = true end
  if InCombat() then return end                  -- la souris sera remise au prochain passage hors combat
  if f.EnableMouse and rec.mouse ~= nil then pcall(f.EnableMouse, f, rec.mouse) end
  Nd._saved[f] = nil
end
local function BridgeRestoreOthers(keep)
  if not Nd._saved then return end
  for f in pairs(Nd._saved) do
    if f ~= keep then BridgeRestore(f) end
  end
end
local function EzHost(on)
  local api = rawget(_G, "EZpexAPI")
  if type(api) == "table" and type(api.SetArrowHost) == "function" and (Nd._ezHost or false) ~= on then
    Nd._ezHost = on
    pcall(api.SetArrowHost, on and "Dropamine" or nil)
  end
end
local function EzRead()
  local api = EzApi()
  if api then
    -- sa case « Afficher la flèche de direction » (EZpexCharacter.arrow, lecture seule) décochée : aucune flèche, pas non plus ici
    local ch = rawget(_G, "EZpexCharacter")
    if type(ch) == "table" and ch.arrow ~= true then return nil end
    return EzFromApi(api)
  end
  if not (EzLoaded() or type(rawget(_G, "EZpexAPI")) == "table") then return nil end
  return EzFromFrame()
end
Nd.SOURCES = { "ezpex", "zygor", "polestar", "rxp", "lodestar" }     -- ordre de priorité
Nd.READERS = { ezpex = EzRead, zygor = ZgFromGame, polestar = PsFromGame, rxp = RxFromGame, lodestar = LsFromGame }
-- Lecture (au plus 10 fois par seconde) ; renvoie l'état du guidage affiché dans la goutte, ou nil. À appeler souvent.
-- Priorité : la source qui guide déjà dans la goutte reste (pas de bascule en route) ; sinon EZpex, puis Zygor.
function Nd.EzPoll(force)
  local t = Now()
  if not force and Nd._ezAt and t - Nd._ezAt >= 0 and t - Nd._ezAt < Nd.EZ_POLL then return Nd._ez end
  Nd._ezAt = t
  local st, f
  if Nd.EzUsable() then
    local found = {}
    for _, id in ipairs(Nd.SOURCES) do
      local s, sf = Nd.READERS[id]()
      if s then
        if s.rel then s.color, s.side = Nd.ColorFor(s.rel) end
        s.id = id
        found[id] = { s, sf }
      end
    end
    local keep = Nd._src and found[Nd._src]
    if keep then st, f = keep[1], keep[2]
    else
      for _, id in ipairs(Nd.SOURCES) do
        if found[id] then st, f = found[id][1], found[id][2] break end
      end
    end
    Nd._src = st and st.id or nil
  else
    Nd._src = nil
  end
  if st and st.via ~= "api" then
    BridgeHide(f)
    BridgeRestoreOthers(f)
  else
    BridgeRestoreOthers(nil)
  end
  EzHost(st ~= nil and st.via == "api")
  Nd._ez = st
  -- Le guidage apparaît ou disparaît : on repeint la goutte tout de suite (le pilote visuel peut déjà dormir,
  -- et une autre lecture a pu changer l'état avant le tic de surveillance)
  if (st ~= nil) ~= (Nd._ezSeen or false) then
    Nd._ezSeen = st ~= nil
    Nd.EzKick()
  end
  return st
end
function Nd.EzKick()
  local function go()
    local S = ns.Slot
    if S and S.NeedsDriver and S.StartDriver and S.NeedsDriver() then pcall(S.StartDriver) end
    if S and S.ApplyTotal then pcall(S.ApplyTotal) end
  end
  if _G.C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(go) end) else pcall(go) end
end
-- Restaure tout (désactivation, déconnexion)
function Nd.EzRelease()
  Nd._ez = nil
  Nd._ezSeen = false
  Nd._src = nil
  BridgeRestoreOthers(nil)
  EzHost(false)
end
-- Surveille l'apparition et la fin du guidage pour réveiller la goutte (le pilote visuel peut dormir)
function Nd.EzStart()
  if Nd._ezTicker or not (_G.C_Timer and C_Timer.NewTicker) then return end
  Nd._ezTicker = C_Timer.NewTicker(0.2, function()
    pcall(Nd.EzPoll, true)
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
  return { rel = rel, cap = rel + facing, dist = dist, color = color, side = side, label = tg.label }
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

-- Thèmes de la flèche (3.17.0) ---------------------------------------------------------
-- Trois thèmes, tous une flèche de la taille d'une tuile du panneau avec la distance écrite dessus comme les compteurs.
-- Une ancienne valeur (goutte, fleche…) retirée des SavedVariables retombe sur le thème par défaut, sans erreur.
Nd.THEME_DEFAULT = "chevrons"
local MEDIA = "Interface\\AddOns\\Dropamine\\Media\\Arrow-"
-- layers, de bas en haut : tex = texture (128 px, posée à la taille d'une tuile), rot = tourne avec le cap,
-- tint = texture blanche qui prend la couleur de l'état (SetVertexColor).
Nd.THEMES = {
  tuile = { label = "Tuile (cadre doré)", tile = true, layers = {
    { tex = MEDIA .. "tuile-cadre.tga" },
    { tex = MEDIA .. "tuile-bord.tga", tint = true },
    { tex = MEDIA .. "tuile-fleche.tga", rot = true } } },
  biseau = { label = "Flèche à biseau", tile = true, layers = {
    { tex = MEDIA .. "biseau-teinte.tga", rot = true, tint = true },
    { tex = MEDIA .. "biseau-base.tga", rot = true } } },
  chevrons = { label = "Chevrons", tile = true, layers = {
    { tex = MEDIA .. "chevrons-base.tga", rot = true },
    { tex = MEDIA .. "chevrons-teinte.tga", rot = true, tint = true } } },
  -- 3.17.1 : la flèche d'EZpex elle-même (sa texture, lue dans son dossier : rien n'est copié, elle est sous GPL), teintée de ses
  -- couleurs (turquoise devant, orange derrière, entre les deux sur le côté). Proposé seulement quand EZpex est chargé.
  ezpex = { label = "EZpex", tile = true, needs = "EZpex", tints = { ahead = { 0.36, 0.93, 1 }, side = { 0.68, 0.78, 0.63 }, behind = { 1, 0.62, 0.25 } }, layers = {
    { tex = "Interface\\AddOns\\EZpex\\media\\arrow", rot = true, tint = true } } },
  -- 3.21.0 : la flèche « 3D » de Polestar (sa feuille d'images pré-calculées : 100 caps, un tous les 3,6°, plus la feuille de
  -- reflets), lue dans le dossier de Polestar comme celle d'EZpex : Polestar est sous GPL-3, rien n'est copié dans Dropamine
  -- (MIT). Entre deux images on fond les deux voisines, comme chez lui, pour que la flèche tourne sans à-coup.
  polestar3d = { label = "Polestar 3D", tile = true, needs = "Polestar", layers = {},
    sheet = { body = "Interface\\AddOns\\Polestar\\Media\\Nav\\arrow3d", spec = "Interface\\AddOns\\Polestar\\Media\\Nav\\arrow3d-spec",
      frames = 100, cols = 10, cell = 102, size = 1024, scale = 1.4 } },
}
-- Couleurs d'état des couches teintées (fournies par le graphiste)
Nd.TINT = { ahead = { 0.37, 0.83, 0.37 }, side = { 0.95, 0.79, 0.30 }, behind = { 0.90, 0.33, 0.29 } }
Nd.THEME_ORDER = { "chevrons", "tuile", "biseau", "ezpex", "polestar3d" }
-- couleur d'un état pour un thème (palette propre au thème, sinon celle du graphiste)
function Nd.TintOf(def, side)
  local t = def and def.tints
  return (t and t[side]) or Nd.TINT[side] or Nd.TINT.ahead
end
-- un thème qui dépend d'un autre addon n'est proposé que si celui-ci est chargé
function Nd.ThemeAvailable(id)
  local def = rawget(Nd.THEMES, id)
  if not def then return false end
  if not def.needs then return true end
  local fn = (type(_G.C_AddOns) == "table" and _G.C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  return Call(fn, def.needs) and true or false
end
function Nd.ThemeIds()
  local out = {}
  for _, id in ipairs(Nd.THEME_ORDER) do if Nd.ThemeAvailable(id) then out[#out + 1] = id end end
  return out
end
function Nd.Theme()
  local v = ns.db and ns.db.ui and ns.db.ui.arrowTheme
  if type(v) == "string" and Nd.ThemeAvailable(v) then return v end
  return Nd.THEME_DEFAULT
end
Nd.HELP_THEME = "Apparence de la flèche de guidage : une flèche de la taille d'une case, avec la distance dessus. Chevrons, Tuile (cadre doré) ou Flèche à biseau."
Nd.HELP_THEME_EZ = "Apparence de la flèche de guidage : une flèche de la taille d'une case, avec la distance dessus. Chevrons, Tuile (cadre doré), Flèche à biseau ou EZpex."
-- la liste des looks dépend des addons chargés : on la refait en place (Dropamine se charge avant EZpex)
function Nd.RefreshThemeChoices()
  local opt = Nd.OPTION_THEME
  if not opt then return end
  local choices = opt.choices
  for i = #choices, 1, -1 do choices[i] = nil end
  for _, id in ipairs(Nd.ThemeIds()) do choices[#choices + 1] = { id, Nd.THEMES[id].label } end
  opt.help = Nd.ThemeAvailable("ezpex") and Nd.HELP_THEME_EZ or Nd.HELP_THEME
end
do
  Nd.OPTION_THEME = { type = "radio", key = "arrowTheme", label = "Thème de la flèche", default = Nd.THEME_DEFAULT, cmd = "Réglage de ce panneau",
    choices = {},
    help = Nd.HELP_THEME,
    set = function(v)
      if ns.SetOpt then ns.SetOpt("arrowTheme", v) end
      local S = ns.Slot
      if S and S.ApplyTotal then pcall(S.ApplyTotal) end
    end }
  if O then
    O.EXTRA[#O.EXTRA + 1] = Nd.OPTION_THEME
    O.EXTRA_HOME.arrowTheme = "display"
    O.EXTRA_HOME.needle = "display"
    -- petit groupe « Flèche de guidage » dans Affichage, juste après « Comportement » (où sont les icônes d'état de la goutte)
    local map = O.MAP and O.MAP.display
    if map then
      local at = #map + 1
      for i, grp in ipairs(map) do if grp[1] == "Comportement" then at = i + 1 end end
      table.insert(map, at, { Nd.GROUP_TITLE, { "needle", "arrowTheme" } })
    end
  end
end
Nd.RefreshThemeChoices()
-- refait à la connexion et quand un addon se charge après nous (ordre alphabétique : EZpex vient après Dropamine)
if type(_G.CreateFrame) == "function" then
  local okEv, ev = pcall(_G.CreateFrame, "Frame")
  if okEv and type(ev) == "table" and ev.RegisterEvent then
    ev:RegisterEvent("PLAYER_LOGIN")
    ev:RegisterEvent("ADDON_LOADED")
    ev:SetScript("OnEvent", function() pcall(Nd.RefreshThemeChoices) end)
  end
end

-- Texte de distance posé sur la flèche (« 11 m »)
function Nd.DistText(st)
  if not st then return "" end
  if (st.via == "frame" or st.via == "polestar" or st.via == "lodestar") and st.text and st.text ~= "" then return tostring(st.text) end
  if st.dist then return string.format(Tr["%d m"], math.floor(st.dist + 0.5)) end
  return st.text and tostring(st.text) or ""
end

function Nd.Hide(t)
  local tex = t and t._needle
  if tex and tex.Hide then tex:Hide() end
  local tile = t and t._needleTile
  if tile then tile.cap = nil end
  if tile and tile.f and tile.f.Hide then tile.f:Hide() end
end

local function TileSize()
  local I = ns.Icons
  local v = I and I.TILE
  v = (ns.N and ns.N(v)) or tonumber(v) or 40
  return math.max(24, v)
end
local function BuildTile(t)
  local parent = t.iconSlot or t
  if type(parent.GetFrameLevel) ~= "function" or not _G.CreateFrame then return nil end
  local okF, f = pcall(_G.CreateFrame, "Frame", nil, parent)
  if not (okF and f) then return nil end
  if f.EnableMouse then pcall(f.EnableMouse, f, false) end
  if f.SetFrameLevel then pcall(f.SetFrameLevel, f, (Call(parent.GetFrameLevel, parent) or 1) + 6) end
  local tile = { f = f, layers = {} }
  tile.t = t
  if f.SetScript then f:SetScript("OnUpdate", function(_, dt) Nd.TileTick(tile, dt) end) end
  tile.text = f:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  if tile.text.SetTextColor then tile.text:SetTextColor(1, 1, 1) end
  if tile.text.SetShadowColor then tile.text:SetShadowColor(0, 0, 0, 1) end
  if tile.text.SetShadowOffset then tile.text:SetShadowOffset(1, -1) end
  return tile
end
-- À chaque image : la flèche suit le regard du joueur sans relire EZpex. Le cap absolu ne change qu'avec le
-- déplacement (relu 10 fois par seconde) ; ici on ne fait que cap - orientation, un SetRotation par couche qui tourne.
-- Le cap et la distance sont relus ici même, 10 fois par seconde : la flèche ne dépend pas du rafraîchissement
-- lent de la goutte (le pilote de Slot tourne vers 2 fois par seconde).
function Nd.TileTick(tile, dt)
  tile.acc = (tile.acc or 0) + (type(dt) == "number" and dt or 0)
  if tile.acc >= Nd.EZ_POLL then
    tile.acc = 0
    local okS, st = pcall(Nd.State)
    if okS and st and st.cap and not st.other then
      tile.cap = st.cap
      if tile.text and tile.text.SetText then tile.text:SetText(Nd.DistText(st)) end
    elseif okS and tile.cap then
      -- plus de guidage (ou orientation cachée) : on éteint la flèche et on repeint la goutte
      tile.cap = nil
      if tile.f and tile.f.Hide then tile.f:Hide() end
      Nd.EzKick()
      return
    end
  end
  local cap, def = tile.cap, tile.def
  if not (cap and def) then return end
  local facing = Num(Call(_G.GetPlayerFacing))
  if not facing then return end
  local rel = Norm(cap - facing)
  local c = Nd.TintOf(def, select(2, Nd.ColorFor(rel)))
  if def.sheet then Nd.SheetTurn(tile, def.sheet, rel, c) end
  for i, L in ipairs(def.layers) do
    local tx = tile.layers[i]
    if tx then
      if L.rot and tx.SetRotation then tx:SetRotation(rel) end
      if L.tint and tx.SetVertexColor then tx:SetVertexColor(c[1], c[2], c[3], 1) end
    end
  end
end

-- Feuille d'images (Polestar 3D) : image la plus proche du cap, la voisine et sa part de fondu (0 sur une image, 0,5 à mi-chemin)
function Nd.SheetBlend(sh, angle)
  local twoPi = 2 * math.pi
  local u = ((angle % twoPi) / twoPi) * sh.frames
  local f = math.floor(u + 0.5)
  local d = u - f
  return f % sh.frames, (d < 0 and f - 1 or f + 1) % sh.frames, math.abs(d)
end
local function SheetCoords(sh, i)
  local col = i % sh.cols
  local row = (i - col) / sh.cols
  return col * sh.cell / sh.size, (col + 1) * sh.cell / sh.size, row * sh.cell / sh.size, (row + 1) * sh.cell / sh.size
end
Nd.SheetCoords = SheetCoords   -- aussi pour les aperçus du setup
function Nd.SheetTurn(tile, sh, rel, c)
  local x = tile.sheet
  if not x then return end
  local f, g, w = Nd.SheetBlend(sh, rel)
  if f ~= x.f then
    x.f = f
    local l, r, t, b = SheetCoords(sh, f)
    x.body:SetTexCoord(l, r, t, b) x.spec:SetTexCoord(l, r, t, b)
  end
  if g ~= x.g then
    x.g = g
    local l, r, t, b = SheetCoords(sh, g)
    x.body2:SetTexCoord(l, r, t, b) x.spec2:SetTexCoord(l, r, t, b)
  end
  x.body:SetVertexColor(c[1], c[2], c[3], 1)
  x.body2:SetVertexColor(c[1], c[2], c[3], w)
  x.spec:SetVertexColor(1, 1, 1, 1 - w)
  x.spec2:SetVertexColor(1, 1, 1, w)
end
local function SheetSetup(tile, sh)
  local x = tile.sheet
  if not x then
    x = {}
    local f = tile.f
    local function tex(path, sub, add)
      local tx = f:CreateTexture(nil, "ARTWORK", nil, sub)
      tx:SetTexture(path)
      if add then tx:SetBlendMode("ADD") end
      return tx
    end
    x.body, x.body2 = tex(sh.body, 0), tex(sh.body, 1)
    x.spec, x.spec2 = tex(sh.spec, 2, true), tex(sh.spec, 2, true)
    tile.sheet = x
  end
  local size = TileSize() * sh.scale
  for _, k in ipairs({ "body", "body2", "spec", "spec2" }) do
    local tx = x[k]
    tx:ClearAllPoints() tx:SetSize(size, size) tx:SetPoint("CENTER", tile.f, "CENTER", 0, 0)
    tx:Show()
  end
  x.f, x.g = nil, nil
end

-- Flèche de la taille d'une tuile (thèmes à textures)
function Nd.ApplyTile(t, st, def)
  local tile = t._needleTile
  if not tile then
    tile = BuildTile(t)
    if not tile then return nil end
    t._needleTile = tile
  end
  local parent = t.iconSlot or t
  if tile.f.GetParent and tile.f:GetParent() ~= parent and tile.f.SetParent then pcall(tile.f.SetParent, tile.f, parent) end
  local size = TileSize()
  tile.f:ClearAllPoints()
  tile.f:SetSize(size, size)
  tile.f:SetPoint("CENTER", t.icon or parent, "CENTER", 0, 0)
  local c = Nd.TintOf(def, st.side or "ahead")
  for i, L in ipairs(def.layers) do
    local tx = tile.layers[i]
    if not tx then
      tx = tile.f:CreateTexture(nil, "ARTWORK", nil, i)
      tile.layers[i] = tx
    end
    tx:ClearAllPoints()
    tx:SetAllPoints(tile.f)
    tx:SetTexture(L.tex)
    if tx.SetRotation then pcall(tx.SetRotation, tx, L.rot and st.rel or 0) end
    if L.tint then tx:SetVertexColor(c[1], c[2], c[3], 1) else tx:SetVertexColor(1, 1, 1, 1) end
    tx:Show()
  end
  for i = #def.layers + 1, #tile.layers do tile.layers[i]:Hide() end   -- reste d'un thème à plus de couches
  if def.sheet then
    SheetSetup(tile, def.sheet)
    Nd.SheetTurn(tile, def.sheet, st.rel or 0, c)
  elseif tile.sheet then
    for _, k in ipairs({ "body", "body2", "spec", "spec2" }) do tile.sheet[k]:Hide() end
  end
  tile.def, tile.cap = def, st.cap
  tile.text:ClearAllPoints()
  tile.text:SetPoint("BOTTOMRIGHT", tile.f, "BOTTOMRIGHT", -3, 3)
  tile.text:SetText(Nd.DistText(st))
  tile.f:Show()
  if t._needle and t._needle.Hide then t._needle:Hide() end
  if t.icon and t.icon.Hide then t.icon:Hide() end
  return tile
end

function Nd.Apply(t)
  local S = ns.Slot
  if not (t and S and S.PlaceIconClip) then return nil end
  local st = Nd.State()
  if not st or st.other then Nd.Hide(t) return nil end
  if st.ez and not st.rel then Nd.Hide(t) return nil end      -- EZpex : arrivé ou orientation cachée
  if Nd.CheckArrival(st) then Nd.Hide(t) return nil end
  local def = Nd.THEMES[Nd.Theme()]
  if def and def.tile then return Nd.ApplyTile(t, st, def) end
  return nil
end

-- Infobulle de la goutte en mode aiguille
function Nd.FillTip(tt)
  local st = Nd.State()
  if not (tt and st) then return false end
  if st.ez then
    local title = Tr["Guidage : EZpex"]
    if st.source == "Zygor" then title = Tr["Guidage : Zygor"]
    elseif st.source == "Polestar" then title = Tr["Guidage : Polestar"]
    elseif st.source == "RestedXP" then title = Tr["Guidage : RestedXP"]
    elseif st.source == "Lodestar" then title = Tr["Guidage : Lodestar"] end
    pcall(tt.SetText, tt, title, 1, 0.82, 0)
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
