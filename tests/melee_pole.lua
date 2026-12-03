-- 3.16.4 : canne à pêche en main : la mêlée comptée est la dernière arme de mêlée portée avant la canne.
-- Charge le vrai bloc de Core.lua (ns.IsFishingPole, NoteMeleeWeapon, CountedMelee), plus le champ eq= de l'export.
-- Usage, depuis la racine de l'addon : lua tests/melee_pole.lua   (code de retour 1 en cas d'échec)
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

local ns = { N = tonumber }
local ch = {}
ns.CharDB = function() return ch end
local SUB = { [7] = "swords", [8] = "swords2h", [1] = "axes2h", [4] = "maces", [2] = "bows", [20] = false }
ns.MapWeaponSubtype = function(_, cid, sid) return (cid == nil or cid == 2) and SUB[sid] or nil end
local CAT = { swords = true, swords2h = true, axes2h = true, maces = true, unarmed = true, bows = true }
ns.CatalogById = function(id) return CAT[id] and { id = id } or nil end
ns.GetInventorySlot = function() return 16 end
local eq
ns.GetEquippedItemInfo = function() return eq end
local W = function(sid) return { classID = 2, subclassID = sid, subType = "x" } end

local src = io.open("Core.lua"):read("a")
local a = src:find("-- 3.16.4 : canne à pêche en main", 1, true)
local b = src:find("-- Résout les 3 tuiles de combat", 1, true)
assert(a and b, "bloc 3.16.4 introuvable dans Core.lua")
local env = setmetatable({ ns = ns, RANGED_IDS = { bows = true, guns = true, crossbows = true, thrown = true, wands = true } },
  { __index = _G })
-- RANGED_IDS est une variable locale de Core.lua : on la fournit comme globale au bloc extrait
assert(load(src:sub(a, b - 1), "pole", "t", env))()

check(ns.IsFishingPole(W(20)) and not ns.IsFishingPole(W(7)) and not ns.IsFishingPole(nil), "canne = classe 2, sous-classe 20")

-- rien en main : mains nues, la mémoire n'est pas touchée
eq = nil
check(ns.CountedMelee(eq) == "unarmed", "rien en main : Mains nues")
check(ns.NoteMeleeWeapon() == nil and ch.lastMelee == nil, "rien en main : rien de mémorisé")

-- canne sans arme mémorisée : comportement d'avant (nil = meilleure mêlée)
eq = W(20)
check(ns.CountedMelee(eq) == nil, "canne sans arme mémorisée : meilleure mêlée (nil)")
check(ns.NoteMeleeWeapon() == nil and ch.lastMelee == nil, "la canne n'est jamais mémorisée")

-- une épée à deux mains équipée est mémorisée, puis la canne la rappelle
eq = W(8)
check(ns.CountedMelee(eq) == "swords2h", "arme en main : sa propre compétence")
check(ns.NoteMeleeWeapon() == "swords2h" and ch.lastMelee == "swords2h", "épée à deux mains mémorisée")
eq = W(20)
local id, viaPole = ns.CountedMelee(eq)
check(id == "swords2h" and viaPole == true, "canne en main : la dernière arme portée avant la canne")
check(ns.NoteMeleeWeapon() == nil and ch.lastMelee == "swords2h", "canne en main : la mémoire reste")

-- une nouvelle arme remplace la mémoire ; une arme à distance ne compte pas comme mêlée
eq = W(1) ns.NoteMeleeWeapon()
check(ch.lastMelee == "axes2h", "nouvelle arme de mêlée : mémoire mise à jour")
eq = W(2) ns.NoteMeleeWeapon()
check(ch.lastMelee == "axes2h", "arc : la mémoire de mêlée ne change pas")

-- mémoire périmée (compétence retirée du catalogue) : on ne s'y fie pas
ch.lastMelee = "disparue"
eq = W(20)
check(ns.CountedMelee(eq) == nil, "mémoire inconnue : meilleure mêlée")

-- ligne d'export : champ eq=
_G.UnitName = function() return "Ray" end
_G.UnitLevel = function() return 39 end
_G.GetGuildInfo = function() return "Everybody Knows" end
_G.GetCurrentRegion = function() return 3 end
_G.time = function() return 1795600000 end
ns.VERSION, ns.db = "3.16.4", { ui = {} }
ns.L = setmetatable({}, { __index = function(_, k) return k end })
ns.SkillsForCharSheet = function()
  return {}, { { id = "maces2h", name = "Masses", rank = 131 }, { id = "swords2h", name = "Épées", rank = 80 } }, { id = 95, name = "Défense", rank = 188 }
end
assert(loadfile("Hiscores.lua"))("Dropamine", ns)
local HS = ns.Hiscores
ch.lastMelee = "swords2h"
eq = W(20)
local line = HS.Build()
check(line:find(";eq=swords2h;", 1, true), "canne en main : eq= donne l'arme mémorisée")
local body, sum = line:sub(#HS.PREFIX + 1):match("^(.*);c=(%x+)$")
check(body and HS.Checksum(body) == sum, "somme de contrôle cohérente avec eq=")
eq = nil
check(HS.Build():find(";eq=unarmed;", 1, true), "rien en main : eq=unarmed")
ch.lastMelee = nil
eq = W(20)
check(not HS.Build():find(";eq=", 1, true), "canne sans arme mémorisée : pas de champ eq")
eq = W(7)
check(HS.Build():find(";eq=swords;", 1, true), "arme en main : eq= donne sa compétence")

print(fail == 0 and "OK : canne à pêche — dernière arme de mêlée mémorisée, comptée en tuile et dans l'export" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
