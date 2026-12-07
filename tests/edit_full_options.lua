-- Mode édition de Dropamine, bouton « Paramètres complets » (3.19.0) : il ouvre le panneau d'options dans
-- une fenêtre à nous, au-dessus du mode édition, sans passer par les Options du jeu (cadre protégé).
-- Usage, depuis la racine de l'addon : lua tests/edit_full_options.lua   (code de retour 1 en cas d'échec)
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local edit, options = read("EditMode.lua"), read("Options.lua")

local function frame(name, parent)
  local f = { name = name, parent = parent, shown = true, scripts = {}, points = 0 }
  local function noop() end
  return setmetatable(f, { __index = function(_, k)
    if k == "Show" then return function(s) if not s.shown then s.shown = true if s.scripts.OnShow then s.scripts.OnShow(s) end end end end
    if k == "Hide" then return function(s) if s.shown then s.shown = false if s.scripts.OnHide then s.scripts.OnHide(s) end end end end
    if k == "SetScript" then return function(s, n, fn) s.scripts[n] = fn end end
    if k == "SetParent" then return function(s, p) s.parent = p end end
    if k == "GetParent" then return function(s) return s.parent end end
    if k == "SetFrameStrata" then return function(s, v) s.strata = v end end
    if k == "ClearAllPoints" then return function(s) s.points = 0 end end
    if k == "SetPoint" then return function(s) s.points = s.points + 1 end end
    if k == "SetSize" then return function(s, w, h) s.w, s.h = w, h end end
    if k == "GetHeight" then return function(s) return s.h end end
    if k == "GetFrameLevel" then return function() return 1 end end
    return noop
  end })
end

local UIParent = frame("UIParent") UIParent.h = 768
local panel = frame("panel", UIParent) panel.shown = false
local created, native = {}, 0
local Options = { height = 3000, Build = function() return panel end, Sync = function() end }
local env = setmetatable({ Options = Options, UIParent = UIParent, UISpecialFrames = {}, ns = { N = tonumber },
  Settings = { OpenToCategory = function() native = native + 1 end },
  TryCreate = function(_, name, parent) local f = frame(name, parent) created[#created + 1] = f return f end }, { __index = _G })
local from = assert(options:find("\nfunction Options.OpenStandalone()", 1, true))
local to = assert(options:find('\n  return "autonome"\nend\n', from, true))
assert(load(options:sub(from, to + #'\n  return "autonome"\nend\n'), "options", "t", env))()

-- le vrai bouton et la vraie fonction du mode édition
local openFull = assert(edit:match("\n(function EM%.OpenFull%(%).-\nend)\n"))
local click = assert(edit:match('d%.full:SetScript%("OnClick", (function%(%).- end)%)\n'))
local deselected = false
local EM = { Deselect = function() deselected = true end }
local env2 = setmetatable({ EM = EM, O = function() return Options end, ns = { Print = function(m) print(m) end } }, { __index = _G })
local onClick = assert(load(openFull .. "\nreturn " .. click, "edit", "t", env2))()

onClick()
local host = Options.host
check(deselected and host and host.shown and panel.shown, "clic : panneau d'options affiché")
check(host and panel.parent == host and panel.points == 2, "le panneau est porté par notre fenêtre")
check(host and host.strata == "FULLSCREEN_DIALOG", "au-dessus du mode édition")
check(native == 0, "les Options du jeu (protégées) ne sont pas appelées")
check(host and host.h == 688, "jamais plus haut que l'écran")
check(env.UISpecialFrames[1] == "DropamineOptionsHost", "Échap la ferme")

host:Hide()
check(not panel.shown, "fermée : le panneau est caché")
panel.parent = frame("SettingsCanvas")   -- les Options du jeu ont repris le panneau entre-temps
onClick()
check(host.shown and panel.shown and panel.parent == host, "rouverte : le panneau revient chez nous")
check(#created == 2, "une seule fenêtre et une seule croix créées")

if fail > 0 then os.exit(1) end
print("edit_full_options : OK")
