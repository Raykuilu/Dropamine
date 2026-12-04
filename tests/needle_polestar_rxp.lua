-- 3.17.0 : flèches de Polestar et de RestedXP (RXPGuides) dans la goutte, lecture seule, priorité entre les quatre sources.
-- Usage, depuis la racine de l'addon : lua tests/needle_polestar_rxp.lua   (code de retour 1 en cas d'échec)
local now = 100
_G.GetTime = function() return now end
local facing = 0
_G.GetPlayerFacing = function() return facing end
local combat = false
_G.InCombatLockdown = function() return combat end
_G.IsAddOnLoaded = function() return false end
local ui = {}
local ns = { db = { ui = ui }, Opt = function(k) return ui[k] ~= false end, Print = function() end }
ns.L = setmetatable({}, { __index = function(_, k) return k end })
ns.Slot = { ApplyTotal = function() end }
_G.C_Timer = { After = function(_, fn) fn() end }

local function Region(kind)
  local r = { kind = kind, shown = true, text = "" }
  function r:GetObjectType() return self.kind end
  function r:IsShown() return self.shown end
  function r:GetText() return self.text end
  return r
end
local function Frame()
  local f = { shown = true, op = 1, mouse = true }
  function f:IsShown() return self.shown end
  function f:IsVisible() return self.shown end
  function f:GetAlpha() return self.op end
  function f:SetAlpha(a) self.op = a end
  function f:IsMouseEnabled() return self.mouse end
  function f:EnableMouse(m) self.mouse = m end
  return f
end
-- Polestar : Polestar.Nav.arrow (cadre, mode, rotation affichée, textes)
local pf = Frame()
local pmode, pangle = "travel", math.rad(25)
local pdist, plabel = Region("FontString"), Region("FontString")
pdist.text = "85 yd" plabel.text = "Forêt d'Elwynn"
_G.Polestar = { Nav = { arrow = { frame = pf, distText = pdist, labelText = plabel,
  GetMode = function() return pf.shown and pmode or nil end, GetAngle = function() return pangle end } } }
-- RestedXP : cadre RXPG_ARROW
local rf = Frame()
rf.element = { wx = 1, wy = 2, title = "Parler au garde" }
rf.orientation, rf.distance, rf.alpha = math.rad(-50), 140, 1
rf.text = Region("FontString") rf.text.text = "|cff00ff00Parler au garde|r\n(140yd)"
_G.RXPG_ARROW = rf

assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function later() now = now + 1 end

-- Polestar et RXP guident tous deux : Polestar d'abord (ordre EZpex, Zygor, Polestar, RXP)
local st = Nd.State()
check(st and st.via == "polestar" and st.source == "Polestar", "Polestar d'abord quand les deux guident")
check(st and near(st.rel, math.rad(25)) and near(st.cap, math.rad(25)), "cap absolu = rotation + orientation")
check(st and st.text == "85 yd" and st.label == "Forêt d'Elwynn", "distance et légende de Polestar")
check(pf.op == 0 and pf.mouse == false and rf.op == 1 and rf.mouse == true, "cadre de Polestar transparent sans souris ; RXP intact")
facing = math.rad(25) later()
st = Nd.State()
check(near(st.cap, math.rad(50)), "Polestar : cap recalculé avec l'orientation du moment")
facing = 0 later()
local lines = {}
local tt = { SetText = function(_, t) lines[#lines + 1] = t end, AddLine = function(_, t) lines[#lines + 1] = t end }
Nd.State()
check(Nd.FillTip(tt) and lines[1] == "Guidage : Polestar" and lines[2] == "Forêt d'Elwynn" and lines[3] == "85 yd", "infobulle Polestar")

-- Polestar passe en « arrivé » (autre mode) : RXP prend le relais, Polestar est restauré
pmode = "arrived" later()
st = Nd.State()
check(st and st.via == "rxp" and pf.op == 1 and pf.mouse == true and rf.op == 0 and rf.mouse == false, "Polestar s'arrête : RXP prend la goutte, Polestar restauré")
check(st and near(st.rel, math.rad(-50)) and st.dist == 140 and st.text == "140 m" and st.label == "Parler au garde" and st.source == "RestedXP", "RXP : rotation, distance, légende sans codes de couleur")
lines = {}
Nd.FillTip(tt)
check(lines[1] == "Guidage : RestedXP", "infobulle RestedXP")
-- Polestar repart pendant que RXP guide : la source déjà affichée reste
pmode = "travel" later()
st = Nd.State()
check(st and st.via == "rxp" and pf.op == 1 and rf.op == 0, "RXP guide déjà : Polestar ne le remplace pas")
-- RXP seul : autre continent, flèche cachée, sans élément
rf.wrongContinent = true later()
st = Nd.State()
check(st and st.via == "polestar" and rf.op == 1, "RXP « autre continent » : il garde son affichage, Polestar prend la main")
pmode = "idle" later()
check(Nd.State() == nil and rf.op == 1 and pf.op == 1, "plus aucun guidage : tout est restauré")
rf.wrongContinent = nil rf.element = nil later()
check(Nd.State() == nil, "RXP sans cible : rien")
rf.element = { wx = 1, wy = 2 } rf.shown = false later()
check(Nd.State() == nil and rf.op == 1, "RXP cache sa flèche : rien")
rf.shown = true later()
_G.GetPlayerFacing = function() return nil end
check(Nd.State() == nil, "orientation cachée : rien")
_G.GetPlayerFacing = function() return facing end later()
check(Nd.State() ~= nil and Nd._src == "rxp", "RXP seul guide")

-- Priorité : EZpex avant Zygor avant Polestar avant RXP
local order = {}
for i, id in ipairs(Nd.SOURCES) do order[i] = id end
check(table.concat(order, ",") == "ezpex,zygor,polestar,rxp,lodestar", "ordre des sources")

-- option décochée, TomTom
ui.needle = false later()
check(Nd.State() == nil and rf.op == 1 and rf.mouse == true, "option décochée : RXP restauré")
ui.needle = nil later()
_G.TomTom = {} later()
check(Nd.State() == nil and rf.op == 1, "TomTom : rien")
_G.TomTom = nil later()

-- combat : la souris reste, l'opacité revient
Nd.State()
check(rf.op == 0 and rf.mouse == false, "hors combat : transparent, sans souris")
combat = true rf.shown = false later()
Nd.State()
check(rf.op == 1 and rf.mouse == false, "en combat : opacité remise, souris laissée")
combat = false later()
Nd.State()
check(rf.mouse == true, "hors combat : souris remise")

-- erreurs dans les addons : pas d'exception
_G.Polestar = { Nav = { arrow = { GetMode = function() error("x") end, GetAngle = function() error("x") end } } }
rf.shown = true later()
check(pcall(Nd.State), "erreur de Polestar : aucune exception")
_G.RXPG_ARROW = { IsVisible = function() error("x") end }
check(pcall(Nd.State), "erreur de RXP : aucune exception")

print(fail == 0 and "OK : Polestar et RestedXP — lecture seule, priorité, restauration, combat" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
