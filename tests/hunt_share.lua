-- Partage de chasse (3.20.0) : Maj+clic prépare une ligne dans la barre de saisie, jamais d'envoi par l'addon.
-- Usage, depuis la racine de l'addon : lua tests/hunt_share.lua   (code de retour 1 en cas d'échec)
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
_G.time = os.time
local sent, typed, opened = 0, {}, {}
_G.SendChatMessage = function() sent = sent + 1 end
_G.GetItemInfo = function(id) if id == 8817 then return "Bottes", "|cff0070dd|Hitem:8817|h[Bottes d'annonciateur]|h|r", 3 end return nil end
_G.ChatFrame_OpenChat = function(t) opened[#opened + 1] = t end
local store = { hunt = { items = {
  { id = 8817, name = "Bottes", attempts = 232, drops = 0, dungeon = "Monastère" },
  { id = 99, name = "Sifflet", attempts = 1, drops = 0 },
  { id = 2262, name = "Marque", attempts = 4, drops = 0, dungeon = "Monastère" },
  { id = 5, name = "Œil", attempts = 0, drops = 0, dungeon = "Monastère" },
  { id = 6, name = "Cape", attempts = 0, drops = 0, dungeon = "Monastère" },
  { id = 7, name = "Hache", attempts = 0, drops = 0, dungeon = "Gnomeregan" },
  { id = 8, name = "Casque", attempts = 0, drops = 1, dungeon = "Gnomeregan" },
}, kills = {}, log = {} } }
local ui = {}
local Tr = setmetatable({}, { __index = function(_, k) return k end })
local ns; ns = { db = { ui = ui }, L = Tr, N = tonumber, On = function() end, Print = function() end, CharDB = function() return store end,
  SlashExt = {}, HelpExt = {}, Progress = {}, Fold = function(x) return tostring(x):lower() end, SetOpt = function(k, v) ui[k] = v end }
ns.Opt = function(k) return ui[k] ~= false end
assert(loadfile("Hunt.lua"))("Dropamine", ns)
local H = ns.Hunt
local link = "|cff0070dd|Hitem:8817|h[Bottes d'annonciateur]|h|r"

check(H.ShareItem(1) and opened[1] == "LFG Monastère, je chasse " .. link .. ", [Marque], [Œil], +1", "une ligne par donjon, 3 liens puis +N : " .. tostring(opened[1]))
check(not tostring(opened[1]):find("dropamine.app", 1, true), "pas de lien par défaut")
check(not tostring(opened[1]):find("essai", 1, true) and not tostring(opened[1]):find("232", 1, true), "pas d'essais dans la ligne")
H.ShareItem(3)
check(opened[2] == "LFG Monastère, je chasse [Marque], " .. link .. ", [Œil], +1", "l'objet cliqué en tête : " .. tostring(opened[2]))
ui.huntLink = true
H.ShareItem(1)
check(opened[3] == opened[1] .. ", dropamine.app/h/6sx.6g", "lien coché : " .. tostring(opened[3]))
ui.huntLink = nil
H.ShareItem(2)
check(opened[4] == "Je chasse [Sifflet]", "sans donjon : " .. tostring(opened[4]))
H.CHAT_MAX = #link + 34
H.ShareItem(1)
check(opened[5] == "LFG Monastère, je chasse " .. link .. ", +3", "chat plein : moins de liens, jamais coupé : " .. tostring(opened[5]))
H.CHAT_MAX = 255
local d = H.ShareDungeons()
check(#d == 2 and d[1].dungeon == "Monastère" and #d[1].items == 4 and #d[2].items == 1, "donjons triés par nombre d'objets, obtenus écartés")
local said = {}
ns.Print = function(m) said[#said + 1] = m end
ns.SlashExt.chasse("partager")
check(said[1] == "1. Monastère (4)" and said[2] == "2. Gnomeregan (1)" and #opened == 5, "commande : liste des donjons")
ns.SlashExt.chasse("share 2")
check(opened[6] == "LFG Gnomeregan, je chasse [Hache]", "commande : ligne du donjon choisi : " .. tostring(opened[6]))
check(H.FoundLine(8817, "Bottes", 12) == link .. " après 12 essais !", "trouvé après 12")
check(H.FoundLine(8817, "Bottes", 1) == link .. " au premier essai !", "premier essai")

-- barre de saisie déjà ouverte : la ligne s'y insère
_G.ChatEdit_GetActiveWindow = function() return { Insert = function(_, t) typed[#typed + 1] = t end } end
H.ShareItem(1)
check(typed[1] and #opened == 6, "insérée dans la barre ouverte")
_G.ChatEdit_GetActiveWindow = nil
check(sent == 0, "jamais envoyé par l'addon")

-- réglage : coupé par défaut ; liste : Maj+clic seulement ; alerte : mention posée sur le toast et effacée au recyclage
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end
check(read("Options.lua"):find('key = "huntLink", label = "Ajouter le lien dropamine.app", default = false', 1, true), "option coupée par défaut")
local fn = assert(read("ProgressUI.lua"):match("\n(function PU%.HuntShareClick%(idx%).-\nend)\n"))
local shared
local PU = {}
assert(load(fn, "pu", "t", setmetatable({ PU = PU, ns = { Hunt = { ShareItem = function(i) shared = i end } } }, { __index = _G })))()
_G.IsShiftKeyDown = function() return false end
check(PU.HuntShareClick(2) == false and not shared, "clic simple : rien")
_G.IsShiftKeyDown = function() return true end
check(PU.HuntShareClick(2) == true and shared == 2, "Maj+clic : partage")

local toast
ns.Progress.Toast = function(_, _, opts)
  toast = { CreateFontString = function() local fs = {} fs.SetPoint = function(_, p) fs.point = p end
    fs.SetText = function(_, t) fs.text = t end fs.Show = function() fs.shown = true end return fs end, EnableMouse = function() end }
  opts.after(toast)
end
local found = assert(read("Hunt.lua"):match("\n(local function Found%(s, it%).-\nend)\n"))
local mark = assert(read("Hunt.lua"):match("\n(local function MarkShare%(f, id, nm, tries%).-\nend)\n"))
assert(load(mark .. "\n" .. found .. "\nreturn Found", "found", "t", setmetatable({ ns = ns, Tr = Tr, H = H, N = tonumber,
  Attempts = function() return 12 end, MakeClickable = function(f) f.clickable = true end }, { __index = _G })))()(store.hunt, store.hunt.items[1])
check(toast and toast.shareFS.text == "|cffffd100Maj+clic|r : partager" and toast.shareFS.point == "BOTTOMRIGHT" and toast.shareFS.shown,
  "alerte : « Maj+clic : partager » en bas à droite")
check(toast.clickable and toast._huntShare.tries == 12, "alerte : clic et essais retenus")
check(read("Toasts.lua"):find("f._huntShare = nil", 1, true), "toast recyclé : mention effacée")

if fail > 0 then os.exit(1) end
print("hunt_share : OK")
