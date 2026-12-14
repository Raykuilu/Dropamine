-- 3.13.0 : fenêtre Progression, thème « jeu » (cadre 100 % Blizzard) et thème « dropamine » (charte du site) : construction complète
-- avec de faux objets d'interface, puis thème, onglets et en-tête ; aucune erreur Lua attendue dans les deux cadres.
local NUM = { GetWidth = 60, GetHeight = 20, GetStringWidth = 50, GetFrameLevel = 5, GetNumPoints = 0, GetAlpha = 1, GetScale = 1, GetLeft = 0, GetTop = 0, GetRight = 0, GetBottom = 0 }
local stub
local function mk(kind, tpl)
  local o = { _kind = kind, _tpl = tpl, _shown = true }
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" or not k:match("^%u") then return nil end   -- champs (minuscules) : vides, comme en jeu
    if NUM[k] then return function() return NUM[k] end end
    if k == "IsShown" or k == "IsVisible" then return function(self) return rawget(self, "_shown") end end
    if k == "Show" then return function(self) rawset(self, "_shown", true) end end
    if k == "Hide" then return function(self) rawset(self, "_shown", false) end end
    if k == "GetText" then return function() return "" end end
    if k == "GetName" then return function(self) return rawget(self, "_name") end end
    if k == "GetParent" then return function(self) return rawget(self, "_parent") or stub() end end
    if k == "GetFontString" then return function() return stub() end end
    if k == "SetScript" or k == "HookScript" then return function(self, n, f) local s = rawget(self, "_scripts") or {} rawset(self, "_scripts", s) s[n] = f end end
    if k == "GetScript" then return function(self, n) local s = rawget(self, "_scripts") return s and s[n] end end
    if k:match("^Create") then return function(self) local c = stub() rawset(c, "_parent", self) return c end end
    if k:match("^Is") or k:match("^Has") then return function() return false end end
    if k:match("^Get") then return function() return nil end end
    return function() end
  end })
