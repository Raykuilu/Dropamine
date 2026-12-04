-- 3.17.0 : flèche de Zygor dans la goutte (lecture seule : cible en cours, position, calcul de cap de Zygor).
-- Usage, depuis la racine de l'addon : lua tests/needle_zygor.lua   (code de retour 1 en cas d'échec)
local now = 100
_G.GetTime = function() return now end
local facing = 0
_G.GetPlayerFacing = function() return facing end
local combat = false
_G.InCombatLockdown = function() return combat end
local ezLoaded = true
_G.IsAddOnLoaded = function(n) return ezLoaded and n == "EZpex" end
local ui = {}
local ns = { db = { ui = ui }, Opt = function(k) return ui[k] ~= false end, Print = function() end }
ns.L = setmetatable({}, { __index = function(_, k) return k end })
local paints = 0
ns.Slot = { ApplyTotal = function() paints = paints + 1 end }
_G.C_Timer = { After = function(_, fn) fn() end }

local function Region(kind)
  local r = { kind = kind, shown = true, text = "", rot = 0 }
  function r:GetObjectType() return self.kind end
  function r:IsShown() return self.shown end
  function r:GetText() return self.text end
  function r:GetRotation() return self.rot end
  return r
end
local function Frame()
  local f = { shown = true, alpha = 1, mouse = true }
  function f:IsShown() return self.shown end
  function f:IsVisible() return self.shown end
  function f:GetAlpha() return self.alpha end
  function f:SetAlpha(a) self.alpha = a end
  function f:IsMouseEnabled() return self.mouse end
  function f:EnableMouse(m) self.mouse = m end
  return f
end
-- Zygor : cadre protégé, sous-cadre « arrow » (affiché en mode direction), titre, cible en cours
local zf = Frame()
zf.arrow = Region("Frame")
zf.title = Region("FontString") zf.title.text = "Tuer 6 loups"
zf.waypoint = { m = 1453, x = 0.5, y = 0.4, title = "Point" }
local ppos = { 0.5, 0.5, 1453 }
local mangle = function() return math.rad(30), 200 end
_G.ZGV = { Pointer = { ArrowFrame = zf },
  LibRover = { GetPlayerPosition = function() return ppos[1], ppos[2], ppos[3] end },
  MapCoords = { Mangle = function(...) return mangle(...) end } }
-- EZpex (pour la priorité)
local ef = Frame()
local etex, edist, ecap = Region("Texture"), Region("FontString"), Region("FontString")
etex.rot = math.rad(40) edist.text = "120 m" ecap.text = "Quête EZpex"
function ef:GetRegions() return etex, edist, ecap end
_G.EZpexArrowFrame = ef
ef.shown = false

assert(loadfile("Needle.lua"))("Dropamine", ns)
local Nd = ns.Needle
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function later() now = now + 1 end

-- Zygor seul : cap de Zygor moins l'orientation, distance, titre ; son cadre devient transparent
local st = Nd.State()
check(st and st.via == "zygor" and st.ez and st.source == "Zygor", "Zygor : guidage lu")
check(st and near(st.cap, math.rad(30)) and near(st.rel, math.rad(30)), "cap absolu de Zygor, relatif à l'orientation 0")
check(st and st.text == "200 m" and st.label == "Tuer 6 loups" and st.dist == 200, "distance et titre de l'étape")
check(Nd.Active() and zf.alpha == 0 and zf.mouse == false and ef.alpha == 1, "cadre de Zygor transparent sans souris ; EZpex intact")
facing = math.rad(30) later()
st = Nd.State()
check(near(st.rel, 0) and near(st.cap, math.rad(30)), "le joueur se tourne : relatif 0, cap absolu inchangé")
facing = math.rad(350) later()
check(near(Nd.State().rel, math.rad(40)), "orientation 350° : 30 - 350 normalisé à 40°")
facing = 0

