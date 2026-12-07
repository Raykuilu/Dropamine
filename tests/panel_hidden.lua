-- Panneau masqué (3.18.1) : il reste masqué après un /reload, avec le profil par personnage.
-- Usage, depuis la racine de l'addon : lua tests/panel_hidden.lua   (code de retour 1 en cas d'échec)
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local core, panel, edit = read("Core.lua"), read("Panel.lua"), read("EditMode.lua")
local from = assert(core:find("\nns.DISPLAY_KEYS = ", 1, true))
local to = assert(core:find("\n-- Bascule (option / commande)", 1, true))
local deep = assert(core:match("\n(local function DeepCopy%(v, seen%).-\nend)\n"))
local ns = { CharKey = function() return "Test-Royaume" end }
assert(load("local ns = ...\n" .. deep .. "\n" .. core:sub(from, to), "profil"))(ns)

-- les vraies fonctions du panneau (ouvert / fermé mémorisé, réouverture au démarrage)
local fa = assert(panel:find("\nlocal baseShow, baseHide, baseToggle = W.Show", 1, true))
local fb = assert(panel:find("\nlocal basePlace = W.PlaceDefault", 1, true))
local shown = false
local function session()   -- un chargement de l'addon : cadre neuf, mêmes SavedVariables
  shown = false
  local W = { Show = function() shown = true return true end, Hide = function() shown = false end,
    Toggle = function() shown = not shown return shown end, IsShown = function() return shown end }
  local UI = { HookSkillFrame = function() end }
  local env = setmetatable({ W = W, UI = UI, P = { SyncEsc = function() end },
    DB = function() return ns.db.ui end, SafeStep = function(_, fn) fn() end }, { __index = _G })
  assert(load(panel:sub(fa, fb), "panel", "t", env))()
  return W, UI, env
end
local function login() ns.ApplyCharProfile() local W, UI = session() UI:HookSkillFrame() return W end
local function logout() ns.RestoreAccountUI() end

-- ancien état : panneau ouvert enregistré dans le profil du personnage
ns.db = { ui = { panelOpen = true, theme = "neutre" }, chars = {} }
local W = login()
check(W.IsShown(), "panneau ouvert : rouvert à la connexion")
W.Toggle()
logout()
W = login()
check(not W.IsShown(), "masqué (/drop, bouton de minicarte) : reste masqué après /reload")
logout()
W = login()
check(not W.IsShown(), "toujours masqué au rechargement suivant")

-- rouvert puis fermé par la croix
W.Show() logout() W = login()
check(W.IsShown(), "rouvert : revient")
W.Hide() logout() W = login()
check(not W.IsShown(), "croix : reste masqué")
logout()

-- réglage du compte « ouvert » et personnage dont le profil ne connaît pas encore la case
ns.db = { ui = { panelOpen = true }, chars = { ["Test-Royaume"] = { uiProfile = {} } } }
W = login() W.Toggle() logout() W = login()
check(not W.IsShown(), "profil sans la case : le masquage est quand même mémorisé")
logout()

-- sans profil par personnage
ns.db = { ui = { panelOpen = true }, chars = { ["Test-Royaume"] = { charUI = false } } }
W = login() W.Toggle() logout() W = login()
check(not W.IsShown(), "réglages du compte : reste masqué")

-- mode édition : le panneau montré le temps de l'édition n'est pas mémorisé comme ouvert
local enter = assert(edit:match("\n(function EM%.Enter%(how%).-\nend)\n"))
ns.db = { ui = {}, chars = {} }
local W2, _, env = session()
env.EM = { stats = { enter = 0 }, Overlay = function() end, HideClickers = function() end, RaiseOverlay = function() end }
env.ns = ns
assert(load(enter, "edit", "t", env))()
env.EM.Enter("jeu")
check(W2.IsShown() and not ns.db.ui.panelOpen, "mode édition : montré, pas mémorisé")

if fail > 0 then os.exit(1) end
print("panel_hidden : OK")