end
stub = function() return mk("obj") end
local created = {}
_G.CreateFrame = function(kind, name, parent, tpl)
  local f = mk(kind, tpl) rawset(f, "_name", name) rawset(f, "_parent", parent)
  created[#created + 1] = f
  if name then _G[name] = f end
  return f
end
_G.UIParent = stub()
_G.UISpecialFrames = {}
_G.GameTooltip = stub()
_G.PanelTemplates_SelectTab = function(t) rawset(t, "_sel", true) end
_G.PanelTemplates_DeselectTab = function(t) rawset(t, "_sel", false) end
_G.PanelTemplates_TabResize = function() end
_G.UnitName = function() return "Ray" end
_G.UnitClass = function() return "Druide", "DRUID" end
_G.UnitLevel = function() return 37 end
_G.InCombatLockdown = function() return false end
_G.GetTime = function() return 100 end
_G.time = os.time
_G.date = os.date

local function boot(style, pre)
  created = {}
  local ns = { db = { ui = {} }, Theme = { Choice = function() return style end, Mode = function() return style == "dropamine" and "flare" or "classic" end }, N = tonumber, On = function() end, Print = function() end, SlashExt = {}, HelpExt = {}, DebugExt = {},
    Opt = function() return true end, L = setmetatable({}, { __index = function(_, k) return k end }),
    CharDB = function() return { progress = {}, lastTotal = 1464 } end, GetPlayerLevel = function() return 37 end, TOTAL_MAX = 2460,
    UI = { snapshot = { total = 1464, totalMax = 2460, tiles = {} } } }
  setmetatable(ns, { __index = function() return nil end })
  if pre then pre(ns) end
  assert(loadfile("DebugWindow.lua"))("Dropamine", ns)
  assert(loadfile("ProgressUI.lua"))("Dropamine", ns)
  local PU = ns.ProgressUI
  local ok, err = pcall(PU.Build)
  assert(ok, style .. " : construction : " .. tostring(err))
  assert(PU.frame, style .. " : pas de fenêtre")
  return ns, PU
end

-- cadre « jeu »
local ns, PU = boot("jeu")
assert(PU.native == true, "cadre jeu : mode natif")
assert(PU.frame._tpl == "PortraitFrameTemplate", "cadre jeu : PortraitFrameTemplate")
local tabs, buttons = 0, 0
for _, f in ipairs(created) do
  if f._tpl == "TabButtonTemplate" then tabs = tabs + 1 end
  if f._tpl == "UIPanelButtonTemplate" then buttons = buttons + 1 end
end
assert(tabs >= 6, "onglets du jeu : " .. tabs)
assert(buttons >= 3, "boutons du jeu : " .. buttons)
local bd = 0
for _, c in ipairs(PU.cards) do if c._bd then bd = bd + 1 end end
assert(bd == #PU.cards and bd > 0, "encadrés du jeu : " .. bd .. "/" .. #PU.cards)
for _, call in ipairs({ "ApplyTheme", "LayoutTabs", "SyncPills" }) do
  local ok, err = pcall(PU[call]) assert(ok, "cadre jeu : " .. call .. " : " .. tostring(err))
end
-- onglet choisi = onglet du jeu sélectionné
local any = false
for _, b in ipairs(PU.frame.tabs) do if b.isTab then PU.SetOn(b, true) any = rawget(b, "_sel") == true break end end
assert(any, "onglet du jeu sélectionné")

-- thème « dropamine » : la fenêtre garde le cadre du jeu (le thème ne touche que les cases)
local _, PU2 = boot("dropamine")
assert(PU2.native, "thème dropamine : fenêtre au cadre du jeu")
for _, call in ipairs({ "ApplyTheme", "LayoutTabs" }) do
  local ok, err = pcall(PU2[call]) assert(ok, "cadre dropamine : " .. call .. " : " .. tostring(err))
end
print("OK : fenêtre Progression — cadre jeu (onglets, boutons, encadrés, barre du total, nom lisible), quel que soit le thème")

-- 3.13.0 : 6 onglets (+ Noël, caché hors saison), vues en pastilles, onglet Compétences
do
  local ns3, PU3 = boot("jeu")
  local ids = {}
  for _, t in ipairs(PU3.TABS) do ids[#ids + 1] = t.id end
  assert(table.concat(ids, ",") == "overview,skills,farm,collection,ach,chars,noel", "onglets : " .. table.concat(ids, ","))
  assert(PU3.GroupOf("charts") == "overview" and PU3.GroupOf("weekly") == "overview" and PU3.GroupOf("hunt") == "collection", "vues rangées")
  -- historique : cuisine +20 aujourd'hui, +37 il y a 3 jours ; bâtons +5 hier
  local days = { ["2026-11-27"] = { skills = { cooking = 20 } }, ["2026-11-26"] = { skills = { staves = 5 } }, ["2026-11-24"] = { skills = { cooking = 37 } } }
  local function off(day, n) local y, m, d = day:match("(%d+)-(%d+)-(%d+)") local t = os.time({ year = y, month = m, day = d + n, hour = 12 }) return os.date("%Y-%m-%d", t) end
  ns3.Progress = { C = function() return {}, { history = days } end, Today = function() return "2026-11-27" end, DayOffset = off }
  ns3.UI.snapshot = { total = 1464, totalMax = 2460, allTiles = {
    { id = "level", kind = "level", name = "Niveau", current = 37 },
    { id = "staves", kind = "melee", name = "Bâtons", current = 110, apiMax = 185 },
    { id = "cooking", kind = "secondary", name = "Cuisine", current = 218, apiMax = 225 },
    { id = "str", kind = "stat", name = "Force", current = 50 },
    { id = "riding", kind = "secondary", name = "Monte", current = 75, apiMax = 75 },
  } }
  local list = PU3.SortSkills(PU3.SkillList(), "gain")
  assert(#list == 3, "3 compétences (pas de caractéristique ni de monte) : " .. #list)
  assert(list[1].key == "cooking" and list[1].today == 20 and list[1].w7 == 57, "cuisine en tête : +20 jour, +57 sur 7 j")
  assert(list[2].key == "staves" and list[2].w7 == 5, "bâtons ensuite")
  assert(PU3.SortSkills(PU3.SkillList(), "gap")[1].key == "staves", "plus loin du max : bâtons (75 points)")
  local det = PU3.SkillDetail(list[1])
  local labels = {} for _, l in ipairs(det) do labels[#labels + 1] = l[1] end
  local txt = table.concat(labels, "|")
  assert(txt:find("Rythme récent") and txt:find("Maximum estimé"), "détail : " .. txt)
  -- rafraîchir l'onglet, changer de vue
  PU3.frame.IsShown = function() return true end
  assert(pcall(PU3.RefreshSkills, PU3.frame.pages.skills), "onglet Compétences rafraîchi")
  -- clic sur l'onglet : la page Compétences reste choisie (une liste blanche la renvoyait sur Aperçu)
  for _, btn in ipairs(PU3.frame.tabs) do if btn.id == "skills" then local s = rawget(btn, "_scripts") s.OnClick(btn) end end
  assert(PU3.State().tab == "skills", "onglet Compétences : " .. tostring(PU3.State().tab))
  assert(PU3.SetTab("weekly", true) == "weekly" and PU3.GroupDefault("overview") == "weekly", "Aperçu se rouvre sur la dernière vue")
  assert(PU3.SetTab("hunt", true) == "hunt" and PU3.GroupDefault("collection") == "hunt", "Collection se rouvre sur la Chasse")
end
print("OK : 6 onglets, vues Aperçu / Collection, onglet Compétences (gains, tri, détail)")

-- 3.13.0 : Farm — vues Maintenant · Spots · Efficacité ; session ici, ce qu'il manque, objectifs ; meilleures zones et tendance
do
  local spots = {
    herbalism = { { zone = "Les Tarides", pts = 30, avg = 1.0, trend = "slower" }, { zone = "Mulgore", pts = 12, avg = 2.0, trend = "steady" } },
    fishing = { { zone = "Les Tarides", pts = 5, avg = 3.0 } },
  }
  local _, PU4 = boot("jeu", function(ns)
    ns.Progress = { Zone = function() return "Les Tarides" end, Session = function() return { zoneGather = { ["Les Tarides"] = 12 } } end,
      Spots = function(id) return spots[id] or {} end, AllSpots = function() return {} end, UnlockedCount = function() return 1, 2 end,
      SkillLabel = function(k) return k end, Dur = function(s) return math.floor(s / 60) .. " min" end }
    ns.Efficiency = {
      Sess = function() return { zoneSecs = { ["Les Tarides"] = 1800 }, lootByZone = { ["Les Tarides"] = { value = 50000 } }, bagMiss = 2 } end,
      SessionItems = function() return { { id = 2447, n = 14 }, { id = 765, n = 6 } } end,
      GoalList = function() return { { i = 1, id = 2770, qty = 20, have = 8, frac = 0.4, name = "Minerai de cuivre" } } end,
      FormatMoney = function(c) return math.floor(c / 10000) .. "po" end,
      Report = function() return { moneyByZone = { ["Les Tarides"] = { net = 80000 } }, zoneSecs = { ["Les Tarides"] = 3600 } } end,
    }
    ns.Slot = { FreeBagSlots = function() return 2 end }
  end)
  local ids = {}
  for _, t in ipairs(PU4.TABS) do if t.id == "farm" then ids = t.pages end end
  assert(table.concat(ids, ",") == "now,spots,efficiency", "vues Farm : " .. table.concat(ids, ","))
  assert(PU4.GroupDefault("farm") == "now", "Farm s'ouvre sur Maintenant")
  assert(pcall(PU4.RefreshFarmNow, PU4.frame.pages.now), "vue Maintenant rafraîchie")
  local best = PU4.BestSpots()
  assert(#best == 2 and best[1].skill == "herbalism" and best[1].zone == "Les Tarides", "meilleure zone d'herboristerie")
  assert(best[1].pts == 30 and best[1].ptsh == nil, "meilleure zone : 30 points, plus de points/heure")
  assert(best[1].gold and math.abs(best[1].gold.gph - 80000) < 1e-6, "or/h de la zone (30 j)")
  assert(pcall(PU4.RefreshSpots, PU4.frame.pages.spots), "vue Spots rafraîchie")
end
print("OK : Farm — Maintenant (session, butin, sacs, objectifs), Spots (meilleures zones par points, or/h)")

-- 3.22.0 (essai) : onglet Noël — page construite, écran vide agréable, joueur proposé, carnet, caché hors saison
do
  local store = { sheet = { level = 40, classFile = "MAGE", professions = { { id = "cooking", name = "Cuisine", rank = 50, max = 150 } } } }
  local ns5, PU5 = boot("jeu", function(n)
    n.CharDB = function() return store end
    n.noelForce = true
    n.CatalogById = function(id) return { id = id, name = "Cuisine" } end
    n.Print = function() end
    assert(loadfile("Noel.lua"))("Dropamine", n)
  end)
  local NO, page = ns5.Noel, PU5.frame.pages.noel
  assert(page, "page Noël construite")
  assert(PU5.NoelOn(), "onglet visible pendant l'essai")
  PU5.LayoutTabs()
  assert(pcall(PU5.RefreshNoel, page), "page Noël vide rafraîchie")
  local texts = {}
  assert(page.empty and page.share, "écran vide et case « me montrer »")
  assert(not NO.Share(), "se montrer : éteint par défaut")
  NO.Add("Cyd Vale", 2, { level = 30, class = "MAGE", profs = { { id = "cooking", rank = 20, max = 150 } } })
  assert(pcall(PU5.RefreshNoel, page), "page Noël avec un joueur rafraîchie")
  assert(page.current == "Cyd Vale", "joueur proposé : Cyd Vale (nom complet)")
  assert(page.giftTitle and page.gifts[1] and page.gifts[1].text, "quoi offrir : lignes d'objets")
  assert(pcall(PU5.NoelNext), "un autre")
  assert(pcall(PU5.NoelPrepare), "préparer sans boîte aux lettres : message, pas d'erreur")
  assert(pcall(PU5.NoelShare) and NO.Share(), "se montrer : allumé")
  -- le vrai clic sur l'onglet (14/12 : la page revenait toujours à la vue d'ensemble)
  PU5.frame:Show()
  for _, id in ipairs({ "noel", "noeltop" }) do
    PU5.SetTab(id) PU5.Refresh()
    assert(PU5.State().tab == id, "onglet gardé : " .. id)
    assert(PU5.frame.pages[id]:IsShown() and not PU5.frame.pages.overview:IsShown(), "page affichée : " .. id)
  end
  local oldSeason = NO.InSeason
  ns5.noelForce = false NO.InSeason = function() return false end NO._seasonAt = nil
  assert(PU5.State().tab == "overview", "hors saison : retour à la vue d'ensemble")
  NO.InSeason = oldSeason NO._seasonAt = nil
  ns5.db.ui.noelShare = false
  PU5.LayoutTabs()
  assert(not PU5.NoelOn() or NO.InSeason(), "caché hors saison")
end
print("OK : onglet Noël — page, écran vide, joueur proposé, case « me montrer », caché hors saison")

-- 3.22.0 (essai) : Top 10 à part, total « vu par ton addon », lutins du moment ; page retirable
do
  local store = { sheet = { level = 40, classFile = "MAGE", professions = {} } }
  local ns6, PU6 = boot("jeu", function(n)
    n.CharDB = function() return store end
    n.noelForce = true
    n.db.ui.noelShare = true
    n.CatalogById = function() return nil end
    n.Print = function() end
    assert(loadfile("Noel.lua"))("Dropamine", n)
  end)
  local NO = ns6.Noel
  assert(PU6.frame.pages.noeltop, "page Top 10 construite")
  assert(PU6.GroupOf("noeltop") == "noel", "le Top 10 reste dans l'onglet Noël")
  store.noel = { gifts = 2, to = { Ann = true, Bob = true }, sent = {}, recv = {}, seen = {},
    peers = { Kim = { g = 3, d = 2, t = os.time(), first = os.time() } } }
  assert(pcall(PU6.RefreshNoel, PU6.frame.pages.noel), "page Noël avec total et lutins")
  assert(pcall(PU6.RefreshNoelTop, PU6.frame.pages.noeltop), "page Top 10 rafraîchie")
  assert(PU6.frame.pages.noeltop.rows[1] and PU6.SetTab("noeltop", true) == "noeltop", "onglet Top 10 choisissable")
end
-- 3.22.0 (essai) : textes réellement posés — carnet sans flèche, compteur commun avec mes cadeaux, pluriels, en-tête
do
  local store = { sheet = { level = 40, classFile = "MAGE", professions = {} } }
  local ns7, PU7 = boot("jeu", function(n)
    n.CharDB = function() return store end
    n.noelForce = true
    n.CatalogById = function() return nil end
    n.Print = function() end
    n.LangCode = function() return "fr" end
    assert(loadfile("Noel.lua"))("Dropamine", n)
  end)
  local p, f = PU7.frame.pages.noel, PU7.frame
  local function cap(fs) rawset(fs, "SetText", function(self, t) rawset(self, "_t", t) end) end
  cap(p.total) cap(p.totalSub) cap(p.lines[1]) cap(p.lines[2]) cap(f.subFS)
  store.noel = { gifts = 0, to = {}, sent = {}, recv = {}, seen = {}, peers = {} }
  ns7.db.ui.noelShare = false
  PU7.RefreshNoel(p)
  assert(p.total._t == "0 cadeau offert" and p.totalSub._t:find("chez 0 joueur qui se montre", 1, true), "0 : singulier : " .. tostring(p.total._t) .. " / " .. tostring(p.totalSub._t))
  store.noel = { gifts = 1, to = { ["Zed Quill"] = true }, sent = { { n = "Zed Quill", t = os.time() } }, recv = { { n = "Ivy Vale", t = os.time() - 5 } }, seen = {}, peers = {} }
  PU7.RefreshNoel(p)
  assert(p.total._t == "1 cadeau offert", "mes cadeaux comptent même sans me montrer : " .. tostring(p.total._t))
  assert(p.lines[1]._t == "Offert à Zed Quill" and p.lines[2]._t == "Reçu de Ivy Vale", "carnet en mots : " .. tostring(p.lines[1]._t) .. " / " .. tostring(p.lines[2]._t))
  assert(not (p.lines[1]._t .. p.lines[2]._t):find("[\226]"), "carnet : aucun signe hors police")
  ns7.db.ui.noelShare = true
  store.noel.peers = { Kim = { g = 3, d = 2, t = os.time(), first = os.time() } }
  PU7.RefreshNoel(p)
  assert(p.total._t == "4 cadeaux offerts" and p.totalSub._t:find("chez 2 joueurs", 1, true), "je me montre : pas de double compte : " .. tostring(p.total._t) .. " / " .. tostring(p.totalSub._t))
  -- sapin : un cadeau à son pied par envoi, six au plus
  assert(p.tree and #p.presents == 6, "sapin et six cadeaux construits")
  local vis = {}
  for i, g in ipairs(p.presents) do rawset(g, "Show", function() vis[i] = true end) rawset(g, "Hide", function() vis[i] = false end) end
  local function seen(n)
    store.noel.sent, store.noel.gifts = {}, n
    for i = 1, n do store.noel.sent[i] = { n = "Zed Quill", t = os.time() - i } end
    PU7.RefreshNoel(p)
    local c = 0 for i = 1, 6 do if vis[i] then c = c + 1 end end
    return c
  end
  assert(seen(0) == 0 and seen(3) == 3 and seen(9) == 6, "un cadeau de plus à chaque envoi, six au plus")
  -- en-tête : nom complet, prénom seul si la place manque
  local oldName = _G.UnitName
  _G.UnitName = function() return "Ray", "Mox" end
  pcall(PU7.RefreshHeader)
  assert(f.subFS._t:find("Ray Mox", 1, true), "en-tête : nom complet : " .. tostring(f.subFS._t))
  rawset(f.app, "GetLeft", function() return 300 end) rawset(f, "GetLeft", function() return 0 end) rawset(f.subFS, "GetStringWidth", function() return 2000 end)
  pcall(PU7.RefreshHeader)
  assert(f.subFS._t:find("Ray ·", 1, true) and not f.subFS._t:find("Mox", 1, true), "en-tête : trop long, prénom seul : " .. tostring(f.subFS._t))
  _G.UnitName = oldName
end
-- 3.22.0 (essai) : joueur proche — classe, niveau, idées de cadeau, « Un autre » par de vrais clics
do
  local store = { sheet = { level = 40, classFile = "MAGE", professions = {} } }
  local ns8, PU8 = boot("jeu", function(n)
    n.CharDB = function() return store end
    n.noelForce = true
    n.CatalogById = function() return nil end
    n.Print = function() end
    n.LangCode = function() return "fr" end
    assert(loadfile("Noel.lua"))("Dropamine", n)
  end)
  local NO, p, f = ns8.Noel, PU8.frame.pages.noel, PU8.frame
  local function cap(fs) rawset(fs, "SetText", function(self, t) rawset(self, "_t", t) end) end
  cap(p.sub) cap(p.status) cap(p.giftTitle) cap(p.name)
  for i = 1, 3 do cap(p.gifts[i].text) end
  local function click(btn) btn:GetScript("OnClick")(btn, "LeftButton") end
  PU8.frame:Show()
  PU8.SetTab("noel") PU8.Refresh()
  -- un seul joueur proche, sans l'addon : classe + niveau, idées, jamais « il veut »
  NO.Add("Ida Cole", 4, nil, nil, { level = 32, class = "PRIEST", className = "Prêtre" })
  PU8.Refresh()
  assert(p.name._t == "Ida Cole", "joueur proche affiché : " .. tostring(p.name._t))
  assert(p.sub._t == "Prêtre niv. 32 · près de toi", "classe et niveau : " .. tostring(p.sub._t))
  assert(p.giftTitle._t == "Idées de cadeau", "titre : " .. tostring(p.giftTitle._t))
  assert(p.gifts[1].id == 4306 and p.gifts[2].id == 3730 and p.gifts[3].id == nil, "métiers inconnus : étoffe et viande de son niveau")
  assert(p.gifts[1].text._t:find("#4306", 1, true) or p.gifts[1].text._t:find("Silk", 1, true), "ligne d'idée posée")
  -- l'infobulle de la ligne (survol) ne plante pas
  p.gifts[1].hit:GetScript("OnEnter")(p.gifts[1].hit) p.gifts[1].hit:GetScript("OnLeave")(p.gifts[1].hit)
  -- « Un autre » avec un seul joueur : on le dit
  click(p.btnNext)
  assert(p.status._t == "Un seul joueur pour l'instant. Survole ceux qui t'entourent.", "un seul joueur : message : " .. tostring(p.status._t))
  -- deux joueurs : « Un autre » change de joueur, à chaque clic
  NO.Add("Max Aron", 4, nil, nil, { level = 12, class = "WARRIOR", className = "Guerrier" })
  PU8.Refresh()
  local first = p.current
  click(p.btnNext)
  assert(p.current ~= first and p.status._t == "", "un autre : change de joueur : " .. tostring(first) .. " → " .. tostring(p.current))
  local second = p.current
  click(p.btnNext)
  assert(p.current ~= second, "un autre, encore : change de nouveau")
  -- le guerrier de niveau 12 : étoffe de son niveau
  if p.current ~= "Max Aron" then click(p.btnNext) end
  assert(p.sub._t == "Guerrier niv. 12 · près de toi" and p.gifts[1].id == 2589, "guerrier 12 : étoffe de lin : " .. tostring(p.gifts[1].id))
  -- 3.22.2 : « Déjà gâtés aujourd'hui », une seule ligne (deux noms au plus), vide s'il n'y en a pas
  cap(p.served)
  local oldServed = NO.Served
  NO.Served = function() return { "Tao Vale", "Eve Kerr", "Zed Lang" } end
  PU8.Refresh()
  assert(p.served._t == "Déjà gâtés aujourd'hui : Tao Vale, Eve Kerr (+1). Ils reviendront demain.", "déjà gâtés : " .. tostring(p.served._t))
  NO.Served = function() return {} end
  PU8.Refresh()
  assert(p.served._t == "", "personne de gâté : ligne vide")
  NO.Served = oldServed
  -- sans l'addon, vu en train de fabriquer : la ligne le dit et les idées suivent la recette
  cap(p.profs)
  NO.cands = {}
  NO.Add("Bea Crane", 4, nil, nil, { level = 40, class = "MAGE", className = "Mage" })
  ns8.NoelRecipes = { [10841] = { 129, 1, 4338 } }
  NO.act["Bea Crane"] = { skill = "firstaid", spell = 10841, trade = true, at = (os.clock and 100) or 100, line = 129, orange = 1, reagent = 4338 }
  p.current = "Bea Crane"
  PU8.Refresh()
  assert(p.profs._t and p.profs._t ~= "", "activité affichée : " .. tostring(p.profs._t))
  assert(p.gifts[1].id == 4338 and p.gifts[2].id == 14047, "idées d'après la recette : " .. tostring(p.gifts[1].id) .. "," .. tostring(p.gifts[2].id))
  NO.act = {}
  -- avec l'addon et un métier à monter : idées du métier
  NO.cands = {}
  NO.Add("Eve Vale", 3, { level = 30, class = "ROGUE", profs = { { id = "cooking", rank = 120, max = 150 } } })
  p.current = "Eve Vale"
  PU8.Refresh()
  assert(p.gifts[1].id == 3730, "avec l'addon : idée du métier : " .. tostring(p.gifts[1].id))
end

print("OK : Noël — total commun, lutins du moment, Top 10 à part ; carnet en mots, compteur et pluriels, en-tête nom complet")
