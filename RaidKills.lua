-- Dropamine 3.16.0 : morts de boss comptées sur les événements de combat du jeu (ENCOUNTER_END / BOSS_KILL),
-- le butin vu au chat seulement en secours. En raid : toast au premier kill puis à des paliers, comptés par
-- personnage à partir de cette version. /drop boss : ce que le jeu a envoyé (pour vérifier, et pour compléter
-- les raids après leur ouverture).
local ADDON, ns = ...
local Tr = ns.L

ns.RaidKills = {}
local RK = ns.RaidKills

local PAIR = 60                      -- les deux événements d'un même combat, ou le butin arrivé juste avant
local QUIET_LOOT = { raid = 7200, party = 1800 }   -- après un événement, le butin de ce boss ne recompte pas
local KEEP = 20                      -- combats gardés pour /drop boss
local KEEP_KILLS, KEEP_LOOT = 50, 100   -- 3.16.1 : kills (en plus du premier de chaque boss) et butin envoyés au site
local LOOT_WINDOW = 4 * 3600            -- un butin appartient au dernier boss tué dans ce raid depuis moins de 4 h

local function N(v) return (ns.N and ns.N(v)) or tonumber(v) or 0 end
local function Plain(v) if v == nil or (ns.IsSecret and ns.IsSecret(v)) then return nil end return v end
local function Now() return (type(_G.time) == "function" and _G.time()) or os.time() end
local function Fold(s) return (ns.Fold and ns.Fold(tostring(s or ""))) or tostring(s or ""):lower() end

local function Store()
  local H = ns.Hunt
  local s = H and H.Store and H.Store()
  if not s then return nil end
  for _, k in ipairs({ "raidKills", "countedAt", "eventAt", "bossNames", "encounters", "rk", "rl" }) do
    s[k] = type(s[k]) == "table" and s[k] or {}
  end
  return s
end

function RK.IsMilestone(n)
  return n == 1 or n == 10 or n == 25 or n == 50 or (n >= 100 and n % 50 == 0)
end

local function Toast(name, n, dungeon, key)
  local P = ns.Progress
  if not (P and P.Toast) then return end
  local H = ns.Hunt
  local title = n == 1 and string.format(Tr["Premier kill : %s"], name) or string.format(Tr["%s : %d kills"], name, n)
  -- « achievement » : reste visible en mode calme « réduit » dans l'instance
  pcall(P.Toast, title, H.LocDungeon(dungeon), { kind = "achievement", variant = "gold" }, "raidkill-" .. key, true)
end

local function Count(s, key, dungeon, name, raid, now)
  s.kills[key] = N(s.kills[key]) + 1
  s.countedAt[key] = now
  if raid then
    local n = N(s.raidKills[key]) + 1
    s.raidKills[key] = n
    if RK.IsMilestone(n) then Toast(name, n, dungeon, key) end
  end
  local PU = ns.ProgressUI
  if PU and PU.RequestRefresh then pcall(PU.RequestRefresh) end
end

-- Appelé par la chasse quand un objet d'un boss précis tombe (au plus une fois par fenêtre de butin).
function RK.FromLoot(dungeon, boss)
  local s, H = Store(), ns.Hunt
  if not (s and dungeon and boss) then return false end
  local key = dungeon .. "|" .. tostring(boss)
  local raid = H.IsRaid(dungeon)
  local now = Now()
  if now - N(s.eventAt[key]) < QUIET_LOOT[raid and "raid" or "party"] then return false end
  Count(s, key, dungeon, H.LocBoss(boss), raid, now)
  return true
end

local function Clean(v)
  local HS = ns.Hiscores
  if HS and HS.clean then return HS.clean(v) end
  return (tostring(v or ""):gsub("[|;:,=~%.%c]", " "))
end
local function GuildNow()
  if type(_G.GetGuildInfo) ~= "function" then return "" end
  local ok, g = pcall(_G.GetGuildInfo, "player")
  return (ok and Plain(g)) and Clean(g) or ""
end

