-- 3.11.1 : un objet sans boss unique (Marque de Kern : monstres des ailes du Monastère) ne compte un essai
-- que si la fenêtre de butin s'ouvre dans un de ses donjons ; les essais faussés d'avant sont remis à zéro une fois.
_G.time = os.time
local handlers = {}
_G.GetItemInfo = function() return nil, nil, 3 end
_G.UnitName = function() return "Ray" end
_G.ForeverDungeonJournal_NS = { DB = {
  ["Scarlet Monastery Armory"] = { level = "20-42", bosses = { { name = "Trash", loot = { { 2262, "Mark of Kern", "Finger", 3 } } } } },
  ["Scarlet Monastery Library"] = { level = "20-42", bosses = { { name = "Trash", loot = { { 2262, "Mark of Kern", "Finger", 3 } } } } },
  ["Gnomeregan"] = { level = "29-38", bosses = { { name = "Crowd Pummeler 9-60", loot = { { 9449, "Manual Crowd Pummeler", "Two-Hand", 3 } } } } },
} }
local store = { hunt = { items = { { id = 2262, name = "Mark of Kern", attempts = 54, drops = 0 } }, kills = {}, log = {} } }
local ns; ns = { db = { ui = {} }, N = tonumber, On = function(e, f) handlers[e] = handlers[e] or {} table.insert(handlers[e], f) end, Print = function() end,
  CharDB = function() return store end, SlashExt = {}, HelpExt = {}, Opt = function(k) return k == "huntOn" end, Progress = { Toast = function() end }, Fold = function(x) return tostring(x):lower() end }
local function fire(e, ...) for _, f in ipairs(handlers[e] or {}) do f(e, ...) end end
assert(loadfile("Hunt.lua"))("Dropamine", ns)
local H = ns.Hunt
local where = nil
_G.GetInstanceInfo = function() if where then return where, "party" end return "Elwynn Forest", "none" end
_G.GetNumLootItems = function() return 0 end
local function tries() return H.List()[1].attempts end
assert(tries() == 0, "les 54 essais faussés sont remis à zéro")
fire("LOOT_OPENED") fire("LOOT_OPENED")
assert(tries() == 0, "en extérieur : aucun essai")
where = "Gnomeregan" fire("LOOT_OPENED")
assert(tries() == 0, "dans un autre donjon : aucun essai")
local clock = 1000000
_G.time = function() return clock end
where = "Scarlet Monastery" fire("LOOT_OPENED") clock = clock + 600 fire("LOOT_OPENED") clock = clock + 1200 fire("LOOT_OPENED")
assert(tries() == 1, "même sortie (butins à moins d'une heure) : un seul essai")
clock = clock + 2 * 3600 fire("LOOT_OPENED")
assert(tries() == 2, "nouvelle sortie plus tard : un essai de plus")
where = "Gnomeregan" fire("LOOT_OPENED") where = "Scarlet Monastery" clock = clock + 60 fire("LOOT_OPENED")
assert(tries() == 2, "un détour ailleurs ne coupe pas la sortie en cours si on revient dans l'heure")
-- 3.20.0 : jamais hors instance, source inconnue = une fois par sortie, butin partagé et bottes connus, remise à zéro
local function item(id) for _, it in ipairs(H.List()) do if it.id == id then return it end end end
local FDJ = _G.ForeverDungeonJournal_NS
local copy = {}
for k, v in pairs(FDJ.DB) do copy[k] = v end
copy["Blackfathom Deeps"] = { level = "22-31", bosses = { { name = "Gelihast", loot = {} } } }
copy["Scarlet Monastery: Graveyard"] = { level = "26-36", bosses = {} }
FDJ.DB = copy
FDJ.GetBossSharedLoot = function(d, b) if d == "Blackfathom Deeps" and b.name == "Gelihast" then return { { 252512, "Brawler's Leather Helm", "Head, Leather", 3 } } end end
store.hunt = { kills = {}, log = {}, attemptsFix311 = true, items = {
  { id = 252512, name = "Casque", attempts = 256, drops = 0 }, { id = 7754, name = "Bottes", attempts = 256, drops = 0 },
  { id = 999999, name = "Inconnu", attempts = 256, drops = 0 }, { id = 2262, name = "Mark of Kern", attempts = 3, drops = 0 } } }
assert(item(252512).attempts == 0 and item(7754).attempts == 0 and item(999999).attempts == 0, "essais gonflés remis à zéro")
assert(item(2262).attempts == 3, "un objet déjà bien compté garde ses essais")
assert(item(252512).dungeon == "Blackfathom Deeps" and item(7754).dungeon:find("Scarlet Monastery", 1, true), "leur lieu est noté")
where = nil clock = clock + 7200 fire("LOOT_OPENED") fire("LOOT_OPENED")
assert(item(999999).attempts == 0 and item(7754).attempts == 0, "hors instance : jamais d'essai")
where = "Gnomeregan" fire("LOOT_OPENED") fire("LOOT_OPENED")
assert(item(999999).attempts == 1, "source inconnue : un essai par sortie")
assert(item(252512).attempts == 0 and item(7754).attempts == 0, "source connue : pas ailleurs")
where = "Blackfathom Deeps" clock = clock + 7200 fire("LOOT_OPENED")
assert(item(252512).attempts == 1 and item(7754).attempts == 0 and item(999999).attempts == 2, "casque : Brassenoire")
where = "Scarlet Monastery" clock = clock + 7200 fire("LOOT_OPENED") fire("LOOT_OPENED")
assert(item(7754).attempts == 1, "bottes : Monastère écarlate, une fois")
assert(item(252512).attempts == 1, "casque : pas au Monastère dans ce journal d'essai")
assert(item(7754).attempts == 1 and store.hunt.attemptsFix320, "remise à zéro une seule fois")
print("OK : essais comptés seulement dans les bons donjons")