-- infobulle
local lines = {}
local tt = { SetText = function(_, t) lines[#lines + 1] = t end, AddLine = function(_, t) lines[#lines + 1] = t end }
later() Nd.State()
check(Nd.FillTip(tt) and lines[1] == "Guidage : Zygor" and lines[2] == "Tuer 6 loups" and lines[3] == "200 m", "infobulle : Guidage : Zygor, étape, distance")

-- Zygor montre autre chose qu'une direction (arrivé, escaliers, bateau…) : il garde son affichage
zf.arrow.shown = false later()
check(Nd.State() == nil and zf.alpha == 1 and zf.mouse == true, "flèche de Zygor remplacée par une icône : rien, cadre restauré")
zf.arrow.shown = true later()
zf.specialmode = "ship" later()
check(Nd.State() == nil and zf.alpha == 1, "mode spécial : rien")
zf.specialmode = nil later()
-- Zygor cache son flèche : rien
zf.shown = false later()
check(Nd.State() == nil and zf.alpha == 1 and zf.mouse == true, "Zygor cache sa flèche : état vidé, cadre restauré")
zf.shown = true later()
-- autre continent / position inconnue : Mangle ne répond pas
local oldMangle = mangle
mangle = function() return nil, nil end later()
check(Nd.State() == nil and zf.alpha == 1, "autre continent : Zygor garde son affichage")
mangle = oldMangle
ppos = { 0, 0, 0 } later()
check(Nd.State() == nil, "position inconnue : rien")
ppos = { 0.5, 0.5, 1453 }
local f0 = facing
_G.GetPlayerFacing = function() return nil end later()
check(Nd.State() == nil and zf.alpha == 1, "orientation cachée : rien")
_G.GetPlayerFacing = function() return facing end later()

-- option décochée
check(Nd.State() ~= nil, "guidage de retour")
ui.needle = false later()
check(Nd.State() == nil and zf.alpha == 1 and zf.mouse == true, "option décochée : Zygor restauré")
ui.needle = nil later()
-- TomTom : on se tait
_G.TomTom = {} later()
check(Nd.State() == nil and zf.alpha == 1, "TomTom : rien")
_G.TomTom = nil later()

-- priorité : la source qui guide déjà reste ; sinon EZpex ; l'autre garde sa flèche
Nd.EzRelease() later()
Nd.State()
check(Nd._src == "zygor" and zf.alpha == 0, "Zygor seul guide")
ef.shown = true later()                                -- EZpex se met à guider aussi
st = Nd.State()
check(st and st.via == "zygor" and zf.alpha == 0 and ef.alpha == 1, "les deux guident : la source déjà affichée reste (Zygor), EZpex garde sa flèche")
zf.shown = false later()                               -- Zygor s'arrête : EZpex prend le relais
st = Nd.State()
check(st and st.via == "frame" and ef.alpha == 0 and zf.alpha == 1, "Zygor s'arrête : EZpex prend la goutte, Zygor restauré")
zf.shown = true later()                                -- Zygor repart pendant qu'EZpex guide
st = Nd.State()
check(st and st.via == "frame" and ef.alpha == 0 and zf.alpha == 1, "EZpex guide déjà : Zygor ne le remplace pas")
Nd.EzRelease() ef.shown = false later()
Nd.State()
Nd.EzRelease() ef.shown = true zf.shown = true later()  -- les deux d'un coup : EZpex d'abord
st = Nd.State()
check(st and st.via == "frame", "départ simultané : EZpex d'abord")
Nd.EzRelease() ef.shown = false later()

-- combat : le cadre de Zygor est protégé, on ne touche pas à la souris ; on la remet hors combat
Nd.State()
check(zf.alpha == 0 and zf.mouse == false, "hors combat : transparent, sans souris")
combat = true zf.shown = false later()
Nd.State()
check(zf.alpha == 1 and zf.mouse == false, "en combat : opacité remise, souris laissée")
combat = false later()
Nd.State()
check(zf.mouse == true and zf.alpha == 1, "hors combat : souris remise comme avant")
zf.shown = true later()
combat = true
Nd.State()
check(zf.alpha == 0 and zf.mouse == true, "guidage qui démarre en combat : seulement l'opacité")
combat = false later()
Nd.State()
check(zf.mouse == false, "hors combat : souris coupée à son tour")
Nd.EzRelease()
check(zf.alpha == 1 and zf.mouse == true, "EzRelease : tout remis")

-- erreur côté Zygor : jamais d'exception
_G.ZGV.LibRover.GetPlayerPosition = function() error("boom") end later()
check(select(1, pcall(Nd.EzPoll, true)), "erreur côté Zygor : aucune exception")
_G.ZGV = nil later()
check(select(1, pcall(Nd.EzPoll, true)) and Nd.State() == nil, "Zygor absent : rien")

print(fail == 0 and "OK : flèche de Zygor dans la goutte" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
