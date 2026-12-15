-- GazetteProvider.lua : seulement des données ; Dropamine marche avec ou sans Addon Gazette ; le fichier suit CHANGELOG.md
local bad = 0
local function check(c, m) if not c then bad = bad + 1 print("ÉCHEC :\t" .. m) end end
local function load(env) local f = assert(loadfile("GazetteProvider.lua", "t", env)) return f("Dropamine") end
local function mk(extra) local e = setmetatable({ type = type, pairs = pairs, ipairs = ipairs, math = math, table = table }, { __index = function(_, k) if k == "AddonGazette" or k == "AddonGazettePendingV1" or k == "C_AddOns" then return nil end error("global lue : " .. tostring(k)) end }) e._G = e for k, v in pairs(extra or {}) do e[k] = v end return e end

-- 1) Gazette installé et actif : un enregistrement, fournisseur complet
local got
local env = mk({ C_AddOns = { DoesAddOnExist = function() return true end, GetAddOnEnableState = function() return 2 end } })
env.AddonGazette = { apiVersion = 1, apiMinorVersion = 1, Register = function(name, p) got = { name = name, p = p } return true end }
load(env)
check(got and got.name == "Dropamine", "enregistré sous le nom du dossier")
local p = got and got.p or {}
check(p.schemaVersion == 1.1 and type(p.getReleases) == "function", "fournisseur 1.1")
local toc = assert(io.open("Dropamine.toc", "rb")):read("*a")
local v = toc:match("## Version: ([%d%.]+)")
local a, b, c = v:match("(%d+)%.(%d+)%.(%d+)")
check(p.currentVersion == v and p.currentReleaseId == a * 1000000 + b * 1000 + c, "version installée = celle du .toc (" .. tostring(p.currentVersion) .. " / " .. v .. ")")
local all = p.getReleases(nil)
check(#all >= 10, "historique fourni (" .. #all .. ")")
local ids, okShape = {}, true
for i, r in ipairs(all) do
  if type(r.id) ~= "number" or ids[r.id] or (i > 1 and r.id <= all[i - 1].id) then okShape = false end
  ids[r.id] = true
  if type(r.version) ~= "string" or #r.version > 80 or (r.headline and #r.headline > 240) or #r.changes < 1 or #r.changes > 192 then okShape = false end
  for _, ch in ipairs(r.changes) do
    if not ({ added = 1, changed = 1, fixed = 1, deprecated = 1, removed = 1, security = 1, important = 1 })[ch.type] or type(ch.text) ~= "string" or ch.text == "" or #ch.text > 2048 or ch.text:find("[%c|]") then okShape = false end
  end
end
check(okShape, "versions, ids croissants, types permis, textes d'une ligne sans | ni caractère de contrôle")
check(#p.getReleases(all[#all - 1].id) == 1, "getReleases(après) ne renvoie que les plus récentes")
check(#p.yankedIds == 0, "aucune version retirée")

-- 2) Gazette absent : rien d'enregistré, rien de cassé, aucune globale écrite
local e2 = mk({ C_AddOns = { DoesAddOnExist = function() return false end } })
local ok2 = pcall(load, e2)
check(ok2 and rawget(e2, "AddonGazettePendingV1") == nil, "Gazette absent : retour sans rien faire")
-- 3) Ancien client sans C_AddOns, Gazette pas encore chargé : file d'attente, une seule entrée, sans écraser l'existante
local e3 = mk()
local e3q = {} e3.AddonGazettePendingV1 = e3q
load(e3)
check(#e3q == 1 and e3q[1][1] == "Dropamine" and e3q[1][2].schemaVersion == 1.1, "file d'attente de Gazette : une entrée ajoutée")
-- 4) Gazette d'une autre version majeure : ignoré sans erreur
local e4 = mk({ C_AddOns = { DoesAddOnExist = function() return true end, GetAddOnEnableState = function() return 2 end } })
e4.AddonGazette = { apiVersion = 2, Register = function() error("ne doit pas être appelé") end }
check(pcall(load, e4), "autre version majeure de Gazette : ignorée")
-- 5) Gazette désactivé
local e5 = mk({ C_AddOns = { DoesAddOnExist = function() return true end, GetAddOnEnableState = function() return 0 end } })
check(pcall(load, e5) and rawget(e5, "AddonGazettePendingV1") == nil, "Gazette désactivé : rien")
-- 6) le fichier est à jour avec CHANGELOG.md
local before = assert(io.open("GazetteProvider.lua", "rb")):read("*a")
local fh = assert(io.popen("node tests/gazette_provider_gen.js 2>&1")) fh:read("*a") fh:close()
local after = assert(io.open("GazetteProvider.lua", "rb")):read("*a")
check(before == after, "GazetteProvider.lua correspond à CHANGELOG.md (relancer node tests/gazette_provider_gen.js)")
-- 7) listé une fois dans le .toc
local n = select(2, toc:gsub("\nGazetteProvider%.lua%s", "\n"))
check(n == 1, "GazetteProvider.lua listé une fois dans le .toc")
print(bad == 0 and "OK : GazetteProvider — données seules, avec ou sans Gazette, à jour" or (bad .. " échec(s)"))
os.exit(bad == 0 and 0 or 1)
