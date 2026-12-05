-- 3.17.0 : flèche EZpex dans la goutte (pont provisoire sur EZpexArrowFrame, puis EZpexAPI).
-- Usage, depuis la racine de l'addon : lua tests/needle_ez.lua   (code de retour 1 en cas d'échec)
local now = 100
_G.GetTime = function() return now end
_G.GetPlayerFacing = function() return 0 end
local loaded = true
_G.IsAddOnLoaded = function(n) return loaded and n == "EZpex" end
local ui = {}
local ns = { db = { ui = ui }, Opt = function(k) return ui[k] ~= false end, Print = function() end }
ns.L = setmetatable({}, { __index = function(_, k) return k end })

-- faux cadre d'EZpex : flèche (Texture), distance et légende (FontString), dans l'ordre de arrow.lua
local function Region(kind)
  local r = { kind = kind, shown = true, text = "", rot = 0 }
  function r:GetObjectType() return self.kind end
  function r:IsShown() return self.shown end
  function r:GetText() return self.text end
  function r:GetRotation() return self.rot end
  return r
end
local tex, dist, cap = Region("Texture"), Region("FontString"), Region("FontString")
local frame = { shown = true, alpha = 1, mouse = true, alphaCalls = {}, hides = 0 }
function frame:IsShown() return self.shown end
function frame:GetRegions() return tex, dist, cap end
function frame:GetAlpha() return self.alpha end
function frame:SetAlpha(a) self.alpha = a self.alphaCalls[#self.alphaCalls + 1] = a end
function frame:IsMouseEnabled() return self.mouse end
function frame:EnableMouse(m) self.mouse = m end
function frame:Hide() self.hides = self.hides + 1 end
_G.EZpexArrowFrame = frame
tex.rot = math.rad(40) dist.text = "120 m" cap.text = "Tuer 8 sangliers"

-- la goutte est repeinte à chaque apparition ou disparition du guidage
local paints = 0
ns.Slot = { ApplyTotal = function() paints = paints + 1 end }
_G.C_Timer = { After = function(_, fn) fn() end }
assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function later() now = now + 1 end

-- guidage affiché : la goutte lit la rotation, la distance et la légende ; EZpex devient transparent
local st = Nd.State()
check(st and st.ez and near(st.rel, math.rad(40)) and st.text == "120 m" and st.label == "Tuer 8 sangliers", "lecture rotation / distance / légende")
check(st and st.side == "side", "couleur selon le cap (40° : devant ou côté)")
check(Nd.Active(), "la goutte devient une aiguille")
check(frame.alpha == 0 and frame.mouse == false and frame.hides == 0, "cadre EZpex transparent, sans souris, jamais caché")

-- cap absolu = rotation lue + orientation du joueur au même instant
check(near(st.cap, math.rad(40)), "cap absolu (orientation 0)")
tex.rot = math.rad(40) later()

-- orientation cachée : l'état est vidé, EZpex garde sa flèche
local gf = _G.GetPlayerFacing
_G.GetPlayerFacing = function() return nil end later()
check(Nd.State() == nil and frame.alpha == 1, "orientation absente : état vidé, EZpex restauré")
_G.GetPlayerFacing = gf later()
Nd.State()

-- infobulle
local lines = {}
local tt = { SetText = function(_, t) lines[#lines + 1] = t end, AddLine = function(_, t) lines[#lines + 1] = t end }
check(Nd.FillTip(tt) and lines[1] == "Guidage : EZpex" and lines[2] == "Tuer 8 sangliers" and lines[3] == "120 m", "infobulle : Guidage : EZpex, étape, distance")

-- au plus 10 lectures par seconde : la rotation change dans la seconde, la lecture reste en cache
tex.rot = math.rad(100)
check(near(Nd.State().rel, math.rad(40)), "lecture mise en cache pendant 0,1 s")
now = now + 0.11
check(near(Nd.State().rel, math.rad(100)), "nouvelle lecture après 0,1 s")
-- rotation hors de [-pi, pi] : ramenée
tex.rot = math.rad(350) later()
check(near(Nd.State().rel, math.rad(-10)), "rotation normalisée")

-- flèche d'EZpex cachée (arrivé) : pas de cap, le texte reste affiché
tex.shown = false dist.text = "Arrivé" later()
st = Nd.State()
check(st and st.ez and st.rel == nil and st.text == "Arrivé", "arrivé : pas de rotation, texte conservé")
local t = { icon = { Hide = function() end, Show = function() end } }
check(Nd.Apply(t) == nil, "arrivé : aucune aiguille dessinée")
tex.shown = true

-- option décochée : tout est restauré
ui.needle = false later()
check(Nd.State() == nil and frame.alpha == 1 and frame.mouse == true, "option décochée : opacité et souris restaurées")
ui.needle = nil later()
check(Nd.State() and frame.alpha == 0, "option recochée : de nouveau transparent")

-- TomTom : on se tait, EZpex est restauré
_G.TomTom = {} later()
check(Nd.State() == nil and frame.alpha == 1, "TomTom : rien, EZpex restauré")
_G.TomTom = nil later()

-- EZpex sans guidage (cadre caché) : rien, et pas de modification
frame.shown = false later()
check(Nd.State() == nil and frame.alpha == 1 and frame.mouse == true, "cadre EZpex caché : pas de guidage")
frame.shown = true later()

-- EZpex absent
loaded = false later()
check(Nd.State() == nil and frame.alpha == 1, "EZpex non chargé : rien ne change")
loaded = true later()

-- le point natif de SkillUp passe après EZpex
Nd.target = { map = 1, x = 0.2, y = 0, label = "Natif", at = now }
st = Nd.State()
check(st and st.ez, "EZpex avant le point natif")
Nd.target = nil

-- déconnexion / désactivation : tout est remis
Nd.State()
Nd.EzRelease()
check(frame.alpha == 1 and frame.mouse == true, "EzRelease : opacité et souris d'origine")

-- EZpexAPI >= 1 : utilisée à la place du pont
local host
_G.EZpexAPI = { version = 1,
  Guide = function() return { aimX = 10, aimY = 0, headX = 0, headY = 0, remaining = 50, label = "Étape API", detail = "Prendre le bateau", nextTitle = "Suite" } end,
  SetArrowHost = function(n) host = n or "none" end }
later() Nd.EzRelease()
st = Nd.EzPoll(true)
check(st and st.via == "api" and near(st.rel, 0) and st.dist == 50 and st.label == "Étape API", "EZpexAPI : cap, distance, étape")
check(host == "Dropamine" and frame.alpha == 1, "EZpexAPI : SetArrowHost(\"Dropamine\"), cadre non touché")
lines = {}
check(Nd.FillTip(tt) and lines[1] == "Guidage : EZpex" and lines[4] == "Prendre le bateau", "EZpexAPI : infobulle avec le détail")
_G.EZpexCharacter = { arrow = false } later()
check(Nd.EzPoll(true) == nil, "EZpexAPI : sa case flèche décochée, rien dans la goutte")
_G.EZpexCharacter = { arrow = true } later()
check(Nd.EzPoll(true) and Nd.EzPoll(true).via == "api", "EZpexAPI : sa case flèche cochée, guidage")
_G.EZpexCharacter = nil later()
_G.EZpexAPI.Guide = function() return nil end later()
check(Nd.EzPoll(true) == nil, "EZpexAPI sans guidage : rien")
Nd.EzRelease()
check(host == "none", "EZpexAPI : SetArrowHost(nil) à la fin")
_G.EZpexAPI = nil

-- rotation illisible alors que la flèche est affichée : on ne cache pas celle d'EZpex
local keep = tex.GetRotation
tex.GetRotation = nil later()
check(Nd.State() == nil and frame.alpha == 1, "GetRotation absent : EZpex garde sa flèche")
tex.GetRotation = keep later()

-- bug en jeu : la flèche restait affichée quand on décochait EZpex. Le guidage disparaît : repeinture tout de suite,
-- même si c'est un autre appel (infobulle, pilote) qui lit l'état le premier.
Nd.EzRelease() later()
Nd.State()
local p0 = paints
check(Nd.Active(), "guidage actif avant décochage")
frame.shown = false later()
check(Nd.State() == nil and Nd._ez == nil, "case EZpex décochée (cadre caché) : état vidé à la lecture suivante")
check(paints > p0 and not Nd.Active(), "case EZpex décochée : la goutte est repeinte, plus d'aiguille")
check(frame.alpha == 1 and frame.mouse == true, "cadre EZpex restauré")
frame.shown = true later()
Nd.State()
p0 = paints
ui.needle = false later()
check(Nd.State() == nil, "option Dropamine décochée : plus de guidage")
check(paints > p0, "option Dropamine décochée : la goutte est repeinte tout de suite")
ui.needle = nil later()
Nd.State()
-- l'état lu avant n'est jamais resservi : cadre caché, rotation et texte anciens
tex.rot = math.rad(90) dist.text = "99 m" frame.shown = false later()
check(Nd.State() == nil, "cadre caché : aucune rotation ni distance anciennes")
frame.shown = true later()
-- IsVisible (cadre dont le parent est caché) prime sur IsShown
function frame:IsVisible() return false end later()
check(Nd.State() == nil, "IsVisible faux : pas de guidage")
frame.IsVisible = nil later()

-- erreur dans EZpex : jamais d'exception chez nous
frame.GetRegions = function() error("boom") end
Nd._ezRegions = nil later()
check(select(1, pcall(Nd.EzPoll, true)), "erreur côté EZpex : aucune exception")

print(fail == 0 and "OK : flèche EZpex dans la goutte" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
