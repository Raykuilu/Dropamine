-- 3.10.0 : lien avec SkillUp Forever (faux SkillUp) : absent, en chargement, infobulle, toast unique
-- seulement pour une étape où il faut se déplacer, Alt+clic.
-- Usage, depuis la racine de l'addon : lua tests/skillup_bridge.lua   (code de retour 1 en cas d'échec)
_G.time = os.time
_G.C_Timer = { After = function(_, fn) fn() end }
local combat = false
local ui = {}
local printed = {}
local ns = { db = { ui = ui }, N = tonumber,
  Opt = function(k) return ui[k] ~= false end, OptOff = function(k) return ui[k] == true end,
  InCombat = function() return combat end, Print = function(m) printed[#printed + 1] = m end, On = function() end }
ns.L = setmetatable({}, { __index = function(_, k) return k end })
local toasts = {}
ns.UI = { SpawnDrop = function(_, icon, title, sub) toasts[#toasts + 1] = { title, sub } return true end }
ns.Options = { EXTRA = {}, EXTRA_HOME = {}, GROUPS = {}, MAP = { prof = {} }, TEST = {} }
assert(loadfile("SkillUp.lua"))("Dropamine", ns)
local SU = ns.SkillUp
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

-- absent
check(SU.Lines("tailoring") == nil, "sans SkillUp : rien")
check(SU.OnAltClick({ id = "tailoring" }) == false, "sans SkillUp : l'Alt+clic reste un clic normal")
check(ns.Options.EXTRA_HOME.profGuide == "prof" and ns.Options.EXTRA_HOME.skillupToasts == "prof", "réglages rangés dans Métiers")
local guideOpt
for _, it in ipairs(ns.Options.EXTRA) do if it.key == "profGuide" then guideOpt = it end end
check(guideOpt and guideOpt.type == "radio" and guideOpt.default == "auto" and #guideOpt.choices == 4, "Guide de métier : radio à 4 choix, automatique par défaut")
check(SU.Choice() == "auto" and SU.Used() == nil, "sans aucun guide : rien")
check(guideOpt.unavailable("skillup") and guideOpt.unavailable("crafters") and not guideOpt.unavailable("auto") and not guideOpt.unavailable("none"), "choix grisés si l'addon est absent")

-- faux SkillUp
local loading, calls, navigated = true, 0, nil
local steps = { { kind = "craft", text = "Craft 12 Bolt of Linen", detail = "75 to 87", spellID = 2963, nav = false },
  { kind = "train", text = "Train Expert", detail = "Trainer, Stormwind · 5g", nav = true } }
local subscriber
_G.SkillUpForever = { API = { version = 1,
  Professions = function()
    calls = calls + 1
    if loading then return nil, "loading" end
    return { { name = "Tailoring", skillLineID = 197, icon = 1, steps = steps } }
  end,
  Subscribe = function(fn) subscriber = fn return function() end end,
  Navigate = function(id, i) navigated = { id, i } return true end } }

check(SU.Lines("tailoring") == nil, "SkillUp en chargement : rien")
check(subscriber ~= nil, "abonné aux changements")
loading = false
subscriber({ professions = true })
local L = SU.Lines("tailoring")
check(L and L[1]:find("Craft 12 Bolt of Linen") and L[3]:find("Train Expert"), "infobulle : étape en cours et suivante")
check(#toasts == 0, "premier passage : pas de toast")
check(printed[1] and printed[1]:find("SkillUp détecté"), "message de bienvenue une fois")

-- lecture paresseuse : pas de nouvel appel sans changement signalé
local before = calls
SU.Lines("tailoring") SU.Lines("tailoring")
check(calls == before, "pas de relecture sans changement")

-- le compteur de fabrication descend : pas de toast
steps[1] = { kind = "craft", text = "Craft 11 Bolt of Linen", spellID = 2963, nav = false }
subscriber({ professions = true })
check(#toasts == 0, "même fabrication : pas de toast")

-- l'étape devient « apprendre » : un toast
steps[1] = { kind = "train", text = "Train Expert", detail = "Trainer, Stormwind · 5g", nav = true }
subscriber({ professions = true })
check(#toasts == 0, "rang de métier : pas de toast (rappel de rang Dropamine)")
steps[1] = { kind = "train", text = "Train Barbaric Shoulders", spellID = 7151, detail = "Trainer, Stormwind · 25s", nav = true }
subscriber({ professions = true })
check(#toasts == 1 and toasts[1][2] == "Train Barbaric Shoulders", "étape où il faut se déplacer : un toast")
subscriber({ professions = true })
check(#toasts == 1, "même étape : pas de second toast")

-- en combat : pas de lecture, rattrapé après
combat = true
steps[1] = { kind = "buy", text = "Buy 20 Silk Cloth", itemID = 4306, nav = true }
local c0 = calls
subscriber({ professions = true })
check(calls == c0 and #toasts == 1, "en combat : rien lu, pas de toast")
combat = false

-- toasts coupés
ui.skillupToasts = false
steps[1] = { kind = "train", text = "Train Dusky Belt", spellID = 9206, nav = true }
subscriber({ professions = true })
check(#toasts == 1, "toasts coupés : rien")
ui.skillupToasts = nil

-- Alt+clic
check(SU.OnAltClick({ id = "tailoring" }) == true and navigated and navigated[1] == 197 and navigated[2] == 1, "Alt+clic : point posé")
check(SU.OnAltClick({ id = "swords" }) == false, "case non métier : clic normal")

-- collection log : liste complète, sources, autres personnages
ns.Fold = function(s) return tostring(s):lower() end
local names = { [2963] = "Bolt of Linen", [7151] = "Barbaric Shoulders", [9206] = "Dusky Belt" }
_G.C_Spell = { GetSpellName = function(id) return names[id] end }
local api = _G.SkillUpForever.API
api.Recipes = function(id) return id == 197 and { 2963, 7151, 9206 } or nil end
api.RecipeRequirement = function(id) return ({ [2963] = { skill = 1, source = "trainer" }, [7151] = { skill = 175, source = "trainer" }, [9206] = { skill = 195, source = "item" } })[id] end
local loading = true
api.RecipeSources = function(id)
  if loading then return nil, "loading" end
  if id == 9206 then return { vendors = {}, quests = {}, drops = { { name = "Defias Pillager", chance = 1.2 } } } end
  return { vendors = {}, quests = {}, drops = {} }
end
api.Recipe = function(id) return { skillLineID = 197 } end
api.Characters = function() return { "Moi-1", "Alt-1" } end
api.Knows = function(key, id) return key == "Alt-1" and id == 9206 end
_G.ForeverCore = { CharacterKey = function() return "Moi-1" end }
local miss = SU.Missing("tailoring", { ["bolt of linen"] = true })
check(miss and #miss == 2 and miss[1].name == "Barbaric Shoulders" and miss[2].lvl == 195, "recettes manquantes triées par niveau")
check(SU.SourceText(9206) == nil, "catalogue SkillUp en chargement : pas de source mise en cache")
loading = false
check(SU.SourceText(9206):find("Defias Pillager") and SU.SourceText(7151) == "Maître de métier", "sources : butin, maître")
check(SU.KnownByAlt(9206) == "Alt" and SU.KnownByAlt(7151) == nil, "recette connue d'un autre personnage")
check(SU.RecipeOwner(9206) == "tailoring", "métier d'une recette")

-- lien coupé
ui.skillupLink = false
check(SU.Lines("tailoring") == nil, "lien coupé : rien dans l'infobulle")
check(SU.AllRecipes("tailoring") == nil, "lien coupé : pas de liste complète")

ui.skillupLink = nil
check(SU.Choice() == "auto", "ancienne case décochée = Aucun, sinon Automatique")
ui.profGuide = "crafters"
check(SU.Used() == nil and SU.Lines("tailoring") == nil, "Crafter's Journal choisi mais absent : rien")
ui.profGuide = nil

-- Crafter's Journal (faux) : sa version, ses lignes de route
local ver = "0.76.0"
_G.C_AddOns = { GetAddOnMetadata = function(_, k) return k == "Version" and ver or nil end }
local cjLines, marked
local function Route() return {
  { title = "|cffffffffFabrique 12× Runed Copper Rod|r", level = "187–195", stepRecipe = 7, current = true, sub = "|cff999999Cuivre|r" },
  { title = "Acheter 30× Coal chez le vendeur extrêmement bavard de la grande ville de Forgefer", level = "195–200", buyRow = "x", go = function() return 77 end },
  { title = "Fait", level = "1–5", done = true },
  { total = true, title = "Total" } } end
_G.CraftersJournal = { RouteLines = function(self, key) cjLines = cjLines or {} cjLines[key] = true if key ~= "Blacksmithing" then return {} end return Route() end,
  ProfLabel = function(self, key) return "Forge" end,
  Waypoints = { Mark = function(id) marked = id return "game" end } }
check(SU.Used() == "skillup", "automatique : SkillUp d'abord quand les deux sont là")
_G.SkillUpForever = nil
check(SU.Used() == "crafters" and SU.Choice() == "auto", "automatique : Crafter's Journal si SkillUp est absent")
local C = SU.Lines("blacksmithing")
check(C and C[1]:find("Crafter's Journal") and C[2]:find("Étape : Fabrique 12× Runed Copper Rod") and cjLines.Blacksmithing, "infobulle Crafter's Journal : étape en cours")
check(C[3]:find("Cuivre") and not C[3]:find("|cff999999"), "détail sans codes de couleur en double")
local widest = 0
for _, l in ipairs(C) do local plain = l:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") widest = math.max(widest, utf8.len(plain)) end
check(widest <= SU.CJ_WIDTH, "infobulle : aucune ligne plus large que " .. SU.CJ_WIDTH .. " (" .. widest .. ")")
check(C[4] and C[4]:find("…") and C[5]:find("Alt%+clic"), "ligne trop longue coupée avec …, Alt+clic proposé")
check(SU.Lines("mining") == nil, "métier que Crafter's Journal ne guide pas : rien")
check(SU.OnAltClick({ id = "blacksmithing" }) == true and marked == 77, "Alt+clic : point posé par Crafter's Journal")
-- versions inconnues : on s'abstient
ver = "0.80.0" SU.cjCache = {}
check(SU.CJ() == nil and SU.Lines("blacksmithing") == nil, "version inconnue : repli sur Prochain +1")
ver = "1.0.0" check(SU.CJ() == nil, "autre version majeure : refusée")
ver = nil check(SU.CJ() == nil, "version illisible : refusée")
ver = "0.76.0"
-- une erreur dans Crafter's Journal ne casse rien
_G.CraftersJournal.RouteLines = function() error("boum") end
SU.cjCache = {}
check(SU.Lines("blacksmithing") == nil, "erreur de Crafter's Journal : rien, pas de plantage")
_G.CraftersJournal.RouteLines = function(self, key) return key == "Blacksmithing" and Route() or {} end
SU.cjCache = {}
-- choix explicites
ui.profGuide = "none" check(SU.Used() == nil and SU.Lines("blacksmithing") == nil, "Aucun : rien")
ui.profGuide = "skillup" check(SU.Used() == nil, "SkillUp choisi mais absent : rien (pas de Crafter's Journal en douce)")
ui.profGuide = "crafters" check(SU.Used() == "crafters" and not guideOpt.unavailable("crafters"), "Crafter's Journal choisi : actif, choix dégrisé")
-- toast : une étape où se déplacer (premier passage = amorçage, pas de toast)
local nt = #toasts
SU.cjCache, SU.dirty = {}, true SU.seeded, SU.last = false, {}
SU.Check()
check(#toasts == nt, "Crafter's Journal : premier passage sans toast")
cjLines = nil
local route2 = Route()
route2[1].current, route2[1].done = nil, true
route2[2].current = true
_G.CraftersJournal.RouteLines = function(self, key) return key == "Blacksmithing" and route2 or {} end
SU.cjCache, SU.dirty = {}, true
SU.Check()
check(#toasts == nt + 1, "Crafter's Journal : toast quand l'étape demande de se déplacer")
ui.profGuide = nil

print(fail == 0 and "OK : lien avec SkillUp" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
