-- 3.22 : option « Barre Niveau total » décochée : la goutte reste (case normale, cliquable), sans nombre ni barre.
-- Compte unique : 9 compétences + goutte (+ JcJ), que la barre soit affichée ou non.
-- Usage, depuis la racine de l'addon : lua tests/drop_alone.lua
local function read(p) local f = assert(io.open(p, "rb")) local s = f:read("*a"):gsub("\r", "") f:close() return s end
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local lay, wide, slot = read("Layout.lua"), read("Wide.lua"), read("Slot.lua")
local function slice(s, a, b) local i = assert(s:find(a, 1, true), a) local j = assert(s:find(b, i, true), b) return s:sub(i, j - 1) end

-- Layout : les vraies fonctions de comptage
local shown, cols, pvp = false, 5, false
local UI = { snapshot = { tiles = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } } }
local Wd = { Shown = function() return shown end, MIN_H = 25, SLIM = 0.5,
  ShouldWiden = function(c, n) return shown and c > 1 and n > 1 end, RowHeight = function() return 25 end, NTiles = function() return 10 end }
assert(load("local Wd, N = ...\n" .. slice(wide, "function Wd.BareRow(cols)", "local function Parts(t)"), "barerow"))(Wd, tonumber)
local I = { TILE = 40, HGAP = 8, VGAP = 12, BASE = { TILE = 40 } }
local L = { Cols = function() return cols end, SCALE_MIN = 90, MARGIN = 12 }
local ns = { Wide = Wd, N = tonumber }
local src = slice(lay, "function L.TileCount()", "-- Mesures courantes") .. slice(lay, "function L.GridSize(", "function L.ListW")
  .. slice(lay, "function L.MinContentSize(", "function L.ApplyMinResize")
  .. "function L.SyncMetrics() end function L.MinMetrics() return 36, 4, 12 end\n"
assert(load("local L, UI, I, ns = ... local W = ns.Wide\n" .. src .. "\nreturn L", "layout"))(L, UI, I, ns)

local function rowsOf(n, c) return math.max(1, math.ceil(n / c)) end
for _, c in ipairs({ 2, 3, 5, 10 }) do
  cols = c
  for _, on in ipairs({ false, true }) do
    shown = on
    local n = L.TileCount()
    check(n == 10, "TileCount = 9 + goutte, option " .. tostring(on) .. " : " .. n)
    local _, gh, _, r = L.GridSize(c)
    local _, mh = L.MinContentSize(c)
    if not on then
      check(L.Rows(c) == rowsOf(10, c), c .. " col. goutte seule : rangées " .. L.Rows(c))
      check(r == rowsOf(10, c), c .. " col. : GridSize rangées " .. tostring(r))
      local alone = c == 3   -- 9 compétences sur 3 colonnes : la goutte est seule sur sa rangée, aussi fine que la barre
      local expect = rowsOf(10, c) * 40 + (rowsOf(10, c) - 1) * 12 - (alone and 15 or 0)
      check(gh == expect, c .. " col. : hauteur de grille " .. gh .. " attendu " .. expect)
      local _, mh2 = L.MinContentSize(c)
      check(mh2 == rowsOf(10, c) * 36 + (rowsOf(10, c) - 1) * 12 + 24 - (alone and 11 or 0), c .. " col. : hauteur minimale cohérente")
    end
  end
end
-- même nombre de cases pour la grille et pour la hauteur du panneau (NTiles de Wide.lua)
local nt = assert(wide:match("local function NTiles%(%)\n(.-)\nend"))
check(not nt:find("Wd.Shown", 1, true), "NTiles ne dépend plus de l'option")

-- GroupTiles : la goutte n'est plus retirée quand l'option est décochée
check(not wide:find("without_total", 1, true), "plus de retrait du total dans GroupTiles")
local gt = slice(wide, "function UI:GroupTiles(tiles)", "local function NTiles")
local grp = { { title = "", tiles = { { kind = "skill" }, { kind = "total" } } } }
local env = { Wd = { Shown = function() return shown end }, UI = {}, ns = { Layout = { Cols = function() return 5 end } },
  baseGroup = function() return grp end, ipairs = ipairs, math = math }
