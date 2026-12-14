-- 3.22.0 (essai) : l'onglet Noël, partie logique (Noel.lua) : saison, joueurs trouvés et leur ordre, messages d'addon,
-- courrier préparé (jamais envoyé, jamais d'argent), limite du jour, carnet local, rien dans l'export du site.
-- Usage, depuis la racine de l'addon : lua tests/noel.lua (code 1 en cas d'échec)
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

-- saison : du 15/12 au 02/01, le reste de l'année rien
local function at(m, d) clock = clock + 100 day = os.time({ year = m == 1 and 2027 or 2026, month = m, day = d, hour = 12 }) end
at(12, 13) check(not NO.InSeason() and not NO.Visible(), "13/12 : hors saison")
at(12, 14) check(NO.InSeason() and NO.Visible(), "14/12 : ouvert (décision du 14/12)")
at(12, 15) check(NO.InSeason() and NO.Visible(), "15/12 : ouvert")
at(1, 2) check(NO.InSeason(), "02/01 : encore ouvert")
at(1, 3) check(not NO.InSeason(), "03/01 : fini")
-- minuit : 13/12 23:59 → 14/12 00:01, sans /reload ni commande : l'événement s'ouvre tout seul
clock = clock + 1000 day = os.time({ year = 2026, month = 12, day = 13, hour = 23, min = 59 })
check(not NO.Visible(), "13/12 23:59 : fermé")
clock = clock + 120 day = day + 120
check(NO.Visible() and NO.InSeason(), "14/12 00:01 : ouvert tout seul, sans /reload")
-- le 14 (ouverture), les cadeaux comptent : un joueur vu le 14 puis le 15 peut avoir offert jusqu'à 5 + 5
at(12, 14)
check(NO.Note("Zed Alba", 5, 5, true), "14/12 : total d'un autre joueur accepté")
at(12, 15)
NO.Note("Zed Alba", 10, 10, true)
check(store.noel and store.noel.peers and store.noel.peers["Zed Alba"] and store.noel.peers["Zed Alba"].g == 10, "15/12 : 5 cadeaux du 14 + 5 du 15 ne sont pas rabotés")
if store.noel and store.noel.peers then store.noel.peers["Zed Alba"] = nil end
at(1, 3)
ns.SlashExt.noel("essai") check(not NO.Visible(), "plus de commande d'essai : reste caché hors saison")
at(12, 16)

