-- 3.20.0 : « Icônes sur les créatures » : une case par métier au lieu de « Recettes ». Migration sans rien écrire :
-- l'ancienne case cochée = tous les métiers cochés, décochée = aucun.
local fails = 0
local function check(ok, msg) if not ok then fails = fails + 1 print("ECHEC " .. msg) end end
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end

local src = read("Options.lua")
local block = assert(src:match("\n(Options%.PLATE_RECIPES = {.-\nOptions%.PlateSummary = PlateSummary)\n"), "bloc des cases par métier")
local ui, ranks = {}, {}
local Options = { SECTIONS = { { id = "prof", items = {} } } }
local ns = { Scanner = { RankOf = function(id) return ranks[id] end } }
ns.Opt = function(k) return ui[k] ~= false end
ns.SetOpt = function(k, v) ui[k] = v end
local Tr = setmetatable({}, { __index = function(_, k) return k end })
local env = setmetatable({ Options = Options, ns = ns, Tr = Tr }, { __index = _G })
assert(load(block, "plates", "t", env))()

local function ticked()
  local n = 0
  for _, e in ipairs(Options.PLATE_RECIPES) do if ns.PlateRecipeOn(e[1]) then n = n + 1 end end
  return n
end
local all = #Options.PLATE_RECIPES
check(all == 8 and #Options.SECTIONS[1].items == all, "une case par métier")
check(ticked() == all, "joueur qui avait « Recettes » (ou rien touché) : tout coché")
ui.scannerIcons = false
check(ticked() == 0 and not ns.PlateRecipeOn("mining"), "joueur qui l'avait décochée : rien")
Options.SetPlateRecipe("cooking", true)
check(ticked() == 1 and ns.PlateRecipeOn("cooking") and ui.scannerIcons == true, "recocher la Cuisine seule")
check(ns.PlateRecipeOn("mining"), "métier sans case : suit l'interrupteur")
Options.SetPlateRecipe("firstaid", true)
Options.SetPlateRecipe("cooking", false)
check(ticked() == 1 and ns.PlateRecipeOn("firstaid") and not ns.PlateRecipeOn("cooking"), "Cuisine et Secourisme séparés")
Options.SetPlateRecipe("firstaid", false)
check(ticked() == 0 and ui.scannerIcons == false, "dernier métier décoché : interrupteur coupé")
ui.scannerIcons = true   -- /drop scanner icones on
check(ticked() == all, "la commande rend tous les métiers")

-- résumé : les métiers du personnage
local choices = { { "plateSkin", "Dépeçage", "skinning" } }
for _, e in ipairs(Options.PLATE_RECIPES) do choices[#choices + 1] = { e[2], e[3], e[1] } end
local function summary(off)
  return Options.PlateSummary(choices, function(k) return not (off or {})[k] end)
end
ranks = { skinning = 210, cooking = 224, firstaid = 163 }
check(summary() == "Dépeçage, Cuisine, Secourisme", "résumé : " .. summary())
check(summary({ plateCooking = true }) == "Dépeçage, Secourisme", "résumé sans Cuisine : " .. summary({ plateCooking = true }))
ranks = {}
check(summary() == "Tout", "aucun métier connu : Tout")
check(Options.PlateSummary(choices, function() return false end) == "Aucun", "rien de coché : Aucun")

check(read("Gather.lua"):find("ns.PlateRecipeOn(sk)", 1, true) and read("Gather.lua"):find("ns.PlateRecipeOn(e.skill)", 1, true), "icônes filtrées par métier")

if fails > 0 then print(fails .. " échec(s)") os.exit(1) end
print("plate_recipes : OK")
