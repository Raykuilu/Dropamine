-- Dropamine 3.22.0 : l'onglet Noël, du 14 décembre (ouverture) au 2 janvier ; les textes annoncent « du 15 décembre ».
-- Offrir un objet utile par courrier à un joueur de sa faction ; l'addon propose un destinataire et prépare le courrier,
-- le joueur pose l'objet et clique lui-même sur Envoyer. Jamais d'argent, jamais de contre-remboursement, jamais d'envoi
-- automatique ni en série (5 courriers préparés par jour au plus).
-- Trouver des joueurs, dans cet ordre : canal Dropamine (annuaire seulement : Forever refuse les messages d'addon sur un
-- canal public, on lit la liste de ses membres puis on les interroge en chuchotement), guilde, groupe, joueur proche.
-- Se montrer aux autres est éteint par défaut (case de l'onglet) ; sans elle on n'envoie aucune fiche et on ne rejoint rien.
-- Ensemble (essai) : un total « vu par ton addon » (jamais celui du serveur), les « lutins du moment » (par ordre d'arrivée,
-- sans rang ni nombre) et une page à part « Top 10 » (par destinataires différents, retirable : NO.TOP_ENABLED). Seuls ceux
-- qui se montrent sont comptés et nommés ; le destinataire n'est jamais annoncé ; un chiffre reçu est borné, jamais cru tel quel.
-- Rien de ce module n'entre dans la ligne d'export du site (Hiscores) : qui offre quoi à qui reste dans ce fichier local.
local ADDON, ns = ...
local Tr = ns.L or setmetatable({}, { __index = function(_, k) return k end })
local NO = {}
ns.Noel = NO

NO.PREFIX = "DropNoel"
NO.CHANNEL = "DropamineNoel"
NO.DAILY_MAX = 5          -- courriers préparés par jour (un jour = date du poste)
NO.KEEP = 60              -- lignes gardées dans le carnet
NO.MAX_CAND = 40          -- joueurs gardés en mémoire
NO.TTL = 1800             -- un joueur non revu depuis 30 minutes est oublié
NO.ASK_EVERY = 45         -- secondes entre deux sondages
NO.REPLY_EVERY = 10       -- secondes entre deux réponses au même joueur (il peut avoir fait /reload et tout oublié)
NO.ROSTER_ASK = 6         -- joueurs du canal interrogés à chaque sondage
NO.TOP_ENABLED = true     -- la page « Top 10 » : false la retire entièrement
NO.ANNOUNCE_WHISPERS = 5  -- joueurs du canal prévenus d'un cadeau, en plus de la guilde et du groupe
NO.PEER_MAX = 200         -- joueurs gardés dans « vus par ton addon »
NO.PEER_DAYS = 30
NO.RECENT = 3 * 86400     -- « du moment » : arrivés depuis 3 jours
NO.ELVES = 6              -- lutins affichés
-- Décision du 14/12 : l'événement ouvre dès le 14 décembre (les textes annoncent « du 15 décembre », la date officielle du jeu) et finit le 2 janvier inclus.
NO.SEASON_START = { month = 12, day = 14 }

local function Now() return (type(_G.time) == "function" and _G.time()) or os.time() end
local function Clock() return (type(_G.GetTime) == "function" and _G.GetTime()) or os.clock() end
local function CI() local c = rawget(_G, "C_ChatInfo") return type(c) == "table" and c or nil end
local function Plain(v) if ns.IsSecret and ns.IsSecret(v) then return nil end return v end

------------------------------------------------------------------------------
-- Noms : sur Forever, UnitName donne le prénom PUIS le nom de famille, et le courrier veut les deux (« Prénom Nom »).
-- Un nom sans nom de famille connu n'est jamais proposé ni écrit. Formes acceptées pour un nom reçu : « Prénom Nom »,
-- « Prénom-Nom », « Prénom Nom-Royaume » ; un prénom seul n'est complété que si un SEUL nom complet de ce prénom est connu
-- (groupe, plaques de nom) : jamais de devinette. On ne coupe plus jamais au premier tiret.
------------------------------------------------------------------------------
local function Fold(v) return (tostring(v):gsub("[%s%-']", ""):lower()) end
local function IsRealm(x)
  if type(x) ~= "string" or x == "" then return false end
  local f = Fold(x)
  for _, fn in ipairs({ "GetRealmName", "GetNormalizedRealmName" }) do
    local g = rawget(_G, fn)
    if type(g) == "function" then
      local ok, r = pcall(g)
      if ok and type(r) == "string" and r ~= "" and Fold(r) == f then return true end
    end
  end
  return false
end
NO.firsts = {}   -- prénom → { [nom complet] = true }, appris des unités vues (groupe, plaques)
function NO.Learn(full)
  local first = type(full) == "string" and full:match("^(%S+) %S")
  if not first then return end
  local set = NO.firsts[first]
  if not set then
    local n = 0
    for _ in pairs(NO.firsts) do n = n + 1 end
    if n >= 300 then NO.firsts = {} end
    set = {}
    NO.firsts[first] = set
  end
  set[full] = true
end
-- « Prénom Nom » ou nil
function NO.Full(name)
  name = Plain(name)
  if type(name) ~= "string" then return nil end
  name = name:gsub("^%s+", ""):gsub("%s+$", "")
  if name == "" or #name > 80 then return nil end
  -- Formes vues sur Forever (TheFishingLog, Core.lua SplitName) : « Prénom Nom-Royaume » (son propre client),
  -- « Prénom-Nom » (message d'addon d'un autre : l'espace devient un tiret, royaume absent) et « Prénom-Nom-Royaume ».
  -- Un nom de personnage n'a jamais de tiret : trois morceaux = le dernier est un royaume (parfois un royaume caché
  -- qui n'est pas le nôtre) ; deux morceaux = royaume si le premier contient déjà l'espace ou si c'est le nôtre.
  local parts = {}
  for p in (name .. "-"):gmatch("([^%-]*)%-") do parts[#parts + 1] = p end
  for _, p in ipairs(parts) do if p == "" then return nil end end
  if #parts > 3 then return nil end
  if #parts == 2 and parts[2]:find(" ", 1, true) then return name:find("^%S+ %S") and name or nil end   -- « Jean-Marc Dupont » : tiret du prénom, rien à retirer
  if #parts == 3 then table.remove(parts)
  elseif #parts == 2 and (parts[1]:find(" ", 1, true) or IsRealm(parts[2])) then table.remove(parts) end
  name = table.concat(parts, " ")
  if name:find(" ", 1, true) then return name:find("^%S+ %S") and name or nil end
  local only, n = nil, 0
  for full in pairs(NO.firsts[name] or {}) do only, n = full, n + 1 end
  if n == 1 then return only end
  return nil
end
-- nom complet d'une unité (UnitName rend le prénom puis le nom de famille)
local function FullUnit(unit)
  if type(_G.UnitName) ~= "function" then return nil end
  local ok, first, last = pcall(_G.UnitName, unit)
  if not ok then return nil end
  first, last = Plain(first), Plain(last)
  if type(first) ~= "string" or first == "" then return nil end
  local full
  if type(last) == "string" and last ~= "" and not IsRealm(last) then full = first .. " " .. last else full = NO.Full(first) end
  if full then NO.Learn(full) end
  return full
end
NO.FullUnit = FullUnit
local function Me() return FullUnit("player") end
NO.Me = Me
-- les membres du groupe, pour reconnaître un prénom seul
function NO.LearnGroup()
  local n = type(_G.GetNumGroupMembers) == "function" and tonumber(_G.GetNumGroupMembers()) or 0
  local raid = type(_G.IsInRaid) == "function" and _G.IsInRaid()
  for i = 1, math.min(n, 40) do FullUnit(raid and ("raid" .. i) or (i == 1 and "player" or ("party" .. (i - 1)))) end
end

------------------------------------------------------------------------------
-- Saison, réglages, carnet
------------------------------------------------------------------------------
function NO.InSeason(t)
  local d = (_G.date or os.date)("*t", t or Now())
  return (d.month == 12 and d.day >= NO.SEASON_START.day)   -- ouverture : voir NO.SEASON_START
    or (d.month == 1 and d.day <= 2)
end
-- année de la fête en cours (janvier appartient à celle de décembre)
function NO.SeasonYear(t)
  local d = (_G.date or os.date)("*t", t or Now())
  return d.month == 1 and d.year - 1 or d.year
end
local function UI() return ns.db and ns.db.ui end
-- plus de mode d'essai pour le joueur (demande du 14/12) : seuls nos tests automatiques forcent l'affichage hors saison
function NO.Test() return ns.noelForce == true end
-- la date n'est relue qu'une fois par minute (les plaques de nom arrivent par dizaines en raid)
function NO.Visible()
  if NO.Test() then return true end
  local now = Clock()
  if not NO._seasonAt or now - NO._seasonAt > 60 or now < NO._seasonAt then
    NO._seasonAt, NO._season = now, NO.InSeason()
    local ui = UI()
    if not NO._season and ui and ui.noelShare == true then NO.EndSeason() end   -- la fête est finie : on se cache, le canal est quitté
  end
  return NO._season
end
-- champ « nl » de la ligne d'export du site (Hiscores.lua) : « nl=<cadeaux>~<joueurs différents> » de CE personnage.
-- Seulement si « Me montrer » est coché avec le texte qui parle du site, pendant la saison. Jamais à qui, de qui, ni quoi.
function NO.ExportField()
  local ui = UI()
  if not (ui and ui.noelShare == true and ui.noelConsent == NO.CONSENT and NO.Visible()) then return nil end
  local g, d = NO.MyCounts()
  g = math.max(0, math.min(math.floor(g), 5 * 20))
  d = math.max(0, math.min(math.floor(d), g))
  return string.format("nl=%d~%d", g, d)
end
-- fin de saison : plus de partage ni de canal ; la saison suivante redemande l'accord du joueur
function NO.EndSeason()
  local ui = UI()
  if ui then ui.noelShare = false end
  NO.Leave()
  NO.cands = {}
  return true
end
function NO.Share() local ui = UI() return ui and ui.noelShare == true or false end
-- le canal met un instant à apparaître : la liste est lue 4 secondes après l'avoir rejoint
function NO.RosterSoon()
  if type(_G.C_Timer) == "table" and type(_G.C_Timer.After) == "function" then _G.C_Timer.After(4, function() pcall(NO.RequestRoster) end) end
end
-- Version du texte de « Me montrer » : la 2 ajoute que le nom et le nombre de cadeaux peuvent paraître sur dropamine.app.
-- Un accord donné avec une version plus ancienne ne vaut pas pour le site : il est remis à « non » à la connexion (voir PLAYER_ENTERING_WORLD).
NO.CONSENT = 2
function NO.SetShare(on)
  local ui = UI()
  if not ui then return false end
  ui.noelShare = on and true or false
  ui.noelConsent = on and NO.CONSENT or nil
  ui.noelYear = on and NO.SeasonYear() or nil
  if on then
    NO.Join()
    NO.RosterSoon()
  else NO.Leave() end
  return true
end

local function Store()
  local c = ns.CharDB and ns.CharDB()
  if not c then return nil end
  local s = c.noel
  if type(s) ~= "table" then s = {} c.noel = s end
  s.sent = type(s.sent) == "table" and s.sent or {}
  s.recv = type(s.recv) == "table" and s.recv or {}
  s.seen = type(s.seen) == "table" and s.seen or {}
  s.mail = type(s.mail) == "table" and s.mail or {}   -- courriers reçus déjà comptés : { s = expéditeur, due = échéance en jours, t = vu le }
  s.me = Me() or s.me   -- nom complet : mes autres personnages me reconnaissent
  -- les essais d'avant la 3.22.0 gardaient le dernier diagnostic : on l'efface (ce personnage, puis les autres, une fois)
  s.diag = nil
  if not NO._diagSwept then
    NO._diagSwept = true
    for _, ch in pairs(ns.db and type(ns.db.chars) == "table" and ns.db.chars or {}) do
      if type(ch) == "table" and type(ch.noel) == "table" then ch.noel.diag = nil end
    end
  end
  return s
end
-- un nouveau Noël : les compteurs repartent de zéro (le carnet, lui, reste)
function NO.NewSeason()
  if not NO.InSeason() then return end
  local s = Store()
  if not s then return end
  local y = NO.SeasonYear()
  if s.year and s.year ~= y then s.gifts, s.to = 0, {} end
  s.year = y
end
local function Today() return (_G.date or os.date)("%Y-%m-%d", Now()) end
function NO.PreparedToday()
  local s = Store()
  if not s or s.day ~= Today() then return 0 end
  return tonumber(s.n) or 0
end
function NO.CanPrepare() return NO.PreparedToday() < NO.DAILY_MAX end
local function CountPrepared()
  local s = Store()
  if not s then return end
  local t = Today()
  if s.day ~= t then s.day, s.n = t, 0 end
  s.n = (tonumber(s.n) or 0) + 1
end
local function Log(list, who, extra)
  local s = Store()
  if not s then return end
  list = s[list]
  list[#list + 1] = { n = who, t = Now(), x = extra }
  while #list > NO.KEEP do table.remove(list, 1) end
end
function NO.Book()
  local s = Store()
  if not s then return 0, 0, {} end
  local last = {}
  for _, e in ipairs(s.sent) do last[#last + 1] = { kind = "sent", n = e.n, t = e.t } end
  for _, e in ipairs(s.recv) do last[#last + 1] = { kind = "recv", n = e.n, t = e.t } end
  table.sort(last, function(a, b) return (a.t or 0) > (b.t or 0) end)
  while #last > 5 do table.remove(last) end
  return #s.sent, #s.recv, last
end

------------------------------------------------------------------------------
-- Ma fiche : niveau, classe, métiers (numéros du catalogue, pas des textes : chaque client les affiche dans sa langue)
------------------------------------------------------------------------------
NO.CARD_PROFS = 5   -- 2 métiers principaux, Cuisine, Pêche, Secourisme
function NO.MyCard()
  local c = ns.CharDB and ns.CharDB()
  local sh = c and c.sheet
  if type(sh) ~= "table" then return nil end
  local profs = {}
  for _, p in ipairs(sh.professions or {}) do
    -- la fiche liste aussi les métiers jamais appris (0/0) et la monte : seulement les vrais métiers
    if type(p.id) == "string" and p.id ~= "" and p.id ~= "riding" and not p.id:find("[~,:;|]") and (tonumber(p.rank) or 0) > 0 and (tonumber(p.max) or 0) > 0 then
      profs[#profs + 1] = { id = p.id, rank = tonumber(p.rank), max = tonumber(p.max) }
    end
  end
  return { level = tonumber(sh.level) or 0, class = type(sh.classFile) == "string" and sh.classFile or "", profs = profs }
end
function NO.Encode(card)
  local p = {}
  for i, x in ipairs(card.profs) do
    if i > NO.CARD_PROFS then break end
    p[#p + 1] = string.format("%s:%d:%d", x.id, x.rank, x.max)
  end
  local cls = card.class:gsub("[^%w]", ""):sub(1, 20)
  local g, d = NO.MyCounts()
  return string.format("C~%d~%s~%s~%d~%d", card.level, cls, table.concat(p, ","), g, d)
end
function NO.Decode(msg)
  local lvl, cls, profs, g, d = tostring(msg):match("^C~(%d+)~(%w*)~([^~]*)~?(%d*)~?(%d*)$")
  if not lvl then return nil end
  -- bornes : niveau 60 au plus, rang et plafond 300 au plus, aucun nombre de plus de 6 chiffres
  if #lvl > 6 or #g > 6 or #d > 6 or tonumber(lvl) > 60 then return nil end
  local out = { level = tonumber(lvl), class = cls, profs = {}, gifts = tonumber(g), distinct = tonumber(d) }
  for id, r, m in profs:gmatch("(%w+):(%d+):(%d+)") do
    if #r > 6 or #m > 6 or tonumber(r) > 300 or tonumber(m) > 300 then return nil end
    if #out.profs < NO.CARD_PROFS and tonumber(r) > 0 and tonumber(m) > 0 then out.profs[#out.profs + 1] = { id = id, rank = tonumber(r), max = tonumber(m) } end
  end
  return out
end
-- le besoin simple : le métier de la fiche encore à monter, le plus bas d'abord
function NO.Need(profs)
  local best, other   -- d'abord un métier pour lequel on a des ressources à proposer (pas la récolte)
  for _, p in ipairs(profs or {}) do
    if p.rank < p.max then
      if #NO.Offer(p.id, p.rank) > 0 then if not best or p.rank < best.rank then best = p end
      elseif not other or p.rank < other.rank then other = p end
    end
  end
  return best or other
end
function NO.ProfName(id)
  local e = ns.CatalogById and ns.CatalogById(id)
  if e and ns.CatalogDisplayName then
    local ok, n = pcall(ns.CatalogDisplayName, e)
    if ok and type(n) == "string" then return n end
  end
  return e and e.name or id
end

------------------------------------------------------------------------------
-- Joueurs trouvés. src : 1 canal, 2 guilde, 3 groupe, 4 joueur proche (le plus petit gagne)
------------------------------------------------------------------------------
NO.cands = {}
NO.asked = {}           -- nom → source par laquelle on l'a interrogé (pour ranger sa réponse)
NO.SRC = { "canal", "guilde", "groupe", "proche" }
function NO.Add(name, src, card, raw, info)
  raw = Plain(raw or name)
  name = NO.Full(name)
  if not name or name == Me() then return false end   -- sans nom de famille : jamais proposé
  local c = NO.cands[name]
  if not c then
    local n = 0
    for _ in pairs(NO.cands) do n = n + 1 end
    if n >= NO.MAX_CAND then
      -- d'abord un inconnu proche (sans fiche Dropamine), le plus ancien ; seulement s'il n'y en a plus, le plus ancien de tous
      local old, oldAt, oldCard
      for k, v in pairs(NO.cands) do
        local card = v.hasCard and true or false
        if not old or (oldCard and not card) or (card == oldCard and v.at < oldAt) then old, oldAt, oldCard = k, v.at, card end
      end
      if old then NO.cands[old] = nil end
    end
    c = { name = name, src = src }
    NO.cands[name] = c
  end
  if src < c.src then c.src = src end
  if type(raw) == "string" then c.raw = raw end   -- tel que reçu : sert à chuchoter
  c.at = Clock()
  if card then c.level, c.class, c.profs, c.hasCard = card.level, card.class, card.profs, true end
  if info and not c.hasCard then   -- vu à l'écran (survol, cible, plaque) : classe et niveau seulement, jamais de métiers
    if info.level then c.level = info.level end
    if info.class then c.class = info.class end
    if info.className then c.className = info.className end
  end
  return true
end
function NO.Prune()
  local now = Clock()
  for k, v in pairs(NO.cands) do if now - v.at > NO.TTL then NO.cands[k] = nil end end
end
-- joueurs à proposer : déjà gâtés aujourd'hui exclus ; ordre canal > guilde > groupe > proche, puis au hasard
function NO.List()
  NO.Prune()
  local s = Store()
  local given = {}
  if s then for _, e in ipairs(s.sent) do if e.t and Now() - e.t < 86400 then given[e.n] = true end end end
  local out = {}
  for _, c in pairs(NO.cands) do if not given[c.name] then out[#out + 1] = c end end
  table.sort(out, function(a, b)
    if a.src ~= b.src then return a.src < b.src end
    local x, y = NO.Activity(a.name) ~= nil, NO.Activity(b.name) ~= nil
    if x ~= y then return x end   -- un joueur vu en train de faire un métier passe avant les autres
    return a.name < b.name
  end)
  return out
end
-- joueurs connus de la liste déjà gâtés (24 h) : ils n'ont pas disparu, ils reviennent demain
function NO.Served()
  local s = Store()
  local given, out = {}, {}
  if s then for _, e in ipairs(s.sent) do if e.t and Now() - e.t < 86400 then given[e.n] = true end end end
  NO.Prune()
  for _, c in pairs(NO.cands) do if given[c.name] then out[#out + 1] = c.name end end
  table.sort(out)
  return out
end
-- Ceux qui montent encore passent avant les niveaux 60, quelle que soit la source (décision de l'utilisateur, 14/12).
-- Niveau inconnu : le jeu cache celui des joueurs bien plus hauts, donc pas compté comme un bas niveau.
function NO.IsLow(c)
  local l = c and tonumber(c.level)
  return l ~= nil and l >= 1 and l < 60
end
function NO.LowFirst(list)
  local low = {}
  for _, c in ipairs(list) do if NO.IsLow(c) then low[#low + 1] = c end end
  return #low > 0 and low or list
end
-- tirage au sort, avec plus de chances pour les plus bas niveaux (jamais toujours le même)
local function Draw(pool)
  local function weight(c) return NO.IsLow(c) and (61 - math.floor(tonumber(c.level))) or 1 end
  local total = 0
  for _, c in ipairs(pool) do total = total + weight(c) end
  local r = math.random(total)
  for _, c in ipairs(pool) do r = r - weight(c) if r <= 0 then return c end end
  return pool[#pool]
end
-- « un autre » : différent de l'actuel si possible ; d'abord ceux d'avant 60, puis la meilleure source, puis ceux vus en train de faire un métier
function NO.Pick(current)
  local list = NO.List()
  if #list == 0 then return nil end
  local others = {}
  for _, c in ipairs(list) do if c.name ~= current then others[#others + 1] = c end end
  if #others == 0 then return list[1] end
  others = NO.LowFirst(others)
  local best = others[1].src   -- NO.List est triée par source
  local pool, active = {}, {}
  for _, c in ipairs(others) do
    if c.src == best then
      pool[#pool + 1] = c
      if NO.Activity(c.name) then active[#active + 1] = c end
    end
  end
  return Draw(#active > 0 and active or pool)
end

------------------------------------------------------------------------------
-- Réseau : messages d'addon invisibles, jamais sur un canal public
------------------------------------------------------------------------------
local function Send(msg, kind, target)
  local c = CI()
  if not (c and type(c.SendAddonMessage) == "function") then return false end
  local ok, res = pcall(c.SendAddonMessage, NO.PREFIX, msg, kind, target)
  if kind == "WHISPER" and msg:sub(1, 2) ~= "T~" then NO.lastRes = tostring(ok) .. "/" .. tostring(res) end   -- pour le diagnostic
  return ok and (res == nil or res == 0 or res == true or res == (rawget(_G, "Enum") and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success))
end
NO.Send = Send

local function GroupKind()
  if type(_G.IsInRaid) == "function" and _G.IsInRaid() then return "RAID" end
  if type(_G.IsInGroup) == "function" and _G.IsInGroup() then return "PARTY" end
end
local function InRaidInstance()
  if type(_G.IsInInstance) ~= "function" then return false end
  local ok, inst, kind = pcall(_G.IsInInstance)
  return ok and inst and (kind == "raid" or kind == "pvp") or false
end

-- canal : rejoint seulement si on se montre ; sert à lire la liste de ses membres (jamais à parler : Forever refuse
-- les messages d'addon sur un canal). Méthode relevée dans Lodestar (LibChehulMesh) et TheFishingLog, qui marchent sur Forever :
-- JoinTemporaryChannel ; liste lue par le rang d'affichage (GetChannelDisplayInfo) après SetSelectedDisplayChannel d'un
-- autre canal puis du nôtre, et l'événement CHANNEL_ROSTER_UPDATE(rang, nombre).
NO.DIR_READ = 600         -- une liste de membres relue au plus toutes les 10 minutes
NO.DIR_SAMPLE = 18        -- noms lus au hasard dans la liste (jamais des milliers)
NO.ASK_RETRY = 40         -- … ou 40 secondes s'il n'a jamais répondu
NO.DIR_RETRY = 40        -- liste relue plus tôt tant que le canal n'a donné personne
NO.ASKED_AGAIN = 600      -- un joueur déjà interrogé n'est pas réinterrogé avant 10 minutes
NO.NF_LIMIT = 8           -- « aucun joueur de ce nom » en NF_WINDOW secondes : on arrête les chuchotements au canal
NO.NF_WINDOW = 300
NO.NF_REST = 1800
NO.dir = { names = {}, count = 0 }
NO.bad = {}               -- nom → jusqu'à quand il ne reçoit plus rien (a répondu « aucun joueur »)
NO.tried = {}             -- nom → jusqu'à quand son éventuelle erreur « aucun joueur » est cachée
NO.nf = {}
NO.lastMsg = {}           -- voie → { at, n } : dernier message reçu, pour /drop noel diag
local function Ruleset()
  local unique = rawget(_G, "RegionalUniqueNamesEnabled")
  if type(unique) ~= "function" then return "" end
  local ok, on = pcall(unique)
  local rules, gr = rawget(_G, "Enum") and Enum.GameRule, rawget(_G, "C_GameRules")
  if not ok or on ~= true or type(rules) ~= "table" or type(gr) ~= "table" or type(gr.IsGameRuleActive) ~= "function" then return "" end
  if rules.HardcoreRuleset == nil or rules.RPRuleset == nil or rules.PvPRuleset == nil then return "" end
  local function is(r) local d, y = pcall(gr.IsGameRuleActive, rules[r]) return d and y == true end
  if is("HardcoreRuleset") then return "HC" end
  local rp, pvp = is("RPRuleset"), is("PvPRuleset")
  return (rp and pvp and "RPPvP") or (rp and "RP") or (pvp and "PvP") or "PvE"
end
-- un canal par faction et par ruleset : un chuchotement ne traverse pas les rulesets de Forever
function NO.ChannelName()
  local f = type(_G.UnitFactionGroup) == "function" and _G.UnitFactionGroup("player")
  return NO.CHANNEL .. ((type(f) == "string" and f ~= "") and f:sub(1, 1) or "N") .. Ruleset()
end
local function ChannelId(name)
  if type(_G.GetChannelName) ~= "function" then return nil end
  local ok, id = pcall(_G.GetChannelName, name or NO.ChannelName())
  if ok and type(id) == "number" and id > 0 then return id end
end
function NO.Join()
  if not (NO.Share() and NO.Visible()) then return false end
  if ChannelId() then NO.Hide() return true end
  if type(_G.JoinTemporaryChannel) == "function" then pcall(_G.JoinTemporaryChannel, NO.ChannelName())
  elseif type(_G.JoinChannelByName) == "function" then pcall(_G.JoinChannelByName, NO.ChannelName())
  else return false end
  NO.Hide()
  return true
end
function NO.Leave()
  if type(_G.LeaveChannelByName) == "function" then pcall(_G.LeaveChannelByName, NO.ChannelName()) end
  NO.dir = { names = {}, count = 0 }
end
-- le canal n'apparaît dans aucune fenêtre de discussion
function NO.Hide()
  local remove = rawget(_G, "ChatFrame_RemoveChannel") or (rawget(_G, "ChatFrameUtil") and _G.ChatFrameUtil.RemoveChannel)
  if type(remove) ~= "function" then return end
  for i = 1, 10 do
    local f = rawget(_G, "ChatFrame" .. i)
    if f then pcall(remove, f, NO.ChannelName()) end
  end
end
-- le jeu refuse parfois la liste aux addons (combat, chat verrouillé, fenêtre des canaux ouverte) : on n'insiste pas
NO.blockedAt = -math.huge
local function RosterLocked()
  if Clock() - NO.blockedAt < 1800 then return true end
  if type(_G.InCombatLockdown) == "function" and _G.InCombatLockdown() then return true end
  local ci = CI()
  if ci and type(ci.InChatMessagingLockdown) == "function" then
    local ok, locked = pcall(ci.InChatMessagingLockdown)
    if ok and locked then return true end
  end
  local cf = rawget(_G, "ChannelFrame")
  if type(cf) == "table" and type(cf.IsShown) == "function" then
    local ok, shown = pcall(cf.IsShown, cf)
    if ok and shown then return true end
  end
  return false
end
-- rang du canal dans la liste d'affichage, nombre de membres, un autre canal à sélectionner d'abord
local function ScanDisplay()
  if type(_G.GetNumDisplayChannels) ~= "function" or type(_G.GetChannelDisplayInfo) ~= "function" then return nil end
  local okN, n = pcall(_G.GetNumDisplayChannels)
  n = okN and tonumber(n) or 0
  local mine, count, other = nil, nil, nil
  local want = NO.ChannelName():lower()
  for i = 1, math.min(n, 60) do
    local ok, name, header, _, _, members = pcall(_G.GetChannelDisplayInfo, i)
    name = Plain(name)
    if ok and type(name) == "string" and name ~= "" and not header then
      if name:lower() == want then mine, count = i, tonumber(Plain(members)) else other = other or i end
    end
  end
  return mine, count, other
end
-- demande la liste au jeu (elle arrive par CHANNEL_ROSTER_UPDATE)
function NO.RequestRoster()
  if not (NO.Share() and NO.Visible()) or RosterLocked() then return false end
  if type(_G.SetSelectedDisplayChannel) ~= "function" then return false end
  if Clock() - (NO.dir.askedAt or -math.huge) < NO.DIR_RETRY - 5 then return false end
  local mine, _, other = ScanDisplay()
  if not mine then return false end
  NO.dir.index, NO.dir.askedAt = mine, Clock()
  NO.dir.waitUntil = Clock() + 10   -- seule la liste demandée sera lue (un événement du jeu arrive aussi pour d'autres raisons)
  if other then pcall(_G.SetSelectedDisplayChannel, other) end
  pcall(_G.SetSelectedDisplayChannel, mine)
  return true
end
-- CHANNEL_ROSTER_UPDATE(rang, nombre) : quelques noms au hasard, jamais toute la liste
function NO.OnRoster(index, count)
  NO.rosterEv = { n = (NO.rosterEv and NO.rosterEv.n or 0) + 1, index = tostring(Plain(index)), count = tostring(Plain(count)), at = Clock() }
  if index ~= NO.dir.index then return end
  if Clock() > (NO.dir.waitUntil or -math.huge) then return end   -- pas demandée par nous
  local ci = CI()
  if not (ci and type(ci.GetChannelRosterInfo) == "function" and type(_G.GetChannelDisplayInfo) == "function") then return end
  local okI, nm = pcall(_G.GetChannelDisplayInfo, index)
  nm = Plain(nm)
  if not okI or type(nm) ~= "string" or nm:lower() ~= NO.ChannelName():lower() then return end
  count = tonumber(Plain(count)) or 0
  local me = type(_G.UnitGUID) == "function" and _G.UnitGUID("player")
  -- on part d'un rang au hasard et on suit la liste : dans un petit canal, tout le monde est lu (le tirage ratait parfois le seul autre joueur)
  local names = {}
  local start = count > 0 and math.random(count) or 1
  for k = 0, math.min(count, NO.DIR_SAMPLE + 1) - 1 do
    if #names >= NO.DIR_SAMPLE then break end
    local ok, name, _, _, guid = pcall(ci.GetChannelRosterInfo, index, (start + k - 1) % count + 1)
    name, guid = Plain(name), Plain(guid)
    if ok and type(name) == "string" and name ~= "" and guid ~= me then names[#names + 1] = name end
  end
  NO.dir.names, NO.dir.count, NO.dir.at = names, count, Clock()
  NO.AskRoster()   -- tout de suite, sans attendre le prochain passage sur la page
end
-- noms de la dernière lecture (vide si rien n'est encore arrivé)
function NO.Roster() return NO.dir.names or {} end

local function NotFoundName(msg)
  local fmt = rawget(_G, "ERR_CHAT_PLAYER_NOT_FOUND_S")
  if type(fmt) ~= "string" or not fmt:find("%s", 1, true) then return nil end
  if NO._nfPat == nil or NO._nfFmt ~= fmt then
    NO._nfFmt = fmt
    NO._nfPat = "^" .. fmt:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("%%%%s", "(.+)") .. "$"
  end
  return msg:match(NO._nfPat)
end
-- « Aucun joueur de ce nom » pour un nom qu'on vient de chuchoter : caché, le nom est mis de côté ; trop d'échecs = frein
function NO.OnNotFound(name)
  NO.bad[name] = Clock() + 600
  NO.cands[name] = nil
  local now, kept = Clock(), {}
  for _, t in ipairs(NO.nf) do if now - t < NO.NF_WINDOW then kept[#kept + 1] = t end end
  kept[#kept + 1] = now
  NO.nf = kept
  if #kept >= NO.NF_LIMIT then NO.brakeUntil = now + NO.NF_REST end
end
function NO.HideNotFound(_, _, msg)
  msg = Plain(msg)
  if type(msg) ~= "string" or not next(NO.tried) then return false end
  local name = NotFoundName(msg)
  local till = name and NO.tried[name]
  if not till or Clock() > till then return false end
  NO.OnNotFound(NO.Full(name) or name)
  return true
end
local function Whisper(full, msg)
  NO.tried[full] = Clock() + 30
  return Send(msg, "WHISPER", full)
end

-- interroge un joueur précis (« Q » invisible) ; src = où il a été trouvé. Pas de rafale : 10 minutes s'il a déjà répondu, 2 sinon
NO.askedAt = {}
NO.qSent = 0
function NO.Query(full, src)
  if not (full and NO.Share() and NO.Visible()) or full == Me() or InRaidInstance() or (ns.InCombat and ns.InCombat()) then return false end
  if (NO.bad[full] and Clock() < NO.bad[full]) or (NO.brakeUntil and Clock() < NO.brakeUntil) then return false end
  local c = NO.cands[full]
  if c and c.hasCard and src < c.src then c.src = src end   -- ciblé d'abord, puis vu dans le canal : c'est bien un joueur du canal
  if Clock() - (NO.askedAt[full] or -math.huge) < ((c and c.hasCard) and NO.ASKED_AGAIN or NO.ASK_RETRY) then return false end
  local n = 0
  for _ in pairs(NO.askedAt) do n = n + 1 end
  if n > 500 then NO.askedAt = {} end
  NO.asked[full], NO.askedAt[full] = math.min(src, NO.asked[full] or src), Clock()
  NO.qSent, NO.qAt = NO.qSent + 1, Clock()
  Whisper(full, "Q")
  return true
end
-- quelques membres du canal, au hasard
function NO.AskRoster()
  local picks = {}
  for _, n in ipairs(NO.Roster()) do local f = NO.Full(n) if f then picks[#picks + 1] = f end end
  for i = #picks, 2, -1 do local j = math.random(i) picks[i], picks[j] = picks[j], picks[i] end
  local n = 0
  for _, f in ipairs(picks) do
    if n >= NO.ROSTER_ASK then break end
    if NO.Query(f, 1) then n = n + 1 end
  end
end
local function FromChannel() for _, c in pairs(NO.cands) do if c.src == 1 then return true end end return false end
-- toutes les 15 secondes, seulement si on se montre et que la fenêtre Progression est ouverte
function NO.Tick()
  if not (NO.Share() and NO.Visible()) then return end
  local f = ns.ProgressUI and ns.ProgressUI.frame
  if f and f.IsShown and f:IsShown() then NO.Ask() end
end
NO._askedAt = 0
-- sondage : guilde, groupe, puis quelques membres du canal ; au plus une fois par ASK_EVERY secondes, jamais en raid ni en combat
function NO.Ask(force)
  if not NO.Visible() or InRaidInstance() or (ns.InCombat and ns.InCombat()) then return false end
  if not force and Clock() - NO._askedAt < NO.ASK_EVERY then return false end
  NO._askedAt = Clock()
  -- rien ne part avant l'accord du joueur (« Me montrer ») : la page dit que personne ne le voit
  if not NO.Share() then return false end
  if type(_G.IsInGuild) == "function" and _G.IsInGuild() then Send("Q", "GUILD") end
  local g = GroupKind()
  if g then NO.LearnGroup() Send("Q", g) end
  do
    if not ChannelId() then NO.Join() NO.RosterSoon() end   -- pas encore dans le canal (ou sorti) : on redemande
    if Clock() - (NO.dir.at or -math.huge) > (FromChannel() and NO.DIR_READ or NO.DIR_RETRY) then NO.RequestRoster() end
    NO.AskRoster()
  end
  return true
end

NO._replied = {}
NO.rx = { Q = 0, C = 0, P = 0, G = 0, sent = 0, held = 0 }   -- pour le diagnostic : reçus par sorte, réponses envoyées ou retenues
NO._gAt = {}
NO._farN = {}
function NO.OnMessage(prefix, msg, dist, sender)
  if prefix ~= NO.PREFIX or type(msg) ~= "string" or #msg > 250 then return end
  local raw = Plain(sender)
  if type(raw) ~= "string" then return end
  if GroupKind() then NO.LearnGroup() end
  -- essai de /drop noel diag : mon propre message, avec la forme exacte du nom d'expéditeur que le jeu donne
  if msg:sub(1, 2) == "T~" and NO.selfTest and msg == NO.selfTest.msg then
    NO.selfTest.got, NO.selfTest.dist, NO.selfTest.sender = Clock(), dist, raw
    return
  end
  if not NO.Visible() then return end   -- hors saison : rien n'est lu ni gardé
  sender = NO.Full(raw)
  if not sender or sender == Me() then return end   -- nom de famille inconnu : on ne retient personne
  do   -- dernier message reçu par voie (pour le diagnostic)
    local lane = (dist == "GUILD" and "guild") or ((dist == "PARTY" or dist == "RAID") and "group") or "whisper"
    local l = NO.lastMsg[lane] or { n = 0 }
    l.at, l.n, l.kind = Clock(), l.n + 1, msg:sub(1, 1)
    NO.lastMsg[lane] = l
    local k = msg:sub(1, 1)
    if NO.rx[k] then NO.rx[k] = NO.rx[k] + 1 end
  end
  if msg == "Q" then
    if not (NO.Share() and NO.Visible()) or InRaidInstance() then return end
    if Clock() - (NO._replied[sender] or -999) < NO.REPLY_EVERY then NO.rx.held = NO.rx.held + 1 return end
    NO._replied[sender] = Clock()
    local card = NO.MyCard()
    if card and Send(NO.Encode(card), "WHISPER", sender) then NO.rx.sent = NO.rx.sent + 1 end   -- le nom clair « Prénom Nom », pas la forme à tiret
    if dist == "WHISPER" then for _, far in ipairs(NO.Gossip(sender)) do Send(far, "WHISPER", sender) end end
    -- il m'a trouvé en premier : je lui demande sa fiche aussi (seul un joueur qui se montre chuchote « Q »)
    if dist == "WHISPER" and not (NO.cands[sender] and NO.cands[sender].hasCard) then NO.Query(sender, 1) end
  elseif msg:sub(1, 2) == "C~" then
    local card = NO.Decode(msg)
    if not card then return end
    local src = (dist == "GUILD" and 2) or ((dist == "PARTY" or dist == "RAID") and 3) or NO.asked[sender] or 1
    if card.gifts then NO.Note(sender, card.gifts, card.distinct) end
    if NO.Add(sender, src, card, raw) and ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
  elseif msg:sub(1, 2) == "P~" then   -- seulement en réponse à ma demande
    local asked = NO.askedAt[sender]
    if not (asked and Clock() - asked < 60) then return end
    -- au plus FAR_MSGS messages par demande et par expéditeur (une nouvelle demande rouvre le relais)
    local fr = NO._farN[sender]
    if not fr or fr.asked ~= asked then fr = { asked = asked, n = 0 } NO._farN[sender] = fr end
    fr.n = fr.n + 1
    if fr.n > NO.FAR_MSGS then return end
    if NO.Hear(msg) and ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
  elseif msg:sub(1, 2) == "G~" then
    local g, d = msg:match("^G~(%d+)~(%d+)$")
    if not g or #g > 6 or #d > 6 then return end
    if Clock() - (NO._gAt[sender] or -999) < 20 then return end   -- un message de cadeau par joueur toutes les 20 s au plus
    NO._gAt[sender] = Clock()
    if NO.Note(sender, g, d) and ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
  end
end

-- joueurs proches : plaques de nom, survol et cible des joueurs amicaux (même faction), sans rien envoyer (sauf la cible, voir AskTarget) ; jamais en combat
NO._hoverAt = {}
function NO.OnHover(unit)
  if Clock() - (NO._hoverAt[unit] or -1) < 0.4 then return end   -- le survol arrive par dizaines à la seconde
  NO._hoverAt[unit] = Clock()
  NO.OnPlate(unit)
  if unit == "target" then NO.AskTarget() end
  if ns.PU_Noel_Changed and NO.cands and next(NO.cands) then pcall(ns.PU_Noel_Changed) end
end
-- un joueur ami que je CIBLE : s'il a Dropamine et se montre, son addon répond avec ses métiers (message invisible ; rien s'il ne l'a pas)
function NO.AskTarget()
  if type(_G.UnitIsPlayer) ~= "function" or not _G.UnitIsPlayer("target") then return end
  if type(_G.UnitIsFriend) == "function" and not _G.UnitIsFriend("player", "target") then return end
  NO.Query(FullUnit("target"), 4)
end
function NO.OnPlate(unit)
  if not NO.Visible() or (ns.InCombat and ns.InCombat()) or InRaidInstance() then return end
  if type(_G.UnitIsPlayer) ~= "function" or not _G.UnitIsPlayer(unit) then return end
  if type(_G.UnitIsFriend) == "function" and not _G.UnitIsFriend("player", unit) then return end
  local full = FullUnit(unit)
  if not full then return end
  local info
  if type(_G.UnitLevel) == "function" then
    local okL, lvl = pcall(_G.UnitLevel, unit)
    lvl = okL and Plain(lvl)
    if type(lvl) == "number" and lvl > 0 then info = { level = lvl } end   -- -1 : trop haut pour être lu
  end
  if type(_G.UnitClass) == "function" then
    local okC, cname, cfile = pcall(_G.UnitClass, unit)
    cname, cfile = okC and Plain(cname), okC and Plain(cfile)
    if type(cfile) == "string" and cfile ~= "" then info = info or {} info.class = cfile if type(cname) == "string" then info.className = cname end end
  end
  if NO.Add(full, 4, nil, full, info) then NO.nearAt = Clock() end
  pcall(NO.ReadCast, unit)   -- il est peut-être déjà en train de pêcher, de cuisiner…
end

------------------------------------------------------------------------------
-- Courrier : préparer (nom, sujet, texte), jamais envoyer
------------------------------------------------------------------------------
-- La lettre est en anglais pour tout le monde (décision de l'utilisateur, 14/12) : les joueurs d'une faction ne partagent pas la même langue.
-- Les autres langues servent seulement à reconnaître une lettre reçue (GreetingSubjects).
local GREET = {
  fr = { "Joyeux Noël !", "Joyeux Noël, de la part d'un joueur de ta faction. Bonne fête !" },
  en = { "Merry Christmas!", "Merry Christmas from a player of your faction! Here are some materials to help you level up your professions.\n\nHappy Winter Veil! Pass it on: be someone's secret stranger too!" },
  de = { "Frohe Weihnachten!", "Frohe Weihnachten von einem Spieler deiner Fraktion. Schönes Winterhauchfest!" },
  es = { "¡Feliz Navidad!", "Feliz Navidad de parte de un jugador de tu facción. ¡Felices fiestas!" },
  it = { "Buon Natale!", "Buon Natale da un giocatore della tua fazione. Buone feste!" },
  pt = { "Feliz Natal!", "Feliz Natal de um jogador da sua facção. Boas festas!" },
  ru = { "С Рождеством!", "С Рождеством от игрока вашей фракции. Хорошего праздника!" },
}
-- jamais le nom de l'addon ni du site dans la lettre : Blizzard interdit la publicité dans les addons (règle 4 de sa politique)
function NO.Greeting()
  local g = GREET.en
  return g[1], g[2]
end
function NO.MailOpen()
  local f = rawget(_G, "SendMailNameEditBox")
  local m = rawget(_G, "MailFrame")
  return type(f) == "table" and type(m) == "table" and m.IsShown and m:IsShown() and true or false
end
-- Renvoie true, ou false + une raison (texte déjà traduit)
function NO.Prepare(name)
  name = NO.Full(name)   -- jamais de courrier préparé avec un prénom seul
  if not name then return false, Tr["Choisis d'abord un joueur."] end
  if not NO.CanPrepare() then return false, string.format(Tr["Assez de cadeaux pour aujourd'hui (%d au plus). À demain !"], NO.DAILY_MAX) end
  if not NO.MailOpen() then return false, Tr["Ouvre d'abord une boîte aux lettres."] end
  if ns.InCombat and ns.InCombat() then return false, Tr["Pas en combat."] end
  -- l'onglet « Envoyer » de la boîte
  local tab = rawget(_G, "MailFrameTab2")
  if type(tab) == "table" and type(tab.Click) == "function" then pcall(tab.Click, tab) end
  local subject, body = NO.Greeting()
  local to, sub, bod = rawget(_G, "SendMailNameEditBox"), rawget(_G, "SendMailSubjectEditBox"), rawget(_G, "SendMailBodyEditBox")
  if to and to.SetText then pcall(to.SetText, to, name) end
  if sub and sub.SetText then pcall(sub.SetText, sub, subject) end
  if bod and bod.SetText then pcall(bod.SetText, bod, body) end
  -- ni argent ni contre-remboursement
  local gold = rawget(_G, "SendMailMoney")
  if type(_G.MoneyInputFrame_SetCopper) == "function" and gold then pcall(_G.MoneyInputFrame_SetCopper, gold, 0) end
  local cod = rawget(_G, "SendMailCODButton")
  if type(cod) == "table" and cod.SetChecked then pcall(cod.SetChecked, cod, false) end
  NO.pending = { name = name, at = Clock() }
  NO.OnMailItems()   -- compte les objets déjà posés : sans ça, une lettre envoyée vide pouvait passer pour un cadeau
  return true
end

-- envoi réel : on note le cadeau quand le jeu confirme (MAIL_SEND_SUCCESS), pour le courrier préparé ici ou à la main
function NO.OnSendMail(target, subject)
  NO._lastSend = { name = NO.Full(target) or Plain(target), subject = subject, at = Clock(), items = NO._items }
end
-- pièces jointes de la lettre en cours d'écriture (relevé à chaque changement : au moment de l'envoi elles sont déjà parties)
function NO.OnMailItems()
  if type(_G.GetSendMailItem) ~= "function" then NO._items = nil return end
  local n = 0
  for i = 1, 12 do
    local ok, name = pcall(_G.GetSendMailItem, i)
    if ok and Plain(name) then n = n + 1 end
  end
  NO._items = n
end
function NO.OnSendSuccess()
  local l = NO._lastSend
  NO._lastSend = nil
  -- repli : si l'envoi n'a pas pu être surveillé, le courrier préparé ici est compté à la confirmation du jeu
  if not l and not NO._hooked and NO.pending and Clock() - NO.pending.at < 900 then l = { name = NO.pending.name, at = Clock() } end
  if not l or Clock() - l.at > 60 then return end
  if not (NO.pending and NO.pending.name == l.name and Clock() - NO.pending.at < 900) then return end
  NO.pending = nil
  if l.items == 0 then return end   -- une lettre sans objet n'est pas un cadeau
  CountPrepared()
  Log("sent", l.name)
  local st = Store()
  if st then
    st.gifts = (tonumber(st.gifts) or 0) + 1
    st.to = type(st.to) == "table" and st.to or {}
    if not st.to[l.name] then
      local n = 0
      for _ in pairs(st.to) do n = n + 1 end
      if n < 1000 then st.to[l.name] = true end
    end
  end
  pcall(NO.Announce)
  if ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
  -- petit mot dans le chat, en français seulement (jamais dans le courrier)
  if ns.Print and (ns.LangCode and ns.LangCode() or "fr") == "fr" then pcall(ns.Print, "Joyeux Colis !") end
end

------------------------------------------------------------------------------
-- Quoi offrir : mêmes objets et mêmes niveaux que la page du site (dropamine.app/data/noel.json, relevée le 14/12/2026) :
-- { objet, niveau où la recette s'apprend, plafond 300 }. Nom et icône viennent du jeu ; aucun texte à traduire.
------------------------------------------------------------------------------
NO.PROF_LINE = { firstaid = 129, tailoring = 197, blacksmithing = 164, leatherworking = 165, alchemy = 171, enchanting = 333, engineering = 202, cooking = 185 }
NO.GIFTS = {
  [129] = { { 2589, 1, 100 }, { 2592, 80, 190 }, { 4306, 150, 240 }, { 4338, 210, 300 }, { 14047, 260, 300 } },
  [197] = { { 2589, 1, 115 }, { 2592, 55, 255 }, { 4306, 100, 250 }, { 4338, 140, 250 }, { 14047, 205, 300 } },
  [164] = { { 2840, 1, 185 }, { 2841, 70, 185 }, { 3575, 120, 220 }, { 3859, 145, 250 }, { 3860, 180, 285 }, { 12359, 225, 300 } },
  [165] = { { 2318, 1, 135 }, { 2319, 35, 170 }, { 4234, 125, 235 }, { 4304, 165, 275 }, { 8170, 225, 300 } },
  [171] = { { 2447, 1, 120 }, { 785, 25, 185 }, { 3356, 135, 235 }, { 3821, 175, 295 }, { 8838, 230, 300 }, { 13463, 270, 300 } },
  [333] = { { 10940, 1, 205 }, { 11083, 130, 230 }, { 11137, 175, 285 }, { 11176, 185, 300 }, { 16204, 270, 300 } },
  [202] = { { 2589, 1, 130 }, { 2840, 1, 180 }, { 2841, 85, 195 }, { 3575, 160, 245 }, { 3860, 190, 300 }, { 12359, 250, 300 } },
  [185] = { { 769, 1, 85 }, { 3173, 40, 140 }, { 12184, 175, 300 }, { 3730, 110, 220 }, { 12207, 225, 300 }, { 12203, 175, 300 } },
}
-- 2 ou 3 objets utiles à ce niveau de métier (le plus avancé d'abord) ; rien si le métier n'a pas de liste ou est au plafond
function NO.Offer(profId, rank)
  local list = NO.GIFTS[NO.PROF_LINE[profId] or 0]
  rank = tonumber(rank)
  if not list or not rank then return {} end
  local out = {}
  for _, e in ipairs(list) do if e[2] <= rank and rank < e[3] then out[#out + 1] = e end end
  table.sort(out, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
  local ids = {}
  for i = 1, math.min(3, #out) do ids[i] = out[i][1] end
  return ids
end
-- nom et icône donnés par le jeu (nil tant que l'objet n'est pas connu du client : on le demande)
------------------------------------------------------------------------------
-- Ce que fait un joueur visible (cible, survol, plaques) : un sort de métier lancé (pêche, cuisine, minage, fabrication…).
-- Reconnu par numéro de sort (tables d'Activity.lua), jamais par un nom traduit ; valeurs secrètes ou absentes : rien, sans erreur.
-- Rien en combat ni en raid. NON PROUVÉ sur Forever : donne-t-il le sort lancé par un autre joueur ? /drop noel diag le mesure.
------------------------------------------------------------------------------
NO.ACT_TTL = 600            -- une activité vue il y a plus de 10 minutes n'est plus affichée
NO.castStat = { events = 0, readable = 0, hidden = 0, jobs = 0 }
NO.act = {}                 -- nom → { skill, spell, at, trade } ; au plus 40 (un par joueur connu)
local function ParseCast(...)
  local name, id, trade
  for i = 1, select("#", ...) do
    local v = Plain(select(i, ...))
    if type(v) == "string" and not name and v ~= "" and not v:find("^Cast%-") and not v:find("^Interface") then name = v end
    if type(v) == "boolean" and i == 6 then trade = v end
    if type(v) == "number" and v > 0 and v < 10000000 and math.floor(v) == v and i >= 7 then id = v end
  end
  return name, id, trade
end
local function SpellFromEvent(...)
  for i = 1, select("#", ...) do
    local v = Plain(select(i, ...))
    if type(v) == "number" and v > 0 and v < 10000000 and math.floor(v) == v then return v end
  end
end
-- métier d'un numéro de sort (tables d'Activity), sinon d'un nom connu ; jamais la fenêtre de métier ouverte de l'utilisateur
NO.LINE_PROF = {}
for key, line in pairs(NO.PROF_LINE) do NO.LINE_PROF[line] = key end
local function SkillOf(spell, name)
  local r = spell and ns.NoelRecipes and ns.NoelRecipes[spell]   -- sort de fabrication : métier, niveau orange, composant principal
  if r and NO.LINE_PROF[r[1]] then return NO.LINE_PROF[r[1]], r end
  local A = ns.Activity
  if not A then return nil end
  local s = spell and A.QuickSkill and A.QuickSkill(spell)
  if s then return s end
  if name and not A.window and A.SkillForSpell then return A.SkillForSpell(spell, name) end
  if name and A.SkillForName then return A.SkillForName(name) end
end
local function Friendly(unit)
  if type(_G.UnitIsPlayer) == "function" and not _G.UnitIsPlayer(unit) then return false end
  if type(_G.UnitIsFriend) == "function" and not _G.UnitIsFriend("player", unit) then return false end
  if type(_G.UnitIsUnit) == "function" and _G.UnitIsUnit(unit, "player") then return false end
  return true
end
-- lit le sort en cours d'une unité (événement ou lecture directe) et retient un sort de métier
function NO.ReadCast(unit, evSpell)
  local st = NO.castStat
  local name, id, trade
  if type(_G.UnitCastingInfo) == "function" then
    local ok, a, b, c, d, e, f, g, h, i = pcall(_G.UnitCastingInfo, unit)
    if ok then name, id, trade = ParseCast(a, b, c, d, e, f, g, h, i) end
  end
  if not name and type(_G.UnitChannelInfo) == "function" then
    local ok, a, b, c, d, e, f, g, h, i = pcall(_G.UnitChannelInfo, unit)
    if ok then name, id, trade = ParseCast(a, b, c, d, e, f, g, h, i) end
  end
  id = evSpell or id
  if not id and not name then return false, true end   -- illisible ou absent
  st.readable = st.readable + 1
  local skill, recipe = SkillOf(id, name)
  if not skill and trade ~= true then return false end   -- un sort qui n'est pas un métier : on n'en retient rien
  local full = FullUnit(unit)
  if not full then return false end
  st.jobs = st.jobs + 1
  st.last = { skill = skill, spell = id, trade = trade == true, at = Clock() }
  local act = { skill = skill, spell = id, trade = trade == true, at = Clock(), line = recipe and recipe[1], orange = recipe and recipe[2], reagent = recipe and recipe[3] }
  local n = 0
  for _ in pairs(NO.act) do n = n + 1 end
  if n >= 40 and not NO.act[full] then NO.act = {} end
  NO.act[full] = act
  NO.Add(full, 4, nil, full)
  if ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
  return true
end
-- UNIT_SPELLCAST_START / CHANNEL_START : seulement cible, survol et plaques (jamais les 40 unités d'un raid)
function NO.OnCast(unit, ...)
  if type(unit) ~= "string" then return end
  if not (unit == "target" or unit == "mouseover" or unit:find("^nameplate%d+$")) then return end
  if not NO.Visible() or (ns.InCombat and ns.InCombat()) or InRaidInstance() then return end
  NO.castStat.events = NO.castStat.events + 1
  if not Friendly(unit) then return end
  local _, unreadable = NO.ReadCast(unit, SpellFromEvent(...))
  if unreadable then NO.castStat.hidden = NO.castStat.hidden + 1 end   -- secret ou absent : on ne montre rien
end
-- activité récente d'un joueur (ou nil)
function NO.Activity(name)
  local a = NO.act[name]
  if a and Clock() - a.at <= NO.ACT_TTL then return a end
end

------------------------------------------------------------------------------
-- Idées de cadeau pour un joueur dont on ne connaît pas les métiers (proche : classe et niveau lus à l'écran) ou qui n'a
-- pas de métier à monter. Que des objets échangeables (ni liés à la prise ni à l'équipement), existant sur Forever, sans
-- « Conjuré » : vérifiés le 14/12/2026 un par un sur nether.wowhead.com/forever/tooltip/item/<id>. { objet, niveau minimal conseillé }.
-- Ce sont des idées, jamais « ce qu'il veut ».
------------------------------------------------------------------------------
-- Des RESSOURCES seulement (demande du 14/12 : rien de déjà fabriqué, ni pain, ni potion, ni sac) ; mêmes objets que NO.GIFTS.
NO.IDEAS = {
  cloth = { { 2589, 1 }, { 2592, 14 }, { 4306, 26 }, { 4338, 40 }, { 14047, 50 } },
  food = { { 769, 1 }, { 3173, 12 }, { 3730, 25 }, { 12184, 36 }, { 12207, 45 } },   -- ingrédients crus, les mêmes que NO.GIFTS (Cuisine)
}
-- combien l'utilisateur en a dans ses sacs (0 si inconnu)
function NO.Have(id)
  local f = (type(_G.C_Item) == "table" and _G.C_Item.GetItemCount) or _G.GetItemCount
  if type(f) ~= "function" then return 0 end
  local ok, n = pcall(f, id)
  n = ok and Plain(n)
  return type(n) == "number" and n > 0 and math.floor(n) or 0
end
-- le meilleur objet d'une catégorie pour ce niveau ; celui qu'on a déjà dans ses sacs (parmi les 3 plus hauts) passe d'abord
local function Pick(kind, level)
  local list, top = NO.IDEAS[kind], {}
  for _, e in ipairs(list) do if e[2] <= level then top[#top + 1] = e[1] end end
  if #top == 0 then return nil end
  for i = #top, math.max(1, #top - 2), -1 do
    local n = NO.Have(top[i])
    if n > 0 then return { id = top[i], have = n } end
  end
  return { id = top[#top], have = 0 }
end
-- 3 idées au plus : ce qu'on a déjà d'abord, puis l'ordre par défaut ; rien si le niveau est inconnu
function NO.Ideas(level, class)
  level = tonumber(level)
  if not level or level < 1 then return {} end
  -- métiers inconnus : seulement le Secourisme et la Cuisine, ouverts à tout le monde (user, 14/12 : « tout le monde est cuisinier / secouriste, pas les autres »)
  local order = { "cloth", "food" }
  local out = {}
  for i, kind in ipairs(order) do
    local p = Pick(kind, level)
    if p then p.rank = i out[#out + 1] = p end
  end
  table.sort(out, function(a, b) if (a.have > 0) ~= (b.have > 0) then return a.have > 0 end return a.rank < b.rank end)
  while #out > 3 do table.remove(out) end
  return out
end
-- idées d'après ce qu'un joueur vient de faire : recette → son composant et celui du palier suivant ; sinon une petite gamme selon
-- son niveau de personnage (le niveau du métier est inconnu : on ne l'affirme pas)
NO.FISH = { bait = { { 6529, 1 }, { 6530, 10 }, { 6532, 20 } } }   -- vérifiés comme NO.IDEAS
local function ByLevel(list, level)
  local best
  for _, e in ipairs(list) do if e[2] <= level then best = e[1] end end
  return best
end
function NO.ActIdeas(act, level)
  if not act then return {} end
  local ids = {}
  local list = act.line and NO.GIFTS[act.line]
  if list and act.reagent then
    local sorted = {}
    for _, e in ipairs(list) do sorted[#sorted + 1] = e end
    table.sort(sorted, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
    for i, e in ipairs(sorted) do
      if e[1] == act.reagent then
        ids[#ids + 1] = e[1]
        for j = i + 1, #sorted do if sorted[j][2] > e[2] then ids[#ids + 1] = sorted[j][1] break end end
        break
      end
    end
  elseif act.skill == "fishing" and level and level >= 1 then
    ids = { ByLevel(NO.FISH.bait, level) }
  elseif NO.PROF_LINE[act.skill or ""] and level and level >= 1 then
    ids = NO.Offer(act.skill, math.min(300, level * 5))   -- niveau de métier estimé d'après le niveau du personnage
  end
  local out = {}
  for _, id in ipairs(ids) do out[#out + 1] = { id = id, have = NO.Have(id) } end
  table.sort(out, function(a, b) return (a.have > 0) and (b.have == 0) end)
  return out
end
-- ce qu'on propose pour un joueur : selon ses métiers s'il a l'addon, sinon (ou sans métier à monter) les idées de classe et de niveau
-- tous les métiers qu'il monte et pour lesquels on a des ressources, le plus bas d'abord
function NO.Needs(profs)
  local out = {}
  for i, p in ipairs(profs or {}) do
    if p.rank < p.max and #NO.Offer(p.id, p.rank) > 0 then out[#out + 1] = { p = p, i = i } end
  end
  table.sort(out, function(a, b) if a.p.rank ~= b.p.rank then return a.p.rank < b.p.rank end return a.i < b.i end)
  for i, x in ipairs(out) do out[i] = x.p end
  return out
end
function NO.Suggest(c)
  if not c then return {}, nil end
  local need = NO.Need(c.profs)
  local out = {}
  if need then
    -- une idée par métier qu'il monte, puis une deuxième… 3 au plus, sans doublon (14/12 : Cuisine seule proposée à qui montait aussi Secourisme)
    local lists, seen = {}, {}
    for _, p in ipairs(NO.Needs(c.profs)) do lists[#lists + 1] = NO.Offer(p.id, p.rank) end
    for n = 1, 3 do
      for _, l in ipairs(lists) do
        if l[n] and not seen[l[n]] and #out < 3 then
          seen[l[n]] = true
          out[#out + 1] = { id = l[n], have = NO.Have(l[n]), rank = #out }
        end
      end
    end
    table.sort(out, function(a, b) if (a.have > 0) ~= (b.have > 0) then return a.have > 0 end return a.rank < b.rank end)   -- ce qu'on a d'abord
    if #out > 0 then return out, need end
  end
  local a = NO.Activity(c.name)
  if a then
    local mine = NO.ActIdeas(a, tonumber(c.level))
    if #mine > 0 then
      for _, x in ipairs(NO.Ideas(c.level, c.class)) do   -- complète avec les idées de classe, sans doublon
        if #mine >= 3 then break end
        local dup = false
        for _, y in ipairs(mine) do if y.id == x.id then dup = true end end
        if not dup then mine[#mine + 1] = x end
      end
      return mine, nil, a
    end
  end
  return NO.Ideas(c.level, c.class), nil, a
end
-- texte de ce qu'il fait : « en ce moment » ou « il y a N min », métier ou recette ; nil si rien de récent
function NO.ActText(name)
  local a = NO.Activity(name)
  if not a then return nil end
  local label, craft
  if a.reagent and a.spell then
    local gi = type(_G.GetSpellInfo) == "function" and _G.GetSpellInfo
    if gi then local ok, n = pcall(gi, a.spell) n = ok and Plain(n) if type(n) == "string" and n ~= "" then label, craft = string.format(Tr["fabrique : %s"], n), true end end
  end
  label = label or (a.skill and NO.ProfName(a.skill)) or Tr["un métier"]
  local age = Clock() - a.at
  if age <= 60 then return craft and label or string.format(Tr["en ce moment : %s"], label) end
  return string.format(Tr["vu il y a %d min : %s"], math.max(1, math.floor(age / 60 + 0.5)), label)
end

function NO.ItemInfo(id)
  local get = (type(_G.C_Item) == "table" and _G.C_Item.GetItemInfo) or _G.GetItemInfo
  local name, icon
  if type(get) == "function" then
    local ok, n, _, _, _, _, _, _, _, _, ic = pcall(get, id)
    if ok then name, icon = n, ic end
  end
  if not icon then
    local gi = (type(_G.C_Item) == "table" and _G.C_Item.GetItemIconByID) or _G.GetItemIcon
    if type(gi) == "function" then local ok, ic = pcall(gi, id) if ok then icon = ic end end
  end
  if not name and type(_G.C_Item) == "table" and type(_G.C_Item.RequestLoadItemDataByID) == "function" then pcall(_G.C_Item.RequestLoadItemDataByID, id) end
  return Plain(name), icon
end

------------------------------------------------------------------------------
-- Ensemble : total « vu par ton addon », lutins du moment, Top 10. Un message « G » par cadeau, jamais le destinataire.
------------------------------------------------------------------------------
-- mes deux chiffres : cadeaux offerts, destinataires différents
function NO.MyCounts()
  local st = Store()
  if not st then return 0, 0 end
  local d = 0
  for _ in pairs(st.to or {}) do d = d + 1 end
  local g = tonumber(st.gifts) or 0
  return g, math.min(d, g)
end
-- ce qu'un joueur peut avoir offert au plus depuis l'ouverture (14/12) : 5 par jour (la limite de l'addon) ; au-delà on ramène au plafond
local function Cap()
  local t = (_G.date or os.date)("*t", Now())
  local start = (_G.time or os.time)({ year = (t.month == 1) and (t.year - 1) or t.year, month = NO.SEASON_START.month, day = NO.SEASON_START.day, hour = 0 })
  local days = math.max(1, math.floor((Now() - start) / 86400) + 1)
  return math.min(NO.DAILY_MAX * days, 5 * 20)   -- 14/12 → 02/01 : 20 jours
end
-- far : appris d'un autre joueur, pas de lui-même (demande du 14/12 : affiché lui aussi ; il a choisi « Me montrer », et ses chiffres restent plafonnés)
function NO.Note(name, g, d, far)
  name = NO.Full(name)
  g, d = tonumber(g), tonumber(d)
  if not name or name == Me() or not g or g < 0 then return false end
  local st = Store()
  if not st then return false end
  st.peers = type(st.peers) == "table" and st.peers or {}
  local cap = Cap()
  g = math.min(math.floor(g), cap)
  d = math.min(math.floor(d or g), g)
  local old = st.peers[name]
  if old then g, d = math.max(g, old.g), math.max(d, old.d) end   -- un compteur ne redescend pas
  if old and (g - old.g > NO.DAILY_MAX) then g, d = old.g + NO.DAILY_MAX, math.min(old.d + NO.DAILY_MAX, old.g + NO.DAILY_MAX) end   -- saut borné
  if not old then
    local n = 0
    for _ in pairs(st.peers) do n = n + 1 end
    if n >= NO.PEER_MAX and far then return false end
    if n >= NO.PEER_MAX then
      local oldest, at
      for k, v in pairs(st.peers) do if not at or v.t < at then oldest, at = k, v.t end end
      if oldest then st.peers[oldest] = nil end
    end
  end
  d = math.min(d, g)
  local same = far and old and old.g == g and old.d == d
  st.peers[name] = { g = g, d = d, t = same and old.t or Now(), first = old and old.first or Now(), far = (far and (not old or old.far)) or nil }
  return true
end
function NO.PrunePeers()
  local st = Store()
  if not st or not st.peers then return end
  for k, v in pairs(st.peers) do if Now() - v.t > NO.PEER_DAYS * 86400 then st.peers[k] = nil end end
end
-- prévenir les autres d'un cadeau : seulement si on participe ; jamais en combat ni en raid ; guilde, groupe et quelques joueurs du canal
function NO.Announce()
  if not (NO.Share() and NO.Visible()) or InRaidInstance() or (ns.InCombat and ns.InCombat()) then return false end
  local g, d = NO.MyCounts()
  local msg = string.format("G~%d~%d", g, d)
  if type(_G.IsInGuild) == "function" and _G.IsInGuild() then Send(msg, "GUILD") end
  local kind = GroupKind()
  if kind then Send(msg, kind) end
  local list = {}
  for _, c in pairs(NO.cands) do if c.src == 1 or (c.src == 4 and c.hasCard) then list[#list + 1] = c.name end end   -- ceux qui ont répondu
  table.sort(list)
  for i = 1, math.min(NO.ANNOUNCE_WHISPERS, #list) do Send(msg, "WHISPER", list[i]) end
  return true
end
-- mes autres personnages (même compte) : nom complet → { g, d }. Sans nom complet connu, un personnage n'est pas compté.
function NO.Alts()
  local out, chars = {}, ns.db and ns.db.chars
  if type(chars) ~= "table" then return out end
  local mine = ns.CharDB and ns.CharDB()
  local known = {}
  for _, c in pairs(chars) do
    local s = type(c) == "table" and c.noel
    if type(s) == "table" then for _, k in ipairs({ "sent", "recv" }) do for _, e in ipairs(type(s[k]) == "table" and s[k] or {}) do
      local first = type(e.n) == "string" and e.n:match("^(%S+) %S")
      if first then if known[first] == nil then known[first] = e.n elseif known[first] ~= e.n then known[first] = false end end
    end end end
  end
  for key, c in pairs(chars) do
    local s = type(c) == "table" and c ~= mine and c.noel
    local g = type(s) == "table" and tonumber(s.gifts) or 0
    if g > 0 then
      local name = s.me or known[tostring(key):match("^([^%-]+)") or ""] or nil
      if name and name ~= Me() then
        local d = 0
        for _ in pairs(type(s.to) == "table" and s.to or {}) do d = d + 1 end
        out[name] = { g = g, d = math.min(d, g) }
      end
    end
  end
  return out
end
-- les autres joueurs connus, sans mes propres personnages
local function Others()
  local st, alts, out = Store(), NO.Alts(), {}
  for name, v in pairs(st and st.peers or {}) do if not alts[name] and name ~= Me() then out[name] = v end end
  return out, alts
end
-- « P~Prénom Nom:cadeaux:destinataires;… » : ce que je sais des autres, pour que les totaux se rejoignent de proche en proche
NO.FAR_MAX = 8
NO.FAR_MSGS = 3
function NO.Gossip(to)
  local others, alts = Others()
  local list = {}
  for n, v in pairs(others) do if v.g > 0 and n ~= to then list[#list + 1] = { n, v } end end
  for n, v in pairs(alts) do if n ~= to then list[#list + 1] = { n, v } end end
  for i = #list, 2, -1 do local j = math.random(i) list[i], list[j] = list[j], list[i] end
  -- tous les lutins connus, en 3 messages au plus (24 noms) ; au-delà, un autre tirage au sort à la demande suivante
  local out, msg, n = {}, "P~", 0
  for _, e in ipairs(list) do
    if not e[1]:find("[:;~|]") then
      local part = string.format("%s:%d:%d;", e[1], e[2].g, e[2].d)
      if n >= NO.FAR_MAX or #msg + #part > 240 then
        out[#out + 1] = msg
        msg, n = "P~", 0
        if #out >= NO.FAR_MSGS then break end
      end
      msg, n = msg .. part, n + 1
    end
  end
  if n > 0 then out[#out + 1] = msg end
  return out
end
function NO.Hear(msg)
  local n, new = 0, false
  for name, g, d in msg:sub(3):gmatch("([^:;]+):(%d+):(%d+);") do
    n = n + 1
    if n > NO.FAR_MAX then break end
    if #g <= 6 and #d <= 6 and #name <= 60 and name:find("^%S+ %S+$") and not name:find("[%d%p%c]") and NO.Note(name, g, d, true) then new = true end
  end
  return new
end
-- total vu par mon addon : moi (si je participe) et les joueurs qui se sont montrés, jamais un total du serveur
function NO.Common()
  NO.PrunePeers()
  local total, who = 0, 0
  total = NO.MyCounts()   -- mes cadeaux comptent toujours ; je ne compte comme « joueur qui se montre » que si je me montre
  if NO.Share() then who = who + 1 end
  local others, alts = Others()
  for _, v in pairs(alts) do total = total + v.g end
  for _, v in pairs(others) do total, who = total + v.g, who + 1 end
  return total, who
end
-- lutins du moment : participants qui ont offert récemment, par ordre d'arrivée, sans rang ni nombre
function NO.Elves()
  NO.PrunePeers()
  local list = {}
  for name, v in pairs((Others())) do
    if v.g > 0 and Now() - v.t < NO.RECENT then list[#list + 1] = { name = name, first = v.first or v.t } end
  end
  table.sort(list, function(a, b) if a.first ~= b.first then return a.first < b.first end return a.name < b.name end)
  local out = {}
  for i = 1, math.min(NO.ELVES, #list) do out[i] = list[i].name end
  return out
end
-- Top 10 : par destinataires différents (pas par objets), participants seulement
function NO.Top()
  if not NO.TOP_ENABLED then return {} end
  NO.PrunePeers()
  local others, alts = Others()
  local list = {}
  for name, v in pairs(others) do if v.d > 0 then list[#list + 1] = { name = name, d = v.d } end end
  if NO.Share() then
    for name, v in pairs(alts) do if v.d > 0 then list[#list + 1] = { name = name, d = v.d } end end
    local _, d = NO.MyCounts()
    if d > 0 then list[#list + 1] = { name = Me() or "?", d = d, me = true } end
  end
  table.sort(list, function(a, b) if a.d ~= b.d then return a.d > b.d end return a.name < b.name end)
  while #list > 10 do table.remove(list) end
  return list
end
-- courrier reçu : un objet envoyé avec l'un de nos textes d'accueil, vu une seule fois
local function GreetingSubjects()
  local set = {}
  for _, g in pairs(GREET) do set[g[1]] = true end
  return set
end
function NO.ScanInbox()
  if type(_G.GetInboxNumItems) ~= "function" or type(_G.GetInboxHeaderInfo) ~= "function" then return end
  local s = Store()
  if not s then return end
  local subjects = GreetingSubjects()
  local used = {}
  local n = select(1, _G.GetInboxNumItems())
  for i = 1, tonumber(n) or 0 do
    local ok, _, _, sender, subject, money, cod, daysLeft, itemCount, _, wasReturned = pcall(_G.GetInboxHeaderInfo, i)
    sender, subject = Plain(sender), Plain(subject)
    if ok and not wasReturned   -- mon propre cadeau qui me revient n'est pas un cadeau reçu
      and type(sender) == "string" and type(subject) == "string" and subjects[subject] and ((tonumber(itemCount) or 0) > 0 or itemCount == true)
      and (tonumber(money) or 0) == 0 and (tonumber(cod) or 0) == 0 then
      -- clé = l'ÉCHÉANCE du courrier (maintenant + jours restants), qui ne bouge pas, et pas daysLeft, qui baisse sans cesse.
      -- Chaque courrier de la boîte est rapproché d'une marque différente (±0,1 jour) : deux vrais courriers du même joueur comptent deux fois.
      local due = Now() / 86400 + (tonumber(daysLeft) or 0)
      local hit
      for j, mk in ipairs(s.mail) do
        if not used[j] and mk.s == sender and math.abs((tonumber(mk.due) or 0) - due) <= 0.1 then hit = j break end
      end
      if hit then used[hit] = true
      else
        s.mail[#s.mail + 1] = { s = sender, due = due, t = Now() }
        used[#s.mail] = true
        Log("recv", NO.Full(sender) or sender)
      end
    end
  end
  -- on oublie les anciennes marques (30 jours au plus)
  for k, t in pairs(s.seen) do if Now() - (tonumber(t) or 0) > 30 * 86400 then s.seen[k] = nil end end
  for j = #s.mail, 1, -1 do if Now() - (tonumber(s.mail[j].t) or 0) > 30 * 86400 then table.remove(s.mail, j) end end
  if ns.PU_Noel_Changed then pcall(ns.PU_Noel_Changed) end
end

------------------------------------------------------------------------------
-- /drop noel diag : une ligne par voie (canal, guilde, groupe, proche) + un chuchotement d'addon à soi-même.
-- Rien n'est envoyé aux autres ; les noms sont masqués (x à la place des lettres : seule la forme se voit).
------------------------------------------------------------------------------
local function Mask(s)
  if type(s) ~= "string" then return "?" end
  -- \1 et pas \0 : le jeu tourne en Lua 5.1, où un zéro coupe le motif (« malformed pattern »)
  return (s:gsub("[\1-\127\194-\244][\128-\191]*", function(c) if c:match("^%a$") or #c > 1 then return "x" end return c end))
end
NO.Mask = Mask
local function Ago(t) if not t then return "jamais" end return string.format("il y a %d s", math.max(0, math.floor(Clock() - t))) end
local function LastLine(lane)
  local l = NO.lastMsg[lane]
  if not l then return "aucun message reçu" end
  return string.format("%d message(s) reçu(s), le dernier %s", l.n, Ago(l.at))
end
local function Later(fn, d)
  if type(_G.C_Timer) == "table" and type(_G.C_Timer.After) == "function" then _G.C_Timer.After(d, fn) else fn() end
end
function NO.Lanes()
  local L = {}
  local bySrc = { 0, 0, 0, 0 }
  for _, c in pairs(NO.cands) do bySrc[c.src] = (bySrc[c.src] or 0) + 1 end
  local function Found(i) return string.format(" ; joueurs trouvés par cette voie : %d", bySrc[i] or 0) end
  -- canal
  local cn = NO.ChannelName()
  if not NO.Share() then
    L[#L + 1] = "canal : éteint (« Me montrer aux autres » est sur non), rien n'est lu ni envoyé"
  else
    local id, mine, count = ChannelId(), ScanDisplay()
    local _, cnt = ScanDisplay()
    local st = id and ("rejoint (n° " .. id .. ")") or "PAS rejoint"
    local lock = RosterLocked() and " ; lecture de la liste bloquée (combat, chat verrouillé ou fenêtre des canaux ouverte)" or ""
    local brake = (NO.brakeUntil and Clock() < NO.brakeUntil) and " ; FREIN : trop de « aucun joueur », plus de chuchotements au canal" or ""
    L[#L + 1] = string.format("canal %s : %s ; rang dans la liste : %s ; membres selon le jeu : %s ; %d nom(s) lus (%s)%s%s", cn, st,
      tostring(mine or "absent"), tostring(cnt or "?"), #NO.Roster(), Ago(NO.dir.at), lock, brake)
    local ev = NO.rosterEv
    local okN, nd = pcall(_G.GetNumDisplayChannels or function() return "?" end)
    L[#L + 1] = string.format("canal, liste du jeu : %s lignes ; demandée %s ; réponses : %s", okN and tostring(nd) or "erreur", Ago(NO.dir.askedAt),
      ev and string.format("%d, la dernière %s (rang %s, %s membres)", ev.n, Ago(ev.at), ev.index, ev.count) or "aucune")
    L[#L + 1] = "canal, dernier envoi (ok/code du jeu) : " .. tostring(NO.lastRes or "aucun")
    local x = NO.rx
    if NO.lastErr then L[#L + 1] = "ERREUR à la réception : " .. NO.lastErr end
    L[#L + 1] = string.format("canal, détail : demandes reçues %d, réponses envoyées %d, retenues %d ; fiches reçues %d, totaux reçus %d", x.Q, x.sent, x.held, x.C, x.P + x.G)
    L[#L + 1] = "canal, chuchotements reçus : " .. LastLine("whisper") .. string.format(" ; demandes envoyées : %d (la dernière %s)", NO.qSent, Ago(NO.qAt)) .. Found(1)
  end
  -- guilde
  local inG = type(_G.IsInGuild) == "function" and _G.IsInGuild()
  L[#L + 1] = "guilde : " .. (inG and "dans une guilde" or "pas de guilde") .. " ; " .. LastLine("guild") .. Found(2)
  -- groupe
  local kind = GroupKind()
  local nG = type(_G.GetNumGroupMembers) == "function" and tonumber(_G.GetNumGroupMembers()) or 0
  L[#L + 1] = "groupe : " .. (kind and (kind == "RAID" and "raid" or "groupe") .. " de " .. nG or "pas de groupe") .. " ; " .. LastLine("group") .. Found(3)
  -- proche (plaques, survol, cible)
  local near = 0
  for _, c in pairs(NO.cands) do if c.src == 4 then near = near + 1 end end
  L[#L + 1] = string.format("proche : %d joueur(s) vus par plaque, survol ou cible ; dernier ajout %s", near, Ago(NO.nearAt))
  -- ce que font les autres joueurs : le point non prouvé
  local cs, jobs = NO.castStat, 0
  for _, a in pairs(NO.act) do if Clock() - a.at <= NO.ACT_TTL then jobs = jobs + 1 end end
  local lastTxt = "aucun"
  if cs.last then
    lastTxt = string.format("%s (sort n° %s%s, %s)", cs.last.skill or "fabrication d'un métier non reconnu", tostring(cs.last.spell or "?"), cs.last.trade and ", sort de métier" or "", Ago(cs.last.at))
  end
  L[#L + 1] = string.format("métiers vus : %d ; dernier sort de métier d'un autre joueur : %s ; sorts d'autres joueurs (cible, survol, plaques) : %d événement(s), %d lisible(s), %d illisible(s)%s",
    jobs, lastTxt, cs.events, cs.readable, cs.hidden, (cs.events == 0) and " — aucun événement reçu : Forever ne donne peut-être pas les sorts des autres, ou personne n'a lancé de sort devant toi" or "")
  -- déjà servis : cachés de la liste pendant 24 h
  local hidden = {}
  local s = Store()
  if s then for _, e in ipairs(s.sent) do if e.t and Now() - e.t < 86400 then hidden[e.n] = true end end end
  local nh, listed, known = 0, #NO.List(), 0
  for _ in pairs(hidden) do nh = nh + 1 end
  for _ in pairs(NO.cands) do known = known + 1 end
  local names = {}
  for n in pairs(NO.cands) do if hidden[n] then names[#names + 1] = Mask(n) end end
  L[#L + 1] = string.format("liste : %d joueur(s) connu(s), %d proposé(s), %d déjà servi(s) dans les dernières 24 h donc cachés%s", known, listed, nh,
    #names > 0 and (" (présents mais cachés : " .. table.concat(names, ", ") .. ")") or "")
  return L
end
function NO.SelfTest(done)
  local me = Me()
  if not me then done({ "chuchotement à soi-même : nom du personnage inconnu" }) return end
  local forms = { me }
  local realm = type(_G.GetNormalizedRealmName) == "function" and _G.GetNormalizedRealmName() or (type(_G.GetRealmName) == "function" and _G.GetRealmName())
  if type(realm) == "string" and realm ~= "" then forms[2] = me .. "-" .. realm:gsub("%s", "") end
  local out = {}
  local function try(i)
    if i > #forms then done(out) return end
    NO.selfTest = { msg = "T~" .. tostring(math.random(1, 999999)) }
    local sent = Send(NO.selfTest.msg, "WHISPER", forms[i])
    Later(function()
      local st = NO.selfTest
      out[#out + 1] = string.format("chuchotement d'addon à soi-même, adresse %s : %s", Mask(forms[i]),
        st and st.got and string.format("REÇU via %s, expéditeur vu sous la forme %s", tostring(st.dist), Mask(st.sender))
        or (sent and "envoyé mais rien reçu en 2 s" or "refusé par le jeu"))
      try(i + 1)
    end, 2)
  end
  try(1)
end
function NO.Diag(print)
  local out = {}
  print = print or function(l) out[#out + 1] = l end
  if NO.Share() then NO.dir.askedAt = nil NO.RequestRoster() end   -- demande locale de la liste au jeu : rien n'est envoyé aux autres
  NO.SelfTest(function(selfLines)
    for _, l in ipairs(NO.Lanes()) do print("Noël diag — " .. l) end
    for _, l in ipairs(selfLines) do print("Noël diag — " .. l) end
    NO.selfTest = nil
    if #out == 0 then return end
    -- montré dans une fenêtre à copier ; repli : le chat (rien n'est gardé dans les réglages)
    local DW = ns.DebugWindow
    if not (DW and DW.Show and pcall(DW.Show, out, { title = "Noël diag (Ctrl+C pour copier)" })) and ns.Print then
      for _, l in ipairs(out) do ns.Print(l) end
    end
  end)
end

------------------------------------------------------------------------------
-- Commande /drop noel [essai|montre|cache]
------------------------------------------------------------------------------
ns.SlashExt = ns.SlashExt or {}
ns.SlashExt.noel = function(rest)
  local raw = tostring(rest or "")
  rest = raw:lower()
  if rest == "diag" then NO.Diag() return end
  -- /drop noel ajoute Prénom Nom : ajoute un joueur à la liste (pour essayer seul, sans autre client en ligne)
  local who = raw:match("^%s*[Aa][Jj][Oo][Uu][Tt][Ee]%s+(.-)%s*$")
  if who and who ~= "" then
    if not NO.Visible() then
      if ns.Print then ns.Print(Tr["Onglet Noël : seulement du 15/12 au 02/01."]) end
      return
    end
    local ok = NO.Add(who, 1)
    if ok then NO.Query(NO.Full(who), 1) end   -- s'il a Dropamine et se montre, sa fiche arrive
    if ns.Print then ns.Print(ok and ("Noël : " .. (NO.Full(who) or who) .. " ajouté à la liste.") or "Noël : il faut un prénom et un nom de famille (« /drop noel ajoute Prénom Nom »).") end
    local PU = ns.ProgressUI
    if ok and PU and PU.Open then pcall(PU.Open, "noel") end
    return
  end
  if not NO.Visible() then
    if ns.Print then ns.Print(Tr["Onglet Noël : seulement du 15/12 au 02/01."]) end
    return
  end
  local PU = ns.ProgressUI
  if PU and PU.Open then pcall(PU.Open, "noel") end
  if PU and PU.SetTab then pcall(PU.SetTab, "noel") end
end

if ns.On then
  local c = CI()
  if c and type(c.RegisterAddonMessagePrefix) == "function" then pcall(c.RegisterAddonMessagePrefix, NO.PREFIX) end
  ns.On("CHAT_MSG_ADDON", function(_, ...)
    local ok, err = pcall(NO.OnMessage, ...)
    if not ok then NO.lastErr = tostring(err) end   -- montré par /drop noel diag : une erreur muette a déjà caché des joueurs
  end)
  ns.On("NAME_PLATE_UNIT_ADDED", function(_, unit) pcall(NO.OnPlate, unit) end)
  ns.On("UNIT_SPELLCAST_START", function(_, unit, ...) pcall(NO.OnCast, unit, ...) end)
  ns.On("UNIT_SPELLCAST_CHANNEL_START", function(_, unit, ...) pcall(NO.OnCast, unit, ...) end)
  ns.On("UPDATE_MOUSEOVER_UNIT", function() pcall(NO.OnHover, "mouseover") end)
  ns.On("PLAYER_TARGET_CHANGED", function() pcall(NO.OnHover, "target") end)
  ns.On("CHANNEL_ROSTER_UPDATE", function(_, ...) pcall(NO.OnRoster, ...) end)
  ns.On("ADDON_ACTION_BLOCKED", function(_, addon, func)
    if addon == "Dropamine" and type(func) == "string" and (func:find("SetSelectedDisplayChannel", 1, true) or func:find("GetChannelRosterInfo", 1, true)) then NO.blockedAt = Clock() end
  end)
  local addFilter = rawget(_G, "ChatFrame_AddMessageEventFilter") or (rawget(_G, "ChatFrameUtil") and _G.ChatFrameUtil.AddMessageEventFilter)
  if type(addFilter) == "function" then pcall(addFilter, "CHAT_MSG_SYSTEM", NO.HideNotFound) end
  ns.On("MAIL_SEND_INFO_UPDATE", function() pcall(NO.OnMailItems) end)
  ns.On("MAIL_SEND_SUCCESS", function() pcall(NO.OnSendSuccess) end)
  ns.On("MAIL_INBOX_UPDATE", function() if NO.Visible() then pcall(NO.ScanInbox) end end)
  ns.On("PLAYER_ENTERING_WORLD", function()
    -- accord donné avec l'ancien texte (sans le site) : il faut le redonner avec le nouveau
    local u = UI()
    if u and u.noelShare == true and (u.noelConsent ~= NO.CONSENT or (u.noelYear and u.noelYear ~= NO.SeasonYear())) then u.noelShare = false NO.Leave() end   -- ou donné pour un Noël passé
    pcall(NO.NewSeason)
    local function later(fn, d) if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(d, fn) else fn() end end
    if not NO._ticker and _G.C_Timer and _G.C_Timer.NewTicker then NO._ticker = _G.C_Timer.NewTicker(15, function() pcall(NO.Tick) end) end
    later(function() if select(2, pcall(NO.Join)) == true then NO.RosterSoon() end end, 30)   -- laisse les canaux du joueur se remettre en place d'abord
  end)
  if type(_G.hooksecurefunc) == "function" then
    if type(rawget(_G, "SendMail")) == "function" then
      NO._hooked = pcall(_G.hooksecurefunc, "SendMail", function(target, subject) NO.OnSendMail(target, subject) end)
    elseif type(rawget(_G, "C_Mail")) == "table" and type(_G.C_Mail.SendMail) == "function" then
      NO._hooked = pcall(_G.hooksecurefunc, _G.C_Mail, "SendMail", function(target, subject) NO.OnSendMail(target, subject) end)
    end
  end
end