-- ma fiche : numéros du catalogue, pas des textes
local card = NO.MyCard()
check(card and card.level == 31 and #card.profs == 2 and card.profs[1].id == "cooking", "fiche : niveau et métiers")
local msg = NO.Encode(card)
check(#msg < 100 and msg:sub(1, 2) == "C~", "fiche encodée courte")
local back = NO.Decode(msg)
check(back and back.level == 31 and back.class == "DRUID" and back.profs[1].rank == 120, "fiche décodée")
check(NO.Decode("C~x") == nil and NO.Decode("n'importe quoi") == nil, "fiche illisible refusée")
local need = NO.Need(back.profs)
check(need and need.id == "cooking", "besoin : le métier encore à monter (pas la pêche pleine)")
check(NO.Need({ { id = "fishing", rank = 75, max = 75 } }) == nil, "aucun besoin quand tout est plein")

-- joueurs trouvés : canal > guilde > groupe > proche
NO.Add("Zed Vale", 4, nil) NO.Add("Bob Vale", 3, back) NO.Add("Ann Vale", 2, nil) NO.Add("Cyd Vale", 1, nil)
local list = NO.List()
check(#list == 4 and list[1].name == "Cyd Vale" and list[2].name == "Ann Vale" and list[3].name == "Bob Vale" and list[4].name == "Zed Vale", "ordre des sources")
check(NO.Pick(nil).name == "Bob Vale", "le seul dont on sait qu'il monte encore (31) passe devant, même trouvé par le groupe")
check(NO.Pick("Bob Vale").name == "Cyd Vale", "ensuite, la meilleure source d'abord")
check(NO.Pick("Cyd Vale").name ~= "Cyd Vale", "« un autre » ne répète pas le joueur actuel quand il y en a d'autres")
check(not NO.Add("Ray Mox", 1, nil), "moi-même jamais proposé")
NO.Add("Bob Vale-Royaume", 2, nil)
check(NO.cands["Bob Vale"].src == 2, "la meilleure source est gardée, le nom est ramené au court")

-- messages : on ne répond que si on se montre ; jamais sur un canal public
sent = {}
NO.OnMessage("DropNoel", "Q", "WHISPER", "Eve Vale-Royaume")
check(#sent == 0, "éteint : aucune fiche envoyée")
ns.db.ui.noelShare = true
NO.OnMessage("DropNoel", "Q", "WHISPER", "Eve Vale-Royaume")
check(#sent == 2 and sent[2].m == "Q" and sent[2].t == "Eve Vale" and sent[1].k == "WHISPER" and sent[1].t == "Eve Vale" and sent[1].m:sub(1, 2) == "C~", "allumé : fiche chuchotée au nom clair « Prénom Nom » (jamais la forme à tiret)")
NO.OnMessage("DropNoel", "Q", "WHISPER", "Eve Vale-Royaume")
check(#sent == 2, "pas deux réponses de suite au même joueur, sa fiche demandée une seule fois")
NO.OnMessage("DropNoel", "C~40~MAGE~cooking:10:300", "GUILD", "Kim Vale-Royaume")
check(NO.cands["Kim Vale"] and NO.cands["Kim Vale"].src == 2 and NO.cands["Kim Vale"].level == 40, "réponse de la guilde rangée en guilde")
NO.OnMessage("DropNoel", "C~40~MAGE~cooking:10:300", "PARTY", "Lou Vale-Royaume")
check(NO.cands["Lou Vale"] and NO.cands["Lou Vale"].src == 3, "réponse du groupe rangée en groupe")
NO.OnMessage("DropNoel", string.rep("x", 300), "GUILD", "Spam Vale-Royaume")
check(not NO.cands["Spam Vale"], "message trop long ignoré")
NO.OnMessage("DropNoel", "C~40~MAGE~cooking:10:300", "GUILD", "Ray Mox")
check(not NO.cands.Ray, "ma propre fiche ignorée")
sent = {}
NO._askedAt = -999
check(NO.Ask(true), "sondage")
local kinds = {}
for _, m in ipairs(sent) do kinds[m.k] = true end
check(kinds.GUILD and kinds.PARTY and not kinds.CHANNEL and not kinds.SAY, "sondage : guilde et groupe seulement, jamais de canal public")
_G.IsInInstance = function() return true, "raid" end
check(not NO.Ask(true), "pas de sondage dans un raid")
_G.IsInInstance = function() return false, "none" end

-- joueurs proches : amicaux seulement, jamais en combat
_G._unitName = { nameplate1 = { "Neo", "Vale" }, nameplate2 = { "Foe", "Vale" } }
_G.UnitIsPlayer = function() return true end
_G.UnitIsFriend = function(_, u) return u ~= "nameplate2" end
NO.OnPlate("nameplate1") NO.OnPlate("nameplate2")
check(NO.cands["Neo Vale"] and NO.cands["Neo Vale"].src == 4 and not NO.cands["Foe Vale"], "plaques : joueur proche de ma faction seulement")

-- courrier : préparer remplit, n'envoie jamais
local function box() local b = { text = "" } function b.SetText(self, t) self.text = t end return b end
_G.SendMailNameEditBox, _G.SendMailSubjectEditBox, _G.SendMailBodyEditBox = box(), box(), box()
_G.MailFrame = { IsShown = function() return true end }
local money = "non touché"
_G.SendMailMoney = {} _G.MoneyInputFrame_SetCopper = function(_, c) money = c end
_G.SendMailCODButton = { checked = true, SetChecked = function(self, v) self.checked = v end }
local sendCalls = 0
_G.SendMail = function() sendCalls = sendCalls + 1 end
local ok, why = NO.Prepare(nil) check(not ok and why, "sans joueur : refus")
_G.MailFrame = nil
ok, why = NO.Prepare("Cyd Vale") check(not ok and why == "Ouvre d'abord une boîte aux lettres.", "boîte fermée : refus")
_G.MailFrame = { IsShown = function() return true end }
ok = NO.Prepare("Cyd Vale")
check(ok and SendMailNameEditBox.text == "Cyd Vale" and SendMailSubjectEditBox.text == "Merry Christmas!" and SendMailBodyEditBox.text:find("Merry Christmas"), "courrier rempli : nom, sujet, texte")
check(money == 0 and SendMailCODButton.checked == false, "jamais d'argent ni de contre-remboursement")
check(sendCalls == 0, "l'addon n'envoie jamais le courrier")
check(not SendMailBodyEditBox.text:lower():find("dropamine") and not SendMailBodyEditBox.text:find("http"), "aucune pub dans le texte")
check(SendMailBodyEditBox.text:find("be someone's secret stranger too!", 1, true), "la lettre invite à continuer la chaîne")
check(SendMailBodyEditBox.text:find("to help you level up your professions", 1, true) and #SendMailBodyEditBox.text < 500, "la lettre dit à quoi sert le cadeau et tient dans un courrier")
for _, l in ipairs({ "en", "de", "ru" }) do ns.LangCode = function() return l end
NO.Prepare("Cyd Vale") check(SendMailSubjectEditBox.text == "Merry Christmas!", "lettre en anglais pour tous : " .. l) end
ns.LangCode = function() return "fr" end

-- le jeu confirme l'envoi : carnet et limite du jour (5)
local function giveTo(name)
  NO.Prepare(name)
  NO.OnSendMail(name, "Joyeux Noël !")
  fire("MAIL_SEND_SUCCESS")
end
for _, n in ipairs({ "Cyd Vale", "Ann Vale", "Bob Vale", "Zed Vale", "Kim Vale" }) do giveTo(n) clock = clock + 1 end
local s, r = NO.Book()
check(s == 5 and r == 0, "carnet : 5 offerts")
ok, why = NO.Prepare("Lou Vale")
check(not ok and why:find("5"), "6e courrier du jour refusé : " .. tostring(why))
-- ceux qui ont déjà reçu depuis moins de 24 h ne sont plus proposés
check(not NO.cands["Cyd Vale"] or (function() for _, c in ipairs(NO.List()) do if c.name == "Cyd Vale" then return false end end return true end)(), "déjà gâté : plus proposé")
at(12, 17)
check(NO.CanPrepare(), "le lendemain, c'est reparti")
-- un courrier envoyé à la main (hors « Préparer ») n'entre pas dans le carnet
local before = NO.Book()
NO.OnSendMail("Quelquun Vale", "salut") fire("MAIL_SEND_SUCCESS")
check(NO.Book() == before, "courrier non préparé ici : pas compté")

-- courrier reçu : seulement un objet, sans argent ni contre-remboursement, une seule fois
local inbox = {
  { sender = "Ivy Vale-Royaume", subject = "Merry Christmas!", money = 0, cod = 0, days = 29.5, items = 1 },
  { sender = "Rob Vale", subject = "Merry Christmas!", money = 500, cod = 0, days = 29, items = 1 },
  { sender = "Sam Vale", subject = "Facture", money = 0, cod = 0, days = 28, items = 1 },
}
_G.GetInboxNumItems = function() return #inbox end
_G.GetInboxHeaderInfo = function(i) local m = inbox[i] return nil, nil, m.sender, m.subject, m.money, m.cod, m.days, m.items end
fire("MAIL_INBOX_UPDATE") fire("MAIL_INBOX_UPDATE")
local _, got, last = NO.Book()
check(got == 1, "reçu : un seul cadeau compté (pas d'argent, pas d'autre sujet, pas de doublon) : " .. tostring(got))
-- le jeu peut donner la pièce jointe en booléen
inbox[#inbox + 1] = { sender = "Lou Vale", subject = "Merry Christmas!", money = 0, cod = 0, days = 27.5, items = true }
fire("MAIL_INBOX_UPDATE")
local _, got2 = NO.Book()
check(got2 == 2, "reçu : pièce jointe en booléen comptée : " .. tostring(got2))
-- /drop noel ajoute Prénom Nom : joueur d'essai, un prénom seul est refusé
ns.SlashExt.noel("ajoute Zed Quill")
check(NO.cands["Zed Quill"] and NO.cands["Zed Quill"].src == 1, "commande d'essai : joueur ajouté")
ns.SlashExt.noel("ajoute Solo")
check(not NO.cands["Solo"], "commande d'essai : prénom seul refusé")

-- ensemble : total vu par mon addon, lutins du moment, Top 10 (essai)
do
  local st = store.noel
  st.peers = nil
  ns.db.ui.noelShare = false
  sent = {}
  -- mes chiffres : 5 cadeaux à 5 destinataires différents ; éteint, rien n'est annoncé
  local g, d = NO.MyCounts()
  check(g == 5 and d == 5, "mes chiffres : 5 cadeaux, 5 destinataires")
  NO._askedAt = -999
  check(not NO.Announce() and #sent == 0, "éteint : aucun cadeau annoncé")
  ns.db.ui.noelShare = true
  clock = clock + 100
  check(NO.Announce(), "allumé : cadeau annoncé")
  local kinds, gm = {}, nil
  for _, m in ipairs(sent) do kinds[m.k] = true if m.m:sub(1, 2) == "G~" then gm = m.m end end
  check(gm == "G~5~5" and kinds.GUILD and kinds.PARTY and not kinds.CHANNEL and not kinds.SAY, "message G : deux nombres, guilde et groupe, jamais de destinataire ni de canal public")
  _G.IsInInstance = function() return true, "raid" end
  sent = {}
  check(not NO.Announce() and #sent == 0, "rien annoncé dans un raid")
  _G.IsInInstance = function() return false, "none" end
  ns.InCombat = function() return true end
  check(not NO.Announce(), "rien annoncé en combat")
  ns.InCombat = function() return false end
  -- ce que je reçois : borné, jamais cru tel quel
  NO.OnMessage("DropNoel", "G~3~2", "GUILD", "Kim Vale-Royaume")
  check(store.noel.peers["Kim Vale"].g == 3 and store.noel.peers["Kim Vale"].d == 2, "cadeau annoncé noté")
  clock = clock + 30
  NO.OnMessage("DropNoel", "G~2~2", "GUILD", "Kim Vale-Royaume")
  check(store.noel.peers["Kim Vale"].g == 3, "un compteur ne redescend pas")
  clock = clock + 30
  NO.OnMessage("DropNoel", "G~900~900", "GUILD", "Kim Vale-Royaume")
  check(store.noel.peers["Kim Vale"].g <= 8, "saut borné : " .. store.noel.peers["Kim Vale"].g)
  NO.OnMessage("DropNoel", "G~900~900", "GUILD", "Kim Vale-Royaume")
  check(store.noel.peers["Kim Vale"].g <= 8, "deux messages en 20 s : le second est ignoré")
  NO.OnMessage("DropNoel", "G~900~900", "GUILD", "Nouveau Vale-Royaume")
  check(store.noel.peers["Nouveau Vale"].g <= 5 * 4, "un nouveau joueur ne dépasse pas ce qui est possible depuis le 14/12 : " .. store.noel.peers["Nouveau Vale"].g)
  NO.OnMessage("DropNoel", "G~4~9", "GUILD", "Odd Vale-Royaume")
  check(store.noel.peers["Odd Vale"].d <= store.noel.peers["Odd Vale"].g, "destinataires différents jamais plus que de cadeaux")
  NO.OnMessage("DropNoel", "G~x~y", "GUILD", "Bad Vale-Royaume")
  NO.OnMessage("DropNoel", "G~-1~0", "GUILD", "Bad Vale-Royaume")
  check(store.noel.peers["Bad Vale"] == nil, "message illisible ignoré")
  -- total, lutins, top
  local total, who = NO.Common()
  check(who >= 3 and total >= 5 + 3, "total vu par mon addon : moi + participants vus")
  local elves = NO.Elves()
  check(#elves >= 3 and elves[1] == "Kim Vale", "lutins : ordre d'arrivée, sans rang")
  local top = NO.Top()
  check(#top >= 3 and top[1].d >= top[2].d and #top <= 10, "top : par destinataires différents, 10 au plus")
  local seenMe = false
  for _, e in ipairs(top) do if e.me then seenMe = true end end
  check(seenMe, "moi dans le top parce que je me montre")
  ns.db.ui.noelShare = false
  top = NO.Top()
  for _, e in ipairs(top) do check(not e.me, "éteint : je ne suis pas nommé") end
  NO.TOP_ENABLED = false
  check(#NO.Top() == 0, "Top 10 retirable")
  NO.TOP_ENABLED = true
  -- la fiche porte mes chiffres
  ns.db.ui.noelShare = true
  local dec = NO.Decode(NO.Encode(NO.MyCard()))
  check(dec and dec.gifts == 5 and dec.distinct == 5, "fiche : chiffres de cadeaux")
  ns.db.ui.noelShare = false
end

-- noms complets : prénom + nom de famille partout (Forever) ; jamais un prénom seul, jamais de devinette
do
  check(NO.Full("Ann Vale") == "Ann Vale" and NO.Full("Ann-Vale") == "Ann Vale" and NO.Full("Ann Vale-Royaume") == "Ann Vale", "trois formes acceptées")
  check(NO.Full("Ann") == nil and NO.Full("Ann-Royaume") == nil and NO.Full("") == nil and NO.Full(nil) == nil, "prénom seul : refusé")
  check(NO.Full("Éloïse Dupré") == "Éloïse Dupré" and NO.Full("Éloïse-Dupré") == "Éloïse Dupré", "accents")
  check(NO.Full("Иван Петров") == "Иван Петров" and NO.Full("Иван-Петров") == "Иван Петров" and NO.Full("Иван Петров-Royaume") == "Иван Петров", "russe")
  check(NO.Full("Jean-Marc Dupont") == "Jean-Marc Dupont", "prénom composé avec nom de famille")
  check(NO.Full("Jean Dupont-Royaume7") == "Jean Dupont" and NO.Full("Foxi-Gamma-Royaume7") == "Foxi Gamma" and NO.Full("Foxi-Gamma") == "Foxi Gamma", "royaume caché retiré ; trois formes du jeu")
  -- même prénom, deux noms différents : deux joueurs, jamais mélangés
  NO.Add("Max Aron", 1, nil) NO.Add("Max Bell", 1, nil)
  check(NO.cands["Max Aron"] and NO.cands["Max Bell"] and NO.cands["Max Aron"] ~= NO.cands["Max Bell"], "même prénom, deux joueurs")
  NO.OnMessage("DropNoel", "C~40~MAGE~cooking:10:300", "GUILD", "Max")
  check(not NO.cands["Max"], "prénom seul ambigu : rien retenu")
  check(not NO.Add("Solo", 1, nil) and not NO.Add("Solo-Royaume", 1, nil), "prénom seul : jamais proposé")
  -- un prénom seul est complété seulement s'il n'a qu'un nom complet connu (plaque de nom)
  _G._unitName = { nameplate3 = { "Tom", "Kerr" } }
  NO.OnPlate("nameplate3")
  check(NO.cands["Tom Kerr"], "plaque : nom complet appris")
  sent = {}
  ns.db.ui.noelShare = true
  NO.OnMessage("DropNoel", "Q", "WHISPER", "Tom")
  check(sent[1] and sent[1].m:sub(1, 2) == "C~" and sent[1].t == "Tom Kerr", "prénom seul d'un nom connu une fois : reconnu, chuchoté au nom clair")
  _G._unitName = { nameplate4 = { "Tom", "Lund" } }
  NO.OnPlate("nameplate4")
  NO._replied = {}
  sent = {}
  NO.OnMessage("DropNoel", "Q", "WHISPER", "Tom")
  check(#sent == 0, "deux Tom connus : on ne devine pas")
  -- courrier : jamais avec un prénom seul ; confirmé seulement pour le même nom complet
  at(12, 18)
  _G.SendMailNameEditBox.text = "intact"
  local ok2 = NO.Prepare("Solo")
  check(not ok2 and SendMailNameEditBox.text == "intact", "courrier : pas de prénom seul")
  local b0 = NO.Book()
  NO.Prepare("Max Aron")
  check(SendMailNameEditBox.text == "Max Aron", "courrier : nom complet écrit")
  NO.OnSendMail("Max Bell", "Joyeux Noël !") fire("MAIL_SEND_SUCCESS")
  check(NO.Book() == b0, "envoyé à un autre « Max » : pas compté")
  NO.Prepare("Max Aron")
  NO.OnSendMail("Max Aron-Royaume", "Joyeux Noël !") fire("MAIL_SEND_SUCCESS")
  check(NO.Book() == b0 + 1, "envoyé au bon nom complet : compté")
  -- « Joyeux Colis ! » : chat, français seulement
  local said, oldPrint, oldLang = {}, ns.Print, ns.LangCode
  ns.Print = function(m) said[#said + 1] = m end
  NO.Prepare("Max Aron") NO.OnSendMail("Max Aron", "Joyeux Noël !") fire("MAIL_SEND_SUCCESS")
  check(said[1] == "Joyeux Colis !", "après l'envoi : « Joyeux Colis ! » en français")
  ns.LangCode = function() return "en" end
  NO.Prepare("Max Aron") NO.OnSendMail("Max Aron", "Joyeux Noël !") fire("MAIL_SEND_SUCCESS")
  check(#said == 1, "autres langues : pas de message")
  ns.Print, ns.LangCode = oldPrint, oldLang
  -- quoi offrir
  local o = NO.Offer("cooking", 120)
  check(#o == 2 and o[1] == 3730 and o[2] == 3173, "quoi offrir : cuisine 120")
  check(#NO.Offer("tailoring", 300) == 0 and #NO.Offer("nimporte", 50) == 0 and #NO.Offer("cooking", nil) == 0, "quoi offrir : plafond, métier inconnu")
  check(#NO.Offer("blacksmithing", 200) <= 3, "quoi offrir : 3 au plus")
end

-- découverte : survol, cible, liste du canal (par le rang d'affichage), noms à tiret, « aucun joueur », diagnostic
do
  clock = clock + 500
  _G._unitName = { mouseover = { "Hal", "Penn" }, target = { "Una", "Wick" } }
  fire("UPDATE_MOUSEOVER_UNIT")
  check(NO.cands["Hal Penn"] and NO.cands["Hal Penn"].src == 4, "survol : joueur ajouté (proche)")
  fire("PLAYER_TARGET_CHANGED")
  check(NO.cands["Una Wick"] and NO.cands["Una Wick"].src == 4, "cible : joueur ajouté (proche)")
  -- formes du nom d'un autre client : réponse chuchotée au nom clair
  sent = {} ns.db.ui.noelShare = true clock = clock + 100
  NO.OnMessage("DropNoel", "Q", "GUILD", "Foxi-Gamma")
  check(#sent == 1 and sent[1].t == "Foxi Gamma" and sent[1].k == "WHISPER", "expéditeur « Prénom-Nom » : réponse à « Prénom Nom »")
  -- canal : nom par faction, rejoint par JoinTemporaryChannel, liste lue par le rang d'affichage
  _G.UnitFactionGroup = function() return "Alliance" end
  check(NO.ChannelName() == "DropamineNoelA", "canal : nom par faction : " .. NO.ChannelName())
  local tmp = {}
  _G.JoinTemporaryChannel = function(n) tmp[#tmp + 1] = n end
  NO.Join()
  check(tmp[1] == "DropamineNoelA", "canal : rejoint par JoinTemporaryChannel")
  local members = {}
  for i = 1, 3000 do members[i] = "Pnj" .. i .. " Nom" .. i end
  local selected = {}
  _G.GetNumDisplayChannels = function() return 3 end
  _G.GetChannelDisplayInfo = function(i)
    if i == 1 then return "General", false, 1, 1, 50 end
    if i == 2 then return "DropamineNoelA", false, 2, 5, #members end
    return "Commerce", false, 3, 4, 20
  end
  _G.SetSelectedDisplayChannel = function(i) selected[#selected + 1] = i end
  local reads = 0
  _G.C_ChatInfo.GetChannelRosterInfo = function(idx, k) reads = reads + 1 if idx == 2 and members[k] then return members[k], nil, nil, "guid" .. k end end
  _G.UnitGUID = function() return "moi" end
  _G.InCombatLockdown = function() return false end
  NO.dir = { names = {}, count = 0 }
  check(NO.RequestRoster() and selected[1] == 1 and selected[2] == 2, "liste : un autre canal puis le nôtre sont sélectionnés")
  fire("CHANNEL_ROSTER_UPDATE", 1, 3000)
  check(#NO.Roster() == 0, "liste : l'événement d'un autre rang est ignoré")
  fire("CHANNEL_ROSTER_UPDATE", 2, 3000)
  check(#NO.Roster() == NO.DIR_SAMPLE and reads <= NO.DIR_SAMPLE * 3, "liste : un échantillon seulement, pas les 3000 noms (" .. reads .. " lectures)")
  -- sondage : chuchote des noms clairs, une seule fois chacun
  sent = {} clock = clock + 100 NO._askedAt = -1000
  NO.Ask()
  local whispers = 0
  for _, m in ipairs(sent) do if m.k == "WHISPER" then whispers = whispers + 1 check(m.t:find("^Pnj%d+ Nom%d+$"), "sondage : nom clair") end end
  check(whispers == NO.ROSTER_ASK, "sondage : " .. NO.ROSTER_ASK .. " joueurs du canal interrogés (" .. whispers .. ")")
  -- « aucun joueur » : message caché, nom mis de côté, frein après trop d'échecs
  _G.ERR_CHAT_PLAYER_NOT_FOUND_S = "Aucun joueur nommé '%s' n'est en jeu."
  local who
  for _, m in ipairs(sent) do if m.k == "WHISPER" then who = m.t break end end
  check(NO.HideNotFound(nil, nil, "Aucun joueur nommé '" .. who .. "' n'est en jeu.") == true and NO.bad[who], "aucun joueur : ligne cachée, nom mis de côté")
  check(NO.HideNotFound(nil, nil, "Aucun joueur nommé 'Inconnu Total' n'est en jeu.") == false, "aucun joueur : la ligne d'un autre n'est pas cachée")
  local before = #NO.nf
  for i = 1, NO.NF_LIMIT do NO.tried["Zz" .. i .. " Yy"] = clock + 30 NO.HideNotFound(nil, nil, "Aucun joueur nommé 'Zz" .. i .. " Yy' n'est en jeu.") end
  sent = {} clock = clock + 100 NO._askedAt = -1000 NO.askedAt = {}
  NO.Ask()
  local w2 = 0 for _, m in ipairs(sent) do if m.k == "WHISPER" then w2 = w2 + 1 end end
  check(w2 == 0, "frein : plus de chuchotements au canal après trop d'échecs")
  NO.brakeUntil = nil NO.nf = {}
  -- diagnostic : une ligne par voie, noms masqués, chuchotement à soi-même
  local lines = {}
  local oldSend = _G.C_ChatInfo.SendAddonMessage
  _G.C_ChatInfo.SendAddonMessage = function(p, m, k, t)
    oldSend(p, m, k, t)
    if k == "WHISPER" and m:sub(1, 2) == "T~" then NO.OnMessage("DropNoel", m, "WHISPER", "Ray-Mox") end   -- le jeu renvoie le chuchotement à soi
    return 0
  end
  sent = {}
  NO.Diag(function(l) lines[#lines + 1] = l end)
  local text = table.concat(lines, "\n")
  check(text:find("canal") and text:find("guilde") and text:find("groupe") and text:find("proche"), "diag : une ligne par voie")
  check(text:find("liste : %d+ joueur") and text:find("déjà servi"), "diag : la liste et les joueurs déjà servis (cachés 24 h) sont dits")
  check(text:find("REÇU") and text:find("xxx%-xxx"), "diag : chuchotement à soi-même, forme du nom vue (masquée)")
  check(not text:find("Ray") and not text:find("Mox") and not text:find("Foxi") and not text:find("Pnj"), "diag : aucun nom en clair")
  local others = 0
  for _, m in ipairs(sent) do if m.t and m.t ~= "Ray Mox" and not m.t:find("^Ray Mox%-") then others = others + 1 end end
  check(others == 0, "diag : rien d'envoyé aux autres (" .. others .. ")")
  _G.C_ChatInfo.SendAddonMessage = oldSend
end

-- idées de cadeau : classe, niveau, ce qu'on a déjà dans ses sacs ; joueur vu à l'écran
do
  local bag = {}
  _G.GetItemCount = function(id) return bag[id] or 0 end
  local function ids(list) local o = {} for i, x in ipairs(list) do o[i] = x.id end return table.concat(o, ",") end
  check(ids(NO.Ideas(32, "PRIEST")) == "4306,3730", "idées prêtre 32 : soie et viande : " .. ids(NO.Ideas(32, "PRIEST")))
  check(ids(NO.Ideas(10, "WARRIOR")) == "2589,769", "idées guerrier 10 : lin et viande : " .. ids(NO.Ideas(10, "WARRIOR")))
  check(#NO.Ideas(nil, "MAGE") == 0 and #NO.Ideas(0, "MAGE") == 0, "niveau inconnu : aucune idée inventée")
  bag[4306] = 5
  local o = NO.Ideas(32, "PRIEST")
  check(o[1].id == 4306 and o[1].have == 5 and #o == 2, "ce qu'il a déjà d'abord, avec le nombre")
  bag[4306] = nil bag[2592] = 12   -- une étoffe d'un cran en dessous qu'il possède déjà vaut mieux que d'en acheter
  o = NO.Ideas(32, "PRIEST")
  check(o[1].id == 2592 and o[1].have == 12, "étoffe déjà possédée (parmi les trois plus hautes) proposée en premier")
  bag[2592] = nil
  -- toutes les idées : sans doublon, paliers croissants
  local seen = {}
  for kind, list in pairs(NO.IDEAS) do
    local last = 0
    for _, e in ipairs(list) do
      check(not seen[e[1]], "idée en double : " .. e[1]) seen[e[1]] = true
      check(e[2] > last, "paliers croissants : " .. kind) last = e[2]
    end
  end
  -- métiers d'abord, repli sur la classe sans métier à monter
  local withProf = { level = 40, class = "MAGE", profs = { { id = "cooking", rank = 120, max = 150 } } }
  local off, need = NO.Suggest(withProf)
  check(need and need.id == "cooking" and #off >= 1 and off[1].id == 3730, "avec métier : idées du métier")
  local capped = { level = 40, class = "MAGE", profs = { { id = "cooking", rank = 150, max = 150 } } }
  -- vu en jeu : Herboristerie, Cuisine et Secourisme au début → une idée pour la cuisine ET une pour le secourisme
  local s = NO.Suggest({ level = 9, class = "PRIEST", profs = { { id = "herbalism", rank = 4, max = 75 }, { id = "cooking", rank = 1, max = 75 }, { id = "firstaid", rank = 1, max = 75 } } })
  check(#s == 2 and s[1].id == 769 and s[2].id == 2589, "une idée par métier : viande et étoffe de lin")
  off, need = NO.Suggest(capped)
  check(not need and #off == 2 and off[1].id == 4338, "métier au plafond : repli classe et niveau (étoffe)")
  off = NO.Suggest({ level = 40, class = "MAGE" })
  check(#off == 2 and off[1].id == 4338, "sans métier connu (proche) : idées de classe")
  -- classe et niveau lus au survol
  _G.UnitLevel = function() return 32 end
  _G.UnitClass = function() return "Prêtre", "PRIEST", 5 end
  _G._unitName = { mouseover = { "Ida", "Cole" } }
  clock = clock + 5
  fire("UPDATE_MOUSEOVER_UNIT")
  local c = NO.cands["Ida Cole"]
  check(c and c.level == 32 and c.class == "PRIEST" and c.className == "Prêtre" and not c.profs, "survol : classe et niveau lus, aucun métier inventé")
  _G.UnitLevel = function() return -1 end
  clock = clock + 5
  fire("UPDATE_MOUSEOVER_UNIT")
  check(NO.cands["Ida Cole"].level == 32, "niveau ?? (-1) : on garde le dernier connu")
  _G.UnitLevel, _G.UnitClass = nil, nil
end

-- ce que fait un joueur visible : sort de métier d'un autre joueur (cible, survol, plaques)
do
  ns.Activity = { QuickSkill = function(id) return ({ [7620] = "fishing", [2550] = "cooking", [2575] = "mining" })[id] end,
    SkillForName = function() return nil end, window = nil }
  _G.UnitIsUnit = function(a, b) return a == b end
  _G._unitName = { target = { "Gus", "Holt" }, nameplate7 = { "Mia", "Frost" }, nameplate8 = { "Lee", "Park" } }
  local casting
  _G.UnitCastingInfo = function(u) if casting and casting.unit == u then return casting.name, "", "icon", 0, 0, casting.trade, "Cast-3-x", false, casting.id end end
  _G.UnitChannelInfo = function() end
  clock = clock + 5
  -- pêche, lue par l'événement
  fire("UNIT_SPELLCAST_CHANNEL_START", "target", "Cast-3-abc", 7620)
  local a = NO.Activity("Gus Holt")
  check(a and a.skill == "fishing" and a.spell == 7620, "pêche d'un autre joueur retenue par numéro de sort")
  check(NO.cands["Gus Holt"] and NO.cands["Gus Holt"].src == 4, "le pêcheur devient un joueur proche")
  -- cuisine, lue directement (découverte : il cuisine déjà quand on le voit)
  casting = { unit = "nameplate7", name = "Cuisson", id = 2550, trade = false }
  _G.UnitIsFriend = function() return true end
  fire("NAME_PLATE_UNIT_ADDED", "nameplate7")
  a = NO.Activity("Mia Frost")
  check(a and a.skill == "cooking", "découverte : sort en cours lu (UnitCastingInfo)")
  -- fabrication : sort de métier mais recette inconnue de nos tables
  casting = { unit = "nameplate8", name = "Recette X", id = 99999, trade = true }
  fire("UNIT_SPELLCAST_START", "nameplate8", "Cast-3-def", 99999)
  a = NO.Activity("Lee Park")
  check(a and a.skill == nil and a.trade == true, "fabrication : métier inconnu mais sort de métier noté")
  -- sort sans rapport avec un métier : rien retenu
  casting = nil
  fire("UNIT_SPELLCAST_START", "target", "Cast-3-zzz", 133)
  check(NO.Activity("Gus Holt").spell == 7620, "boule de feu : rien retenu")
  -- valeurs absentes : aucune erreur, compté comme illisible
  local before = NO.castStat.hidden
  fire("UNIT_SPELLCAST_START", "target")
  check(NO.castStat.hidden == before + 1, "sort absent : illisible, sans erreur")
  -- unités ignorées, combat, raid
  local ev = NO.castStat.events
  fire("UNIT_SPELLCAST_START", "party1", "Cast", 7620) fire("UNIT_SPELLCAST_START", "raid12", "Cast", 7620)
  check(NO.castStat.events == ev, "party et raid ignorés (jamais les 40 unités)")
  ns.InCombat = function() return true end
  fire("UNIT_SPELLCAST_START", "target", "Cast", 2575)
  check(NO.Activity("Gus Holt").spell == 7620, "rien en combat")
  ns.InCombat = function() return false end
  -- ami seulement
  _G.UnitIsFriend = function() return false end
  fire("UNIT_SPELLCAST_START", "target", "Cast", 2575)
  check(NO.Activity("Gus Holt").spell == 7620, "un ennemi n'est pas retenu")
  _G.UnitIsFriend = function(_, u) return u ~= "nameplate2" end
  -- coût : 40 plaques, 2000 événements
  local t0 = os.clock()
  for i = 1, 2000 do fire("UNIT_SPELLCAST_START", "nameplate" .. (i % 40 + 20), "Cast", 133) end
  local ms = (os.clock() - t0) * 1000
  check(ms < 200, string.format("coût : 2000 événements en %.1f ms", ms))
  -- ancienneté : plus affiché après 10 minutes
  clock = clock + 601
  check(NO.Activity("Gus Holt") == nil, "activité périmée après 10 minutes")
  -- diag
  local lines = {}
  NO.Diag(function(l) lines[#lines + 1] = l end)
  local text = table.concat(lines, "\n")
  check(text:find("métiers vus : %d") and text:find("dernier sort de métier d'un autre joueur") and text:find("sort n°"), "diag : ligne des métiers vus")
  check(not text:find("Gus") and not text:find("Holt") and not text:find("Frost"), "diag : aucun nom")
  _G.UnitCastingInfo, _G.UnitChannelInfo, _G.UnitIsUnit = nil, nil, nil
  ns.Activity = nil
end

-- recette vue → composant et palier suivant ; pêche ; texte ; ordre de choix
do
  assert(loadfile("Data/NoelRecipes.lua"))("Dropamine", ns)
  check(ns.NoelRecipes[10841] and ns.NoelRecipes[10841][1] == 129 and ns.NoelRecipes[10841][3] == 4338, "table de recettes : bandage épais en tisse-mage")
  ns.Activity = { QuickSkill = function(id) return ({ [7620] = "fishing" })[id] end, SkillForName = function() return nil end }
  _G.UnitIsFriend = function() return true end
  _G.UnitIsUnit = function(a, b) return a == b end
  _G.GetSpellInfo = function(id) return id == 10841 and "Bandage épais en tisse-mage" or nil end
  _G._unitName = { target = { "Bea", "Crane" }, mouseover = { "Cal", "Dunn" } }
  local casting = { name = "Bandage épais en tisse-mage", id = 10841, trade = true }
  _G.UnitCastingInfo = function(u) if u == "target" and casting then return casting.name, "", "i", 0, 0, true, "Cast-3-z", false, casting.id end end
  _G.UnitChannelInfo = function() end
  clock = clock + 700
  NO.cands = {}
  fire("UNIT_SPELLCAST_START", "target", "Cast-3-z", 10841)
  local a = NO.Activity("Bea Crane")
  check(a and a.skill == "firstaid" and a.reagent == 4338 and a.trade, "recette reconnue par son numéro : secourisme, tisse-mage")
  local ideas = NO.ActIdeas(a, 40)
  check(#ideas == 2 and ideas[1].id == 4338 and ideas[2].id == 14047, "idées : l'étoffe de la recette puis celle du palier suivant")
  NO.cands["Bea Crane"].level, NO.cands["Bea Crane"].class = 40, "MAGE"
  local off = NO.Suggest(NO.cands["Bea Crane"])
  check(#off == 3 and off[1].id == 4338 and off[2].id == 14047, "proposition : recette, palier, puis la cuisine")
  local txt = NO.ActText("Bea Crane")
  check(txt == "fabrique : Bandage épais en tisse-mage", "texte : fabrique la recette (" .. tostring(txt) .. ")")
  clock = clock + 180
  check(NO.ActText("Bea Crane"):find("vu il y a 3 min", 1, true), "texte : vu il y a 3 min : " .. tostring(NO.ActText("Bea Crane")))
  -- pêche : petite gamme selon le niveau du personnage, jamais un niveau de métier
  casting = nil
  fire("UNIT_SPELLCAST_CHANNEL_START", "mouseover", "Cast-3-y", 7620)
  local f = NO.Activity("Cal Dunn")
  check(f and f.skill == "fishing", "pêche d'un autre joueur")
  local fi = NO.ActIdeas(f, 12)
  check(#fi == 1 and fi[1].id == 6530, "pêche niveau 12 : appât de cette gamme")
  -- ordre : le joueur vu au travail passe avant un autre joueur proche
  NO.Add("Zed Nobody", 4, nil, nil, { level = 20, class = "MAGE" })
  clock = clock + 1
  fire("UNIT_SPELLCAST_CHANNEL_START", "mouseover", "Cast-3-y", 7620)
  local list = NO.List()
  check(NO.Activity(list[1].name) ~= nil, "ordre : un joueur vu en train de travailler d'abord")
  for _ = 1, 5 do
    local pick = NO.Pick(nil)
    check(NO.Activity(pick.name) ~= nil, "un autre : parmi ceux vus au travail d'abord")
  end
  _G.UnitCastingInfo, _G.UnitChannelInfo, _G.UnitIsUnit, _G.GetSpellInfo = nil, nil, nil, nil
  ns.Activity, ns.NoelRecipes = nil, nil
end

-- rien de tout ça ne sort vers le site
local hs = assert(io.open("Hiscores.lua", "rb")):read("*a")
-- depuis la 3.22.2 la ligne porte seulement le champ « nl » (nombre de cadeaux et de joueurs, avec accord), rien d'autre de Noël
local onlyField = hs:find("Noel.ExportField", 1, true) ~= nil
for w in hs:gmatch("Noel%.(%w+)") do if w ~= "ExportField" then onlyField = false end end
check(onlyField and not hs:find("noelShare", 1, true), "Hiscores ne lit de Noël que ExportField")
local nsrc = assert(io.open("Noel.lua", "rb")):read("*a")
-- le jeu tourne en Lua 5.1 : un zéro dans un motif le coupe (erreur vue en jeu le 14/12) ; ici, Lua 5.4 ne le verrait pas
for line in assert(io.open("Dropamine.toc", "rb")):read("*a"):gmatch("[^\r\n]+") do
  local h = line:find("%.lua%s*$") and io.open((line:gsub("\\", "/"):gsub("%s+$", "")), "rb")
  if h then check(not h:read("*a"):find('["\'%[]\\0%-'), "motif avec un zéro, refusé par le jeu : " .. line) h:close() end
end
check(not nsrc:find("ns%.Hiscores") and not nsrc:find("RK%.Export"), "Noel.lua ne touche pas à l'export")

print(fail == 0 and "OK : Noël — saison, joueurs trouvés, messages, courrier préparé, limite du jour, carnet local, rien dans l'export" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
