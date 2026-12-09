-- 3.16.0 : raids embarqués (sans le Journal des donjons), kills comptés sur les événements de combat sans double
-- compte avec le butin, toasts au premier kill puis aux paliers, « dry streak » de la chasse.
local handlers = {}
local clock = 1000000
_G.time = function() return clock end
local QUAL = { [2589] = 0, [7909] = 3 }
_G.GetItemInfo = function(link) local id = tonumber(tostring(link):match("item:(%d+)")) return nil, nil, QUAL[id] or 4 end
_G.UnitName = function() return "Ray" end
_G.UnitFactionGroup = function() return "Horde" end
local guild = "Les Veilleurs"
_G.GetGuildInfo = function() return guild end
_G.GetNumGroupMembers = function() return 32 end
_G.LOOT_ITEM_SELF = "You receive loot: %s."
local where = { "Onyxia's Lair", "raid", 249 }
_G.GetInstanceInfo = function() return where[1], where[2], 9, "", 40, 0, false, where[3] end
local toasts, printed = {}, {}
local store = { hunt = { items = { { id = 18813, name = "Ring of Binding", attempts = 7, drops = 0 } }, kills = {}, log = {} } }
local ns; ns = { db = { ui = {} }, N = tonumber, Print = function(m) printed[#printed + 1] = m end, CharDB = function() return store end,
  SlashExt = {}, HelpExt = {}, Opt = function() return true end, Fold = function(x) return tostring(x):lower() end,
  L = setmetatable({}, { __index = function(_, k) return k end }),
  Progress = { Toast = function(title, sub, opts) toasts[#toasts + 1] = { title = title, sub = sub, kind = opts.kind } end },
  On = function(e, f) handlers[e] = handlers[e] or {} table.insert(handlers[e], f) return true end }
local function fire(e, ...) for _, f in ipairs(handlers[e] or {}) do f(e, ...) end end
local function load(f) assert(loadfile(f))("Dropamine", ns) end
load("Data/Raids.lua") load("Hunt.lua") load("RaidKills.lua")
local H = ns.Hunt
local KEY = "Onyxia's Lair|Onyxia"

-- sans le Journal : Onyxia au log, côté du joueur seulement, marquée provisoire ; raids vides absents
local raid
for _, s in ipairs(H.LogSections()) do
  for _, e in ipairs(s.entries) do
    if e.key == "dj:Onyxia's Lair" then raid = e end
    assert(e.key ~= "dj:Barrow Deeps" and e.key ~= "dj:Hyjal Summit", "raid sans objet : pas encore affiché")
  end
end
assert(raid and raid.provisional and raid.y == 9, "9 objets pour un camp (tête et tendon compris) : " .. tostring(raid and raid.y))
local ids = {}
for _, it in ipairs(raid.bosses[1].items) do ids[it.id] = true end
assert(ids[18422] and ids[18705] and not ids[18423] and not ids[16939], "tête Horde seule, aucun casque")

-- objet déjà chassé avant la mise à jour : relié au boss, compteur remis à zéro
local it = H.List()[1]
assert(it.raid and it.attempts == 0 and store.hunt.items[1].bossKey == KEY)

-- combat perdu : rien ; victoire : les deux événements ne comptent qu'une fois
fire("ENCOUNTER_END", 1084, "Onyxia", 9, 40, 0)
assert(not store.hunt.kills[KEY] and #toasts == 0, "défaite")
fire("BOSS_KILL", 1084, "Onyxia")   -- sans taille ni difficulté : ceux du jeu (9, 32)
local rk = store.hunt.rk
assert(#rk == 1 and rk[1].e == 1084 and rk[1].d == 9 and rk[1].n == 32 and rk[1].t == clock and rk[1].f and rk[1].g == "Les Veilleurs")
fire("ENCOUNTER_END", 1084, "Onyxia", 148, 25, 1)    -- le second événement complète l'enregistrement
assert(#store.hunt.rk == 1 and store.hunt.rk[1].d == 148 and store.hunt.rk[1].n == 25)
assert(store.hunt.kills[KEY] == 1 and store.hunt.raidKills[KEY] == 1)
assert(#toasts == 1 and toasts[1].title == "Premier kill : Onyxia" and toasts[1].kind == "achievement")
-- butin distribué bien après (maître du butin) : pas de second kill
local function loot(id) fire("CHAT_MSG_LOOT", "Bob receives loot: |cffa335ee|Hitem:" .. id .. "::::::::|h[X]|h|r.", "Bob") end
clock = clock + 900 loot(17068) clock = clock + 900 loot(17075)
assert(store.hunt.kills[KEY] == 1, "le butin ne recompte pas")
assert(H.List()[1].attempts == 1)
-- semaines suivantes : paliers 10 et 25 seulement ; nom dans une langue inconnue : reconnu par l'instance
where[1] = "Логово Ониксии"
for _ = 2, 25 do clock = clock + 604800 fire("BOSS_KILL", 1084, "Ониксия") end
assert(store.hunt.raidKills[KEY] == 25 and H.List()[1].attempts == 25)
assert(#toasts == 3 and toasts[2].title == "Ониксия : 10 kills" and toasts[3].title == "Ониксия : 25 kills")
-- butin reçu en raid : rare ou mieux seulement, rattaché au dernier boss tué
assert(#store.hunt.rl == 0, "le butin distribué aux autres n'est pas à nous")
local function mine(id, col) fire("CHAT_MSG_LOOT", "You receive loot: |c" .. col .. "|Hitem:" .. id .. "::::::::|h[X]|h|r.", "Ray") end
mine(17064, "ffa335ee") mine(2589, "ff9d9d9d") mine(7909, "ff0070dd")
assert(#store.hunt.rl == 2 and store.hunt.rl[1].i == 17064 and store.hunt.rl[1].e == 1084 and store.hunt.rl[2].i == 7909)
-- sans événement : le butin compte, une fois
clock = clock + 604800 loot(17068) loot(17075)
assert(store.hunt.kills[KEY] == 26 and store.hunt.raidKills[KEY] == 26, "secours par le butin")
-- événement juste après le butin (même combat) : pas de double compte
clock = clock + 5 fire("ENCOUNTER_END", 1084, "Ониксия", 9, 40, 1)
assert(store.hunt.kills[KEY] == 26)

ns.RaidData["Barrow Deeps"].bosses = {}  -- les vrais boss sont maintenant dans Data/Raids.lua : on rejoue le cas « pas encore décrit »
-- raid pas encore décrit : compté et fêté sous son numéro ; une fois décrit, les compteurs suivent
where = { "Barrow Deeps", "raid", 9999 }
clock = clock + 100 fire("ENCOUNTER_END", 4001, "Amethrax", 9, 10, 1)
assert(store.hunt.raidKills["Barrow Deeps|#4001"] == 1 and toasts[#toasts].title == "Premier kill : Amethrax")
ns.RaidData["Barrow Deeps"].bosses = { { name = "Amethrax", encounterID = 4001, loot = {} } }
clock = clock + 604800 fire("ENCOUNTER_END", 4001, "Amethrax", 9, 10, 1)
assert(store.hunt.raidKills["Barrow Deeps|Amethrax"] == 2 and not store.hunt.raidKills["Barrow Deeps|#4001"])

-- boss de donjon : compté sans toast ; hors instance : ignoré
_G.ForeverDungeonJournal_NS = { DB = { ["Deadmines"] = { level = "15-20", bosses = { { name = "Mr. Smite",
  loot = { { 5192, "Thief's Blade", "One-Hand, Sword", 3 } } } } } } }
local before = #toasts
where = { "Deadmines", "party", 36 }
clock = clock + 100 fire("ENCOUNTER_END", 2970, "Mr. Smite", 1, 5, 1)
assert(store.hunt.kills["Deadmines|Mr. Smite"] == 1 and #toasts == before)
clock = clock + 120 loot(5192)
assert(store.hunt.kills["Deadmines|Mr. Smite"] == 1)
assert(H.SourceOf(5192) and H.SourceOf(17068), "le Journal et nos raids, ensemble")
where = { "Elwynn Forest", "none", 0 }
clock = clock + 100 fire("BOSS_KILL", 1, "Hogger")
ns.SlashExt.boss("")
assert(printed[#printed]:find("Hogger", 1, true) and printed[#printed]:find("non compté", 1, true))
ns.SlashExt.boss("test")
assert(toasts[#toasts].title == "Premier kill : Onyxia")
print("OK : raids, kills et toasts")

-- ligne du site : 50 derniers kills + le premier de chaque boss ; butin : les 100 derniers
store.hunt.rk, store.hunt.rl = {}, {}
where = { "Onyxia's Lair", "raid", 249 } guild = "Les Veilleurs"
for i = 1, 80 do clock = clock + 100 store.hunt.countedAt = {} fire("ENCOUNTER_END", i <= 60 and 1084 or 1085, "Boss", 9, 40, 1) end
local first = 0
for _, r in ipairs(store.hunt.rk) do if r.f then first = first + 1 end end
assert(first == 2 and #store.hunt.rk == 52, "2 premiers kills + 50 derniers : " .. #store.hunt.rk)
local seen = {}
for _, r in ipairs(store.hunt.rk) do if r.f then seen[r.e] = true end end
assert(store.hunt.rk[1].f and seen[1084] and seen[1085], "premiers kills gardés")
for i = 1, 130 do clock = clock + 1 mine(10000 + i, "ffa335ee") end
assert(#store.hunt.rl == 100 and store.hunt.rl[100].i == 10130 and store.hunt.rl[1].i == 10031)
guild = "Autre Guilde" clock = clock + 100 store.hunt.countedAt = {} fire("ENCOUNTER_END", 1084, "Onyxia", 9, 10, 1)
local f, nk, nl = ns.RaidKills.Export()
assert(nk == 52 and nl == 100, nk .. " " .. nl)
assert(f[1]:find("^rk=1084~9~%d+~40~Les Veilleurs,"), "guilde du moment quand elle diffère de la guilde actuelle")
assert(f[1]:find("~1084~9~%d+~10~$") or f[1]:find("1084~9~%d+~10~$"), "guilde actuelle : champ vide")
assert(f[2]:find("^rl=10031~1085~%d+,"))
print("OK : lignes rk et rl, " .. #f[1] + #f[2] .. " caractères")

-- 3.16.2 : objet rare reçu en raid hors liste : « Divers » du raid, x et y montent ensemble, une seule fois
local function totals()
  local x, y
  for _, sec in ipairs(H.LogSections()) do
    for _, e in ipairs(sec.entries) do if e.key == "dj:Onyxia's Lair" then x, y = e.x, e.y end end
  end
  return x, y
end
store.hunt.extra = nil
where = { "Repaire d'Onyxia", "raid", 249 }          -- client français : reconnu par le numéro d'instance
local x0, y0 = totals()
local function mineNamed(id, name, col) fire("CHAT_MSG_LOOT", "You receive loot: |c" .. col .. "|Hitem:" .. id .. "::::::::|h[" .. name .. "]|h|r.", "Ray") end
mineNamed(55555, "Lame Inconnue", "ffa335ee") mineNamed(55555, "Lame Inconnue", "ffa335ee")
mineNamed(2589, "Lin", "ff9d9d9d") mineNamed(7909, "Gemme bleue", "ff0070dd")
local x1, y1 = totals()
assert(x1 == x0 + 2 and y1 == y0 + 2, "deux objets hors liste, une fois chacun : " .. x1 .. "/" .. y1 .. " (avant " .. x0 .. "/" .. y0 .. ")")
mineNamed(17068, "Deathbringer", "ffa335ee")        -- déjà dans la liste : pas de doublon
assert(select(2, totals()) == y1)
local misc
for _, sec in ipairs(H.LogSections()) do for _, e in ipairs(sec.entries) do
  if e.key == "dj:Onyxia's Lair" then for _, b in ipairs(e.bosses) do if b.name == "Divers" then misc = b end end end end end
assert(misc and #misc.items == 2 and misc.items[1].got and misc.items[1].name == "Gemme bleue" and misc.items[2].name == "Lame Inconnue", "fiche Divers")
-- la ligne du site : cl compte les mêmes x et y, ci contient les objets hors liste
local HS = dofile and loadfile("Hiscores.lua")
ns.SkillsForCharSheet = function() return {}, { { id = 136, name = "x", rank = 10 } }, { rank = 5 } end
ns.VERSION = "3.16.2"
_G.UnitLevel = function() return 60 end _G.GetCurrentRegion = function() return 3 end _G.UnitName = function() return "Ray" end
assert(HS)("Dropamine", ns)
local line = ns.Hiscores.Build()
local b36 = ns.Hiscores.B36(55555)
local x2, y2 = totals()
assert(line and line:find("Onyxia's Lair~" .. x2 .. "~" .. y2, 1, true), "cl : même compte que le log")
local ci = line:match(";ci=([^;]*)")
assert(ci and (("." .. ci .. "."):find("." .. b36 .. ".", 1, true)), "ci : l'objet hors liste")
-- raid pas du tout décrit : une fiche à lui, avec ses objets
where = { "Raid Inconnu", "raid", 7777 }
mineNamed(66666, "Anneau Neuf", "ffa335ee")
local found
for _, sec in ipairs(H.LogSections()) do for _, e in ipairs(sec.entries) do if e.key == "dj:Raid Inconnu" then found = e end end end
assert(found and found.x == 1 and found.y == 1, "raid inconnu : fiche Divers")
-- hors raid : rien
where = { "Deadmines", "party", 36 }
mineNamed(77777, "Cape de donjon", "ffa335ee")
assert(not (store.hunt.extra["Deadmines"]), "pas de Divers hors raid")
print("OK : Divers des raids dans le collection log")

-- 3.16.3 : nom du raid dans la langue de l'addon (/drop lang), pas celle du client
ns.LOCALE_OF = { en = "enUS", fr = "frFR", de = "deDE" }
local lang = "fr"
ns.LangCode = function() return lang end
_G.GetLocale = function() return "frFR" end
assert(H.LocDungeon("Onyxia's Lair") == "Repaire d'Onyxia" and H.LocDungeon("Barrow Deeps") == "Barrow Deeps" and H.LocDungeon("Deadmines") == "Deadmines")
lang = "en"
assert(H.LocDungeon("Onyxia's Lair") == "Onyxia's Lair", "client français, addon en anglais : anglais")
lang = "de"
assert(H.LocDungeon("Onyxia's Lair") == "Onyxias Hort")
-- client français, addon en anglais : l'instance est quand même reconnue par son nom
lang = "en"
where = { "Repaire d'Onyxia", "raid", 0 }
assert(select(1, ns.RaidKills.Resolve(nil, "Onyxia", "Repaire d'Onyxia", nil)) == "Onyxia's Lair")
local asked = {}
_G.C_Item = { RequestLoadItemDataByID = function(id) asked[#asked + 1] = id end, GetItemIconByID = function() return nil end }
assert(H.Icon(18705):find("QuestionMark") and H.Icon(18705) and #asked == 1 and asked[1] == 18705, "icône inconnue : demandée une fois")
print("OK : nom de raid dans la langue de l'addon, icônes demandées")
