-- 3.21.0 : données des raids (Data/Raids.lua) et script de remplissage (docs/dev/raids_fill.lua) pour l'ouverture de
-- Barrow Deeps et Hyjal Summit. Usage, depuis la racine de l'addon : lua tests/raids_data.lua (code 1 en cas d'échec)
package.path = "./?.lua;" .. package.path
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local R = dofile("docs/dev/raids_fill.lua")

local function write(path, s) local f = assert(io.open(path, "wb")) f:write(s) f:close() end
local function read(path) local f = assert(io.open(path, "rb")) local s = f:read("*a") f:close() return s end

------------------------------------------------------------------------------
-- 1. le fichier livré : forme, IDs uniques, raids confirmés complets
------------------------------------------------------------------------------
local text, data = assert(R.Load("Data/Raids.lua"))
check(R.Replace(text, data) == text, "Data/Raids.lua est dans la forme du script (relancer lua docs/dev/raids_fill.lua pour la réécrire)")
local encSeen, instSeen = {}, {}
for rname, r in pairs(data) do
  check(r.raid == true and type(r.level) == "string", rname .. " : raid = true et level")
  if r.instanceID then
    check(math.type(r.instanceID) == "integer" and r.instanceID > 0, rname .. " : instanceID entier")
    check(not instSeen[r.instanceID], rname .. " : instanceID déjà pris par " .. tostring(instSeen[r.instanceID]))
    instSeen[r.instanceID] = rname
  end
  local names = {}
  for i, b in ipairs(r.bosses) do
    check(type(b.name) == "string" and b.name ~= "" and not names[b.name], rname .. " boss " .. i .. " : nom unique")
    names[b.name] = true
    if b.encounterID then
      check(math.type(b.encounterID) == "integer" and b.encounterID > 0, rname .. " / " .. b.name .. " : encounterID entier")
      check(not encSeen[b.encounterID], rname .. " / " .. b.name .. " : encounterID " .. b.encounterID .. " déjà pris par " .. tostring(encSeen[b.encounterID]))
      encSeen[b.encounterID] = rname .. " / " .. b.name
    end
    for lang, n in pairs(b.names or {}) do
      check(lang:match("^%l%l%u%u$") and type(n) == "string" and n ~= "", rname .. " / " .. b.name .. " : names[" .. lang .. "]")
    end
    for _, it in ipairs(b.loot or {}) do
      check(math.type(it[1]) == "integer" and type(it[2]) == "string" and type(it[3]) == "string" and (it[4] or 0) >= 1 and it[4] <= 5,
        rname .. " / " .. b.name .. " : objet " .. tostring(it[1]))
    end
  end
  if not r.provisional then
    local problems = {}
    for _, p in ipairs(R.Problems(r, rname)) do if not p:find("butin vide", 1, true) then problems[#problems + 1] = p end end
    check(#problems == 0, rname .. " confirmé mais incomplet : " .. table.concat(problems, " ; "))
  end
end
check(data["Barrow Deeps"] and data["Hyjal Summit"] and data["Onyxia's Lair"], "les trois raids sont dans la table")
check(#data["Onyxia's Lair"].bosses == 1 and data["Onyxia's Lair"].bosses[1].encounterID == 1084 and #data["Barrow Deeps"].bosses == 8 and #data["Hyjal Summit"].bosses == 13,
  "boss d'ouverture : Onyxia 1, Barrow Deeps 8, Hyjal Summit 13, avec leur encounterID")

------------------------------------------------------------------------------
-- 2. le script, sur une copie
------------------------------------------------------------------------------
local dataPath, svPath, svFr, paste = os.tmpname(), os.tmpname(), os.tmpname(), os.tmpname()
-- les scénarios partent de raids sans boss : on vide Barrow Deeps et Hyjal Summit dans la copie (les vrais boss sont dans Data/Raids.lua)
local fixture = select(2, R.Load("Data/Raids.lua"))
for _, n in ipairs({ "Barrow Deeps", "Hyjal Summit" }) do fixture[n].bosses = {} fixture[n].provisional = true fixture[n].instanceID = nil end
write(dataPath, R.Replace(text, fixture))
local function run(args)
  local out = {}
  local code = R.Main(args, function(m) out[#out + 1] = m end)
  return code, table.concat(out, "\n")
end

write(svPath, [[
DropamineDB = { chars = { ["Ray-Test"] = { hunt = { encounters = {
  { at = 30, ev = "ENCOUNTER_END", id = 9002, name = "Brakkar", inst = "Barrow Deeps", kind = "raid", map = 1234, won = true },
  { at = 10, ev = "ENCOUNTER_END", id = 9001, name = "Amethrax", inst = "Barrow Deeps", kind = "raid", map = 1234, won = true },
  { at = 20, ev = "BOSS_KILL", id = 9001, name = "Amethrax", inst = "Barrow Deeps", kind = "raid", map = 1234, won = true },
  { at = 40, ev = "ENCOUNTER_END", id = 1084, name = "Onyxia", inst = "Onyxia's Lair", kind = "raid", map = 249, won = false },
  { at = 50, ev = "ENCOUNTER_END", id = 2970, name = "Mr. Smite", inst = "Deadmines", kind = "party", map = 36, won = true },
  { at = 60, ev = "ENCOUNTER_END", id = 7, name = "Inconnu", inst = "Raid Inconnu", kind = "raid", map = 7777, won = true },
} } } } }
]])
local code, out = run({ "--data", dataPath, "--sv", svPath })
check(code == 0, "script : code 0")
local _, d1 = assert(R.Load(dataPath))
local barrow = d1["Barrow Deeps"]
check(barrow.instanceID == 1234 and #barrow.bosses == 2, "Barrow Deeps : instanceID et 2 boss")
check(barrow.bosses[1].name == "Amethrax" and barrow.bosses[1].encounterID == 9001 and barrow.bosses[2].encounterID == 9002 and not barrow.bosses[1].needsEN,
  "boss dans l'ordre des kills (le plus ancien d'abord), nom anglais")
check(d1["Onyxia's Lair"].bosses[1].encounterID == 1084 and d1["Onyxia's Lair"].instanceID == 249, "Onyxia : encounterID inscrit par le premier combat")
check(out:find("raid inconnu « Raid Inconnu »", 1, true) and not d1["Raid Inconnu"], "raid inconnu signalé, pas inventé")
check(not out:find("Smite", 1, true), "combat de donjon ignoré")
local before = read(dataPath)
code, out = run({ "--data", dataPath, "--sv", svPath })
check(code == 0 and out:find("rien à changer", 1, true) and read(dataPath) == before, "relancer : rien ne change")
local _, outDry = run({ "--data", dataPath, "--sv", svPath, "--dry" })
check(outDry:find("rien à changer", 1, true), "--dry")

-- client français : nom dans la langue du client, nom anglais à confirmer
write(svFr, [[
DropamineDB = { x = { hunt = { encounters = {
  { at = 10, ev = "ENCOUNTER_END", id = 9101, name = "Furie-Hiver", inst = "Sommet d'Hyjal", kind = "raid", map = 5554, won = true },
  { at = 20, ev = "ENCOUNTER_END", id = 1084, name = "Onyxia", inst = "Repaire d'Onyxia", kind = "raid", map = 249, won = true },
} } } }
]])
code, out = run({ "--data", dataPath, "--sv", svFr, "--lang", "frFR" })
local _, d2 = assert(R.Load(dataPath))
local hy = d2["Hyjal Summit"]
check(hy.instanceID == 5554 and hy.bosses[1].name == "Furie-Hiver" and hy.bosses[1].needsEN and hy.bosses[1].names.frFR == "Furie-Hiver",
  "Hyjal : boss vu par un client français, nom anglais à confirmer")
check(out:find("nom anglais à confirmer", 1, true), "le script le dit")
check(not d2["Onyxia's Lair"].bosses[1].needsEN and #d2["Onyxia's Lair"].bosses == 1, "Onyxia (même nom en français) : pas de doublon")
code, out = run({ "--data", dataPath, "--confirm", "Hyjal Summit" })
check(code == 1 and out:find("NON CONFIRMÉ", 1, true) and out:find("nom anglais", 1, true) and select(2, R.Load(dataPath))["Hyjal Summit"].provisional,
  "confirmation refusée tant qu'un nom anglais manque")

-- rapports : boss, butin et lignes de /drop boss (couleurs, fin de ligne Windows)
write(paste, table.concat({
  "# rapport du serveur et du Codex",
  "boss|Hyjal Summit|9101|Rage Winterchill|Furie-Hiver||1",
  "boss|Hyjal Summit||Anetheron||2",
  "loot|Hyjal Summit|9101|30000|Test Helm|Head, Plate|4",
  "loot|Hyjal Summit|Rage Winterchill|30001|Test Ring|Finger|4|log|Horde",
  "loot|Hyjal Summit|Rage Winterchill|30001|Test Ring|Finger|4|log|Horde",
  "|cff00ff00ENCOUNTER_END #9102 Anetheron · Hyjal Summit (raid 5555) · compté : Hyjal Summit|Anetheron (1)|r",
  "n'importe quoi",
  "",
}, "\r\n"))
code, out = run({ "--data", dataPath, "--paste", paste })
_, d2 = assert(R.Load(dataPath))
hy = d2["Hyjal Summit"]
check(code == 0 and #hy.bosses == 2 and hy.bosses[1].name == "Rage Winterchill" and not hy.bosses[1].needsEN and hy.bosses[1].names.frFR == "Furie-Hiver",
  "boss| : nom anglais confirmé, nom français gardé")
check(hy.bosses[2].name == "Anetheron" and hy.bosses[2].encounterID == 9102 and hy.instanceID == 5555, "ligne /drop boss : ID rattaché au boss déjà nommé, instanceID du jeu (provisoire)")
check(#hy.bosses[1].loot == 2 and hy.bosses[1].loot[1][2] == "Test Helm" and hy.bosses[1].loot[2].log and hy.bosses[1].loot[2].faction == "Horde", "loot| : objets, log et camp, sans doublon")
check(out:find("ligne ignorée", 1, true), "ligne inutilisable signalée")
check(read(dataPath):find("\n      { name = \"Rage Winterchill\", encounterID = 9101, names = { frFR = \"Furie-Hiver\" }, loot = {\n", 1, true), "forme écrite")
local R2 = select(1, R.Load(dataPath))
check(R.Replace(R2, select(2, R.Load(dataPath))) == R2, "forme canonique après remplissage")

-- confirmation
write(paste, "boss|Barrow Deeps||Sans ID||\n")
run({ "--data", dataPath, "--paste", paste })
code, out = run({ "--data", dataPath, "--confirm", "Barrow Deeps" })
check(code == 1 and out:find("encounterID manquant", 1, true), "confirmation refusée : encounterID manquant")
code = run({ "--data", dataPath, "--confirm", "Hyjal Summit" })
_, d2 = assert(R.Load(dataPath))
check(code == 0 and not d2["Hyjal Summit"].provisional and d2["Barrow Deeps"].provisional, "Hyjal confirmé, Barrow Deeps reste provisoire")
-- raid confirmé : un autre numéro d'instance est signalé, pas appliqué
write(svPath, [[
DropamineDB = { x = { hunt = { encounters = {
  { at = 10, id = 9101, name = "Rage Winterchill", inst = "Hyjal Summit", kind = "raid", map = 6000 },
} } } }
]])
code, out = run({ "--data", dataPath, "--sv", svPath })
check(out:find("rien changé", 1, true) and select(2, R.Load(dataPath))["Hyjal Summit"].instanceID == 5555, "raid confirmé : instanceID différent signalé")
code, out = run({ "--data", dataPath, "--bidon" })
check(code == 1, "option inconnue")
-- champ inconnu dans la table : refusé plutôt que perdu
write(paste, (read(dataPath):gsub("instanceID = 5555", "instanceID = 5555, oups = true", 1)))
check(not R.Load(paste), "champ inconnu refusé")

------------------------------------------------------------------------------
-- 3. l'addon lit ces données : ID, nom anglais ou français, instance
------------------------------------------------------------------------------
local handlers, clock = {}, 5000000
_G.time = function() return clock end
_G.UnitName = function() return "Ray" end
_G.GetGuildInfo = function() return "G" end
_G.GetNumGroupMembers = function() return 10 end
local where = { "Sommet d'Hyjal", "raid", 5555 }
_G.GetInstanceInfo = function() return where[1], where[2], 9, "", 10, 0, false, where[3] end
local store = { hunt = { items = {}, kills = {}, log = {} } }
local toasts = {}
local ns = { db = { ui = {} }, N = tonumber, Print = function() end, CharDB = function() return store end, SlashExt = {}, HelpExt = {},
  Opt = function() return true end, Fold = function(x) return tostring(x):lower() end,
  L = setmetatable({}, { __index = function(_, k) return k end }),
  Progress = { Toast = function(title) toasts[#toasts + 1] = title end },
  On = function(e, f) handlers[e] = handlers[e] or {} table.insert(handlers[e], f) return true end,
  LOCALE_OF = { en = "enUS", fr = "frFR" }, LangCode = function() return "fr" end }
local function fire(e, ...) for _, f in ipairs(handlers[e] or {}) do f(e, ...) end end
assert(loadfile(dataPath))("Dropamine", ns)
assert(loadfile("Hunt.lua"))("Dropamine", ns)
assert(loadfile("RaidKills.lua"))("Dropamine", ns)
local H = ns.Hunt
check(H.LocBoss("Rage Winterchill") == "Furie-Hiver" and H.LocBoss("Anetheron") == "Anetheron", "nom du boss dans la langue de l'addon")
fire("ENCOUNTER_END", 9101, "Furie-Hiver", 9, 10, 1)
check(store.hunt.raidKills["Hyjal Summit|Rage Winterchill"] == 1 and toasts[#toasts] == "Premier kill : Furie-Hiver", "kill par encounterID")
clock = clock + 900
fire("BOSS_KILL", nil, "Furie-Hiver")
check(store.hunt.raidKills["Hyjal Summit|Rage Winterchill"] == 2, "kill reconnu par le nom français, sans ID")
clock = clock + 900
fire("BOSS_KILL", nil, "Rage Winterchill")
check(store.hunt.raidKills["Hyjal Summit|Rage Winterchill"] == 3, "… ou par le nom anglais")
clock = clock + 900
fire("ENCOUNTER_END", 9999, "Boss Inconnu", 9, 10, 1)
check(store.hunt.raidKills["Hyjal Summit|#9999"] == 1, "ID inconnu : compté sous son numéro")
check(#store.hunt.rk == 2 and store.hunt.rk[1].e == 9101 and store.hunt.rk[2].e == 9999, "ligne rk : l'encounterID du jeu, rien sans ID")

for _, p in ipairs({ dataPath, svPath, svFr, paste }) do os.remove(p) end
if fail > 0 then print(fail .. " échec(s)") os.exit(1) end
print("raids_data : OK")