local fn = assert(load("local Wd, UI, ns, baseGroup, ipairs, math = ... " ..
  "UI.GroupTiles = nil local function f(self, tiles) local groups = baseGroup(self, tiles)\n" ..
  gt:match("function UI:GroupTiles%(tiles%)\n  local groups = baseGroup%(self, tiles%)\n(.*)$") .. "\nreturn f", "group"))
local f = fn(env.Wd, env.UI, env.ns, env.baseGroup, ipairs, math)
shown = false
local out = f({}, {})
local has = false
for _, g in ipairs(out) do for _, d in ipairs(g.tiles) do if d.kind == "total" then has = true end end end
check(has, "option décochée : la goutte reste dans la grille")
shown = true
out = f({}, {})
check(#out == 2 and out[2].tiles[1].kind == "total", "option cochée : barre sur sa propre rangée")

-- la flèche de guidage / états (Slot) ne dépendent plus de l'option
local fv = slice(slot, "local function FlaskVisible(t)", "function S.FlaskTile()")
check(not fv:find("Shown()", 1, true) or fv:find("t:IsShown", 1, true) and not fv:find("Wd.Shown", 1, true), "FlaskVisible ignore l'option")

-- aucun nombre sur la goutte seule
check(wide:find("local function BareDrop", 1, true), "goutte seule sans nombre")
-- ni fond gris ni cadre derrière la goutte seule ; tout revient si la case sert à autre chose
do
  local function tex() local o = { a = 1, on = true } function o:Hide() self.on = false end function o:Show() self.on = true end function o:SetAlpha(v) self.a = v end return o end
  local bevel
  local W = { Shown = function() return shown end }
  local Ns = { Theme = { ShowBevel = function(_, on) bevel = on end } }
  local code = slice(wide, "function Wd.HideVialChrome(t)", "function Wd.PlaceVialIcon") .. slice(wide, "function Wd.MuteBarHighlight(t)", "function Wd.Paint(t)")
    .. slice(wide, "local function BareDrop(t)", "Wd.BareDrop = BareDrop") .. "\nreturn BareDrop"
  local bare = assert(load("local Wd, ns = ...\n" .. code, "bare"))(W, Ns)
  -- JcJ affiché (11 cases, 5 colonnes, la capture de l'user) : même hauteur de panneau avec et sans la barre
  Wd.NTiles = function() return 11 end
  L.Rows = function(c) return rowsOf(11, c) end
  UI.snapshot.tiles[10] = 10
  shown = true local _, withBar = L.GridSize(5)
  shown = false local _, without = L.GridSize(5)
  check(withBar == without, "cocher ou décocher la barre ne change pas la hauteur : " .. withBar .. " / " .. without)
  local t = { data = { kind = "total" }, bg333 = tex(), checkTex = tex(), hoverTex = tex(), hlTex = tex(), countFS = tex(), _clsSlot = tex(), _numShade = tex(), icon = tex(), _bevel = {} }
  shown = false
  check(bare(t) and not t.bg333.on and t.bg333.a == 0 and bevel == false and not t.hlTex.on and not t._clsSlot.on and not t._numShade.on and t.hoverTex.a == 0 and not t.countFS.on, "goutte seule : ni fond gris, ni cadre, ni nombre")
  check(t.icon.on, "goutte seule : l'icône reste")
  t.data = { kind = "skill" }
  check(not bare(t) and t.bg333.on and t.bg333.a == 1 and bevel == true and t.checkTex.a == 1 and t.hoverTex.a == 1, "case réutilisée pour une compétence : fond et cadre reviennent")
end
print(fail == 0 and "OK : goutte toujours présente (option Niveau total décochée)" or ("ÉCHECS : " .. fail))
os.exit(fail == 0 and 0 or 1)
