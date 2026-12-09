-- Remplit Data/Raids.lua à partir des premiers kills de raid (ouverture des raids de Forever, décembre 2026).
-- Rien n'est deviné : le script ne range que ce que le jeu, le serveur ou le Codex ont donné.
--
-- Usage, depuis la racine de l'addon :
--   lua docs/dev/raids_fill.lua --status                        état de chaque raid et ce qui manque
--   lua docs/dev/raids_fill.lua --sv <Dropamine.lua> [--lang frFR]   combats vus par le jeu (SavedVariables, 20 derniers)
--   lua docs/dev/raids_fill.lua --paste <fichier> [--lang frFR]      lignes de /drop boss collées, ou lignes raid| boss| loot|
--   lua docs/dev/raids_fill.lua --confirm "Barrow Deeps"        retire « provisional » une fois le raid complet
--   --dry : montre ce qui changerait sans écrire ; --data <fichier> : autre fichier que Data/Raids.lua
-- Détail et formats : docs/dev/RAIDS-OUVERTURE.md
local M = {}

local BEGIN_MARK, END_MARK = "-- BEGIN RAID-DATA", "-- END RAID-DATA"
local RAID_ORDER = { "Onyxia's Lair", "Barrow Deeps", "Hyjal Summit" }
local RAID_KEYS = { level = true, raid = true, provisional = true, instanceID = true, bosses = true }
local BOSS_KEYS = { name = true, npcID = true, encounterID = true, names = true, needsEN = true, loot = true }
local LOOT_KEYS = { log = true, faction = true }

------------------------------------------------------------------------------
-- Lecture de Data/Raids.lua et vérification du format
------------------------------------------------------------------------------
local function readFile(path)
  local f, err = io.open(path, "rb")
  if not f then return nil, err end
  local s = f:read("*a")
  f:close()
  return s
end

local function check(data)
  for rname, r in pairs(data) do
    for k in pairs(r) do if not RAID_KEYS[k] then error(rname .. " : champ inconnu « " .. tostring(k) .. " »", 0) end end
    for _, b in ipairs(r.bosses or {}) do
      for k in pairs(b) do if not BOSS_KEYS[k] then error(rname .. " / " .. tostring(b.name) .. " : champ inconnu « " .. tostring(k) .. " »", 0) end end
      for _, it in ipairs(b.loot or {}) do
        for k in pairs(it) do
          if type(k) ~= "number" and not LOOT_KEYS[k] then error(rname .. " / " .. tostring(b.name) .. " : objet, champ inconnu « " .. tostring(k) .. " »", 0) end
        end
      end
    end
  end
end

function M.Load(path)
  local text, err = readFile(path)
  if not text then return nil, err end
  local ns = {}
  local chunk, lerr = load(text, "@" .. path, "t")
  if not chunk then return nil, lerr end
  local ok, rerr = pcall(chunk, "Dropamine", ns)
  if not ok then return nil, rerr end
  if type(ns.RaidData) ~= "table" then return nil, "ns.RaidData absent de " .. path end
  local okc, cerr = pcall(check, ns.RaidData)
  if not okc then return nil, cerr end
  for _, r in pairs(ns.RaidData) do r.bosses = r.bosses or {} end
  return text, ns.RaidData, ns.RaidNames or {}
end

------------------------------------------------------------------------------
-- Écriture : le bloc entre les deux marqueurs, toujours dans la même forme
------------------------------------------------------------------------------
local function q(s)
  return '"' .. (tostring(s):gsub('[\\"]', "\\%0"):gsub("\n", "\\n")) .. '"'
end

