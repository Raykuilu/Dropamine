-- Position des toasts (3.19.0) : une fois glissés à la main, ils restent où on les a posés,
-- y compris après un /reload et quand l'écran change de taille.
-- Usage, depuis la racine de l'addon : lua tests/toast_position.lua   (code de retour 1 en cas d'échec)
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
_G.unpack = _G.unpack or table.unpack
_G.print = print
local screen = { w = 1920, h = 1080 }
_G.UIParent = { GetWidth = function() return screen.w end, GetHeight = function() return screen.h end }
local function frame()
  local f = { w = 260, h = 46 }
  function f:ClearAllPoints() self.point = nil end
  function f:SetPoint(...) self.point = { ... } end
  function f:SetSize(w, h) self.w, self.h = w, h end
  return f
end
local handlers, db = {}, {}
local function load_notif()
  local UI = { _H = { RectOf = function() return 1700, 1900, 900, 700 end, SizeOf = function(f) return f.w, f.h end },
    DropDir = function() return "haut" end, DropWidth = function() return 260 end, DropFirstHeight = function() return 46 end,
    BuildDrops = function(self) return self.dropsFrame end, ApplyDropsLayout = function() end,
    ToggleDropsMove = function() end, PlaceDropsHandle = function() end, PackDrops = function() end }
  local ns = { L = setmetatable({}, { __index = function(_, k) return k end }), UI = UI, db = db,
    Window = { frame = frame(), DebugLines = function() return {} end },
    Panel = { SavePos = function() end, ApplyMode = function() end },
    N = tonumber, On = function(ev, fn) handlers[ev] = fn end }
  assert(load(read("Notif.lua"), "Notif.lua"))("Dropamine", ns)
  UI.dropsFrame = frame()
  return ns, UI
end
local function at(f, x, y) return f.point and f.point[1] == "BOTTOMLEFT" and f.point[4] == x and f.point[5] == y end

-- accroché au panneau (défaut), puis glissé en mode édition du jeu
db.ui = {}
local ns, UI = load_notif()
UI:BuildDrops()
check(ns.Notif.Mode() == "dessus", "défaut : accroché au panneau")
UI.dropsFrame._osrsEditMoving = true
db.ui.dropsPos = { point = "BOTTOMLEFT", relativePoint = "BOTTOMLEFT", x = 600, y = 300, sw = 1920, sh = 1080 }
UI:DropsDragged()
UI:ApplyDropsLayout()
UI.dropsFrame._osrsEditMoving = nil
check(ns.Notif.Mode() == "detache", "glisser : position libre")
ns.Panel.SavePos()
check(at(UI.dropsFrame, 600, 300), "le panneau bouge : les toasts ne suivent plus")

-- /reload : mêmes SavedVariables, position reposée à l'entrée dans le monde
ns, UI = load_notif()
UI:BuildDrops()
handlers.PLAYER_ENTERING_WORLD()
check(at(UI.dropsFrame, 600, 300), "après /reload : même place")

-- profil du personnage appliqué tard : la position suit
db.ui.dropsPos = { point = "BOTTOMLEFT", relativePoint = "BOTTOMLEFT", x = 100, y = 120, sw = 1920, sh = 1080 }
ns.Notif.Set("detache")
check(at(UI.dropsFrame, 100, 120), "position mémorisée changée : reposée")

-- écran plus petit : près du bord droit, la distance au bord est gardée ; rien hors écran
db.ui.dropsPos = { point = "BOTTOMLEFT", relativePoint = "BOTTOMLEFT", x = 1600, y = 1000, sw = 1920, sh = 1080 }
screen.w, screen.h = 1280, 720
handlers.DISPLAY_SIZE_CHANGED()
check(at(UI.dropsFrame, 960, 640), "écran réduit : même distance aux bords")
check(db.ui.dropsPos.x == 1600, "valeur mémorisée intacte")
screen.w, screen.h = 1920, 1080
handlers.UI_SCALE_CHANGED()
check(at(UI.dropsFrame, 1600, 1000), "écran d'origine : place d'origine")
db.ui.dropsPos = { point = "BOTTOMLEFT", relativePoint = "BOTTOMLEFT", x = 1850, y = -40 }
handlers.UI_SCALE_CHANGED()
check(at(UI.dropsFrame, 1660, 0), "ancienne position hors écran : ramenée dedans")

