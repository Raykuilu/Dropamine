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

local function N(v) return (ns.N and ns.N(v)) or tonumber(v) or 0 end
local function Plain(v) if v == nil or (ns.IsSecret and ns.IsSecret(v)) then return nil end return v end
local function Now() return (type(_G.time) == "function" and _G.time()) or os.time() end
local function Fold(s) return (ns.Fold and ns.Fold(tostring(s or ""))) or tostring(s or ""):lower() end

local function Store()
  local H = ns.Hunt
  local s = H and H.Store and H.Store()
  if not s then return nil end
  for _, k in ipairs({ "raidKills", "countedAt", "eventAt", "bossNames", "encounters" }) do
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
  for _, n in ipairs({ dname, ns.Hunt.LocDungeon(dname) }) do
    local f = Fold(n)
    if f ~= "" and (f == h or f:find(h, 1, true) or h:find(f, 1, true)) then return true end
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
            or (want and (Fold(b.name) == want or Fold(H.LocBoss(b.name)) == want)) then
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

function RK.OnEncounter(event, encounterID, name, success)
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
  if now - N(s.countedAt[key]) < PAIR then return end
  Count(s, key, dungeon, name or ns.Hunt.LocBoss(boss), raid, now)
end

if ns.On then
  ns.On("ENCOUNTER_END", function(event, id, name, _, _, success)
    pcall(RK.OnEncounter, event, id, name, Plain(success) == 1 or Plain(success) == true)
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
