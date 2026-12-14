-- 3.22.0 (essai) : deux ou trois joueurs simulés, chacun avec son Noel.lua, reliés par un faux réseau (canal + chuchotements).
-- Ils se trouvent par la liste du canal, échangent leurs métiers et arrivent au même total de cadeaux.
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local clock, day = 1000, os.time({ year = 2026, month = 12, day = 16, hour = 12 })
local wire, log, members, clients = {}, {}, {}, {}
local function dash(n) return (n:gsub(" ", "-")) end   -- forme vue par les autres sur Forever
local function client(name, sheet, chars)
  local me = { name = name, handlers = {}, timers = {} }
  local first, last = name:match("^(%S+) (%S+)$")
  local E = setmetatable({}, { __index = function(_, k) if k == "C_Timer" then return me.C_Timer end
    if k == "os" or k == "io" or k == "require" or k == "utf8" or k == "package" then return nil end   -- absents de WoW
    return _G[k] end })
  E._G = E
  E.time = function(t) if t then return os.time(t) end return day end
  E.date = os.date
  E.GetTime = function() return clock end
  E.UnitName = function(u) if u == "player" then return first, last end if u == "target" and me.target then return me.target:match("^(%S+) (%S+)$") end end
  E.UnitGUID = function() return "g" .. name end
  E.UnitIsPlayer = function() return true end
  E.UnitIsFriend = function() return true end
  E.UnitFactionGroup = function() return "Alliance" end
  E.IsInGuild = function() return false end
  E.IsInGroup = function() return false end
  E.IsInRaid = function() return false end
  E.IsInInstance = function() return false, "none" end
  E.JoinTemporaryChannel = function() me.inChan = true members[#members + 1] = name end
  E.GetChannelName = function() return me.inChan and 5 or 0 end
  E.GetNumDisplayChannels = function() return 2 end
  E.GetChannelDisplayInfo = function(i) if i == 1 then return "General", false, 1, 1, 9 end if me.inChan then return "DropamineNoelA", false, 2, 5, #members end end
  E.SetSelectedDisplayChannel = function(i) if i == 2 then wire[#wire + 1] = function() me.fire("CHANNEL_ROSTER_UPDATE", 2, #members) end end end
  E.C_ChatInfo = { RegisterAddonMessagePrefix = function() end,
    GetChannelRosterInfo = function(_, i) local n = members[i] if n then return dash(n), nil, nil, "g" .. n end end,
    SendAddonMessage = function(p, m, k, t)
      assert(#m <= 255, "message trop long")
      log[#log + 1] = { from = name, to = t, m = m, k = k }
      local c = k == "WHISPER" and clients[t]
      if c then wire[#wire + 1] = function() c.fire("CHAT_MSG_ADDON", p, m, k, dash(name)) end end
      return 0
    end }
  me.C_Timer = { After = function(d, fn) me.timers[#me.timers + 1] = { at = clock + d, fn = fn } end, NewTicker = function(d, fn) me.tick = { every = d, at = clock + d, fn = fn } end }

  me.store = { sheet = sheet }
  local all = chars or {}
  all[first .. "-"] = me.store
  local ns = { noelForce = true, db = { ui = {}, chars = all }, CharDB = function() return me.store end, L = setmetatable({}, { __index = function(_, k) return k end }),
    Print = function() end, InCombat = function() return false end, LangCode = function() return "fr" end,
    ProgressUI = { frame = { IsShown = function() return true end } } }
  ns.On = function(ev, fn) me.handlers[ev] = me.handlers[ev] or {} table.insert(me.handlers[ev], fn) end
  me.fire = function(ev, ...) for _, fn in ipairs(me.handlers[ev] or {}) do fn(ev, ...) end end
  assert(loadfile("Noel.lua", "t", E))("Dropamine", ns)
  me.NO, me.ns = ns.Noel, ns
  clients[name] = me
  return me
end
local function run(sec)
  for _ = 1, sec do
    clock, day = clock + 1, day + 1
    for _, c in pairs(clients) do
      for i = #c.timers, 1, -1 do if c.timers[i].at <= clock then local f = table.remove(c.timers, i).fn f() end end
      if c.tick and c.tick.at <= clock then c.tick.at = clock + c.tick.every c.tick.fn() end
    end
    while #wire > 0 do table.remove(wire, 1)() end
  end
end
-- comme la vraie fiche du jeu : les métiers jamais appris y sont aussi, à 0/0, avant les autres
local function card(l, id, r)
  local p = {}
  for _, x in ipairs({ "alchemy", "blacksmithing", "enchanting", "engineering", "herbalism", "mining" }) do p[#p + 1] = { id = x, rank = 0, max = 0 } end
  for _, x in ipairs({ "leatherworking", "skinning", "fishing", "firstaid" }) do p[#p + 1] = { id = x, rank = 300, max = 300 } end
  p[#p + 1] = { id = id, rank = r, max = 300 }
  p[#p + 1] = { id = "riding", rank = 75, max = 75 }
  return { level = l, classFile = "DRUID", professions = p }
end
-- Bao a un autre personnage, Ava Dubois : chacun a offert un cadeau à l'autre
local alt = { noel = { gifts = 1, to = { ["Bao Tournesol"] = true }, sent = { { n = "Bao Tournesol", t = day } }, recv = { { n = "Bao Tournesol", t = day } } } }
local ray = client("Bao Tournesol", card(48, "cooking", 224), { ["Ava-"] = alt })
ray.store.noel = { gifts = 1, to = { ["Ava Dubois"] = true }, sent = { { n = "Ava Dubois", t = day } }, recv = { { n = "Ava Dubois", t = day } } }
local tao = client("Lia Brindille", card(12, "tailoring", 60))
for _, c in pairs(clients) do c.fire("PLAYER_ENTERING_WORLD") end
run(40)
check(#log == 0, "personne ne se montre : rien n'est envoyé")
check(select(1, ray.NO.Common()) == 2, "Bao voit ses deux personnages : 2 cadeaux (" .. ray.NO.Common() .. ")")
check(select(1, tao.NO.Common()) == 0, "Lia ne voit encore rien")
ray.NO.SetShare(true)
run(20)
tao.NO.SetShare(true)   -- arrive après la première lecture de la liste
run(20)
check(tao.NO.cands["Bao Tournesol"] and tao.NO.cands["Bao Tournesol"].hasCard, "Lia a trouvé Bao par le canal en 20 s")
check(ray.NO.cands["Lia Brindille"] and ray.NO.cands["Lia Brindille"].hasCard, "Bao a trouvé Lia sans attendre sa prochaine lecture")
local need = ray.NO.Need(ray.NO.cands["Lia Brindille"].profs)
check(need and need.id == "tailoring", "Bao voit le métier que Lia monte")
local got = {}
for _, x in ipairs(tao.NO.cands["Bao Tournesol"].profs or {}) do got[#got + 1] = x.id .. x.rank end
check(table.concat(got, ",") == "leatherworking300,skinning300,fishing300,firstaid300,cooking224", "Lia reçoit les 5 vrais métiers de Bao, sans les 0/0 ni la monte : " .. table.concat(got, ","))
local n, who = tao.NO.Common()
check(n == 2 and who == 3, "Lia voit les 2 cadeaux : celui de Bao et celui de Ava Dubois (" .. n .. ", " .. who .. ")")
check(select(1, ray.NO.Common()) == 2, "Bao reste à 2, sans double compte")
local top = tao.NO.Top()
check(#top == 2 and top[1].name == "Ava Dubois" and top[2].name == "Bao Tournesol", "Top 10 de Lia : Bao et le lutin appris par Bao")
do   -- 20 lutins connus : tous transmis, en 3 messages de 250 octets au plus
  local keep = ray.store.noel.peers
  ray.store.noel.peers = {}
  for k = 1, 20 do ray.NO.Note("Lutin" .. string.char(64 + k) .. " Vale", 2, 1) end
  local msgs, names = ray.NO.Gossip("Lia Brindille"), {}
  for _, m in ipairs(msgs) do
    check(#m <= 250, "message trop long : " .. #m)
    for nm in m:sub(3):gmatch("([^:;]+):%d+:%d+;") do names[nm] = true end
  end
  local n = 0
  for _ in pairs(names) do n = n + 1 end
  check(#msgs <= 3 and n == 21, "20 lutins et mon autre personnage transmis : " .. n)
  ray.store.noel.peers = keep
end
check(#ray.NO.Top() == 2, "Top 10 de Bao : lui et Ava Dubois")
-- Bao offre à Lia : le total de Lia monte aussitôt
ray.store.noel.gifts = 2 ray.store.noel.to["Lia Brindille"] = true
ray.NO.Announce()
run(1)
check(select(1, tao.NO.Common()) == 3 and select(1, ray.NO.Common()) == 3, "un cadeau de plus : 3 partout")
-- pas d'avalanche : 10 minutes page ouverte, deux joueurs
local before = #log
run(600)
check(#log - before <= 24, "10 minutes : peu de messages (" .. (#log - before) .. ")")
check(select(1, tao.NO.Common()) == 3 and select(1, ray.NO.Common()) == 3, "les totaux ne gonflent pas avec le temps")
-- Lia fait /reload juste après un échange : elle a tout oublié, Bao doit lui répondre à nouveau sans attendre des minutes
do
  ray.NO._replied = { ["Lia Brindille"] = clock - 15 }   -- il lui a répondu il y a 15 s
  local peers = tao.store.noel.peers
  tao = client("Lia Brindille", tao.store.sheet)
  tao.ns.db.ui.noelShare = true tao.ns.db.ui.noelConsent = 2
  tao.inChan = true
  tao.fire("PLAYER_ENTERING_WORLD")
  run(50)
  check(tao.NO.cands["Bao Tournesol"] and tao.NO.cands["Bao Tournesol"].hasCard, "après un /reload : Bao retrouvé en moins de 50 s")
  check(select(1, tao.NO.Common()) == 3, "après un /reload : même total (" .. tao.NO.Common() .. ")")
  local _, w = ray.NO.Common()
  check(w == 2, "Bao : lui et Lia se montrent, même si Lia n'a rien offert (" .. w .. ")")
end
-- un joueur que je cible, avec l'addon
local eve = client("Eve Vale", card(20, "cooking", 50))
eve.ns.db.ui.noelShare = true eve.ns.db.ui.noelConsent = 2
ray.target = "Eve Vale"
ray.fire("PLAYER_TARGET_CHANGED")
run(1)
check(ray.NO.cands["Eve Vale"] and ray.NO.cands["Eve Vale"].hasCard, "joueur ciblé : sa fiche arrive")
-- un message non demandé n'apprend rien
tao.NO.OnMessage("DropNoel", "P~Faux Nom:5:5;", "WHISPER", "Vil Type")
check(select(1, tao.NO.Common()) == 3, "total transmis sans l'avoir demandé : ignoré")
-- diagnostic : dans la fenêtre à copier, et gardé dans les réglages
do
  local shown
  ray.ns.DebugWindow = { Show = function(l, o) shown = l end }
  ray.NO.Diag()
  run(10)
  check(shown and #shown >= 8 and ray.store.noel.diag == nil, "diag : fenêtre à copier, rien gardé dans les réglages")
  local text = table.concat(shown or {}, "\n")
  check(text:find("DropamineNoelA", 1, true) and text:find("réponses : %d") and not text:find("Lia"), "diag : canal en clair, joueurs masqués")
end
-- Bao passe sur un autre personnage : le nouveau trouve Lia tout seul, fenêtre fermée, peu après l'arrivée dans le canal (30 s)
do
  for i, n in ipairs(members) do if n == "Bao Tournesol" then table.remove(members, i) break end end
  clients["Bao Tournesol"] = nil
  local mo = client("Ava Dubois", card(10, "enchanting", 30))
  mo.ns.db.ui.noelShare = true mo.ns.db.ui.noelConsent = 2
  mo.ns.ProgressUI = nil
  mo.fire("PLAYER_ENTERING_WORLD")
  run(40)
  check(mo.NO.cands["Lia Brindille"] and mo.NO.cands["Lia Brindille"].hasCard, "changement de personnage : Lia trouvée en 40 s, fenêtre fermée")
  check(tao.NO.cands["Ava Dubois"] and tao.NO.cands["Ava Dubois"].hasCard, "et Lia voit Ava Dubois")
end
for _, m in ipairs(log) do if m.k ~= "WHISPER" then check(false, "jamais de message public : " .. m.k) end end
print(fail == 0 and "OK : Noël à deux — canal, métiers, même total partout, Top 10, aucun double compte" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