-- jamais déplacés : place libre par défaut loin de la minicarte
db.ui.dropsPos = nil
ns.Notif.Set("detache")
check(UI.dropsFrame.point[1] == "TOP", "défaut libre en haut au centre, pas sur la minicarte")

-- le recalage sur le bord du panneau ne touche pas une position libre
local toasts = read("Toasts.lua")
local align = assert(toasts:match("\n(function UI:AlignDropsToPanel%(%).-\nend)\n"))
local moved = false
local f = frame() f.GetTop = function() return 346 end
f.ClearAllPoints = function() moved = true end
local env = setmetatable({ UI = { dropsFrame = f, DropWidth = function() return 260 end } }, { __index = _G })
env.ns = { N = tonumber, db = { ui = {} }, Notif = { Mode = function() return "detache" end },
  Window = { frame = { GetLeft = function() return 1700 end, GetRight = function() return 1900 end } } }
assert(load(align .. "\nUI:AlignDropsToPanel()", "align", "t", env))()
check(not moved, "position libre : pas de recalage sur le panneau")

-- les vrais gestionnaires : glisser terminé (Toasts.lua) + sauvegarde (UI.lua), puis /reload
db.ui = {}
ns, UI = load_notif()
UI:BuildDrops()
local handler = assert(toasts:match('\n  f:SetScript%("OnDragStop", (function%(self%).-\n  end)%)'))
local save = assert(read("UI.lua"):match("\n(local function SaveFramePos%(frame, key%).-\nend)\n"))
UI.SnapDropsToChat = function(self) self:ApplyDropsLayout() end
local env2 = setmetatable({ ns = ns, UI = UI }, { __index = _G })
local stop = assert(load(save .. "\nreturn " .. handler, "drag", "t", env2))()
local df = UI.dropsFrame
df._osrsEditMoving = true
df.GetLeft, df.GetBottom = function() return 420 end, function() return 250 end
stop(df)
df._osrsEditMoving = nil
check(db.ui.notifMode == "detache" and db.ui.dropsPos.x == 420 and db.ui.dropsPos.y == 250, "glisser réel : mode libre et position sauvées")
ns, UI = load_notif()
UI:BuildDrops()
handlers.PLAYER_ENTERING_WORLD()
check(ns.Notif.Mode() == "detache" and ns.Notif.state.eff == "detache", "après /reload : toujours libre")
check(db.ui.dropsPos.x == 420 and db.ui.dropsPos.y == 250 and at(UI.dropsFrame, 420, 250), "après /reload : dropsPos intacte")

-- /drop drops move : un toast d'exemple à glisser, retiré quand on fige
local toggle = assert(toasts:match("\n(function UI:ToggleDropsMove%(%).-\nend)\n"))
local shown = false
local mf = frame()
local U = { dropsFrame = mf, BuildDrops = function() end, ApplyDropsEnabled = function() end, DropsEnabled = function() return true end,
  ShowEditPreview = function() shown = true end, HideEditPreview = function() shown = false end }
local env3 = setmetatable({ UI = U, ns = { db = { ui = {} }, Print = function() end },
  Tr = setmetatable({}, { __index = function(_, k) return k end }), SaveFramePos = function() end }, { __index = _G })
assert(load(toggle, "toggle", "t", env3))()
U:ToggleDropsMove() check(shown and mf._osrsMoving, "move : toast d'exemple affiché")
U:ToggleDropsMove() check(not shown and not mf._osrsMoving, "figer : toast d'exemple retiré")

if fail > 0 then os.exit(1) end
print("toast_position : OK")