-- 3.16.1 : un enregistrement par kill de raid, pour la ligne du site : numéro du combat, difficulté, heure UTC,
-- taille du groupe, guilde au moment du kill. On garde le premier kill de chaque boss et les 50 derniers.
function RK.Record(s, encounterID, diff, size, now)
  local first = true
  for _, r in ipairs(s.rk) do if r.e == encounterID then first = false break end end
  s.rk[#s.rk + 1] = { e = encounterID, d = diff, t = now, n = size, g = GuildNow(), f = first or nil }
  local extra = 0
  for _, r in ipairs(s.rk) do if not r.f then extra = extra + 1 end end
  for i = 1, #s.rk do
    if extra <= KEEP_KILLS then break end
    if not s.rk[i].f then table.remove(s.rk, i) extra = extra - 1 break end
  end
end

-- butin reçu par le joueur en raid (rare ou mieux) : objet, boss tué en dernier dans ce raid, heure
function RK.OnMyLoot(id, quality, itemName)
  local s = Store()
  local here, kind, mapId = nil, nil, nil
  if type(_G.GetInstanceInfo) == "function" then
    local ok, name, k, _, _, _, _, _, iid = pcall(_G.GetInstanceInfo)
    if ok then here, kind, mapId = Plain(name), Plain(k), Plain(iid) end
  end
  if not (s and kind == "raid" and id and (tonumber(quality) or 0) >= 3) then return end
  -- 3.16.2 : objet hors liste : il entre dans « Divers » du raid (nom anglais de la table, sinon celui du jeu)
  local H = ns.Hunt
  if H and H.AddRaidExtra then
    local d, _, home = RK.Resolve(nil, nil, here, mapId)
    pcall(H.AddRaidExtra, d or home or here, id, itemName)
  end
  local now = Now()
  local last = s.lastRaid
  local enc = (last and last.inst == here and now - N(last.t) < LOOT_WINDOW) and last.e or 0
  s.rl[#s.rl + 1] = { i = id, e = enc, t = now }
  while #s.rl > KEEP_LOOT do table.remove(s.rl, 1) end
end

-- champs de la ligne Hiscores : rk=enc~difficulté~heure~taille~guilde,… (guilde vide = celle de la ligne) ; rl=objet~enc~heure,…
function RK.Export()
  local s = Store()
  if not s or (#s.rk == 0 and #s.rl == 0) then return nil end
  local mine = GuildNow()
  local rk, rl = {}, {}
  for _, r in ipairs(s.rk) do
    rk[#rk + 1] = string.format("%d~%d~%d~%d~%s", N(r.e), N(r.d), N(r.t), N(r.n), (r.g and r.g ~= mine) and r.g or "")
  end
  for _, r in ipairs(s.rl) do rl[#rl + 1] = string.format("%d~%d~%d", N(r.i), N(r.e), N(r.t)) end
  local f = {}
  if #rk > 0 then f[#f + 1] = "rk=" .. table.concat(rk, ",") end
  if #rl > 0 then f[#f + 1] = "rl=" .. table.concat(rl, ",") end
  return f, #rk, #rl
end

local function Instance()
  if type(_G.GetInstanceInfo) ~= "function" then return nil end
  local ok, name, kind, _, _, _, _, _, id = pcall(_G.GetInstanceInfo)
  if not ok then return nil end
  kind = Plain(kind)
  if kind ~= "party" and kind ~= "raid" then return nil end
  return Plain(name), kind, Plain(id)
end

local function SameDungeon(dname, here)
  local h = Fold(here)
  if h == "" then return false end
  local all = { dname, ns.Hunt.LocDungeon(dname) }
  for _, n in pairs(ns.RaidNames and ns.RaidNames[dname] or {}) do all[#all + 1] = n end   -- 3.16.3 : le nom du client, quelle que soit la langue de l'addon
  for _, n in ipairs(all) do
    local f = Fold(n)
    if f ~= "" and (f == h or f:find(h, 1, true) or h:find(f, 1, true)) then return true end
  end
  return false
end

-- 3.21.0 : le nom reçu est celui du boss en anglais, dans la langue de l'addon, ou dans une des langues de la table (names)
local function NamedLike(b, want)
  if Fold(b.name) == want or Fold(ns.Hunt.LocBoss(b.name)) == want then return true end
  for _, n in pairs(type(b.names) == "table" and b.names or {}) do
    if Fold(n) == want then return true end
  end
  return false
end

-- Rend le donjon et le boss (noms anglais de la table) d'un combat, ou nil si on ne le reconnaît pas.
function RK.Resolve(encounterID, name, here, instanceID)
  local H = ns.Hunt
  local db = H and H.DB and H.DB()
  if not db then return nil end
  local want = name and Fold(name)
  local alone, home
  for dname, d in pairs(db) do
    if type(d) == "table" and type(d.bosses) == "table" then
      local byId = instanceID and d.instanceID == instanceID
      if byId or (here and SameDungeon(dname, here)) then
        home = dname
        for _, b in ipairs(d.bosses) do
          if (encounterID and b.encounterID == encounterID)
            or (want and NamedLike(b, want)) then
            return dname, b.name
          end
        end
        -- raid à un seul boss, reconnu par son numéro d'instance : son nom peut être dans une langue inconnue
        if byId and d.raid and #d.bosses == 1 then alone = d.bosses[1].name end
      end
    end
  end
  if alone then return home, alone end
  return nil, nil, home
end

function RK.OnEncounter(event, encounterID, name, success, diff, size)
  local s = Store()
  if not s then return end
  encounterID, name = tonumber(Plain(encounterID) or ""), Plain(name)
  local here, kind, instanceID = Instance()
  local now = Now()
  local entry = { at = now, ev = event, id = encounterID, name = name, inst = here, kind = kind, map = instanceID,
    won = success and true or false }
  s.encounters[#s.encounters + 1] = entry
  while #s.encounters > KEEP do table.remove(s.encounters, 1) end
  if not (success and kind and (encounterID or name)) then return end
  local raid = kind == "raid"
  if raid and encounterID then s.lastRaid = { e = encounterID, inst = here, t = now } end
  local dungeon, boss, home = RK.Resolve(encounterID, name, here, instanceID)
  local key
  if dungeon then
    key = dungeon .. "|" .. tostring(boss)
    -- un boss de raid compté avant d'être décrit dans la table : ses compteurs rejoignent la bonne fiche
    local old = encounterID and (dungeon .. "|#" .. encounterID)
    if old and s.raidKills[old] then
      s.raidKills[key] = N(s.raidKills[key]) + N(s.raidKills[old])
      s.kills[key] = N(s.kills[key]) + N(s.kills[old])
      s.raidKills[old], s.kills[old] = nil, nil
    end
  elseif raid and (home or here) then
    -- boss de raid pas encore décrit (nouveaux raids) : compté et fêté quand même, sous son numéro
    dungeon = home or here
    key = dungeon .. "|#" .. tostring(encounterID or name)
  else
    return
  end
  if name then s.bossNames[key] = name end
  entry.key = key
  s.eventAt[key] = now
  diff, size = tonumber(Plain(diff) or ""), tonumber(Plain(size) or "")
  if raid and encounterID then
    local last = s.rk[#s.rk]
    if now - N(s.countedAt[key]) < PAIR then
      -- le second événement du même combat (ENCOUNTER_END porte la difficulté et la taille) complète l'enregistrement
      if last and last.e == encounterID and now - N(last.t) < PAIR then last.d, last.n = diff or last.d, size or last.n end
      return
    end
    if not diff and type(_G.GetInstanceInfo) == "function" then
      local okI, _, _, d = pcall(_G.GetInstanceInfo)
      diff = okI and tonumber(Plain(d) or "") or nil
    end
  elseif now - N(s.countedAt[key]) < PAIR then return end
  Count(s, key, dungeon, name or ns.Hunt.LocBoss(boss), raid, now)
  if raid and encounterID then
    if not size then
      local ok, n = pcall(_G.GetNumGroupMembers or function() return 1 end)
      size = ok and tonumber(Plain(n) or "") or 1
    end
    RK.Record(s, encounterID, diff or 0, math.max(1, size), now)
  end
end

if ns.On then
  ns.On("ENCOUNTER_END", function(event, id, name, diff, size, success)
    pcall(RK.OnEncounter, event, id, name, Plain(success) == 1 or Plain(success) == true, diff, size)
  end)
  ns.On("BOSS_KILL", function(event, id, name) pcall(RK.OnEncounter, event, id, name, true) end)
end

-- /drop boss : les derniers combats reçus ; /drop boss test : aperçu du toast
ns.SlashExt.boss = function(rest)
  if tostring(rest or ""):match("test") then
    local P = ns.Progress
    if P and P.Toast then
      pcall(P.Toast, string.format(Tr["Premier kill : %s"], ns.Hunt.LocBoss("Onyxia")), ns.Hunt.LocDungeon("Onyxia's Lair"),
        { kind = "achievement", variant = "gold", force = true }, "raidkill-test", true)
    end
    return
  end
  local s = Store()
  if not s or #s.encounters == 0 then ns.Print(Tr["Aucun combat de boss reçu pour l'instant."]) return end
  for i = math.max(1, #s.encounters - 7), #s.encounters do
    local e = s.encounters[i]
    local line = string.format("%s #%s %s · %s (%s %s)", tostring(e.ev), tostring(e.id), tostring(e.name),
      tostring(e.inst), tostring(e.kind), tostring(e.map))
    if not e.won then line = line .. " · " .. Tr["défaite"]
    elseif e.key then line = line .. " · " .. string.format(Tr["compté : %s (%d)"], e.key, N(s.kills[e.key]))
    else line = line .. " · " .. Tr["non compté"] end
    ns.Print(line)
  end
end
