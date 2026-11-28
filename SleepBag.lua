-- Dropamine 3.14.0 : le sac de couchage (« Sac de couchage douillet », objet de vendeur de Forever) : bonus d'XP
-- partagé avec le groupe. /drop sac (ou le bouton Sac de la fenêtre Progression) crée une macro à glisser dans la barre :
--  * un clic pose le sac à tes pieds ([@player], sans cercle de placement) et l'annonce en /dire, en anglais pour
--    tous (serveurs aux langues mêlées) : « Sleeping bag down, group XP bonus! /w Prénom Nom inv to join · auto-invite
--    by Dropamine » ; le jeu n'autorise /dire que pendant un clic, d'où l'annonce dans la macro ;
--  * tant que tu es « Au repos » grâce au sac (aura 1331671, 2 h au plus ; 5 minutes de grâce avant qu'elle
--    n'arrive), qui te chuchote « inv » (ou « invite », « 123 »), aussi par Battle.net, est invité : seulement si tu
--    es seul ou chef, groupe pas plein, jamais en raid, une fois par joueur ; l'aura partie, « Invitations fermées » ;
--    recouché dans le sac (l'aura revient, pendant la pose), « Invitations rouvertes », sans réinviter personne ;
--  * si le jeu exigeait un clic pour inviter, les demandes attendent le prochain clic sur la macro ;
--  * rappel unique la première fois que le sac est dans les sacs.
local _, ns = ...
local Tr = ns.L

local SB = { WINDOW = 300, ANNOUNCE_GAP = 60, PENDING = 120,
  AURA = 1331671,            -- « Au repos » donné par le sac (spell 1331671)
  MACRO = "Sac Dropamine",   -- nom français ; la macro prend le nom traduit (Tr) et retrouve l'ancien
  WORDS = { inv = true, invite = true, ["123"] = true } }
ns.SleepBag = SB
SB.state = { until_ = 0, lastAnnounce = -1e9, invited = {}, queue = {}, blocked = {} }

local function Call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if not ok then return nil end
  if ns.Unsecret then return ns.Unsecret(a, b, c) end
  return a, b, c
end
local function now() return Call(_G.GetTime) or 0 end
local function lower(s) return (string.lower(tostring(s or ""))) end

-- aura « Au repos » du sac sur le joueur, par son identifiant (pas son nom : 7 langues) : true/false et sa fin
-- (GetTime), ou nil si aucune API d'aura ne répond. C_UnitAuras par identifiant, sinon parcours des auras.
function SB.RestAura()
  local fake = SB.state.fake   -- /drop sac test : aura simulée (sac en recharge), en mémoire seulement
  if fake then
    if now() < fake then return true, fake end
    SB.state.fake = nil
  end
  local U, any = _G.C_UnitAuras, false
  if type(U) == "table" and type(U.GetPlayerAuraBySpellID) == "function" then
    local ok, a = pcall(U.GetPlayerAuraBySpellID, SB.AURA)
    if ok then
      any = true
      if type(a) == "table" then return true, tonumber(a.expirationTime) end
    end
  end
  local byIndex = type(U) == "table" and type(U.GetAuraDataByIndex) == "function" and U.GetAuraDataByIndex
  local buff = _G.UnitBuff or _G.UnitAura
  if byIndex or type(buff) == "function" then
    for i = 1, 40 do
      local id, exp
      if byIndex then
        local ok, d = pcall(byIndex, "player", i, "HELPFUL")
        if ok then any = true end
        if not ok or type(d) ~= "table" then break end
        id, exp = tonumber(d.spellId), tonumber(d.expirationTime)
      else
        local ok, name, _, _, _, _, e, _, _, _, sid = pcall(buff, "player", i, "HELPFUL")
        if ok then any = true end
        if not ok or name == nil then break end
        id, exp = tonumber(sid), tonumber(e)
      end
      if id == SB.AURA then return true, exp end
    end
  end
  if any then return false end
  return nil
end

-- fenêtre d'invitation : ouverte tant que l'aura « Au repos » du sac est sur le joueur. Avant qu'elle n'arrive
-- (déroulement, ~15 s), 5 minutes de grâce (SB.WINDOW) ; elle partie, fermée. Notée en heure réelle (time()) dans
-- DropamineDB, pour survivre à un /reload ; si plus aucune API d'aura ne répond, la fin notée de l'aura sert de repli.
local function epoch() return Call(_G.time) or 0 end
local function close()
  local db, st = ns.db, SB.state
  if db then db.sleepBagWin, db.sleepBagRest, db.sleepBagRestEnd = nil, nil, nil end
  st.until_, st.open, st.rest = 0, nil, nil
end
local function grace()
  if now() <= SB.state.until_ then return true end
  local at = ns.db and ns.db.sleepBagWin
  return type(at) == "number" and epoch() - at >= 0 and epoch() - at < SB.WINDOW
end
function SB.IsOpen()
  local db, st = ns.db, SB.state
  if not (st.open or (db and type(db.sleepBagWin) == "number")) then return false end
  local on, exp = SB.RestAura()
  if on then
    st.rest = true
    if db then
      db.sleepBagRest = true
      if exp and exp > 0 then db.sleepBagRestEnd = epoch() + (exp - now()) end
    end
    return true
  end
  local seen = st.rest or (db and db.sleepBagRest)
  if on == nil then
    local fin = db and db.sleepBagRestEnd
    if type(fin) == "number" and epoch() < fin then return true end
  end
  if not seen and grace() then return true end
  close()
  if seen then ns.Print(Tr["Invitations fermées."]) end
  return false
end
-- la pose du sac (macro, /drop sac ouvrir) dure au plus SB.POSE : on peut sortir du sac et s'y recoucher, les
-- invitations se rouvrent toutes seules, sans réinviter qui l'a déjà été (liste gardée dans DropamineDB).
SB.POSE = 7200 + 300
function SB.Invited()
  local db = ns.db
  if not db then return SB.state.invited end
  if type(db.sleepBagInvited) ~= "table" then db.sleepBagInvited = {} end
  return db.sleepBagInvited
end
function SB.PoseActive()
  local at = ns.db and ns.db.sleepBagPose or SB.state.pose
  return type(at) == "number" and epoch() - at >= 0 and epoch() - at < SB.POSE
end
function SB.NewPose()
  local db, st = ns.db, SB.state
  st.invited, st.blocked, st.pose = {}, {}, epoch()
  if db then db.sleepBagInvited, db.sleepBagPose = {}, st.pose end
end
local function endPose()
  local db = ns.db
  SB.state.pose = nil
  if db then db.sleepBagPose = nil end
end
function SB.OpenWindow()
  local db = ns.db
  if not SB.PoseActive() then SB.NewPose() end
  if db then db.sleepBagWin, db.sleepBagRest, db.sleepBagRestEnd = epoch(), nil, nil end
  SB.state.until_, SB.state.open, SB.state.rest = now() + SB.WINDOW, true, nil
  SB.IsOpen()
end
-- l'aura a changé (joueur seulement) : fermeture dès que « Au repos » disparaît ; pendant une pose, réouverture dès
-- qu'elle revient. Hors d'une pose, rien n'est lu.
function SB.OnAura(unit)
  if unit ~= "player" then return end
  local db, st = ns.db, SB.state
  if st.open or (db and type(db.sleepBagWin) == "number") then SB.IsOpen() return end
  if not SB.PoseActive() then
    if (db and db.sleepBagPose) or st.pose then endPose() end
    return
  end
  if not SB.RestAura() then return end
  if db then db.sleepBagWin, db.sleepBagRest, db.sleepBagRestEnd = epoch(), nil, nil end
  st.until_, st.open, st.rest = now() + SB.WINDOW, true, nil
  if SB.IsOpen() then ns.Print(Tr["Invitations rouvertes."]) end
end

-- mode test (/drop sac test) : sans poser le sac (recharge), dit si l'aura 1331671 est lue sur ce client, puis
-- simule 2 minutes « Au repos » : un ami chuchote « inv » pour essayer ; /drop sac test stop simule le lever.
-- Rien n'est dit en /dire ; les règles d'invitation restent les mêmes.
SB.TEST = 120
-- l'aura est-elle lue ? ligne en couleur (vert : vue, jaune : pas là, rouge : illisible) ; aussi /drop sac aura
function SB.PrintAura(on)
  if on == "read" then
    local fake = SB.state.fake
    SB.state.fake = nil
    on = SB.RestAura()
    SB.state.fake = fake
  end
  if on then ns.Print("|cff40ff40" .. Tr["Aura « Au repos » du sac (1331671) : vue sur toi."] .. "|r")
  elseif on == false then ns.Print("|cffffd100" .. Tr["Aura « Au repos » du sac (1331671) : pas sur toi."] .. "|r")
  else ns.Print("|cffff4040" .. Tr["Aura « Au repos » du sac : illisible sur ce client."] .. "|r") end
  return on
end
function SB.Test(stop)
  local st = SB.state
  if stop then
    if not st.fake then ns.Print(Tr["Mode test : aucun test en cours."]) return false end
    st.fake = nil
    SB.IsOpen()
    return true
  end
  st.fake = nil
  local on = SB.RestAura()
  SB.NewPose() SB.OpenWindow() endPose()   -- un test n'est pas une pose : pas de réouverture après
  st.queue, st.fake = {}, now() + SB.TEST
  SB.IsOpen()
  ns.Print(Tr["Mode test : invitations ouvertes 2 minutes comme si tu étais au repos dans le sac (rien n'est dit en /dire). Fais chuchoter « inv » par un ami ; /drop sac test stop pour simuler la fin du repos."])
  SB.PrintAura(on)   -- en dernier, bien visible : lu avant la simulation
  -- fin des 2 minutes : pas d'événement d'aura, on revérifie nous-mêmes
  local T = _G.C_Timer
  if T and type(T.After) == "function" then
    local mine = st.fake
    pcall(T.After, SB.TEST + 0.5, function() if st.fake == nil or st.fake == mine then SB.IsOpen() end end)
  end
  return true
end

-- ------------------------------------------------------------------------------------------------ l'objet
-- Sur Forever, le nom interne d'un objet du serveur peut manquer : on regarde aussi le nom affiché dans son lien
-- et celui de son sort « Utiliser ». L'identifiant trouvé est gardé.
SB.NAMES = { "sac de couchage", "couchage", "sleeping bag", "bedroll", "bed roll", "schlafsack", "saco de dormir", "sacco a pelo", "спальн" }
function SB.IsBagName(name)
  local n = lower(name)
  if n == "" then return false end
  for _, k in ipairs(SB.NAMES) do if string.find(n, k, 1, true) then return true end end
  return false
end
local function linkName(link) return type(link) == "string" and link:match("|h%[(.-)%]|h") or nil end
function SB.Each(fn)
  local C = _G.C_Container
  local getN = (C and C.GetContainerNumSlots) or _G.GetContainerNumSlots
  local getId = (C and C.GetContainerItemID) or _G.GetContainerItemID
  if type(getN) ~= "function" or type(getId) ~= "function" then return nil end
  for bag = 0, 4 do
    for slot = 1, (Call(getN, bag) or 0) do
      local id = Call(getId, bag, slot)
      if id then local r = fn(bag, slot, id) if r then return r end end
    end
  end
  return nil
end
function SB.FindItem()
  local C = _G.C_Container
  local getLink = (C and C.GetContainerItemLink) or _G.GetContainerItemLink
  return SB.Each(function(bag, slot, id)
    if SB.IsBagName(Call(_G.GetItemInfo, id)) or SB.IsBagName(linkName(Call(getLink, bag, slot))) or SB.IsBagName(Call(_G.GetItemSpell, id)) then return id end
  end)
end
local function knownId()
  local db = ns.db
  local id = SB.FindItem()
  if id and db then db.sleepBagItem = id end
  return id or (db and db.sleepBagItem)
end
function SB.Has() return SB.FindItem() ~= nil end

-- ------------------------------------------------------------------------------------------------ l'annonce
function SB.MacroBody(id)
  -- l'identifiant marche dans toutes les langues ; sans lui (sac pas encore vu), le nom français, seul connu
  return (id and ("/use [@player] item:" .. id) or "/use [@player] Sac de couchage douillet") .. "\n/drop sac annonce"
end
SB.SAY = "Sleeping bag down, group XP bonus! /w %s inv to join · auto-invite by Dropamine"
function SB.Text(name) return string.format(SB.SAY, name or "?") end
-- sur Forever, UnitName donne le prénom puis le nom de famille : il faut les deux pour chuchoter
function SB.FullName()
  local first, last = Call(_G.UnitName, "player")
  if type(last) == "string" and last ~= "" and not last:find("%-") then return first .. " " .. last end
  return first
end

-- nom du déroulement : celui du sort de l'objet (langue du client) ; en secours, ces mots (« Déroulement de sac », ~15 s)
SB.CAST_WORDS = { "déroulement", "unroll", "bedroll", "sleeping bag", "schlafsack", "saco", "sacco", "спальн" }
function SB.IsCast(name, spell)
  if not name then return false end
  if spell and name == spell then return true end
  local n = lower(name)
  for _, k in ipairs(SB.CAST_WORDS) do if string.find(n, k, 1, true) then return true end end
  return SB.IsBagName(name)
end
local function cooldown(id)
  local get = (_G.C_Container and _G.C_Container.GetItemCooldown) or _G.GetItemCooldown
  return Call(get, id)
end
-- vient d'être posé : déroulement en cours, fini depuis peu sans annonce, ou recharge commencée à l'instant
-- (2 minutes si le cercle de placement attendait un clic au sol)
function SB.JustUsed(id)
  if not id then return false end
  local st, t = SB.state, now()
  local spell = Call(_G.GetItemSpell, id)
  if SB.IsCast(Call(_G.UnitCastingInfo, "player"), spell) or SB.IsCast(Call(_G.UnitChannelInfo, "player"), spell) then return true end
  if st.lastCast and t - st.lastCast < SB.PENDING and st.lastCast > st.lastAnnounce then return true end
  local start, dur = cooldown(id)
  if start and dur and dur > 0 and start > 0 then
    local p = st.pending
    return t - start < ((p and t - p < SB.PENDING) and SB.PENDING or 2)
  end
  return false
end
-- prêt à être posé par ce clic : utilisable, pas en recharge, immobile
function SB.Ready(id)
  if not id then return false end
  if Call(_G.IsUsableItem, id) == false then return false end
  local start, dur = cooldown(id)
  if start and dur and dur > 0 and start > 0 and start + dur > now() then return false end
  local speed = Call(_G.GetUnitSpeed, "player")
  return not (speed and speed > 0)
end
function SB.Announce()
  local st = SB.state
  if ns.InCombat and ns.InCombat() then return false end
  local id = knownId()
  if not SB.JustUsed(id) then
    if Call(_G.SpellIsTargeting) then   -- cercle de placement ouvert : on attend le clic au sol
      if not (st.pending and now() - st.pending < SB.PENDING) then ns.Print(Tr["Pose le sac au sol, puis reclique sur la macro pour l'annoncer."]) end
      st.pending = now()
      return false
    end
    if not SB.Ready(id) then return false end   -- même clic que /use [@player] : le déroulement commence à peine
  end
  local t = now()
  if t - st.lastAnnounce < SB.ANNOUNCE_GAP then SB.OpenWindow() return false end
  if type(_G.SendChatMessage) ~= "function" or not pcall(_G.SendChatMessage, SB.Text(SB.FullName()), "SAY") then return false end
  st.lastAnnounce, st.pending = t, nil
  SB.NewPose()   -- nouvelle pose : nouvelle liste d'invités
  SB.OpenWindow()
  return true
end
-- fin du déroulement sans annonce : rappel (un addon ne peut pas écrire en /dire tout seul)
function SB.OnCast(unit, spellID)
  if unit ~= "player" then return end
  local id = ns.db and ns.db.sleepBagItem
  if not SB.IsCast(Call(_G.GetSpellInfo, spellID), id and Call(_G.GetItemSpell, id)) then return end
  local st, t = SB.state, now()
  st.lastCast = t
  if t - st.lastAnnounce > 30 then ns.Print(Tr["Sac posé : reclique sur la macro pour l'annoncer."]) end
end

-- ------------------------------------------------------------------------------------------------ les invitations
function SB.CanInvite()
  if Call(_G.IsInRaid) then return false end
  local n = Call(_G.GetNumGroupMembers) or 0
  if n >= 5 then return false end
  if n > 0 and not Call(_G.UnitIsGroupLeader, "player") then return false end
  return true
end
local function inviteFn() return (_G.C_PartyInfo and _G.C_PartyInfo.InviteUnit) or _G.InviteUnit end
local function blockedText() return string.format(Tr["Le jeu bloque l'invitation automatique : clique sur ta macro sac pour inviter %s."], table.concat(SB.state.queue, ", ")) end
-- pendant un clic du joueur (macro) : les invitations en attente partent. Un joueur déjà invité n'est repris que
-- si le jeu avait bloqué sa tentative (il restait en file jusqu'au message du jeu : plus de réinvitation en double).
function SB.Flush()
  local st, n, done = SB.state, 0, SB.Invited()
  local invite = inviteFn()
  if type(invite) ~= "function" then return 0 end
  for _, who in ipairs(st.queue) do
    if (not done[who] or st.blocked[who]) and SB.CanInvite() and pcall(invite, who) then done[who] = true n = n + 1 end
  end
  st.queue, st.blocked = {}, {}
  return n
end
function SB.OnWhisper(msg, sender)
  local st = SB.state
  if not SB.IsOpen() then return false end
  local word = lower(msg):gsub("^%s+", ""):gsub("%s+$", "")
  if not SB.WORDS[word] then return false end
  local who = tostring(sender or "")
  local done = SB.Invited()
  if who == "" or done[who] then return false end
  for _, q in ipairs(st.queue) do if q == who then return false end end
  if not SB.CanInvite() then return false end
  st.queue[#st.queue + 1] = who
  if ns.db and ns.db.sleepBagClick then ns.Print(blockedText()) return false end
  ns.Print(string.format(Tr["%s demande une invitation."], who))
  done[who] = true   -- la tentative compte : une invitation par joueur et par pose, même après /reload
  local invite = inviteFn()
  if type(invite) == "function" then pcall(invite, who) end
  return true
end
-- le jeu a bloqué l'invitation : mode « clic » pour la suite ; les joueurs en file seront invités au clic
function SB.OnBlocked(addon, fn)
  if tostring(addon) ~= "Dropamine" or not tostring(fn):find("InviteUnit", 1, true) then return end
  if ns.db then ns.db.sleepBagClick = true end
  for _, q in ipairs(SB.state.queue) do SB.state.blocked[q] = true end
  if #SB.state.queue > 0 then ns.Print(blockedText()) end
end
-- « Vous avez invité X à rejoindre votre groupe. » (texte du jeu, dans sa langue) : X sort de la file
function SB.OnSystem(msg)
  local fmt = _G.ERR_INVITE_PLAYER_S
  if type(fmt) ~= "string" or type(msg) ~= "string" then return end
  local who = msg:match("^" .. fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1"):gsub("%%s", "(.+)") .. "$")
  if not who then return end
  local st = SB.state
  for i = #st.queue, 1, -1 do
    local q = st.queue[i]
    if q == who or q:match("^([^%-]+)") == who then SB.Invited()[q] = true st.blocked[q] = nil table.remove(st.queue, i) end
  end
end
-- messages Battle.net : l'expéditeur est un compte ; on invite le personnage WoW qu'il joue (« Nom-Royaume » ailleurs)
function SB.BNetCharacter(bnID)
  local B = _G.C_BattleNet
  local info = B and type(B.GetAccountInfoByID) == "function" and Call(B.GetAccountInfoByID, bnID)
  local g = type(info) == "table" and info.gameAccountInfo
  if type(g) ~= "table" or not g.characterName or g.characterName == "" then return nil end
  if g.clientProgram and g.clientProgram ~= "WoW" then return nil end
  if g.wowProjectID and _G.WOW_PROJECT_ID and g.wowProjectID ~= _G.WOW_PROJECT_ID then return nil end
  local mine = (Call(_G.GetRealmName) or ""):gsub("%s", "")
  local realm = tostring(g.realmName or ""):gsub("%s", "")
  return (realm ~= "" and realm ~= mine) and (g.characterName .. "-" .. realm) or g.characterName
end
-- deux écoutes des chuchotements (l'événement et le filtre du chat) : un même message n'est traité qu'une fois
local seen = {}
local function heard(how, msg, sender)
  local key, t = tostring(sender) .. "|" .. tostring(msg), now()
  local s = seen[key]
  if s and s.how ~= how and t - s.t < 1 then return end
  seen[key] = { t = t, how = how }
  SB.OnWhisper(msg, sender)
end
if ns.On then
  ns.On("CHAT_MSG_WHISPER", function(_, msg, sender) heard("event", msg, sender) end)
  -- bnSenderID : 13e argument de l'événement (12e après le texte)
  ns.On("CHAT_MSG_BN_WHISPER", function(_, msg, ...) local who = SB.BNetCharacter((select(12, ...))) if who then heard("bnet", msg, who) end end)
  ns.On("ADDON_ACTION_BLOCKED", function(_, addon, fn) SB.OnBlocked(addon, fn) end)
  ns.On("ADDON_ACTION_FORBIDDEN", function(_, addon, fn) SB.OnBlocked(addon, fn) end)
  ns.On("CHAT_MSG_SYSTEM", function(_, msg) SB.OnSystem(msg) end)
  ns.On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID) SB.OnCast(unit, spellID) end)
  ns.On("UNIT_AURA", function(_, unit) SB.OnAura(unit) end)
end
if type(_G.ChatFrame_AddMessageEventFilter) == "function" then
  pcall(_G.ChatFrame_AddMessageEventFilter, "CHAT_MSG_WHISPER", function(_, _, msg, sender) heard("filter", msg, sender) return false end)
end

-- ------------------------------------------------------------------------------------------------ la macro
-- « Sac Dropamine » (par personnage), créée ou mise à jour, puis posée sur le curseur pour la barre
function SB.MakeMacro()
  if ns.InCombat and ns.InCombat() then return false, Tr["Hors combat seulement."] end
  if type(_G.CreateMacro) ~= "function" then return false, Tr["Macros indisponibles."] end
  local id = knownId()
  -- icône « ? » (134400) : le jeu montre celle de l'objet utilisé par la macro (le vrai sac), avec sa recharge
  local body, icon, name = SB.MacroBody(id), 134400, Tr[SB.MACRO]
  local idx = Call(_G.GetMacroIndexByName, name) or 0
  if idx <= 0 then idx = Call(_G.GetMacroIndexByName, SB.MACRO) or 0 end
  if idx > 0 then Call(_G.EditMacro, idx, name, icon, body)
  else
    local _, perChar = Call(_G.GetNumMacros)
    if (perChar or 0) >= (_G.MAX_CHARACTER_MACROS or 18) then return false, Tr["Plus de place pour une macro de personnage."] end
    idx = Call(_G.CreateMacro, name, icon, body, true) or 0
  end
  if idx <= 0 then return false, Tr["Macros indisponibles."] end
  Call(_G.PickupMacro, idx)
  return true, id
end
-- macro sur le curseur, avec l'explication (commande /drop sac et bouton Sac de la fenêtre Progression)
function SB.Give()
  local ok, info = SB.MakeMacro()
  if not ok then ns.Print(info) return false end
  ns.Print(Tr["Macro « Sac Dropamine » sur ton curseur : pose-la dans ta barre. Un clic pose le sac, l'annonce en /dire et invite qui te chuchote « inv » tant que tu es au repos dans le sac."]
    .. (info and "" or (" " .. Tr["(sac pas trouvé dans tes sacs : la macro utilise son nom)"])))
  return true
end
-- rappel automatique, une seule fois : la première fois que le sac est dans les sacs
function SB.HintOnce()
  local db = ns.db
  if not db or db.sleepBagHint or not SB.Has() then return false end
  db.sleepBagHint = true
  ns.Print(Tr["Tu as un sac de couchage : /drop sac (ou le bouton Sac de la fenêtre Progression) crée une macro qui le pose, l'annonce et invite qui te chuchote « inv »."])
  return true
end
if ns.On then
  ns.On("BAG_UPDATE_DELAYED", function() SB.HintOnce() end)
  ns.On("PLAYER_ENTERING_WORLD", function() SB.HintOnce() end)
end

ns.SlashExt = ns.SlashExt or {}
local function slash(rest)
  local r = lower(rest)
  if r:match("^%s*annonce") or r:match("^%s*announce") then
    if #SB.state.queue > 0 then SB.Flush() end   -- des joueurs attendent : ce clic les invite aussi
    SB.Announce()
  elseif r:match("^%s*aura") then   -- couché dans le vrai sac : l'aura 1331671 est-elle lue ?
    SB.PrintAura("read")
  elseif r:match("^%s*test") then
    SB.Test(r:match("^%s*test%s+stop") ~= nil or r:match("^%s*test%s+fin") ~= nil)
  elseif r:match("^%s*ouvr") or r:match("^%s*open") then   -- invitations ouvertes sans annonce (annonce faite à la main)
    SB.NewPose() SB.OpenWindow()
    ns.Print(Tr["Invitations automatiques ouvertes tant que tu es au repos dans le sac : qui te chuchote « inv » est invité."])
  else
    SB.Give()
  end
end
ns.SlashExt.sac, ns.SlashExt.bag, ns.SlashExt.sleepingbag = slash, slash, slash
ns.HelpExt = ns.HelpExt or {}
ns.HelpExt[#ns.HelpExt + 1] = "/drop sac : macro du sac de couchage (pose, annonce, invitations auto sur « inv »)"   -- traduit à l'affichage
