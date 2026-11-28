-- Sac de couchage (3.14.0) : macro, annonce /dire sobre, invitations auto sur « inv ».
-- Usage, depuis la racine de l'addon : lua tests/sleep_bag.lua   (code de retour 1 en cas d'échec)
local T = 100
local said, invited, macros, cursor = {}, {}, {}, nil
local combat, cd, casting, group, leader, raid = false, { 0, 0 }, nil, 0, false, false
local BAG = 99001
_G.GetTime = function() return T end
_G.time = function() return 1700000000 + T end
_G.UnitName = function() return "Ray" end
_G.C_Container = {
  GetContainerNumSlots = function(b) return b == 0 and 2 or 0 end,
  GetContainerItemID = function(b, s) if b == 0 and s == 2 then return BAG end return s == 1 and 123 or nil end,
  GetItemCooldown = function() return cd[1], cd[2] end,
}
_G.GetItemInfo = function(id) return id == BAG and "Sac de couchage douillet" or "Pain" end
_G.GetItemSpell = function(id) return id == BAG and "Dérouler le sac" or nil end
_G.UnitCastingInfo = function() return casting end
_G.UnitChannelInfo = function() return nil end
local targeting = false
_G.SpellIsTargeting = function() return targeting end
_G.GetItemIcon = function() return 134400 end
_G.SendChatMessage = function(msg, ch) said[#said + 1] = { msg, ch } end
_G.InviteUnit = function(who) invited[#invited + 1] = who end
_G.IsInRaid = function() return raid end
_G.GetNumGroupMembers = function() return group end
_G.UnitIsGroupLeader = function() return leader end
_G.GetMacroIndexByName = function(n) for i, m in ipairs(macros) do if m.name == n then return i end end return 0 end
_G.GetNumMacros = function() return 0, #macros end
_G.CreateMacro = function(name, icon, body) macros[#macros + 1] = { name = name, icon = icon, body = body } return #macros end
_G.EditMacro = function(i, name, icon, body) macros[i] = { name = name, icon = icon, body = body } return i end
_G.PickupMacro = function(i) cursor = i end
local handlers = {}
local prints = {}
local ns = { db = {}, L = setmetatable({}, { __index = function(_, k) return k end }), SlashExt = {}, HelpExt = {},
  On = function(ev, fn) handlers[ev] = fn return true end, Print = function(m) prints[#prints + 1] = m end,
  InCombat = function() return combat end, Unsecret = function(...) return ... end }
assert(loadfile("SleepBag.lua"))("Dropamine", ns)
local SB = ns.SleepBag
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function whisper(msg, who) handlers.CHAT_MSG_WHISPER("CHAT_MSG_WHISPER", msg, who) end

-- macro : identifiant de l'objet trouvé dans les sacs, annonce par /drop sac annonce, posée sur le curseur
ns.SlashExt.sac("")
check(#macros == 1 and macros[1].body == "/use [@player] item:99001\n/drop sac annonce", "corps de la macro : " .. tostring(macros[1] and macros[1].body))
check(macros[1].name == "Sac Dropamine" and macros[1].icon == 134400 and cursor == 1, "nom, icône automatique (celle du sac), curseur")
check(ns.db.sleepBagItem == BAG, "identifiant gardé")
ns.SlashExt.bag("")
check(#macros == 1, "deuxième fois : la même macro est mise à jour")
combat = true
ns.SlashExt.sac("") check(prints[#prints] == "Hors combat seulement.", "pas de macro en combat")
combat = false

-- annonce : seulement si le sac vient d'être posé
whisper("inv", "Bob-Forever") check(#invited == 0, "pas d'invitation avant l'annonce")
cd = { 50, 600 } ns.SlashExt.sac("annonce")
check(#said == 0, "recharge commencée il y a longtemps : rien n'est dit")
casting = "Dérouler le sac" ns.SlashExt.sac("annonce") casting = nil
check(#said == 1 and said[1][2] == "SAY", "pendant le déroulement du sac : annonce en /dire")
check(said[1][1] == "Sleeping bag down, group XP bonus! /w Ray inv to join · auto-invite by Dropamine", "message sobre, en anglais pour tous : " .. tostring(said[1] and said[1][1]))
T = 110 cd = { 109.5, 600 } ns.SlashExt.sac("annonce")
check(#said == 1, "une annonce par minute au plus")

-- invitations
whisper("  INV ", "Bob-Forever") check(invited[1] == "Bob-Forever", "« inv » (casse et espaces ignorés) : invité")
whisper("inv", "Bob-Forever") check(#invited == 1, "une seule invitation par joueur")
whisper("salut, inv ?", "Zed") check(#invited == 1, "phrase : pas d'invitation")
whisper("123", "Kim") check(invited[2] == "Kim", "« 123 » marche aussi")
group, leader = 3, false whisper("invite", "Lou") check(#invited == 2, "dans un groupe sans être chef : rien")
leader = true whisper("invite", "Lou") check(invited[3] == "Lou", "chef : invité")
group = 5 whisper("inv", "Max") check(#invited == 3, "groupe plein : rien")
group, raid = 2, true whisper("inv", "Max") check(#invited == 3, "raid : rien")
raid = false T = 110 + 301 whisper("inv", "Max") check(#invited == 3, "après 5 minutes : fini")

check(ns.HelpExt[1]:find("/drop sac", 1, true) == 1, "ligne d'aide")
-- client sans [@player] : cercle de placement ; l'annonce part au clic suivant sur la macro (dans les 2 minutes)
T = 1000 cd = { 0, 0 } said = {} prints = {}
targeting = true ns.SlashExt.sac("annonce")
check(#said == 0 and prints[1] == "Pose le sac au sol, puis reclique sur la macro pour l'annoncer.", "cercle ouvert : on explique, rien n'est dit")
ns.SlashExt.sac("annonce") check(#prints == 1, "explication une seule fois")
targeting = false T = 1010 cd = { 1004, 600 }   -- posé au sol 6 s plus tôt
ns.SlashExt.sac("annonce") check(#said == 1, "clic suivant : annoncé")
T = 1200 cd = { 1180, 600 } said = {} ns.SlashExt.sac("annonce") check(#said == 0, "sans cercle en attente : seulement à l'instant")
-- nom interne différent de l'infobulle (objet du serveur) : reconnu par le nom affiché dans son lien
_G.GetItemInfo = function(id) return id == BAG and "Cozy Bedding" or "Pain" end
check(SB.FindItem() == nil, "nom interne inconnu, rien d'autre : pas trouvé")
_G.C_Container.GetContainerItemLink = function(b, s) return (b == 0 and s == 2) and "|cffffffff|Hitem:99001::::|h[Sac de couchage douillet]|h|r" or nil end
check(SB.FindItem() == BAG, "reconnu par le nom du lien")
_G.C_Container.GetContainerItemLink = nil
_G.GetItemSpell = function(id) return id == BAG and "Sleeping Bag" or nil end
check(SB.FindItem() == BAG, "reconnu par le nom du sort")
-- premier clic ([@player]) : sac prêt, immobile, hors combat → annonce tout de suite ; en mouvement → rien
_G.IsUsableItem = function() return true end
local speed = 0 _G.GetUnitSpeed = function() return speed end
T = 2000 cd = { 0, 0 } said = {} targeting = false casting = nil
ns.SlashExt.sac("annonce") check(#said == 1, "prêt : annoncé dans le même clic")
T = 3000 said = {} speed = 7 ns.SlashExt.sac("annonce") check(#said == 0, "en mouvement : rien") speed = 0
-- nom du déroulement dans la langue du client (lu sur l'objet), ou mots de secours
check(SB.IsCast("Déroulement de sac", nil) and SB.IsCast("Unroll Bedroll", nil) and not SB.IsCast("Pain", "Dérouler le sac"), "noms du déroulement")
-- fin du déroulement sans annonce : rappel, puis le clic suivant annonce même hors fenêtre de recharge
T = 4000 cd = { 3985, 600 } said = {} prints = {}
_G.GetSpellInfo = function(sid) return sid == 777 and "Déroulement de sac" or "Autre" end
SB.OnCast("player", 777) check(prints[1] == "Sac posé : reclique sur la macro pour l'annoncer.", "rappel à la fin du déroulement")
SB.OnCast("party1", 777) check(#prints == 1, "un autre joueur : rien")
T = 4030 ns.SlashExt.sac("annonce") check(#said == 1, "clic après le déroulement : annoncé")
-- invitation bloquée par le jeu (clic exigé) : retenu, file d'attente, le clic suivant sur la macro invite tout le monde
_G.ERR_INVITE_PLAYER_S = "Vous avez invité %s à rejoindre votre groupe."
T = 5000 cd = { 4999, 600 } said = {} prints = {} invited = {} group, leader, raid = 0, false, false
ns.SlashExt.sac("annonce") check(#said == 1, "annonce (fenêtre d'invitation ouverte)")
whisper("inv", "Ana") check(prints[#prints] == "Ana demande une invitation." and invited[1] == "Ana", "tentée tout de suite, signalée")
SB.OnSystem("Vous avez invité Ana à rejoindre votre groupe.") check(#SB.state.queue == 0, "confirmée par le jeu : sortie de la file")
whisper("inv", "Bea") SB.OnBlocked("Dropamine", "InviteUnit()")
check(ns.db.sleepBagClick == true and prints[#prints]:find("clique sur ta macro sac pour inviter Bea", 1, true), "bloquée : mode clic, message")
whisper("inv", "Cid") check(#invited == 2 and #SB.state.queue == 2, "en mode clic : Cid attend sans tentative")
T = 5100 cd = { 5099, 600 } ns.SlashExt.sac("annonce")
check(invited[3] == "Bea" and invited[4] == "Cid" and #SB.state.queue == 0, "clic sur la macro : Bea et Cid invités")
SB.OnBlocked("AutreAddon", "InviteUnit()") SB.OnBlocked("Dropamine", "CastSpell()")
-- /reload : la mémoire de l'addon repart à zéro, mais la fenêtre (heure réelle, dans DropamineDB) reste ouverte
T = 6000 cd = { 5999, 600 } ns.db.sleepBagClick = nil said = {} invited = {}
ns.SlashExt.sac("annonce") check(#said == 1, "annonce avant /reload")
SB.state.until_ = 0 SB.state.lastAnnounce = -1e9 SB.state.invited = {} SB.state.queue = {}
T = 6100 whisper("inv", "Dan") check(invited[1] == "Dan", "après /reload : toujours invité")
T = 6000 + 301 whisper("inv", "Eve") check(#invited == 1, "5 minutes passées : fini")
T = 9000 invited = {} ns.SlashExt.sac("ouvrir") whisper("inv", "Fay") check(invited[1] == "Fay", "/drop sac ouvrir : invitations ouvertes sans annonce")
-- message Battle.net (ami BattleTag) : on invite le personnage qu'il joue
_G.GetRealmName = function() return "Forever" end
local acc = { [42] = { gameAccountInfo = { characterName = "Framby", realmName = "Forever", clientProgram = "WoW" } },
  [43] = { gameAccountInfo = { characterName = "Zoe", realmName = "Autre Royaume", clientProgram = "WoW" } },
  [44] = { gameAccountInfo = { clientProgram = "App" } } }
_G.C_BattleNet = { GetAccountInfoByID = function(id) return acc[id] end }
check(SB.BNetCharacter(42) == "Framby" and SB.BNetCharacter(43) == "Zoe-AutreRoyaume" and SB.BNetCharacter(44) == nil, "personnage d'un ami Battle.net")
T = 9100 invited = {} ns.SlashExt.sac("ouvrir")
handlers.CHAT_MSG_BN_WHISPER("CHAT_MSG_BN_WHISPER", "inv", "|Kq1|k", "", "", "", "", 0, 0, "", 0, 7, "", 42)
check(invited[1] == "Framby", "chuchotement Battle.net « inv » : Framby invité")
handlers.CHAT_MSG_BN_WHISPER("CHAT_MSG_BN_WHISPER", "inv", "|Kq2|k", "", "", "", "", 0, 0, "", 0, 8, "", 44)
check(#invited == 1, "ami pas en jeu : rien")
-- rappel automatique, une seule fois, quand le sac est dans les sacs ; bouton de la fenêtre Progression = macro
prints = {} ns.db.sleepBagHint = nil
check(SB.HintOnce() == true and prints[1]:find("/drop sac", 1, true), "rappel la première fois")
check(SB.HintOnce() == false and #prints == 1, "puis plus jamais")
check(SB.Has() == true, "possède le sac")
check(SB.Give() == true and cursor ~= nil, "bouton Sac : macro sur le curseur")
-- prénom + nom (Forever) : UnitName donne les deux ; l'annonce les met
check(SB.FullName() == "Ray", "prénom seul si le jeu ne donne pas le nom")
_G.UnitName = function() return "Ray", "Kuilu" end
check(SB.FullName() == "Ray Kuilu", "prénom et nom")
check(SB.Text(SB.FullName()) == "Sleeping bag down, group XP bonus! /w Ray Kuilu inv to join · auto-invite by Dropamine", "annonce avec prénom et nom")
_G.UnitName = function() return "Ray" end

-- après 3.14.0 : invitations ouvertes tant que l'aura « Au repos » du sac (sort 1331671) est sur le joueur
local aura = nil   -- nil : pas d'aura ; sinon sa fin (GetTime)
_G.C_UnitAuras = { GetPlayerAuraBySpellID = function(id) if id == 1331671 and aura then return { spellId = id, expirationTime = aura } end return nil end }
group, leader, raid = 0, false, false ns.db.sleepBagClick = nil SB.state.queue = {}
T = 20000 cd = { 19999, 600 } said = {} invited = {} prints = {}
ns.SlashExt.sac("annonce") check(#said == 1, "aura : annonce")
T = 20010 whisper("inv", "Gus") check(invited[1] == "Gus", "aura pas encore là (déroulement) : grâce, invité")
aura = 20015 + 7200 SB.OnAura("player")
T = 20000 + 3600 whisper("inv", "Hal") check(invited[2] == "Hal", "au repos depuis 1 h (bien après 5 minutes) : toujours invité")
check(ns.db.sleepBagRest == true and math.abs(ns.db.sleepBagRestEnd - (1700000000 + 20015 + 7200)) < 1, "aura vue et sa fin notée (heure réelle)")
-- /reload pendant le repos : mémoire vide, l'aura est toujours là
SB.state.until_ = 0 SB.state.open = nil SB.state.rest = nil SB.state.invited = {} SB.state.queue = {}
T = 20000 + 3700 whisper("inv", "Ian") check(invited[3] == "Ian", "après /reload, toujours au repos : invité")
-- l'aura part (on se lève du sac) : fermeture immédiate, message court, plus d'invitation
prints = {} aura = nil SB.OnAura("party1") check(#prints == 0, "aura d'un autre : rien")
SB.OnAura("player") check(prints[1] == "Invitations fermées." and #prints == 1, "aura partie : « Invitations fermées. »")
check(ns.db.sleepBagWin == nil and not SB.IsOpen(), "fenêtre fermée (aussi dans DropamineDB)")
whisper("inv", "Jo") check(#invited == 3, "après la fin du repos : plus d'invitation")
SB.OnAura("player") check(#prints == 1, "message une seule fois")
-- aura jamais arrivée : fermée sans message après les 5 minutes de grâce
T = 30000 cd = { 29999, 600 } said = {} invited = {} prints = {} SB.state.queue = {}
ns.SlashExt.sac("annonce") check(#said == 1, "annonce sans aura")
T = 30000 + 299 whisper("inv", "Kai") check(invited[1] == "Kai", "grâce : invité")
T = 30000 + 301 whisper("inv", "Lea") check(#invited == 1 and #prints == 1, "grâce passée sans aura : fermé, sans « Invitations fermées »")
-- 2 h : l'aura expire d'elle-même (le jeu la retire) → fermé
T = 40000 cd = { 39999, 600 } said = {} invited = {} prints = {} SB.state.queue = {}
aura = 40000 + 7200 ns.SlashExt.sac("annonce") check(#said == 1 and ns.db.sleepBagRest == true, "déjà au repos à l'annonce")
T = 40000 + 7199 whisper("inv", "Mia") check(invited[1] == "Mia", "1 h 59 : invité")
T = 40000 + 7201 aura = nil SB.OnAura("player") whisper("inv", "Ned") check(#invited == 1 and prints[#prints] == "Invitations fermées.", "2 h : fini")
-- repli par l'index des auras (client sans GetPlayerAuraBySpellID)
_G.C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return { spellId = 999 } elseif i == 2 and aura then return { spellId = 1331671, expirationTime = aura } end end }
aura = 50 check(SB.RestAura() == true, "aura trouvée par index")
aura = nil check(SB.RestAura() == false, "absente par index")
_G.C_UnitAuras = nil
_G.UnitBuff = function(_, i) if i == 1 and aura then return "Au repos", 0, 0, nil, 7200, aura, "player", false, false, 1331671 end end
aura = 60 local on, fin = SB.RestAura() check(on == true and fin == 60, "aura trouvée par UnitBuff (10e retour)")
aura = nil check(SB.RestAura() == false, "UnitBuff : absente")
_G.UnitBuff = nil
-- plus aucune API d'aura : la fin notée de l'aura sert de repli
check(SB.RestAura() == nil, "aucune API : inconnu")
T = 60000 SB.OpenWindow() ns.db.sleepBagRest, ns.db.sleepBagRestEnd = true, 1700000000 + 60000 + 3600
invited = {} T = 60000 + 1800 whisper("inv", "Oli") check(invited[1] == "Oli", "sans API : ouvert jusqu'à la fin notée de l'aura")
T = 60000 + 3601 whisper("inv", "Pat") check(#invited == 1, "sans API : fermé après la fin notée")
-- /drop sac test : sac en recharge, aura simulée 2 minutes, diagnostic de l'aura, fin par « stop » ou au bout de 2 minutes
local timers = {}
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { d = d, fn = fn } end }
aura = nil
_G.C_UnitAuras = { GetPlayerAuraBySpellID = function(id) if id == 1331671 and aura then return { spellId = id, expirationTime = aura } end return nil end }
T = 70000 cd = { 69990, 600 } said = {} invited = {} prints = {} SB.state.queue = {}
ns.SlashExt.sac("test")
check(prints[1]:find("Mode test", 1, true) == 1 and prints[2] == "|cffffd100Aura « Au repos » du sac (1331671) : pas sur toi.|r", "test : explication puis diagnostic en couleur, en dernier")
check(#said == 0 and #timers == 1 and timers[1].d > 120, "test : rien en /dire, minuterie de fin")
T = 70000 + 60 whisper("inv", "Quy") check(invited[1] == "Quy", "test : invité comme au repos")
T = 70000 + 60 whisper("inv", "Quy") check(#invited == 1, "test : une invitation par joueur")
prints = {} ns.SlashExt.sac("test stop") check(prints[1] == "Invitations fermées.", "test stop : fin du repos simulée")
whisper("inv", "Ray2") check(#invited == 1, "test stop : plus d'invitation")
prints = {} ns.SlashExt.sac("test stop") check(prints[1] == "Mode test : aucun test en cours.", "stop sans test")
-- sans « stop » : la minuterie ferme au bout de 2 minutes
timers = {} prints = {} T = 80000 ns.SlashExt.sac("test")
T = 80000 + 121 timers[1].fn() check(prints[#prints] == "Invitations fermées." and not SB.IsOpen(), "test : fermé au bout de 2 minutes")
-- aura réelle lue : le diagnostic le dit
aura = 90000 + 7200 prints = {} T = 90000 ns.SlashExt.sac("test") check(prints[2] == "|cff40ff40Aura « Au repos » du sac (1331671) : vue sur toi.|r", "diagnostic : aura vue")
SB.state.fake = nil aura = nil SB.OnAura("player")
_G.C_UnitAuras = nil prints = {} T = 91000 ns.SlashExt.sac("test") check(prints[2] == "|cffff4040Aura « Au repos » du sac : illisible sur ce client.|r", "diagnostic : aucune API")
SB.Test(true)
-- /drop sac aura : lecture réelle, sans tenir compte du test en cours
_G.C_UnitAuras = { GetPlayerAuraBySpellID = function(id) if id == 1331671 and aura then return { spellId = id, expirationTime = aura } end return nil end }
aura = nil prints = {} T = 92000 ns.SlashExt.sac("test") prints = {} ns.SlashExt.sac("aura")
check(prints[1] == "|cffffd100Aura « Au repos » du sac (1331671) : pas sur toi.|r" and SB.state.fake ~= nil, "/drop sac aura : vraie lecture, test gardé")
aura = 99999 prints = {} ns.SlashExt.sac("aura") check(prints[1] == "|cff40ff40Aura « Au repos » du sac (1331671) : vue sur toi.|r", "/drop sac aura : vue")
SB.Test(true) aura = nil SB.OnAura("player")
_G.C_Timer = nil

-- sortir du sac et s'y recoucher : invitations rouvertes toutes seules, sans réinviter personne
local reads = 0
_G.C_UnitAuras = { GetPlayerAuraBySpellID = function(id) reads = reads + 1 if id == 1331671 and aura then return { spellId = id, expirationTime = aura } end return nil end }
local function reload()   -- la mémoire de l'addon repart à zéro, DropamineDB reste
  SB.state.until_, SB.state.open, SB.state.rest, SB.state.pose = 0, nil, nil, nil
  SB.state.invited, SB.state.queue, SB.state.blocked, SB.state.lastAnnounce = {}, {}, {}, -1e9
end
group, leader, raid = 0, false, false ns.db.sleepBagClick = nil
T = 100000 cd = { 99999, 600 } said = {} invited = {} prints = {} SB.state.queue = {}
aura = T + 7200 ns.SlashExt.sac("annonce") check(#said == 1, "cycle : annonce, déjà au repos")
whisper("inv", "Abe") check(invited[1] == "Abe", "cycle : Abe invité")
prints = {} T = 100100 aura = nil SB.OnAura("player") check(prints[1] == "Invitations fermées.", "cycle 1 : sorti du sac, fermé")
whisper("inv", "Bob2") check(#invited == 1, "hors du sac : pas d'invitation")
prints = {} T = 100200 aura = T + 7000 SB.OnAura("player") check(prints[1] == "Invitations rouvertes." and #prints == 1, "cycle 1 : recouché, rouvert sans macro")
check(#said == 1, "pas de nouvelle annonce en /dire")
whisper("inv", "Abe") check(#invited == 1, "Abe pas réinvité après la réouverture")
whisper("inv", "Bob2") check(invited[2] == "Bob2", "Bob2 invité après la réouverture")
SB.OnAura("player") check(#prints == 2, "aura toujours là : pas de second « rouvertes »")
-- deuxième cycle, avec /reload pendant la sortie
prints = {} T = 100300 aura = nil SB.OnAura("player") check(prints[1] == "Invitations fermées.", "cycle 2 : fermé")
reload()
prints = {} T = 100400 aura = T + 6800 SB.OnAura("player") check(prints[1] == "Invitations rouvertes.", "cycle 2 : /reload pendant la sortie, rouvert")
whisper("inv", "Abe") whisper("inv", "Bob2") check(#invited == 2, "après /reload : Abe et Bob2 pas réinvités")
whisper("inv", "Cyd") check(invited[3] == "Cyd", "après /reload : Cyd invité")
-- /reload pendant le repos : la fenêtre reste ouverte, la liste aussi
reload() T = 100500 whisper("inv", "Cyd") check(#invited == 3, "/reload au repos : Cyd pas réinvité")
whisper("inv", "Dee") check(invited[4] == "Dee", "/reload au repos : Dee invitée")
-- troisième cycle
prints = {} T = 100600 aura = nil SB.OnAura("player") T = 100700 aura = T + 6600 SB.OnAura("player")
check(prints[1] == "Invitations fermées." and prints[2] == "Invitations rouvertes.", "cycle 3 : fermé puis rouvert")
-- un autre joueur : rien n'est lu
local before = reads SB.OnAura("target") SB.OnAura("party1") check(reads == before, "UNIT_AURA d'un autre : aucune lecture")
-- pose finie (plus de 2 h) : l'aura qui revient ne rouvre plus ; hors d'une pose, aucune lecture
prints = {} T = 100800 aura = nil SB.OnAura("player")
T = 100000 + SB.POSE + 1 aura = T + 7200 SB.OnAura("player") check(#prints == 1 and not SB.IsOpen(), "pose finie : pas de réouverture")
before = reads SB.OnAura("player") SB.OnAura("player") check(reads == before, "hors d'une pose : aucune lecture d'aura")
-- un test n'est pas une pose : pas de réouverture après « stop »
aura = nil T = 120000 ns.SlashExt.sac("test") SB.Test(true)
prints = {} aura = T + 7200 SB.OnAura("player") check(#prints == 0, "après le mode test : pas de réouverture")
aura = nil
-- réinvitation en double (corrigé) : un invité pas encore confirmé par le jeu reste en file ; le clic suivant ne le réinvite pas
T = 130000 cd = { 129999, 600 } said = {} invited = {} prints = {} SB.state.queue = {}
ns.SlashExt.sac("annonce") whisper("inv", "Eli") check(invited[1] == "Eli" and #SB.state.queue == 1, "Eli invité, pas encore confirmé")
T = 130100 cd = { 130099, 600 } ns.SlashExt.sac("annonce") check(#invited == 1, "clic suivant : Eli pas réinvité")
-- … mais un joueur dont l'invitation a été bloquée l'est bien au clic
whisper("inv", "Fin") SB.OnBlocked("Dropamine", "InviteUnit()")
T = 130200 cd = { 130199, 600 } ns.SlashExt.sac("annonce") check(invited[3] == "Fin" and #invited == 3, "bloqué : réinvité au clic, une fois")
ns.db.sleepBagClick = nil
print(fail == 0 and "OK : sac de couchage" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
