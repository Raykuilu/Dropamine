local NUM = { GetWidth = 60, GetHeight = 20, GetStringWidth = 50, GetFrameLevel = 5, GetNumPoints = 0, GetAlpha = 1, GetScale = 1, GetLeft = 0, GetTop = 0, GetRight = 0, GetBottom = 0 }
local stub
local function mk(kind, tpl)
  local o = { _kind = kind, _tpl = tpl, _shown = true }
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" or not k:match("^%u") then return nil end   -- champs (minuscules) : vides, comme en jeu
    if NUM[k] then return function() return NUM[k] end end
    if k == "IsShown" or k == "IsVisible" then return function(self) return rawget(self, "_shown") end end
    if k == "Show" then return function(self) rawset(self, "_shown", true) end end
    if k == "SetShown" then return function(self, v) rawset(self, "_shown", v and true or false) end end
    if k == "Hide" then return function(self) rawset(self, "_shown", false) end end
    if k == "GetText" then return function() return "" end end
    if k == "GetName" then return function(self) return rawget(self, "_name") end end
    if k == "GetParent" then return function(self) return rawget(self, "_parent") or stub() end end
    if k == "GetFontString" then return function() return stub() end end
    if k == "SetScript" or k == "HookScript" then return function(self, n, f) local s = rawget(self, "_scripts") or {} rawset(self, "_scripts", s) s[n] = f end end
    if k == "GetScript" then return function(self, n) local s = rawget(self, "_scripts") return s and s[n] end end
    if k:match("^Create") then return function(self) local c = stub() rawset(c, "_parent", self) return c end end
    if k:match("^Is") or k:match("^Has") then return function() return false end end
    if k:match("^Get") then return function() return nil end end
    return function() end
  end })
end
stub = function() return mk("obj") end
local created = {}
_G.CreateFrame = function(kind, name, parent, tpl)
  local f = mk(kind, tpl) rawset(f, "_name", name) rawset(f, "_parent", parent)
  created[#created + 1] = f
  if name then _G[name] = f end
  return f
end
_G.UIParent = stub()
_G.UISpecialFrames = {}
_G.GameTooltip = stub()
_G.PanelTemplates_SelectTab = function(t) rawset(t, "_sel", true) end
_G.PanelTemplates_DeselectTab = function(t) rawset(t, "_sel", false) end
_G.PanelTemplates_TabResize = function() end
_G.UnitName = function() return "Ray" end
_G.UnitClass = function() return "Druide", "DRUID" end
_G.UnitLevel = function() return 37 end
_G.InCombatLockdown = function() return false end
_G.GetTime = function() return 100 end
_G.time = os.time
_G.date = os.date

-- 3.17.0 : étape « Flèche de guidage » dans la visite, et visite rapide d'une seule étape pour ceux qui ont déjà validé.
local theme = "dropamine"
local ui = {}
_G.BackdropTemplateMixin = {}
_G.C_Texture = { GetAtlasInfo = function() return { file = "atlas", width = 280, height = 40, leftTexCoord = 0, rightTexCoord = 1, topTexCoord = 0, bottomTexCoord = 1 } end }
local handlers, timers, combat = {}, {}, false
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { d = d, fn = fn } end }
local function runTimers() local t = timers timers = {} for _, x in ipairs(t) do x.fn() end end
local ns = { db = { ui = ui }, EnsureDB = function() return { ui = ui } end,
  STYLE = { BORDER = { 0.65, 0.49, 0.27, 1 }, ICON_CROP = { 0.08, 0.92, 0.08, 0.92 } },
  Theme = { Choice = function() return theme end, Mode = function() return "flare" end, Set = function(v) theme = v return v end,
    Round = function() return "r" end, IconSkin = function(t) rawset(t, "_bevel", {}) return t._bevel end },
  N = tonumber, On = function(ev, fn) handlers[ev] = fn end, Print = function() end, SlashExt = {}, HelpExt = {}, DebugExt = {},
  Opt = function(k, d) if ui[k] == nil then return d ~= false end return ui[k] end,
  L = setmetatable({}, { __index = function(_, k) return k end }),
  CharDB = function() return { progress = {}, lastTotal = 1 } end, GetPlayerLevel = function() return 37 end, TOTAL_MAX = 2460,
  SetOpt = function(k, v) ui[k] = v end, InCombat = function() return combat end, UI = { snapshot = { total = 1, totalMax = 2460, tiles = {} } } }
