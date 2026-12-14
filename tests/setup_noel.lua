-- 3.22.0 : fenêtre « Nouveauté » de Noël (L'Illustre Inconnu) : une fois, pendant l'événement seulement, case jamais cochée d'avance, textes dans le cadre (7 langues).
local NUM = { GetWidth = 60, GetHeight = 20, GetStringWidth = 50, GetFrameLevel = 5, GetNumPoints = 0, GetAlpha = 1, GetScale = 1, GetLeft = 0, GetTop = 0, GetRight = 0, GetBottom = 0 }
local stub
local function mk(kind, tpl)
  local o = { _kind = kind, _tpl = tpl, _shown = true }
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" or not k:match("^%u") then return nil end   -- champs (minuscules) : vides, comme en jeu
    if NUM[k] then return function() return NUM[k] end end
    if k == "IsShown" or k == "IsVisible" then return function(self) return rawget(self, "_shown") end end
    if k == "Show" then return function(self) rawset(self, "_shown", true) end end
    if k == "SetShown" then return function(self, v) rawset(self, "_shown", v and true or false) end end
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

-- 3.17.0 : étape « Flèche de guidage » dans la visite, et visite rapide d'une seule étape pour ceux qui ont déjà validé.
local theme = "dropamine"
local ui = {}
_G.BackdropTemplateMixin = {}
_G.C_Texture = { GetAtlasInfo = function() return { file = "atlas", width = 280, height = 40, leftTexCoord = 0, rightTexCoord = 1, topTexCoord = 0, bottomTexCoord = 1 } end }
local handlers, timers, combat = {}, {}, false
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { d = d, fn = fn } end }
local function runTimers() local t = timers timers = {} for _, x in ipairs(t) do x.fn() end end
local ns = { db = { ui = ui }, EnsureDB = function() return { ui = ui } end,
  STYLE = { BORDER = { 0.65, 0.49, 0.27, 1 }, ICON_CROP = { 0.08, 0.92, 0.08, 0.92 } },
  Theme = { Choice = function() return theme end, Mode = function() return "flare" end, Set = function(v) theme = v return v end,
    Round = function() return "r" end, IconSkin = function(t) rawset(t, "_bevel", {}) return t._bevel end },
  N = tonumber, On = function(ev, fn) handlers[ev] = fn end, Print = function() end, SlashExt = {}, HelpExt = {}, DebugExt = {},
  Opt = function(k, d) if ui[k] == nil then return d ~= false end return ui[k] end,
  L = setmetatable({}, { __index = function(_, k) return k end }),
  CharDB = function() return { progress = {}, lastTotal = 1 } end, GetPlayerLevel = function() return 37 end, TOTAL_MAX = 2460,
  SetOpt = function(k, v) ui[k] = v end, InCombat = function() return combat end, UI = { snapshot = { total = 1, totalMax = 2460, tiles = {} } } }
setmetatable(ns, { __index = function() return nil end })
local applied = 0
ns.Slot = { ApplyTotal = function() applied = applied + 1 end }
assert(loadfile("Skin.lua"))("Dropamine", ns)
assert(loadfile("DebugWindow.lua"))("Dropamine", ns)
assert(loadfile("ProgressUI.lua"))("Dropamine", ns)
assert(loadfile("Needle.lua"))("Dropamine", ns)
assert(loadfile("Setup.lua"))("Dropamine", ns)
local S = ns.Setup
-- hors saison (ns.Noel absent) : l'étape de Noël n'est ni montrée ni comptée comme vue
local SEEN = S.NEWS_VERSION - 1
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function shown(o) return o:IsShown() end
local function boot(saved)           -- un chargement du jeu avec ces réglages
  local copy = {} for k, v in pairs(saved) do copy[k] = v end saved = copy
  for k in pairs(ui) do ui[k] = nil end
  for k, v in pairs(saved) do ui[k] = v end
  timers = {}
  S.mode = nil
  if _G.DropamineSetupFrame then _G.DropamineSetupFrame:Hide() end
  handlers.ADDON_LOADED(nil, "Dropamine")
  handlers.PLAYER_ENTERING_WORLD()
  runTimers()
end
local function frameShown() local f = _G.DropamineSetupFrame return f and f:IsShown() end

