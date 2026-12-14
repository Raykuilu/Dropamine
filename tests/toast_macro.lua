-- 3.22.0 : par défaut, un clic sur un toast de recette ne passe jamais par « /run » (le jeu affiche alors son alerte « script personnalisé »)
_G.ProfessionsUtil = { OpenProfessionFrameToRecipe = function() end }
_G.CreateFrame = function() return setmetatable({}, { __index = function() return function() end end }) end
local ui = {}
local ns = setmetatable({ db = { ui = ui }, N = tonumber, Tr = setmetatable({}, { __index = function(_, k) return k end }), UI = {} }, { __index = function(_, k) if k == "On" or k == "Print" then return function() end end end })
assert(loadfile("CraftOpen.lua"))("Dropamine", ns)
local CO = ns.CraftOpen
CO.IsModern = function() return true end
local c = { skill = "firstaid", recipe = "Bandage en lin", rid = 3275 }
assert(CO.ToastMacro(c) == nil, "par défaut : aucune macro")
ui.toastSecure = false
assert(CO.ToastMacro(c) == nil, "coupé : aucune macro")
ui.toastSecure = true
assert(tostring(CO.ToastMacro(c)):find("^/run "), "activé par le joueur lui-même : macro")
ns.db = nil
assert(CO.ToastMacro(c) == nil, "réglages pas encore chargés : aucune macro")
print("OK : clic sur un toast — pas de /run par défaut")
