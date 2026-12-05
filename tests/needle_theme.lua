-- 3.17.0 : thèmes de la flèche (chevrons / tuile / biseau) : taille d'une tuile, bordure de la couleur de l'état, distance dessus.
-- Usage, depuis la racine de l'addon : lua tests/needle_theme.lua   (code de retour 1 en cas d'échec)
local now = 100
_G.GetTime = function() return now end
_G.GetPlayerFacing = function() return 0 end
-- objets factices : toute méthode inconnue ne fait rien ; on garde ce qui nous intéresse
local function Obj(kind)
  local o = { _kind = kind, shown = true, w = 0, h = 0, calls = {} }
  local m = {}
  function m:Hide() self.shown = false end
  function m:Show() self.shown = true end
  function m:SetShown(v) self.shown = v and true or false end
  function m:IsShown() return self.shown end
  function m:SetSize(w, h) self.w, self.h = w, h end
  function m:SetWidth(w) self.w = w end
  function m:SetHeight(h) self.h = h end
  function m:GetWidth() return self.w end
  function m:GetHeight() return self.h end
  function m:SetRotation(r) self.rot = r end
  function m:SetColorTexture(r, g, b) self.col = { r, g, b } end
  function m:SetVertexColor(r, g, b) self.vcol = { r, g, b } end
  function m:SetTexture(x) self.tex = x end
  function m:SetText(x) self.txt = x end
  function m:SetScript(name, fn) self.scripts = self.scripts or {} self.scripts[name] = fn end
  function m:GetParent() return self.parent end
  function m:SetParent(p) self.parent = p end
  function m:GetFrameLevel() return 3 end
  function m:CreateTexture() return Obj("Texture") end
  function m:CreateFontString() return Obj("FontString") end
  return setmetatable(o, { __index = function(_, k) if m[k] then return m[k] end if type(k) == "string" and k:match("^%u") then return function() end end end })
end
_G.CreateFrame = function(_, _, parent) local f = Obj("Frame") f.parent = parent return f end

local ui = {}
local ns = { db = { ui = ui }, Opt = function(k) return ui[k] ~= false end, Print = function() end, N = tonumber }
ns.L = setmetatable({}, { __index = function(_, k) return k end })
ns.Icons = { TILE = 40 }
ns.Slot = { PlaceIconClip = function(t) return t.clip, t.content, 28, 28 end }
local O = { EXTRA = {}, EXTRA_HOME = {}, GROUPS = { grpSkillUp = { items = { { "skillupLink", "Lien" }, { "skillupToasts", "Toast" } } } },
  MAP = { display = { { "Apparence", { "theme" } }, { "Comportement", { "locked", "grpSlots" } }, { "Autre", { "x" } } } } }
ns.Options = O
assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

local function Tile()
  local t = Obj("Frame")
  t.icon, t.iconSlot, t.clip, t.content = Obj("Texture"), Obj("Frame"), Obj("Frame"), Obj("Frame")
  return t
end
-- état : EZpex (le plus simple à fabriquer)
local function Ez(rel, text) return { ez = true, via = "frame", rel = rel, text = text or "11 m", label = "Étape", color = select(1, Nd.ColorFor(rel)), side = select(2, Nd.ColorFor(rel)) } end
Nd.State = function() return Nd._test end