-- faux module Noël : saison réglable, partage enregistré
local season, shareOn, shareCalls = true, false, {}
ns.Noel = { Visible = function() return season end, Share = function() return shareOn end,
  SetShare = function(on) shareOn = on and true or false shareCalls[#shareCalls + 1] = on return true end }
local openedTab
ns.ProgressUI.Open = function(tab) openedTab = tab end
local NOEL = S.NOEL_STEP
check(NOEL and NOEL.noel and NOEL.since == S.NEWS_VERSION, "étape de Noël dans les nouveautés (since = version suivante)")

-- joueur à jour sauf Noël : une seule fenêtre, rien que Noël
boot({ setupDone = true, tourVersion = S.TOUR_VERSION, newsVersion = S.NEWS_VERSION - 1 })
local f = _G.DropamineSetupFrame
check(frameShown() and S.mode == "news" and #S.newsList == 1 and S.newsList[1] == NOEL, "saison : fenêtre de Noël seule")
check(shown(f.checks[1].cb) and f.checks[1].cfg[1] == "noelShare", "case « Me montrer aux autres Dropamine »")
check(f.checks[1].cfg.get() == false and not ui.noelShare and #shareCalls == 0, "case décochée au départ, rien de partagé")
check(shown(f.note) and shown(f.tree) and shown(f.actions[1]) and not shown(f.prev) and shown(f.skip), "note, sapin, bouton, pas de Précédent")
-- cocher puis décocher : branché sur NO.SetShare
f.checks[1].cb:GetScript("OnClick")({ GetChecked = function() return true end })
check(shareCalls[1] == true and shareOn, "case cochée : NO.SetShare(true)")
f.checks[1].cb:GetScript("OnClick")({ GetChecked = function() return false end })
check(shareCalls[2] == false and not shareOn, "case décochée : NO.SetShare(false)")
-- bouton : onglet Noël
f.actions[1].fn()
check(openedTab == "noel", "bouton « Ouvrir l'onglet Noël »")
-- aucun mot interdit
local all = (NOEL.text .. " " .. NOEL.note .. " " .. NOEL.checks[1][3]):lower()
for _, w in ipairs({ "anonym", "prix", "récompense", "tu recevras", "gagn" }) do check(not all:find(w, 1, true), "texte sans « " .. w .. " »") end
-- validée : ne revient pas
S.Close(true)
check(ui.newsVersion == S.NEWS_VERSION, "Valider : Noël vue")
boot(ui)
check(not frameShown(), "s'ouvre une seule fois")

-- hors saison : ni fenêtre, ni étape de visite, et Noël reste à voir
season = false
boot({ setupDone = true, tourVersion = S.TOUR_VERSION, newsVersion = S.NEWS_VERSION - 1 })
check(not frameShown(), "hors saison : pas de fenêtre")
check(ui.newsVersion == S.NEWS_VERSION - 1, "hors saison : rien de marqué comme vu")
boot({})
check(frameShown() and S.mode == "tour", "nouveau joueur : visite complète hors saison")
local hasNoel = false
for _, st in ipairs(S.Current()) do if st.noel then hasNoel = true end end
check(not hasNoel, "hors saison : pas d'étape Noël dans la visite")
S.Close(true)
check(ui.newsVersion == S.NEWS_VERSION - 1, "visite hors saison : Noël reste à voir")
season = true
boot(ui)
check(frameShown() and S.mode == "news" and S.newsList[1] == NOEL, "début de l'événement : la fenêtre de Noël s'ouvre")
S.Close(true)
-- en saison, la visite complète contient l'étape, juste avant « C'est prêt ! »
boot({})
local cur = S.Current()
check(cur[#cur - 1] == NOEL and cur[#cur].recap, "saison : étape Noël dans la visite, avant le récap")
S.Close(true)

-- /drop setup noel : la revoir, même hors saison, sans la marquer vue
season = false
for k in pairs(ui) do ui[k] = nil end
ui.setupDone, ui.tourVersion, ui.newsVersion = true, S.TOUR_VERSION, S.NEWS_VERSION - 1
_G.DropamineSetupFrame:Hide()
ns.SlashExt.setup("noel")
check(frameShown() and S.mode == "news" and #S.newsList == 1 and S.newsList[1] == NOEL, "/drop setup noel : la fenêtre de Noël")
S.Close(true)
check(ui.newsVersion == S.NEWS_VERSION - 1, "/drop setup noel : relecture, pas marquée vue")
ns.SlashExt.setup("")
check(#S.Current() == 10 and not S.Current()[9].noel, "/drop setup après : plus de Noël hors saison")
S.Close(false)

-- les textes tiennent dans le cadre (470 de haut, 380 de large à gauche du sapin), dans les 7 langues
local function strings(file, tag)
  local f = assert(io.open(file, "rb")) local src = f:read("*a"):gsub("\r", "") f:close()
  local out = {}
  for k, key in pairs({ text = NOEL.text, check = NOEL.checks[1][3], note = NOEL.note, button = NOEL.actions[1][1] }) do
    local v = src:match("\n" .. tag .. '%["' .. key:gsub("%p", "%%%0") .. '"%] = "(.-)"\n')
    out[k] = v or key
    if file:find("enUS") or tag == "T" then check(v ~= nil, file .. " : " .. k .. " traduit") end
  end
  return out
end
local function utf8len(s) local n = 0 for _ in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end return n end
local langs = { { "Locales/enUS.lua", "E", 6.2 }, { "Locales/deDE.lua", "T", 6.4 }, { "Locales/esES.lua", "T", 6.2 }, { "Locales/itIT.lua", "T", 6.2 },
  { "Locales/ptBR.lua", "T", 6.2 }, { "Locales/ruRU.lua", "T", 7.0 } }
local function lines(s, perChar, width) return math.ceil(utf8len(s) * perChar * 1.1 / width) end
local function height(s, perChar, width, lh) return lines(s, perChar, width) * lh end
local fr = { text = NOEL.text, check = NOEL.checks[1][3], note = NOEL.note, button = NOEL.actions[1][1] }
local sets = { { "fr", fr, 6.4 } }
for _, l in ipairs(langs) do sets[#sets + 1] = { l[1]:match("(%a+)%.lua"), strings(l[1], l[2]), l[3] } end
for _, s in ipairs(sets) do
  local t, c = s[2], s[3]
  local y = 108 + height(t.text, c, 380, 14) + 14      -- texte
  y = y + 26 + 8                                          -- case
  y = y + height(t.note, c * 0.85, 380, 12) + 14         -- note
  y = y + 22                                              -- bouton
  check(y <= 470 - 62, s[1] .. " : le contenu (" .. y .. " px) tient au-dessus des boutons du bas")
  check(utf8len(t.check) * c + 40 <= 380, s[1] .. " : libellé de la case sur une ligne")
  check(utf8len(t.button) * c + 28 <= 380, s[1] .. " : bouton assez court")
end

print(fail == 0 and "OK : fenêtre Nouveauté de Noël — une fois, en saison seulement, case décochée, textes dans le cadre" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