setmetatable(ns, { __index = function() return nil end })
local applied = 0
ns.Slot = { ApplyTotal = function() applied = applied + 1 end }
assert(loadfile("Skin.lua"))("Dropamine", ns)
assert(loadfile("DebugWindow.lua"))("Dropamine", ns)
assert(loadfile("ProgressUI.lua"))("Dropamine", ns)
assert(loadfile("Needle.lua"))("Dropamine", ns)
assert(loadfile("Setup.lua"))("Dropamine", ns)
local S = ns.Setup
-- hors saison (ns.Noel absent) : l'étape de Noël n'est ni montrée ni comptée comme vue
local SEEN = S.NEWS_VERSION - 1
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function shown(o) return o:IsShown() end
local function boot(saved)           -- un chargement du jeu avec ces réglages
  local copy = {} for k, v in pairs(saved) do copy[k] = v end saved = copy
  for k in pairs(ui) do ui[k] = nil end
  for k, v in pairs(saved) do ui[k] = v end
  timers = {}
  S.mode = nil
  if _G.DropamineSetupFrame then _G.DropamineSetupFrame:Hide() end
  handlers.ADDON_LOADED(nil, "Dropamine")
  handlers.PLAYER_ENTERING_WORLD()
  runTimers()
end
local function frameShown() local f = _G.DropamineSetupFrame return f and f:IsShown() end

