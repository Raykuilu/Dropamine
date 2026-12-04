-- 3.17.0 : thèmes de la flèche (goutte / tuile) : taille d'une tuile, bordure de la couleur de l'état, distance dessus.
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
local O = { EXTRA = {}, EXTRA_HOME = {}, GROUPS = { grpSkillUp = { items = {} } } }
ns.Options = O
assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

local function Tile()
  local t = Obj("Frame")
  t.icon, t.iconSlot, t.clip, t.content = Obj("Texture"), Obj("Frame"), Obj("Frame"), Obj("Frame")
  return t
end
-- état : EZpex (le plus simple à fabriquer)
local function Ez(rel, text) return { ez = true, via = "frame", rel = rel, text = text or "11 m", label = "Étape", color = select(1, Nd.ColorFor(rel)), side = select(2, Nd.ColorFor(rel)) } end
Nd.State = function() return Nd._test end

-- option : une liste, goutte par défaut
local opt
for _, it in ipairs(O.EXTRA) do if it.key == "arrowTheme" then opt = it end end
check(opt and opt.type == "radio" and opt.default == "goutte" and #opt.choices >= 2 and opt.choices[1][1] == "goutte" and opt.choices[2][1] == "tuile", "option Thème de la flèche : liste, goutte par défaut")
check(Nd.Theme() == "goutte", "thème par défaut : goutte")
ui.arrowTheme = "inconnu"
check(Nd.Theme() == "goutte", "thème inconnu : goutte")

-- goutte : comme avant, l'icône est cachée, aucune tuile créée
local t = Tile()
Nd._test = Ez(0)
check(Nd.Apply(t) ~= nil and t._needle and t._needle.shown and t._needleTile == nil, "goutte : aiguille dans l'icône")

-- tuile : cadre de la taille d'une tuile, bordure de la couleur de l'état, distance dessus
ui.arrowTheme = "tuile"
Nd._test = Ez(0, "11 m")
local tile = Nd.ApplyTile and Nd.Apply(t)
check(tile and tile.f.shown and tile.f.w == 40 and tile.f.h == 40, "tuile : 40 × 40, comme une case")
check(tile and tile.bg.shown and tile.edges[1].shown, "tuile : fond et bordure affichés")
check(tile and tile.edges[1].col[2] == 1 and tile.edges[1].col[1] < 0.5, "devant : bordure verte")
check(tile and tile.text.txt == "11 m", "distance écrite sur la tuile")
check(tile and tile.arrow.vcol[1] == 1 and tile.arrow.vcol[2] == 1 and tile.arrow.vcol[3] == 1, "tuile : flèche non teintée (dorée d'origine)")
check(t._needle and not t._needle.shown and not t.icon.shown, "tuile : l'aiguille de la goutte et l'icône sont cachées")
Nd._test = Ez(math.rad(70))
tile = Nd.Apply(t)
check(tile and tile.edges[1].col[1] == 1 and tile.edges[1].col[2] > 0.8 and tile.edges[1].col[3] < 0.3, "sur le côté : bordure jaune")
check(math.abs(tile.arrow.rot - math.rad(70)) < 1e-6, "la flèche tourne")
Nd._test = Ez(math.pi)
tile = Nd.Apply(t)
check(tile.edges[1].col[1] == 1 and tile.edges[1].col[2] < 0.5, "derrière : bordure rouge")

-- distance d'un point natif : formatée par nous
Nd._test = { rel = 0, dist = 11.4, color = Nd.COLORS.ahead, side = "ahead", label = "X" }
tile = Nd.Apply(t)
check(tile.text.txt == "11 m", "point natif : « 11 m »")

-- retour à la goutte : la tuile disparaît
ui.arrowTheme = "goutte"
Nd._test = Ez(0)
Nd.Apply(t)
check(not t._needleTile.f.shown and t._needle.shown, "retour à la goutte : tuile cachée")
-- fin du guidage : Hide éteint tout
ui.arrowTheme = "tuile" Nd.Apply(t) Nd.Hide(t)
check(not t._needleTile.f.shown and not t._needle.shown, "Hide : tuile et aiguille cachées")
-- arrivé (pas de cap) : rien
Nd._test = { ez = true, via = "frame", text = "Arrivé" }
check(Nd.Apply(t) == nil and not t._needleTile.f.shown, "arrivé : pas de flèche")

print(fail == 0 and "OK : thèmes de la flèche — goutte, tuile (taille d'une case, bordure d'état, distance)" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