local function sortedKeys(t)
  local out = {}
  for k in pairs(t) do out[#out + 1] = k end
  table.sort(out)
  return out
end

local function raidOrder(data)
  local out, seen = {}, {}
  for _, k in ipairs(RAID_ORDER) do if data[k] then out[#out + 1] = k seen[k] = true end end
  for _, k in ipairs(sortedKeys(data)) do if not seen[k] then out[#out + 1] = k end end
  return out
end

function M.Serialize(data)
  local L = { "ns.RaidData = {" }
  for _, rname in ipairs(raidOrder(data)) do
    local r = data[rname]
    local head = "  [" .. q(rname) .. "] = { level = " .. q(r.level or "60") .. ", raid = true"
    if r.provisional then head = head .. ", provisional = true" end
    if r.instanceID then head = head .. ", instanceID = " .. r.instanceID end
    if #r.bosses == 0 then
      L[#L + 1] = head .. ", bosses = {} },"
    else
      L[#L + 1] = head .. ","
      L[#L + 1] = "    bosses = {"
      for _, b in ipairs(r.bosses) do
        local line = "      { name = " .. q(b.name)
        if b.npcID then line = line .. ", npcID = " .. b.npcID end
        if b.encounterID then line = line .. ", encounterID = " .. b.encounterID end
        if b.names and next(b.names) then
          local parts = {}
          for _, k in ipairs(sortedKeys(b.names)) do parts[#parts + 1] = k .. " = " .. q(b.names[k]) end
          line = line .. ", names = { " .. table.concat(parts, ", ") .. " }"
        end
        if b.needsEN then line = line .. ", needsEN = true" end
        if #(b.loot or {}) == 0 then
          L[#L + 1] = line .. ", loot = {} },"
        else
          L[#L + 1] = line .. ", loot = {"
          for _, it in ipairs(b.loot) do
            local s = "        { " .. it[1] .. ", " .. q(it[2]) .. ", " .. q(it[3]) .. ", " .. (it[4] or 1)
            if it.log then s = s .. ", log = true" end
            if it.faction then s = s .. ", faction = " .. q(it.faction) end
            L[#L + 1] = s .. " },"
          end
          L[#L + 1] = "      } },"
        end
      end
      L[#L + 1] = "    } },"
    end
  end
  L[#L + 1] = "}"
  return table.concat(L, "\n")
end

function M.Replace(text, data)
  local a = text:find(BEGIN_MARK, 1, true)
  local b, e = text:find(END_MARK, 1, true)
  if not (a and b and b > a) then error("marqueurs " .. BEGIN_MARK .. " / " .. END_MARK .. " absents", 0) end
  local lineEnd = text:find("\n", a, true)
  return text:sub(1, lineEnd) .. M.Serialize(data) .. "\n" .. text:sub(b)
end

------------------------------------------------------------------------------
-- Rangement des observations
------------------------------------------------------------------------------
local function lower(s) return tostring(s or ""):lower() end

local function sameName(b, n)
  if not n or n == "" then return false end
  n = lower(n)
  if lower(b.name) == n then return true end
  for _, v in pairs(b.names or {}) do if lower(v) == n then return true end end
  return false
end

-- le raid d'après le nom donné par le client (anglais, ou une langue de ns.RaidNames)
function M.ResolveRaid(data, names, inst)
  if data[inst] then return data[inst], inst end
  local want = lower(inst)
  for rname in pairs(data) do
    if lower(rname) == want then return data[rname], rname end
    for _, n in pairs(names[rname] or {}) do if lower(n) == want then return data[rname], rname end end
  end
  return nil
end

local function findBoss(r, id, ...)
  if id then
    for _, b in ipairs(r.bosses) do if b.encounterID == id then return b end end
  end
  for _, b in ipairs(r.bosses) do
    if not (id and b.encounterID and b.encounterID ~= id) then
      for _, n in ipairs({ ... }) do if sameName(b, n) then return b end end
    end
  end
  return nil
end

local function setOrder(r, b, pos)
  pos = tonumber(pos)
  if not pos then return false end
  local from
  for i, x in ipairs(r.bosses) do if x == b then from = i end end
  pos = math.max(1, math.min(pos, #r.bosses))
  if from == pos then return false end
  table.remove(r.bosses, from)
  table.insert(r.bosses, pos, b)
  return true
end

local function setName(b, lang, name, log, where)
  if not name or name == "" then return end
  if lang == "enUS" then
    if b.name ~= name and b.needsEN then
      log("~ " .. where .. " : nom anglais « " .. name .. " » (remplace « " .. b.name .. " »)")
      b.name, b.needsEN = name, nil
    end
  elseif name ~= b.name and (b.names or {})[lang] ~= name then
    b.names = b.names or {}
    b.names[lang] = name
    log("~ " .. where .. " : nom " .. lang .. " « " .. name .. " »")
  end
end

-- un combat vu par le jeu : e = { id, name, inst, map }
function M.Encounter(data, names, e, lang, log)
  local r, rname = M.ResolveRaid(data, names, e.inst or "")
  if not r then log("? raid inconnu « " .. tostring(e.inst) .. " » : à ajouter à la main (ligne raid|) avant de relire ce combat") return end
  local map = tonumber(e.map)
  if map and map > 0 then
    if not r.instanceID then r.instanceID = map log("+ " .. rname .. " : instanceID " .. map)
    elseif r.instanceID ~= map then
      if r.provisional then   -- tant que le raid est provisoire, le numéro vu en jeu fait foi
        log("~ " .. rname .. " : instanceID " .. map .. " vu en jeu (remplace " .. r.instanceID .. ", provisoire)")
        r.instanceID = map
      else
        log("! " .. rname .. " : instanceID " .. r.instanceID .. " dans la table, " .. map .. " vu en jeu (rien changé)")
      end
    end
  end
  local id = tonumber(e.id)
  local b = findBoss(r, id, e.name)
  if b then
    if id and not b.encounterID then b.encounterID = id log("~ " .. rname .. " / " .. b.name .. " : encounterID " .. id) end
    setName(b, lang, e.name, log, rname .. " / " .. b.name)
    return
  end
  for _, x in ipairs(r.bosses) do
    if sameName(x, e.name) then log("! " .. rname .. " : « " .. e.name .. " » existe déjà avec l'ID " .. tostring(x.encounterID) .. ", vu avec " .. tostring(id) .. " : ajouté à part, à vérifier") break end
  end
  b = { name = e.name, encounterID = id, loot = {} }
  if lang ~= "enUS" then b.names, b.needsEN = { [lang] = e.name }, true end
  r.bosses[#r.bosses + 1] = b
  log("+ " .. rname .. " / " .. e.name .. " : encounterID " .. tostring(id) .. (b.needsEN and " (nom anglais à confirmer)" or "") .. ", rang " .. #r.bosses .. " (ordre d'apparition : à vérifier)")
end

------------------------------------------------------------------------------
-- Entrées
------------------------------------------------------------------------------
-- SavedVariables : tous les « encounters » des personnages, du plus ancien au plus récent
function M.FromSavedVariables(path)
  local env = {}
  local chunk, err = loadfile(path, "t", env)
  if not chunk then return nil, err end
  local ok, rerr = pcall(chunk)
  if not ok then return nil, rerr end
  local out, seen = {}, {}
  local function walk(t, depth)
    if type(t) ~= "table" or depth > 9 or seen[t] then return end
    seen[t] = true
    if type(t.encounters) == "table" then
      for _, e in ipairs(t.encounters) do
        if type(e) == "table" and e.kind == "raid" and e.id and e.inst then out[#out + 1] = e end
      end
    end
    for _, v in pairs(t) do walk(v, depth + 1) end
  end
  for _, v in pairs(env) do walk(v, 0) end
  table.sort(out, function(a, b) return (tonumber(a.at) or 0) < (tonumber(b.at) or 0) end)
  return out
end

-- une ligne de /drop boss : « ENCOUNTER_END #1084 Onyxia · Onyxia's Lair (raid 249) · compté : … »
function M.ParseDropBoss(line)
  line = line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  local ev, id, name, inst, kind, map = line:match("(%u+_%u+) #(%d+) (.-) · (.-) %((%w+) (%-?%d+)%)")
  if not ev or kind ~= "raid" then return nil end
  return { id = tonumber(id), name = name, inst = inst, map = tonumber(map) }
end

local function split(line)
  local out = {}
  for field in (line .. "|"):gmatch("(.-)|") do out[#out + 1] = (field:gsub("^%s+", ""):gsub("%s+$", "")) end
  return out
end

-- lignes de rapport :
--   raid|<raid en anglais>|<instanceID>
--   boss|<raid>|<encounterID ou vide>|<nom anglais>|<nom dans la langue --lang ou vide>|<rang ou vide>
--   loot|<raid>|<encounterID ou nom anglais du boss>|<objet>|<nom anglais>|<emplacement>|<qualité>|<log>|<faction>
function M.Record(data, names, fields, lang, log)
  local kind = fields[1]
  local r, rname = M.ResolveRaid(data, names, fields[2] or "")
  if not r then log("? " .. kind .. "| : raid inconnu « " .. tostring(fields[2]) .. " »") return end
  if kind == "raid" then
    local id = tonumber(fields[3])
    if id and r.instanceID ~= id then
      log((r.instanceID and "~ " or "+ ") .. rname .. " : instanceID " .. id)
      r.instanceID = id
    end
  elseif kind == "boss" then
    local id, en, loc, pos = tonumber(fields[3]), fields[4], fields[5], fields[6]
    if not en or en == "" then log("? boss| sans nom anglais : ligne ignorée") return end
    local b = findBoss(r, id, en, loc)
    if b then
      if id and not b.encounterID then b.encounterID = id log("~ " .. rname .. " / " .. b.name .. " : encounterID " .. id) end
      if b.needsEN then b.name, b.needsEN = en, nil log("~ " .. rname .. " / " .. en .. " : nom anglais confirmé") end
    else
      b = { name = en, encounterID = id, loot = {} }
      r.bosses[#r.bosses + 1] = b
      log("+ " .. rname .. " / " .. en .. (id and (" : encounterID " .. id) or " : sans encounterID pour l'instant") .. ", rang " .. #r.bosses)
    end
    if loc and loc ~= "" then setName(b, lang ~= "enUS" and lang or "frFR", loc, log, rname .. " / " .. b.name) end
    if setOrder(r, b, pos) then log("~ " .. rname .. " / " .. b.name .. " : rang " .. pos) end
  elseif kind == "loot" then
    local key, itemId, name, slot, quality = fields[3], tonumber(fields[4]), fields[5], fields[6], tonumber(fields[7])
    local b = findBoss(r, tonumber(key), key)
    if not b then log("? loot| : boss « " .. tostring(key) .. " » inconnu dans " .. rname) return end
    if not (itemId and name and name ~= "" and slot and slot ~= "") then log("? loot| incomplet : " .. table.concat(fields, "|")) return end
    local item = { itemId, name, slot, quality or 4 }
    for i = 8, #fields do
      if fields[i] == "log" then item.log = true
      elseif fields[i] ~= "" then item.faction = fields[i] end
    end
    for i, old in ipairs(b.loot) do
      if old[1] == itemId and old.faction == item.faction then
        local same = old[2] == name and old[3] == slot and old[4] == item[4] and old.log == item.log
        if not same then b.loot[i] = item log("~ " .. rname .. " / " .. b.name .. " : objet " .. itemId .. " mis à jour") end
        return
      end
    end
    b.loot[#b.loot + 1] = item
    log("+ " .. rname .. " / " .. b.name .. " : objet " .. itemId .. " " .. name)
  end
end

function M.FromPaste(data, names, path, lang, log)
  local text, err = readFile(path)
  if not text then return nil, err end
  for line in (text .. "\n"):gmatch("(.-)\r?\n") do
    local trimmed = line:gsub("^%s+", "")
    if trimmed ~= "" and trimmed:sub(1, 1) ~= "#" then
      local head = trimmed:match("^(%a+)|")
      if head == "raid" or head == "boss" or head == "loot" then
        M.Record(data, names, split(trimmed), lang, log)
      else
        local e = M.ParseDropBoss(trimmed)
        if e then M.Encounter(data, names, e, lang, log) else log("- ligne ignorée : " .. trimmed:sub(1, 70)) end
      end
    end
  end
  return true
end

------------------------------------------------------------------------------
-- État et confirmation
------------------------------------------------------------------------------
function M.Problems(r, rname)
  local p = {}
  if not r.instanceID then p[#p + 1] = "instanceID manquant" end
  if #r.bosses == 0 then p[#p + 1] = "aucun boss" end
  for i, b in ipairs(r.bosses) do
    if not b.encounterID then p[#p + 1] = "boss " .. i .. " « " .. b.name .. " » : encounterID manquant" end
    if b.needsEN then p[#p + 1] = "boss " .. i .. " « " .. b.name .. " » : nom anglais à confirmer" end
    if #(b.loot or {}) == 0 then p[#p + 1] = "boss " .. i .. " « " .. b.name .. " » : butin vide" end
  end
  return p
end

function M.Status(data, out)
  for _, rname in ipairs(raidOrder(data)) do
    local r = data[rname]
    local p = M.Problems(r, rname)
    out(string.format("%s : %s, instanceID %s, %d boss", rname, r.provisional and "provisoire" or "confirmé", tostring(r.instanceID or "?"), #r.bosses))
    for _, line in ipairs(p) do out("    - " .. line) end
  end
end

function M.Confirm(data, rname, log)
  local r = M.ResolveRaid(data, {}, rname)
  if not r then return nil, "raid inconnu : " .. rname end
  local problems = {}
  for _, line in ipairs(M.Problems(r, rname)) do
    if not line:find("butin vide", 1, true) then problems[#problems + 1] = line end   -- un boss sans objet de classe reste possible
  end
  if #problems > 0 then return nil, rname .. " : " .. table.concat(problems, " ; ") end
  r.provisional = nil
  log("~ " .. rname .. " : confirmé (provisional retiré)")
  return true
end

------------------------------------------------------------------------------
-- Ligne de commande
------------------------------------------------------------------------------
function M.Main(argv, out)
  out = out or print
  local opt = { data = "Data/Raids.lua", lang = "enUS" }
  local i = 1
  while i <= #argv do
    local a = argv[i]
    if a == "--dry" or a == "--status" then opt[a:sub(3)] = true
    elseif a == "--data" or a == "--sv" or a == "--paste" or a == "--lang" or a == "--confirm" then i = i + 1 opt[a:sub(3)] = argv[i]
    else out("option inconnue : " .. a) return 1 end
    i = i + 1
  end
  local text, data, names = M.Load(opt.data)
  if not text then out("lecture impossible : " .. tostring(data)) return 1 end
  local changes = {}
  local function log(m) changes[#changes + 1] = m out(m) end
  if opt.sv then
    local list, err = M.FromSavedVariables(opt.sv)
    if not list then out("SavedVariables illisible : " .. tostring(err)) return 1 end
    if #list == 0 then out("aucun combat de raid dans " .. opt.sv) end
    for _, e in ipairs(list) do M.Encounter(data, names, e, opt.lang, log) end
  end
  if opt.paste then
    local ok, err = M.FromPaste(data, names, opt.paste, opt.lang, log)
    if not ok then out("fichier illisible : " .. tostring(err)) return 1 end
  end
  if opt.confirm then
    local ok, err = M.Confirm(data, opt.confirm, log)
    if not ok then out("NON CONFIRMÉ : " .. err) return 1 end
  end
  local new = M.Replace(text, data)
  if new == text then
    out("rien à changer")
  elseif opt.dry then
    out("(--dry : rien écrit)")
  else
    local f = assert(io.open(opt.data, "wb"))
    f:write(new)
    f:close()
    out("écrit : " .. opt.data)
  end
  if opt.status or not (opt.sv or opt.paste or opt.confirm) then out("") M.Status(data, out) end
  return 0
end

if arg and arg[0] and arg[0]:find("raids_fill%.lua$") then os.exit(M.Main(arg)) end
return M
