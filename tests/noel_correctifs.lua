-- 3.22.1 : correctifs de relecture de Noël (courrier reçu, accord avant tout envoi, relais P~, bornes, liste du canal, mémoire, fin de saison)
-- Usage : lua tests/noel_correctifs.lua
package.path = "./?.lua;" .. package.path
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

local clock, day = 1000, os.time({ year = 2026, month = 12, day = 16, hour = 12 })
_G.time = function(t) if t then return os.time(t) end return day end
_G.GetTime = function() return clock end
_G.UnitName = function(u) if u == "player" then return "Ray", "Mox" end local x = _G._unitName and _G._unitName[u] if x then return x[1], x[2] end end
_G.GetRealmName = function() return "Royaume" end
local sent = {}
_G.C_ChatInfo = { RegisterAddonMessagePrefix = function() end,
  SendAddonMessage = function(p, m, k, t) sent[#sent + 1] = { p = p, m = m, k = k, t = t } return 0 end }
_G.IsInGuild = function() return true end
_G.IsInGroup = function() return true end
_G.IsInRaid = function() return false end
_G.IsInInstance = function() return false, "none" end
local joined = {}
_G.JoinChannelByName = function(n) joined[#joined + 1] = n end
_G.GetChannelName = function() return 0 end
_G.LeaveChannelByName = function() end

local store = { sheet = { level = 31, classFile = "DRUID", professions = {
  { id = "cooking", name = "Cuisine", rank = 120, max = 150 }, { id = "fishing", name = "Pêche", rank = 75, max = 75 } } } }
local ui = {}
local handlers = {}
local ns = { db = { ui = ui }, CharDB = function() return store end, L = setmetatable({}, { __index = function(_, k) return k end }),
  Print = function() end, InCombat = function() return false end, LangCode = function() return "fr" end,
  On = function(e, f) handlers[e] = handlers[e] or {} table.insert(handlers[e], f) end,
  CatalogById = function(id) return { id = id, name = id:sub(1, 1):upper() .. id:sub(2) } end,
  CatalogDisplayName = function(e) return e.name end, SlashExt = {} }
assert(loadfile("Noel.lua"))("Dropamine", ns)
local NO = ns.Noel
local function fire(e, ...) for _, f in ipairs(handlers[e] or {}) do f(e, ...) end end

-- ===== 3.22.1 : correctifs de relecture =====
ns.db.ui.noelShare = false
ns.NoelOpen = nil
local function peerG(n) return store.noel and store.noel.peers and store.noel.peers[n] and store.noel.peers[n].g end

-- 1. courrier reçu : compté une seule fois même quand daysLeft baisse ; deux vrais courriers = deux
do
  store.noel = nil
  local m = { { sender = "Ann Vale", subject = "Joyeux Noël !", money = 0, cod = 0, days = 29.9, items = 1 } }
  _G.GetInboxNumItems = function() return #m end
  _G.GetInboxHeaderInfo = function(i) local x = m[i] return nil, nil, x.sender, x.subject, x.money, x.cod, x.days, x.items end
  fire("MAIL_INBOX_UPDATE")
  local _, got = NO.Book()
  check(got == 1, "courrier reçu : compté une fois (" .. tostring(got) .. ")")
  for h = 1, 6 do   -- toutes les 2 h 24 : daysLeft baisse de 0,1
    day = day + 8640 clock = clock + 8640 m[1].days = m[1].days - 0.1
    fire("MAIL_INBOX_UPDATE")
  end
  _, got = NO.Book()
  check(got == 1, "courrier reçu : pas recompté quand daysLeft baisse (" .. tostring(got) .. ")")
  m[2] = { sender = "Ann Vale", subject = "Joyeux Noël !", money = 0, cod = 0, days = 29.9 - 0.6 + 0.5, items = 1 }   -- un autre courrier, arrivé plus tard
  fire("MAIL_INBOX_UPDATE") fire("MAIL_INBOX_UPDATE")
  _, got = NO.Book()
  check(got == 2, "deux vrais courriers du même joueur : deux (" .. tostring(got) .. ")")
  m[3] = { sender = "Ann Vale", subject = "Joyeux Noël !", money = 0, cod = 0, days = m[2].days, items = 1 }   -- même échéance, au même instant
  fire("MAIL_INBOX_UPDATE") fire("MAIL_INBOX_UPDATE")
  _, got = NO.Book()
  check(got == 3, "deux courriers arrivés ensemble : les deux comptent (" .. tostring(got) .. ")")
end

-- 2. NO.Ask : rien ne part sans l'accord du joueur
do
  ui.noelShare = false
  sent = {} NO._askedAt = -9999
  NO.Ask(true)
  local q = 0 for _, x in ipairs(sent) do if x.m == "Q" then q = q + 1 end end
  check(q == 0, "sans « Me montrer » : aucun Q envoyé (" .. q .. ")")
  ui.noelShare = true sent = {} NO._askedAt = -9999
  NO.Ask(true)
  q = 0 for _, x in ipairs(sent) do if x.m == "Q" then q = q + 1 end end
  check(q >= 1, "avec « Me montrer » : Q envoyé à la guilde ou au groupe")
  ui.noelShare = false
end

-- 3. P~ : au plus FAR_MSGS messages par demande et par expéditeur
do
  store.noel = nil ui.noelShare = true
  NO.askedAt["Ann Vale"] = clock
  local names = { "Aaa Bbb", "Ccc Ddd", "Eee Fff", "Ggg Hhh", "Iii Jjj" }
  for i, nm in ipairs(names) do clock = clock + 1 NO.OnMessage("DropNoel", "P~" .. nm .. ":2:2;", "WHISPER", "Ann Vale") end
  local kept = 0 for _, nm in ipairs(names) do if peerG(nm) then kept = kept + 1 end end
  check(kept == NO.FAR_MSGS, "P~ : " .. NO.FAR_MSGS .. " messages au plus par demande (" .. kept .. ")")
  NO.askedAt["Ann Vale"] = clock + 1 clock = clock + 2   -- nouvelle demande : le compte repart
  NO.OnMessage("DropNoel", "P~Kkk Lll:2:2;", "WHISPER", "Ann Vale")
  check(peerG("Kkk Lll"), "P~ : une nouvelle demande rouvre le relais")
  ui.noelShare = false
end

-- 4. valeurs reçues : bornes
do
  check(NO.Decode("C~61~MAGE~cooking:100:150~0~0") == nil, "fiche : niveau 61 refusé")
  check(NO.Decode("C~60~MAGE~cooking:300:300~0~0") ~= nil, "fiche : niveau 60, rang 300 / 300 acceptés")
  check(NO.Decode("C~40~MAGE~cooking:301:300~0~0") == nil, "fiche : rang 301 refusé")
  check(NO.Decode("C~40~MAGE~cooking:100:301~0~0") == nil, "fiche : plafond 301 refusé")
  check(NO.Decode("C~40~MAGE~cooking:100:150~1234567~0") == nil, "fiche : nombre de 7 chiffres refusé")
  check(NO.Decode("C~40~MAGE~cooking:100:150~999999~5") ~= nil, "fiche : 6 chiffres acceptés")
  store.noel = nil ui.noelShare = true clock = clock + 100
  NO.OnMessage("DropNoel", "G~1234567~5", "GUILD", "Bob Vale")
  check(not peerG("Bob Vale"), "G~ : nombre de 7 chiffres refusé")
  NO.askedAt["Bob Vale"] = clock
  NO.OnMessage("DropNoel", "P~Mmm Nnn:1234567:2;", "WHISPER", "Bob Vale")
  check(not peerG("Mmm Nnn"), "P~ : nombre de 7 chiffres refusé")
  ui.noelShare = false
end

-- 5. liste du canal : seulement celle qu'on a demandée
do
  ui.noelShare = true
  local members = { "Rr Aa", "Ss Bb", "Tt Cc" }
  _G.GetNumDisplayChannels = function() return 2 end
  _G.GetChannelDisplayInfo = function(i) if i == 1 then return "General", false, 1, 1, 9 end return "DropamineNoelA", false, 2, 5, #members end
  _G.SetSelectedDisplayChannel = function() end
  _G.C_ChatInfo.GetChannelRosterInfo = function(idx, k) if idx == 2 and members[k] then return members[k], nil, nil, "g" .. k end end
  _G.UnitFactionGroup = function() return "Alliance" end
  _G.UnitGUID = function() return "moi" end
  _G.InCombatLockdown = function() return false end
  NO.dir = { names = {}, count = 0, index = 2 }
  fire("CHANNEL_ROSTER_UPDATE", 2, 3)
  check(#NO.Roster() == 0, "liste : un événement qu'on n'a pas demandé est ignoré")
  clock = clock + 1000 NO.dir.askedAt = nil
  check(NO.RequestRoster(), "liste : demande faite")
  fire("CHANNEL_ROSTER_UPDATE", 2, 3)
  check(#NO.Roster() == 3, "liste : la liste demandée est lue (" .. #NO.Roster() .. ")")
  clock = clock + 100
  NO.dir.names, NO.dir.count = {}, 0
  fire("CHANNEL_ROSTER_UPDATE", 2, 3)
  check(#NO.Roster() == 0, "liste : après la fenêtre de lecture, plus rien n'est traité")
  ui.noelShare = false
end

-- 7. joueurs en mémoire : les inconnus proches partent d'abord
do
  NO.cands = {}
  for i = 1, NO.MAX_CAND do clock = clock + 1 NO.Add("Pro " .. string.char(65 + i % 26) .. string.char(97 + math.floor(i / 26)), 1, { level = 30, class = "MAGE", profs = {} }) end
  clock = clock + 1 NO.Add("Near One", 4, nil, "Near One", { level = 20 })
  clock = clock + 1 NO.Add("Near Two", 4, nil, "Near Two", { level = 20 })
  clock = clock + 1 NO.Add("Zed Nouveau", 1, { level = 30, class = "MAGE", profs = {} })
  local cards, near = 0, 0
  for _, c in pairs(NO.cands) do if c.hasCard then cards = cards + 1 elseif c.src == 4 then near = near + 1 end end
  check(near == 0 and NO.cands["Zed Nouveau"], "40 places : les inconnus proches partent avant les joueurs Dropamine (" .. near .. " restent)")
  NO.cands = {}
end

-- 8. fin de saison : rien n'est gardé, le canal est quitté, l'accord retombe
do
  ui.noelShare = true
  local left = {}
  _G.LeaveChannelByName = function(n) left[#left + 1] = n end
  day = os.time({ year = 2027, month = 1, day = 3, hour = 12 }) clock = clock + 1000
  store.noel = nil NO.cands = {}
  NO.OnMessage("DropNoel", "C~40~MAGE~cooking:100:150~0~0", "GUILD", "Hors Saison")
  check(not NO.cands["Hors Saison"], "hors saison : un message reçu ne laisse rien")
  fire("PLAYER_ENTERING_WORLD")
  check(not NO.Visible() and ui.noelShare == false, "hors saison : « Me montrer » repasse à non")
  check(left[1] == "DropamineNoelA", "hors saison : le canal est quitté")
  day = os.time({ year = 2026, month = 12, day = 16, hour = 12 })
  ui.noelShare = true clock = clock + 1000 NO._seasonAt = nil
  check(NO.Visible(), "saison suivante : visible")
  day = os.time({ year = 2027, month = 1, day = 3, hour = 12 }) clock = clock + 1000
  NO.Visible()   -- le passage au 3 janvier, en jeu, suffit aussi
  check(ui.noelShare == false, "fin de saison en cours de jeu : « Me montrer » repasse à non")
  day = os.time({ year = 2026, month = 12, day = 16, hour = 12 }) clock = clock + 1000
end

-- 8b. lettre envoyée sans objet : pas un cadeau
do
  ui.noelShare = false store.noel = nil NO._seasonAt = nil clock = clock + 1000
  NO.Visible()
  local before = select(1, NO.MyCounts())
  NO.pending = { name = "Ann Vale", at = clock }
  NO._items = 0
  NO.OnSendMail("Ann Vale", "Joyeux Noël !")
  NO.OnSendSuccess()
  check(select(1, NO.MyCounts()) == before, "lettre sans objet : pas comptée comme un cadeau")
  NO.pending = { name = "Ann Vale", at = clock }
  NO._items = 1
  NO.OnSendMail("Ann Vale", "Joyeux Noël !")
  NO.OnSendSuccess()
  check(select(1, NO.MyCounts()) == before + 1, "lettre avec objet : comptée")
end

-- joueurs d'avant 60 proposés d'abord
do
  local keep, oldList, oldAct = NO.cands, NO.List, NO.Activity
  local L = {}
  NO.List = function() return L end
  NO.Activity = function() return nil end
  local function count(cur)
    local n = {}
    for _ = 1, 2000 do local c = NO.Pick(cur) n[c.name] = (n[c.name] or 0) + 1 end
    return n
  end
  L = { { name = "Soixante", src = 1, level = 60 }, { name = "Vingt", src = 4, level = 20 } }
  check(count(nil).Soixante == nil, "un niveau 20 tout proche passe avant un 60 du canal")
  L = { { name = "Dix", src = 1, level = 10 }, { name = "Cinquante", src = 1, level = 50 }, { name = "Soixante", src = 1, level = 60 } }
  local n = count(nil)
  check(not n.Soixante and n.Dix > n.Cinquante and n.Cinquante > 0, "le plus bas sort plus souvent, l'autre sort aussi")
  check(count("Dix").Cinquante == 2000, "« un autre » ne répète pas le joueur actuel")
  L = { { name = "Soixante", src = 1, level = 60 }, { name = "Inconnu", src = 1 } }
  n = count(nil)
  check(n.Soixante and n.Inconnu, "personne avant 60 : les 60 et les niveaux inconnus sont proposés")
  L = { { name = "Soixante", src = 1, level = 60 } }
  check(NO.Pick("Soixante").name == "Soixante", "un seul joueur, niveau 60 : proposé")
  L = {}
  check(NO.Pick(nil) == nil, "liste vide")
  NO.List, NO.Activity, NO.cands = oldList, oldAct, keep
end

-- 3.22.2 : accord pour le site, champ « nl », « déjà gâtés »
do
  ui.noelShare = false ui.noelConsent = nil store.noel = nil NO._seasonAt = nil clock = clock + 1000 day = os.time({ year = 2026, month = 12, day = 16, hour = 12 })
  check(NO.ExportField() == nil, "champ nl : absent si « Me montrer » est éteint")
  ui.noelShare = true
  check(NO.ExportField() == nil, "champ nl : absent avec un accord donné avant le texte du site")
  NO.SetShare(true)
  check(ui.noelConsent == NO.CONSENT, "accord : enregistré avec la version du texte")
  store.noel = { gifts = 7, to = { ["Ann Vale"] = true, ["Bob Vale"] = true, ["Cyd Vale"] = true, ["Dan Vale"] = true, ["Eve Vale"] = true } }
  local f = NO.ExportField()
  check(f == "nl=7~5", "champ nl : cadeaux ~ joueurs différents (" .. tostring(f) .. ")")
  check(not f:find("Vale"), "champ nl : jamais un nom")
  store.noel.gifts = 3
  check(NO.ExportField() == "nl=3~3", "champ nl : joueurs différents <= cadeaux")
  store.noel.gifts = 99999
  check(NO.ExportField() == "nl=100~5", "champ nl : jamais plus que la saison ne permet")
  day = os.time({ year = 2027, month = 1, day = 3, hour = 12 }) clock = clock + 1000
  check(NO.ExportField() == nil, "champ nl : absent hors saison")
  ui.noelShare = true ui.noelConsent = NO.CONSENT
  day = os.time({ year = 2026, month = 12, day = 16, hour = 12 }) clock = clock + 1000
  NO.SetShare(false)
  check(ui.noelConsent == nil and NO.ExportField() == nil, "décoché : l'accord est retiré, plus de champ")
  -- première connexion en 3.22.2 avec l'ancien accord : remis sur « non »
  ui.noelShare = true ui.noelConsent = nil
  fire("PLAYER_ENTERING_WORLD")
  check(ui.noelShare == false, "ancien accord : remis sur « non » à la connexion")
  ui.noelShare = true ui.noelConsent = NO.CONSENT
  fire("PLAYER_ENTERING_WORLD")
  check(ui.noelShare == true, "accord donné avec le nouveau texte : conservé")
  ui.noelShare = false ui.noelConsent = nil
  -- déjà gâtés
  store.noel = { sent = { { n = "Tao Vale", t = day - 3600 }, { n = "Eve Kerr", t = day - 90000 } }, gifts = 2, to = {} }
  NO.cands = {} clock = clock + 10
  NO.Add("Tao Vale", 4, nil, "Tao Vale", { level = 20 }) NO.Add("Eve Kerr", 4, nil, "Eve Kerr", { level = 20 }) NO.Add("Zed Lang", 4, nil, "Zed Lang", { level = 20 })
  local sv = NO.Served()
  check(#sv == 1 and sv[1] == "Tao Vale", "déjà gâtés : seulement ceux de moins de 24 h et encore connus (" .. #sv .. ")")
  NO.cands = {}
end

-- les textes de « Me montrer » tiennent dans leur cadre (4 lignes de 382 px au plus) en 7 langues, et disent le site
do
  local function loc(file, tag, key)
    local fh = assert(io.open(file, "rb")) local src = fh:read("*a"):gsub("\r", "") fh:close()
    return src:match("\n" .. tag .. '%["' .. key:gsub("%p", "%%%0") .. '"%] = "(.-)"\n')
  end
  local keys = {
    "Les autres Dropamine voient ton nom, ton niveau, tes métiers et tes cadeaux, ainsi que le nom et les cadeaux de tes autres personnages qui en ont offert. Nom et cadeaux peuvent aussi paraître sur dropamine.app.",
    "Éteint : personne ne te voit, et rien n'est envoyé. Coche pour apparaître dans la liste des autres joueurs Dropamine ; ton nom et ton nombre de cadeaux peuvent alors aussi paraître sur dropamine.app.",
    "Déjà gâtés aujourd'hui : %s. Ils reviendront demain." }
  local function len(s) local n = 0 for _ in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end return n end
  for _, l in ipairs({ { "Locales/enUS.lua", "E", 5.3 }, { "Locales/deDE.lua", "T", 5.5 }, { "Locales/esES.lua", "T", 5.3 }, { "Locales/itIT.lua", "T", 5.3 }, { "Locales/ptBR.lua", "T", 5.3 }, { "Locales/ruRU.lua", "T", 6.2 } }) do
    for i, k in ipairs(keys) do
      local v = loc(l[1], l[2], k)
      check(v ~= nil, l[1] .. " : texte " .. i .. " traduit")
      if v and i < 3 then
        check(v:find("dropamine.app", 1, true), l[1] .. " : le site est nommé (" .. i .. ")")
        check(math.ceil(len(v) * l[3] * 1.1 / 382) <= 4, l[1] .. " : texte " .. i .. " tient en 4 lignes (" .. len(v) .. " signes)")
      end
      if v and i == 3 then check(len(v:gsub("%%s", "Tao Vale, Eve Kerr (+9)")) * l[3] <= 382, l[1] .. " : « déjà gâtés » sur une ligne") end
    end
  end
  for i, k in ipairs(keys) do
    if i < 3 then check(math.ceil(len(k) * 5.6 * 1.1 / 382) <= 4, "français : texte " .. i .. " tient en 4 lignes (" .. len(k) .. " signes)") end
  end
end

-- relecture du 14/12 : courrier renvoyé, lettre vide, accord d'un autre Noël
do
  local oldN, oldH, oldI = _G.GetInboxNumItems, _G.GetInboxHeaderInfo, _G.GetSendMailItem
  store.noel = nil day = os.time({ year = 2026, month = 12, day = 16, hour = 12 }) clock = clock + 1000 NO._seasonAt = nil
  local back = true
  _G.GetInboxNumItems = function() return 1 end
  _G.GetInboxHeaderInfo = function() return nil, nil, "Ann Vale", "Merry Christmas!", 0, 0, 29, 1, false, back end
  NO.ScanInbox()
  local _, r = NO.Book() check(r == 0, "mon cadeau renvoyé n'est pas un cadeau reçu")
  back = false NO.ScanInbox()
  _, r = NO.Book() check(r == 1, "un vrai cadeau reçu est toujours compté")
  _G.GetInboxNumItems, _G.GetInboxHeaderInfo = oldN, oldH
  -- l'événement des objets n'a jamais eu lieu : la préparation compte elle-même
  local oldOpen = NO.MailOpen NO.MailOpen = function() return true end
  NO._items = nil _G.GetSendMailItem = function() return nil end
  local before = NO.MyCounts()
  check(NO.Prepare("Zed Vale") == true, "courrier préparé")
  NO.OnSendMail("Zed Vale", "Merry Christmas!") NO.OnSendSuccess()
  check(NO.MyCounts() == before, "lettre vide sans événement du jeu : pas comptée")
  NO.Prepare("Zed Vale") _G.GetSendMailItem = function(i) if i == 1 then return "Étoffe de lin" end end NO.OnMailItems()
  NO.OnSendMail("Zed Vale", "Merry Christmas!") NO.OnSendSuccess()
  check(NO.MyCounts() == before + 1, "avec un objet : comptée")
  NO.MailOpen, _G.GetSendMailItem = oldOpen, oldI
  -- d'un Noël à l'autre
  NO.SetShare(true) fire("PLAYER_ENTERING_WORLD")
  check(NO.Share() and ui.noelYear == 2026 and store.noel.year == 2026, "même Noël : accord gardé")
  day = os.time({ year = 2027, month = 1, day = 1, hour = 12 }) clock = clock + 1000 fire("PLAYER_ENTERING_WORLD")
  check(NO.Share() and NO.MyCounts() == before + 1, "1er janvier : toujours le même Noël")
  day = os.time({ year = 2027, month = 12, day = 16, hour = 12 }) clock = clock + 1000 fire("PLAYER_ENTERING_WORLD")
  check(not NO.Share() and NO.MyCounts() == 0, "Noël suivant : l'accord est redemandé, le compteur repart de zéro")
  day = os.time({ year = 2026, month = 12, day = 16, hour = 12 }) clock = clock + 1000 store.noel = nil ui.noelShare = false ui.noelConsent = nil ui.noelYear = nil NO._seasonAt = nil
end

print(fail == 0 and "OK : correctifs 3.22.1" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
