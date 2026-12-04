-- 3.17.0 : flèche de Lodestar dans la goutte (lecture seule de son cadre LodestarArrow), priorité en dernier.
-- Usage, depuis la racine de l'addon : lua tests/needle_lodestar.lua   (code de retour 1 en cas d'échec)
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

local function Region()
  local r = { shown = true, text = "", rot = 0 }
  function r:IsShown() return self.shown end
  function r:GetText() return self.text end
  function r:GetRotation() return self.rot end
  return r
end
local lf = { shown = true, op = 1, mouse = true }
function lf:IsShown() return self.shown end
function lf:IsVisible() return self.shown end
function lf:GetAlpha() return self.op end
function lf:SetAlpha(a) self.op = a end
function lf:IsMouseEnabled() return self.mouse end
function lf:EnableMouse(m) self.mouse = m end
lf.tex, lf.icon, lf.wait, lf.dist, lf.name = Region(), Region(), Region(), Region(), Region()
lf.icon.shown, lf.wait.shown = false, false
lf.tex.rot = math.rad(-35) lf.dist.text = "212 yd" lf.name.text = "Parler à Hogger"
_G.LodestarArrow = lf

assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function later() now = now + 1 end

local st = Nd.State()
check(st and st.via == "lodestar" and st.source == "Lodestar" and st.ez, "Lodestar : guidage lu")
check(st and near(st.rel, math.rad(-35)) and near(st.cap, math.rad(-35)), "cap = rotation affichée + orientation")
check(st and st.text == "212 yd" and st.label == "Parler à Hogger", "distance et légende")
check(lf.op == 0 and lf.mouse == false, "cadre transparent, sans souris")
facing = math.rad(20) later()
check(near(Nd.State().cap, math.rad(-35) + math.rad(20)), "cap recalculé avec l'orientation du moment")
facing = 0 later()
local lines = {}
local tt = { SetText = function(_, t) lines[#lines + 1] = t end, AddLine = function(_, t) lines[#lines + 1] = t end }
Nd.State()
check(Nd.FillTip(tt) and lines[1] == "Guidage : Lodestar" and lines[2] == "Parler à Hogger", "infobulle")
-- icône (pierre de foyer, bateau) ou attente : Lodestar garde son affichage
lf.icon.shown = true later()
check(Nd.State() == nil and lf.op == 1 and lf.mouse == true, "icône : Lodestar garde son affichage, cadre restauré")
lf.icon.shown = false lf.wait.shown = true later()
check(Nd.State() == nil, "attente : rien")
lf.wait.shown = false lf.tex.shown = false later()
check(Nd.State() == nil, "pas de flèche : rien")
lf.tex.shown = true lf.shown = false later()
check(Nd.State() == nil and lf.op == 1, "cadre caché : rien")
lf.shown = true later()
check(Nd.State() and Nd._src == "lodestar", "Lodestar revient")
-- dernier en priorité : EZpex ou RXP passent avant s'ils guident et que Lodestar n'est pas déjà affiché
Nd.EzRelease() later()
local rf = { shown = true, op = 1, mouse = true, element = {}, alpha = 1, orientation = 0.2, distance = 50 }
function rf:IsShown() return self.shown end
function rf:IsVisible() return self.shown end
function rf:GetAlpha() return self.op end
function rf:SetAlpha(a) self.op = a end
function rf:IsMouseEnabled() return self.mouse end
function rf:EnableMouse(m) self.mouse = m end
rf.text = Region()
_G.RXPG_ARROW = rf
st = Nd.State()
check(st.via == "rxp" and lf.op == 1 and rf.op == 0, "RXP et Lodestar guident : RXP d'abord, Lodestar garde sa flèche")
check(Nd.SOURCES[#Nd.SOURCES] == "lodestar", "Lodestar en dernier")
rf.shown = false later()
st = Nd.State()
check(st and st.via == "lodestar" and lf.op == 0 and rf.op == 1, "RXP s'arrête : Lodestar prend la goutte")
-- option, TomTom, combat, erreurs
ui.needle = false later()
check(Nd.State() == nil and lf.op == 1 and lf.mouse == true, "option décochée : restauré")
ui.needle = nil later() Nd.State()
combat = true lf.shown = false later() Nd.State()
check(lf.op == 1 and lf.mouse == false, "combat : opacité remise, souris laissée")
combat = false lf.shown = true later() Nd.State() lf.shown = false later() Nd.State()
check(lf.mouse == true, "hors combat : souris remise")
_G.LodestarArrow = { IsVisible = function() error("x") end }
check(pcall(Nd.State), "erreur de Lodestar : aucune exception")

print(fail == 0 and "OK : Lodestar — lecture seule, icône et attente laissées à Lodestar, priorité, restauration, combat" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