-- la visite complète contient l'étape, avant « C'est prêt ! »
local idx
for i, st in ipairs(S.STEPS) do if st.title == "Flèche de guidage" then idx = i end end
check(idx and idx == #S.STEPS - 3 and S.STEPS[idx].arrows, "visite complète : étape Flèche de guidage")
local gidx
for i, st in ipairs(S.STEPS) do if st.title == "Guide de métier" then gidx = i end end
check(gidx and gidx == #S.STEPS - 2 and S.STEPS[gidx].guides, "visite complète : étape Guide de métier avant le récap")
check(S.STEPS[idx].checks[1][1] == "needle" and S.STEPS[idx].text:find("EZpex") and S.STEPS[idx].text:find("Zygor")
  and S.STEPS[idx].text:find("Polestar") and S.STEPS[idx].text:find("RestedXP"), "case needle et addons pris en charge cités")

-- nouveau joueur : visite complète, pas de visite rapide en plus
boot({})
check(frameShown() and S.mode == "tour", "nouveau joueur : visite complète")
local f = _G.DropamineSetupFrame
check(#f.arrowCards == 3, "trois aperçus de flèche (EZpex absent)")
S.Show(idx)
check(shown(f.arrowCards[1]) and shown(f.arrowCards[3]) and shown(f.arrowLabel) and not shown(f.themeCards[1]), "page de la flèche : aperçus visibles")
check(f.checks[1].cb:IsShown() and f.checks[1].cfg[1] == "needle", "page de la flèche : case needle")
-- clic sur un aperçu : thème enregistré, goutte repeinte
applied = 0
f.arrowCards[3]:GetScript("OnMouseUp")()
check(ui.arrowTheme == "biseau" and applied == 1, "clic sur Biseau : arrowTheme + repaint")
f.arrowCards[2]:GetScript("OnMouseUp")()
check(ui.arrowTheme == "tuile", "clic sur Tuile")
-- EZpex et Polestar chargés : cinq cases sur deux rangées, chacune dans la fenêtre ; éteints : elles repartent
do
  _G.IsAddOnLoaded = function(n) return n == "EZpex" or n == "Polestar" end
  local height
  rawset(f, "SetHeight", function(_, h) height = h end)
  S.Show(idx)
  check(#f.arrowCards == 5 and f.arrowRows == 2 and shown(f.arrowCards[5]), "EZpex et Polestar chargés : cinq aperçus, deux rangées")
  check(18 + 3 * f.arrowW + 2 * 8 <= 540 - 18 and f.arrowW >= 16 + 3 * 32 + 2 * 10, "trois cases tiennent dans la fenêtre, trois flèches dans une case")
  check(height == 420 + f.arrowH + 8, "fenêtre plus haute pour la deuxième rangée")
  local polestar = f.arrowCards[5]
  _G.IsAddOnLoaded = function(n) return n == "EZpex" end
  S.Show(idx)
  check(#f.arrowCards == 4 and not shown(polestar), "Polestar éteint : sa case disparaît")
  _G.IsAddOnLoaded = nil
  S.Show(idx)
  check(#f.arrowCards == 3 and f.arrowRows == 1 and height == 420, "aucun des deux : trois aperçus, une rangée")
end
-- cases d'aperçu : trois flèches (3 couches max) en vert, jaune, rouge
S.Show(1)
check(not shown(f.arrowCards[1]), "autre page : aperçus masqués")
S.Close(true)
check(ui.setupDone and ui.tourVersion == S.TOUR_VERSION and ui.newsVersion == SEEN, "visite validée : plus de visite rapide à venir")
boot(ui)
check(not frameShown(), "visite faite : rien au rechargement")

-- joueur qui a déjà validé la visite (sans newsVersion) : visite rapide d'une étape
boot({ setupDone = true, tourVersion = S.TOUR_VERSION })
f = _G.DropamineSetupFrame
check(frameShown() and S.mode == "news", "déjà validée : visite rapide")
check(#S.NEWS_STEPS == 3 and #S.newsList == 2 and not shown(f.themeCards[1]) and shown(f.arrowCards[1]), "visite rapide (rien vu) : flèche puis guide")
check(not shown(f.prev) and shown(f.skip), "visite rapide : Passer, pas de Précédent")
check(not shown(f.dots[1]) and not shown(f.dots[9]), "visite rapide : pas de points")
S.Close(true)
check(ui.newsVersion == SEEN and ui.setupDone, "Valider : nouveauté vue")
boot(ui)
check(not frameShown(), "nouveauté vue : ne revient pas")

-- a déjà vu la nouveauté 1 : seulement le guide de métier, une seule fois
local guideCalls = {}
ns.SkillUp = { Choice = function() return ui.profGuide or "auto" end, Available = function(id) return id ~= "crafters" end }
boot({ setupDone = true, tourVersion = S.TOUR_VERSION, newsVersion = 1 })
f = _G.DropamineSetupFrame
check(frameShown() and S.mode == "news" and #S.newsList == 1 and S.newsList[1].guides, "nouveauté 1 déjà vue : seulement l'étape Guide de métier")
check(shown(f.guideCards[1]) and shown(f.guideCards[4]) and shown(f.guideLabel) and not shown(f.arrowCards[1]), "page du guide : quatre choix visibles, flèche masquée")
check(f.checks[1].cb:IsShown() and f.checks[1].cfg[1] == "skillupToasts", "page du guide : case du toast")
check(not shown(f.prev) and shown(f.skip) and f.nextBtn ~= nil, "une seule étape : Valider, pas de Précédent")
f.guideCards[2]:GetScript("OnMouseUp")()
check(ui.profGuide == "skillup", "clic sur SkillUp : profGuide enregistré")
f.guideCards[3]:GetScript("OnMouseUp")()
check(ui.profGuide == "skillup", "Crafter's Journal absent : clic sans effet")
f.guideCards[4]:GetScript("OnMouseUp")()
check(ui.profGuide == "none", "clic sur Aucun")
f.guideCards[1]:GetScript("OnMouseUp")()
check(ui.profGuide == "auto", "clic sur Automatique")
S.Close(true)
boot(ui)
check(not frameShown(), "guide vu : ne revient pas")
ns.SkillUp = nil
for k in pairs(ui) do ui[k] = nil end

-- Passer
boot({ setupDone = true, tourVersion = S.TOUR_VERSION })
f.skip:GetScript("OnClick")(f.skip)
check(ui.newsVersion == SEEN, "Passer : nouveauté vue")
boot(ui)
check(not frameShown(), "après Passer : ne revient pas")
-- bouton Valider
boot({ setupDone = true, tourVersion = S.TOUR_VERSION })
f.nextBtn:GetScript("OnClick")(f.nextBtn) f.nextBtn:GetScript("OnClick")(f.nextBtn)
check(ui.newsVersion == SEEN and not frameShown(), "bouton Valider : fermé et mémorisé")

-- compte existant sans visite validée ancienne (tourVersion 1) : visite complète, qui contient l'étape
boot({ setupDone = true, tourVersion = 1 })
check(frameShown() and S.mode == "tour", "ancienne visite : visite complète, pas la rapide")
S.Close(true)

-- combat : jamais ouverte en combat, réessayée ensuite
combat = true
boot({ setupDone = true, tourVersion = S.TOUR_VERSION })
check(not frameShown(), "en combat : rien d'ouvert")
combat = false
runTimers()
check(frameShown() and S.mode == "news", "combat fini : la visite rapide s'ouvre")
combat = true
boot({})
check(not frameShown(), "visite complète en combat : rien")
combat = false runTimers()
check(frameShown() and S.mode == "tour", "combat fini : visite complète")

-- commande de test
_G.DropamineSetupFrame:Hide()
ns.SlashExt.setup("news")
check(frameShown() and S.mode == "news", "/drop setup news : visite rapide")
ns.SlashExt.setup("")
check(S.mode == "tour" and #S.STEPS == 11, "/drop setup : visite complète")
-- rejouer la nouveauté quand tout est vu : la dernière étape
ui.newsVersion = SEEN
ns.SlashExt.setup("news")
check(S.mode == "news" and #S.newsList == 1 and S.newsList[1].guides, "/drop setup news après tout vu : la dernière nouveauté")

print(fail == 0 and "OK : visite — étape Flèche de guidage, visite rapide pour ceux qui ont déjà validé, Passer, combat" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
