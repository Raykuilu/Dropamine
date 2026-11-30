-- Case retenue pendant le toast (Compact.lua) : elle doit TOUJOURS finir par afficher la vraie valeur, même avec des
-- gains enchaînés dans un même toast (au-delà du filet de 30 s) ou un cadre de toast recyclé.
-- Usage, depuis la racine de l'addon : lua tests/toast_hold.lua   (code de retour 1 en cas d'échec)
local f = assert(io.open("Compact.lua", "rb")) local src = f:read("*a"):gsub("\r", "") f:close()
local from = assert(src:find("\nC.holds = {}", 1, true))
local to = assert(src:find("\nlocal baseSpawn = UI.SpawnDrop", 1, true))
local T, timers = 0, {}
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { at = T + d, fn = fn } end }
_G.GetTime = function() return T end
local function run(secs)
  local stop = T + secs
  while true do
    local best
    for i, t in ipairs(timers) do if t.at <= stop and (not best or t.at < timers[best].at) then best = i end end
    if not best then break end
    local t = table.remove(timers, best)
    T = math.max(T, t.at) t.fn()
  end
  T = stop
end
local tile = { data = { skillName = "Dépeçage", id = "skinning", current = 224, inTotal = true }, IsShown = function() return true end, _countTop = 224 }
local total = { data = { kind = "total", current = 1369 }, IsShown = function() return true end, _countTop = 1369 }
local env = setmetatable({}, { __index = _G })
env.UI = { embed = { tiles = { tile, total } }, dropsActive = {}, UpdateTile = function() end, DropHold = function() return 2.6 end }
env.W = { IsShown = function() return true end }
env.P, env.I, env.ns = {}, {}, { Opt = function() return true end }
env.N, env.RectOf = tonumber, function() return nil end
env.SafeStep = function(_, fn, ...) fn(...) end
env.HostCenter = function() return nil end   -- pas de position à l’écran : l’éclat arrive tout de suite
-- les vrais C.Launch et C.Land, pris dans le fichier
local function body(name) return assert(src:match("\n(function C%." .. name .. "%(.-\nend)\n"), name) end
local C = load("local C = {}\n" .. src:sub(from, to) .. "\n" .. body("Launch") .. "\n" .. body("Land") .. "\nreturn C", "compact", "t", env)()
C.Pulse = function() end
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function held() return C.holds["s:Dépeçage"] ~= nil or C.holds.total ~= nil end
local function newDrop()
  local d = { hooks = {} }
  d.HookScript = function(self, _, fn) self.hooks[#self.hooks + 1] = fn end
  return d
end
local function show(d) env.UI.dropsActive[#env.UI.dropsActive + 1] = d end
-- comme UI:DismissDrop : caché, retiré de la pile, puis le cadre est remis au vivier
local function dismiss(d)
  for _, h in ipairs(d.hooks) do h(d) end
  for i = #env.UI.dropsActive, 1, -1 do if env.UI.dropsActive[i] == d then table.remove(env.UI.dropsActive, i) end end
  d._osrsFly = nil
end
local opts = { kind = "skill", skillName = "Dépeçage", skillId = "skinning", accumulate = { delta = 1 } }

-- cas normal : toast, disparition, éclat → la case est libérée
local d = newDrop() show(d) C.Register(d, "i", opts) check(held(), "retenue pendant le toast")
run(2) dismiss(d) run(3) check(not held(), "toast fini : case libérée")

-- gains enchaînés dans le même toast au-delà du filet, puis fin du toast
d = newDrop() show(d) C.Register(d, "i", opts)
run(40) check(not held(), "toast encore là après 30 s : case libérée par le filet")
C.Register(d, "i", opts)   -- nouveau gain cumulé sur le même toast
run(1) dismiss(d) run(5) check(not held(), "gain après le filet puis fin du toast : case libérée (pas bloquée)")
run(60) check(not held(), "toujours libérée")

-- cadre recyclé pour un autre toast avant le passage suivant : l'ancienne retenue ne reste pas
d = newDrop() show(d) C.Register(d, "i", opts) run(1)
dismiss(d) show(d)   -- même cadre réutilisé tout de suite (autre toast, sans case)
run(4) check(not held(), "cadre recyclé : ancienne retenue libérée")

print(fail == 0 and "OK : cases retenues pendant le toast" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