-- option : une liste à trois choix, chevrons par défaut
local opt
for _, it in ipairs(O.EXTRA) do if it.key == "arrowTheme" then opt = it end end
check(opt and opt.type == "radio" and opt.default == "chevrons", "option Thème de la flèche : liste, chevrons par défaut")
check(Nd.Theme() == "chevrons", "thème par défaut : chevrons")
do
  local ids = {}
  for _, c in ipairs(opt.choices) do ids[#ids + 1] = c[1] end
  check(table.concat(ids, ",") == "chevrons,tuile,biseau" and not opt.multi and not opt.checklist, "liste à choix unique : chevrons, tuile, biseau (EZpex absent)")
end
-- anciennes valeurs (thèmes retirés, valeur absurde) : chevrons, sans erreur
for _, old in ipairs({ "goutte", "fleche", "inconnu", 12, true, "__index" }) do
  ui.arrowTheme = old
  check(select(1, pcall(Nd.Theme)) and Nd.Theme() == "chevrons", "ancienne valeur « " .. tostring(old) .. " » : chevrons")
end
ui.arrowTheme = nil

-- rangement : réglages d'affichage, petit groupe « Flèche de guidage » juste après « Comportement » ; rien chez SkillUp
local grp = O.MAP.display[3]
check(grp and grp[1] == "Flèche de guidage" and #grp[2] == 2 and grp[2][1] == "needle" and grp[2][2] == "arrowTheme", "groupe Flèche de guidage : une case (EZpex et SkillUp) et le thème")
check(O.MAP.display[2][1] == "Comportement" and O.MAP.display[4][1] == "Autre", "autres groupes d'Affichage intacts")
check(O.EXTRA_HOME.needle == "display" and O.EXTRA_HOME.arrowTheme == "display", "les deux réglages sont dans Affichage")
local needleOpt
for _, it in ipairs(O.EXTRA) do if it.key == "needle" then needleOpt = it end end
check(needleOpt and needleOpt.type == "check" and needleOpt.label == "Flèche de guidage dans la goutte", "une seule case pour tous les guidages")
check(not (function() for _, it in ipairs(O.EXTRA) do if it.key == "ezarrow" then return true end end end)(), "plus de case EZpex à part")
check(#O.GROUPS.grpSkillUp.items == 2, "groupe SkillUp : seulement lien et toasts")

-- chevrons (par défaut) : deux couches, de la taille d'une tuile avec la distance
local t = Tile()
Nd._test = Ez(0, "11 m")
local gt = Nd.Apply(t)
check(gt and gt.f.shown and gt.f.w == 40 and gt.f.h == 40 and gt.text.txt == "11 m" and #gt.layers == 2, "chevrons : 40 × 40 avec la distance")
check(gt and near(gt.layers[2].vcol[1], 0.37) and near(gt.layers[2].vcol[2], 0.83), "chevrons : teinte de l'état")
check(gt and gt.layers[1].tex:find("chevrons-base", 1, true) and not t.icon.shown, "chevrons : base puis teinte, icône cachée")
-- la taille suit celle des tuiles du panneau (pas celle de l'ancienne petite goutte)
ns.Icons.TILE = 52
check(Nd.Apply(t).f.w == 52, "la taille suit la taille des tuiles (52)")
ns.Icons.TILE = 40

-- tuile : trois couches (cadre, bordure teintée, flèche qui tourne) à la taille d'une tuile, distance dessus
ui.arrowTheme = "tuile"
Nd._test = Ez(0, "11 m")
local tile = Nd.Apply(t)
local Ly = tile and tile.layers
check(tile and tile.f.shown and tile.f.w == 40 and tile.f.h == 40, "tuile : 40 × 40, comme une case")
check(Ly and #Ly == 3 and Ly[1].shown and Ly[2].shown and Ly[3].shown, "tuile : cadre, bordure, flèche affichés")
check(Ly and Ly[1].vcol[1] == 1 and Ly[1].vcol[3] == 1 and Ly[3].vcol[1] == 1, "cadre et flèche : couleur d'origine")
check(Ly and near(Ly[2].vcol[1], 0.37) and near(Ly[2].vcol[2], 0.83) and near(Ly[2].vcol[3], 0.37), "devant : bordure vert 0.37 / 0.83 / 0.37")
check(Ly and Ly[1].rot == 0 and Ly[2].rot == 0, "cadre et bordure ne tournent pas")
check(tile and tile.text.txt == "11 m", "distance écrite sur la tuile")
check(not t.icon.shown, "tuile : l'icône est cachée")
Nd._test = Ez(math.rad(70))
tile = Nd.Apply(t)
check(near(tile.layers[2].vcol[1], 0.95) and near(tile.layers[2].vcol[2], 0.79) and near(tile.layers[2].vcol[3], 0.30), "sur le côté : bordure jaune 0.95 / 0.79 / 0.30")
check(math.abs(tile.layers[3].rot - math.rad(70)) < 1e-6, "la flèche tourne")
Nd._test = Ez(math.pi)
tile = Nd.Apply(t)
check(near(tile.layers[2].vcol[1], 0.90) and near(tile.layers[2].vcol[2], 0.33) and near(tile.layers[2].vcol[3], 0.29), "derrière : bordure rouge 0.90 / 0.33 / 0.29")

-- thèmes sans cadre : base dorée + couche teinte par l'état, toutes deux tournées ; une couche de moins que la tuile : masquée
for _, id in ipairs({ "biseau", "chevrons" }) do
  ui.arrowTheme = id
  Nd._test = Ez(math.rad(70))
  tile = Nd.Apply(t)
  check(tile and #Nd.THEMES[id].layers == 2 and tile.layers[1].shown and tile.layers[2].shown and not tile.layers[3].shown, id .. " : deux couches, la troisième masquée")
  local nt = 0
  for i, L in ipairs(Nd.THEMES[id].layers) do
    local v = tile.layers[i].vcol
    if L.tint then nt = nt + 1 check(near(v[1], 0.95) and near(v[2], 0.79) and near(v[3], 0.30), id .. " : couche teinte jaune")
    else check(v[1] == 1 and v[2] == 1 and v[3] == 1, id .. " : base sans teinte") end
  end
  check(nt == 1, id .. " : une couche teinte")
  check(id == "chevrons" and not Nd.THEMES[id].layers[1].tint or id ~= "chevrons" and Nd.THEMES[id].layers[1].tint, id .. " : ordre des couches du graphiste")
  check(math.abs(tile.layers[1].rot - math.rad(70)) < 1e-6 and math.abs(tile.layers[2].rot - math.rad(70)) < 1e-6, id .. " : tout tourne")
  check(tile.text.txt == "11 m" and tile.f.w == 40, id .. " : distance dessus, taille d'une tuile")
end
-- thème EZpex : ses couleurs (turquoise devant, orange derrière) ; les autres thèmes gardent celles du graphiste
do
  local ez, ch = Nd.THEMES.ezpex, Nd.THEMES.chevrons
  local a, b = Nd.TintOf(ez, "ahead"), Nd.TintOf(ez, "behind")
  check(a[1] == 0.36 and a[3] == 1 and b[1] == 1 and b[3] == 0.25, "thème EZpex : turquoise devant, orange derrière")
  check(not Nd.ThemeAvailable("ezpex") and #Nd.ThemeIds() == 3, "EZpex absent : thème non proposé")
  _G.IsAddOnLoaded = function(n) return n == "EZpex" end
  check(Nd.ThemeAvailable("ezpex") and #Nd.ThemeIds() == 4 and Nd.THEMES.ezpex.layers[1].tex:find("EZpex", 1, true), "EZpex chargé : thème proposé, texture lue chez lui")
  ns.db = { ui = { arrowTheme = "ezpex" } }
  check(Nd.Theme() == "ezpex", "thème EZpex choisi : appliqué")
  _G.IsAddOnLoaded = nil
  check(Nd.Theme() == "chevrons", "EZpex retiré : retombe sur chevrons")
  -- EZpex se charge APRÈS Dropamine : la liste du menu (faite au chargement du fichier) doit se mettre à jour
  check(#opt.choices == 3 and not opt.help:find("EZpex", 1, true), "avant EZpex : 3 choix, aide sans EZpex")
  _G.IsAddOnLoaded = function(n) return n == "EZpex" end
  Nd.RefreshThemeChoices()
  local has = false
  for _, c in ipairs(opt.choices) do if c[1] == "ezpex" then has = true end end
  check(#opt.choices == 4 and has and opt.help:find("EZpex", 1, true), "EZpex chargé après nous : 4 choix (même liste) et aide qui le cite")
  _G.IsAddOnLoaded = nil
  Nd.RefreshThemeChoices()
  check(#opt.choices == 3, "EZpex retiré : retour à 3 choix")
  ns.db = { ui = ui }
  check(Nd.TintOf(ch, "ahead") == Nd.TINT.ahead and Nd.TintOf(nil, "side") == Nd.TINT.side, "autres thèmes : couleurs du graphiste")
end
-- les textures livrées existent (TGA 128 × 128 en 32 bits)
for id, def in pairs(Nd.THEMES) do
  for _, L in ipairs(def.layers or {}) do
    if not def.needs and L.tex:find("AddOns", 1, true) then
    local name = L.tex:match("([^\\]+)$")
    local fh = io.open("Media/" .. name, "rb")
    local head = fh and fh:read(18)
    if fh then fh:close() end
    check(head and head:byte(3) == 2 and head:byte(13) == 128 and head:byte(15) == 128 and head:byte(17) == 32, id .. " : " .. name .. " (TGA 128 × 128, 32 bits)")
    end
  end
end
ui.arrowTheme = "tuile"

-- distance d'un point natif : formatée par nous
Nd._test = { rel = 0, dist = 11.4, color = Nd.COLORS.ahead, side = "ahead", label = "X" }
tile = Nd.Apply(t)
check(tile.text.txt == "11 m", "point natif : « 11 m »")

-- retour au thème par défaut : deux couches, la troisième de la tuile masquée
ui.arrowTheme = nil
Nd._test = Ez(0)
Nd.Apply(t)
check(t._needleTile.f.shown and t._needleTile.layers[2].shown and not t._needleTile.layers[3].shown, "retour à chevrons : deux couches")
-- fin du guidage : Hide éteint tout
ui.arrowTheme = "tuile" Nd.Apply(t) Nd.Hide(t)
check(not t._needleTile.f.shown, "Hide : tuile cachée")
-- arrivé (pas de cap) : rien
Nd._test = { ez = true, via = "frame", text = "Arrivé" }
check(Nd.Apply(t) == nil and not t._needleTile.f.shown, "arrivé : pas de flèche")

-- à chaque image : la flèche suit le regard du joueur sans nouvelle lecture (cap absolu - orientation)
do
  local facing = 0
  _G.GetPlayerFacing = function() return facing end
  ui.arrowTheme = "tuile"
  local st = Ez(math.rad(30)) st.cap = math.rad(30) + facing   -- lu quand le joueur regardait au nord, flèche à 30° de lui
  Nd._test = st
  local tl = Nd.Apply(t)
  local tick = tl.f.scripts and tl.f.scripts.OnUpdate
  check(type(tick) == "function", "OnUpdate posé sur le cadre de la flèche")
  facing = math.rad(30)                                       -- le joueur se tourne vers la cible : sans relire, la flèche passe devant
  tick()
  check(near(tl.layers[3].rot, 0), "le joueur se tourne : la flèche suit tout de suite (30° puis 0°)")
  check(near(tl.layers[2].vcol[1], 0.37), "la couleur suit aussi (vert devant)")
  check(tl.layers[1].rot == 0 and tl.layers[2].rot == 0, "cadre et bordure ne tournent toujours pas")
  facing = math.rad(30) + math.pi                             -- il tourne le dos
  tick()
  check(near(math.abs(tl.layers[3].rot), math.pi) and near(tl.layers[2].vcol[1], 0.90), "dos tourné : flèche vers l'arrière, bordure rouge")
  facing = nil tick()                                         -- orientation cachée : on ne touche à rien
  check(near(math.abs(tl.layers[3].rot), math.pi), "orientation absente : rien ne bouge")
  facing = 0
  -- le cap et la distance sont relus par la flèche elle-même (10 fois par seconde), sans passer par la goutte
  st = Ez(0) st.cap = math.rad(100) st.text = "42 m"
  Nd._test = st
  tick(nil, 0.05)
  check(tl.text.txt == "11 m", "avant 0,1 s : pas de relecture")
  tick(nil, 0.06)
  check(tl.text.txt == "42 m", "après 0,1 s : distance relue sans repeindre la goutte")
  facing = 0 tick(nil, 0)
  check(near(tl.layers[3].rot, math.rad(100)), "après 0,1 s : nouveau cap pris en compte")
  -- le guidage disparaît : la flèche s'éteint d'elle-même
  Nd._test = nil
  local kicks = 0
  local oldKick = Nd.EzKick
  Nd.EzKick = function() kicks = kicks + 1 end
  tick(nil, 0.2)
  check(not tl.f.shown and kicks == 1, "guidage disparu : flèche éteinte et goutte repeinte par la flèche elle-même")
  Nd.EzKick = oldKick
  tl = Nd.Apply(t)
  Nd._test = st
  tl = Nd.Apply(t)
  -- thème à deux couches tournantes : toutes tournent
  ui.arrowTheme = "chevrons"
  Nd._test = st
  tl = Nd.Apply(t)
  facing = math.rad(10) tl.f.scripts.OnUpdate()
  check(near(tl.layers[1].rot, math.rad(90)) and near(tl.layers[2].rot, math.rad(90)), "chevrons : les deux couches tournent à chaque image")
  -- état vidé : plus de suivi
  Nd.Hide(t)
  facing = math.rad(90) tl.f.scripts.OnUpdate()
  check(near(tl.layers[1].rot, math.rad(90)), "après Hide : la flèche ne bouge plus")
  facing = 0
  ui.arrowTheme = "tuile"
end

print(fail == 0 and "OK : thèmes de la flèche — chevrons, tuile, biseau (taille d'une case, bordure d'état, distance)" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
