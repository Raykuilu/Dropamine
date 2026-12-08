-- Partage de chasse (3.20.0) : Maj+clic prépare une ligne dans la barre de saisie, jamais d'envoi par l'addon.
-- Usage, depuis la racine de l'addon : lua tests/hunt_share.lua   (code de retour 1 en cas d'échec)
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
_G.time = os.time
local sent, typed, opened = 0, {}, {}
_G.SendChatMessage = function() sent = sent + 1 end
-- client français : liens et noms du jeu en français (objet 6 : absent des données anglaises)
local FR = { [8817] = "Bottes d'annonciateur", [2262] = "Marque de Kern", [5] = "Œil de Paleth", [6] = "Cape de bataille" }
_G.GetItemInfo = function(id) if FR[id] then return FR[id], "|cff0070dd|Hitem:" .. id .. "|h[" .. FR[id] .. "]|h|r", 3 end return nil end
_G.ChatFrame_OpenChat = function(t) opened[#opened + 1] = t end
local store = { hunt = { items = {
  { id = 8817, name = "Bottes", attempts = 232, drops = 0, dungeon = "Scarlet Monastery: Graveyard" },
  { id = 99, name = "Sifflet", attempts = 1, drops = 0 },
  { id = 2262, name = "Marque", attempts = 4, drops = 0, dungeon = "Scarlet Monastery: Graveyard" },
  { id = 5, name = "Œil", attempts = 0, drops = 0, dungeon = "Scarlet Monastery: Graveyard" },
  { id = 6, name = "Cape", attempts = 0, drops = 0, dungeon = "Scarlet Monastery: Graveyard" },
  { id = 7, name = "Hache", attempts = 0, drops = 0, dungeon = "Gnomeregan" },
  { id = 8, name = "Casque", attempts = 0, drops = 1, dungeon = "Gnomeregan" },
}, kills = {}, log = {}, attemptsFix311 = true, attemptsFix320 = true } }
-- client français : le Journal affiche les donjons traduits, la ligne de groupe reste en anglais
_G.ForeverDungeonJournal_NS = { DB = { ["Scarlet Monastery: Graveyard"] = { level = "26-36", bosses = { { name = "Trash", loot = {
  { 8817, "Harbinger Boots", "Feet, Leather", 3 }, { 2262, "Mark of Kern", "Finger", 3 }, { 5, "Eye of Paleth", "Neck", 3 } } } } } },
LocalizeDungeonName = function(n)
  return ({ ["Scarlet Monastery: Graveyard"] = "Monastère écarlate : Cimetière", ["Gnomeregan"] = "Gnomeregan" })[n] or n
end }
local ui = {}
local Tr = setmetatable({}, { __index = function(_, k) return k end })
local ns; ns = { db = { ui = ui }, L = Tr, N = tonumber, On = function() end, Print = function() end, CharDB = function() return store end,
  SlashExt = {}, HelpExt = {}, Progress = {}, Fold = function(x) return tostring(x):lower() end, SetOpt = function(k, v) ui[k] = v end }
ns.Opt = function(k) return ui[k] ~= false end
assert(loadfile("Hunt.lua"))("Dropamine", ns)
local H = ns.Hunt
local link = "|cff0070dd|Hitem:8817|h[Bottes d'annonciateur]|h|r"
local cape = "|cff0070dd|Hitem:6|h[Cape de bataille]|h|r"

check(H.ShareItem(1) and opened[1] == "LFG SM Graveyard, need Harbinger Boots, Mark of Kern, Eye of Paleth, +1", "une ligne par donjon, 3 objets puis +N : " .. tostring(opened[1]))
check(H.List()[1].name == FR[8817], "la liste reste en français")
for _, fr in ipairs({ "Bottes", "annonciateur", "Marque", "Œil", "Cape", "|H" }) do
  check(not tostring(opened[1]):find(fr, 1, true), "aucun texte français dans la ligne : " .. fr)
end
check(H.List()[1].dungeon == "Monastère écarlate : Cimetière" and not tostring(opened[1]):find("Monast", 1, true) and not tostring(opened[1]):find("Cimeti", 1, true), "aucun nom de donjon en français dans la ligne")
check(H.LfgName("Dire Maul: East") == "Dire Maul East" and H.LfgName("The Deadmines") == "The Deadmines" and H.LfgName(nil) == nil, "noms anglais courts")
check(not tostring(opened[1]):find("dropamine.app", 1, true), "pas de lien par défaut")
check(not tostring(opened[1]):find("essai", 1, true) and not tostring(opened[1]):find("232", 1, true), "pas d'essais dans la ligne")
H.ShareItem(3)
check(opened[2] == "LFG SM Graveyard, need Mark of Kern, Harbinger Boots, Eye of Paleth, +1", "l'objet cliqué en tête : " .. tostring(opened[2]))
-- lien au format du serveur (vecteurs donnés par le serveur)
check(H.Fnv1a("") == 2166136261 and H.Fnv1a("a") == 0xe40c292c, "FNV-1a")
local who = { "Ray", "Kuilu" }
_G.UnitName = function() return who[1], who[2] end
_G.GetCurrentRegion = function() return 3 end
ns.IsFrench = function() return true end
-- vecteur du serveur : eu/ray-kuilu (30jehxx) + objet 7756 (7jc) ; ni essais ni langue dans le lien
check(H.SiteKey() == "eu/ray-kuilu" and H.ShareUrl(7756) == "https://dropamine.app/h/30jehxx7jc", "vecteur du serveur : " .. tostring(H.ShareUrl(7756)))
check(H.ShareUrl(1) == "https://dropamine.app/h/30jehxx1" and H.ShareUrl(H.ITEM_MAX) == "https://dropamine.app/h/30jehxxzzzz", "objet sur 1 à 4 caractères")
who = { "A", "B" }
local url = H.ShareUrl(8817)
check(url and url:find("/h/07wexb8", 1, true), "eu/a-b : zéro à gauche (07wexb8)")
check(url and url:match("^https://dropamine%.app/h/[0123456789abcdefghjkmnpqrstvwxyz]+$") and #url == #"https://dropamine.app/h/" + 10, "personnage toujours sur 7 caractères : " .. tostring(url))
who = { "Élise", "Moon" }
_G.GetCurrentRegion = function() return 1 end
check(H.SiteKey() == "us/élise-moon" and H.ShareUrl(7756) == "https://dropamine.app/h/1qjee517jc", "accents, octets UTF-8 : " .. tostring(H.ShareUrl(7756)))
who = { "A", "B" }
_G.GetCurrentRegion = function() return 3 end
ui.huntLink = true
H.ShareItem(1)
check(opened[3] == opened[1] .. ", " .. url, "lien de l'objet cliqué : " .. tostring(opened[3]))
who = { "A" }
check(H.ShareUrl(7756) == "https://dropamine.app/h/7jc", "sans nom de famille : lien anonyme")
check(H.ShareUrl(nil) == nil and H.ShareUrl(H.ITEM_MAX + 1) == nil, "sans identifiant valable : pas de lien")
ui.huntLink = nil
H.ShareItem(2)
check(opened[4] == "Need [Sifflet]", "sans donjon : " .. tostring(opened[4]))
H.CHAT_MAX = 45
H.ShareItem(1)
check(opened[5] == "LFG SM Graveyard, need Harbinger Boots, +3", "chat plein : moins d'objets, jamais coupé : " .. tostring(opened[5]))
H.CHAT_MAX = 255
check(H.ShareCommand == nil and H.ShareDungeons == nil, "pas de sélecteur ni de commande")
check(H.FoundLine(8817, "Bottes", 12) == link .. " après 12 essais !", "trouvé après 12")
check(H.FoundLine(8817, "Bottes", 1) == link .. " au premier essai !", "premier essai")

-- nom anglais inconnu : le lien du jeu, pour cet objet seulement
H.CHAT_MAX = 400
H.ShareItem(5)
check(opened[6] == "LFG SM Graveyard, need " .. cape .. ", Harbinger Boots, Mark of Kern, +1", "lien du jeu pour le seul objet inconnu : " .. tostring(opened[6]))
H.CHAT_MAX = 255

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
